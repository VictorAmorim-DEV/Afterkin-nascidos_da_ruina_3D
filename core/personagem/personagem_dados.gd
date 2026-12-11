# Portado de: scripts/player/player.gd (2D v2d-final): vitais, fôlego, fome, sede, cansaço, raça, origem e o save
# do personagem. O corpo (movimento, posturas, colisão) fica em entidades/jogador/; o visual também.
class_name PersonagemDados
extends RefCounted
## Estado lógico de um personagem, separado do corpo e do visual. Um por jogador (regra do co-op), serializável.
## Não conta tempo sozinho: o tempo de jogo chega pelo Relogio (passar_horas) e o tempo real pelo corpo
## (atualizar), que é como o 2D fazia (fome e sede por hora de jogo; fôlego e o dano da fome/sede zeradas por segundo).
## Valores de balanceamento = os do 2D, sem mudança.

signal morreu(causa: String)
signal renasceu
signal aviso(texto: String)                  ## mensagem curta para quem mostra (2D: aviso() → HUD)
signal infeccao_completa                     ## a infecção chegou a 0 h (virar vampiro é transformação: pendência)

const NOMES_RACA: Dictionary = {"human": "Humano", "rat": "Rato", "vampire": "Vampiro", "zombie": "Zumbi"}
const SEQUELA_VIDA: float = 10.0              ## vida máxima a menos durante a sequela (2D: Infeccao.SEQUELA_VIDA)
## Faixas de cansaço: [descanso mínimo, teto do fôlego, nome]. Abaixo de 15, esgotado: o fôlego só chega a 15%.
const TETOS_FOLEGO: Array = [[70.0, 1.0, "Descansado"], [50.0, 0.8, "Cansado"], [30.0, 0.6, "Muito cansado"],
	[15.0, 0.4, "Exausto"], [0.0, 0.15, "Esgotado"]]
## Abaixo disso o corpo conta como parado para o fôlego (2D: 12 u/s ÷ 49,48 u/m).
const LIMIAR_PARADO_M_S: float = 0.2425

# --- fôlego: balanceamento EXPERIMENTAL do 3D (decisão do Victor, 30/11/2026; substitui o do 2D) ---
## Humano saudável, descansado e sem modificadores: ~30 s correndo com o fôlego cheio, recupera tudo em ~15 s
## parado e em ~30 s andando. Os modificadores do 2D (calor, carga, cansaço, sede, doença, exaustão) continuam.
var stamina_max: float = 100.0
var gasto_correr: float = 100.0 / 30.0       ## taxa de referência por segundo no modo rápido (em pé = 100%)
var consumo_em_pe: float = 1.0               ## fração da taxa por postura no modo rápido
var consumo_agachado: float = 0.75
var consumo_deitado: float = 0.5
var regen_parado: float = 100.0 / 15.0       ## por segundo, parado em pé
var regen_andando: float = 100.0 / 30.0      ## por segundo, andando em pé
## Agachado e deitado recuperam mais, na mesma proporção do 2D (18 e 24 contra 13 parado).
var regen_agachado: float = 100.0 / 15.0 * 18.0 / 13.0
var regen_deitado: float = 100.0 / 15.0 * 24.0 / 13.0
var gasto_pulo: float = 10.0                 ## por pulo (2D)
var limite_exaustao: float = 20.0            ## fôlego mínimo para voltar a correr depois da exaustão (20%)
## Cheias, a fome zera em ~1,5 dia de jogo e a sede em ~0,75 dia (docs/DECISOES_DESIGN.md Q29).
var fome_por_hora: float = 2.78
var sede_por_hora: float = 5.56
var sede_no_calor: float = 0.5               ## +50% de sede no calor máximo (tarde)
var sede_correndo: float = 0.3               ## +30% de sede correndo
var folego_no_calor: float = 0.3             ## correr no calor máximo gasta +30% de fôlego
## Descanso 100 = descansado. Acordado, zera em ~20 h de jogo.
var cansaco_por_hora: float = 5.0
var cansaco_correndo: float = 0.6            ## +60% de cansaço correndo
var descanso_na_cama: float = 14.0           ## quanto volta por hora descansando na cama
var dano_fome_s: float = 0.7                 ## vida por segundo real com a fome em 0
var dano_sede_s: float = 1.0                 ## vida por segundo real com a sede em 0

# --- identidade ---
var genero: String = "m"                     ## "m" ou "f": as falas dos NPCs se ajustam
var origem: String = ""                      ## policial, mecanico, enfermeiro ou mestre_obras (Origens)
var local_inicio: String = ""                ## onde estava quando tudo começou
var raca: String = "human"                   ## human, rat, vampire ou zombie
var forma: String = "human"                  ## só o rato alterna: "human" ou "rat"

# --- vitais ---
var vida_max: float = 100.0
var vida: float = 100.0
var stamina: float = 100.0                   ## fôlego
var exausto: bool = false
var variacao_folego_s: float = 0.0           ## quanto o fôlego mudou por segundo no último quadro (diagnóstico)
var fome: float = 100.0                      ## 100 = saciado
var sede: float = 100.0                      ## 100 = hidratado
var descanso: float = 100.0                  ## 100 = descansado
var morto: bool = false
var carga: float = 0.0                       ## sobrecarga da mochila (0 a 1), revista sempre que a mochila muda
var inventario: Inventario = Inventario.new()
var atalhos: Atalhos = Atalhos.new()          ## teclas 1–8 (02.5B): vínculos com itens reais da mochila

# --- saúde, infecção e sangue (regras em Doencas, Infeccao e Sangue; números em data/sobrevivencia/regras.json) ---
var condicoes: Array[Dictionary] = []        ## condições ativas (vazia = saudável), uma por tipo; regras em Condicoes
var causa_condicao: String = ""              ## a condição cujo fim matou (para a causa da morte); limpa ao renascer
var incubacao_h: float = -1.0                ## horas até a disenteria aparecer (< 0 = nada incubando)
var sol: float = 0.0                         ## exposição solar do vampiro, em segundos ao sol direto
var sangue_t: float = 0.0                    ## horas que ainda restam do efeito do sangue
var sangue_forca: float = 0.0
var sangue_vel: float = 0.0
var sequela_h: float = 0.0                   ## horas de sequela do tratamento da Sede (vida máxima menor)
# --- travas de teste (C4): só o painel DEV liga, por AcoesDev, que confere Dev.ativo(). Começam desligadas, ficam
# só na memória (para_dict não as grava) e valem só para este personagem. Sem elas ligadas, nada muda nas regras.
var dev_invencivel: bool = false             ## não perde vida nem morre (dano, fome, sede, sol, doença)
var dev_necessidades_congeladas: bool = false  ## fome, sede e descanso não baixam (comer, beber e dormir ainda sobem)
var dev_folego_infinito: bool = false        ## o fôlego não gasta (correr, pular) e a exaustão não acontece
var habilidades: Array[String] = []          ## habilidades aprendidas (Medicina...), por personagem (regra do co-op)

# --- o que o corpo informa a cada quadro (não vai para o save) ---
var noite: bool = false                      ## Relogio.eh_noite() do mundo
var ao_sol: bool = false                     ## de dia e fora de cobertura (2D: ao_sol_direto)
## Temperatura (02.4 rev. 3, valores experimentais em regras.json "fogueira"). Ainda sem efeito no corpo:
## hipotermia, hipertermia e temperatura corporal ficam para avaliação (pendência).
var temperatura_ambiente: float = 23.0       ## °C do ar (Relogio.temperatura)
var calor_alvo: float = 0.0                  ## °C que as fogueiras dão aqui agora (a mais forte, sem somar)
var calor_atual: float = 0.0                 ## °C acumulados, que andam até o alvo aos poucos (tempo real)
var aquecido: bool:                          ## alguma fogueira acesa está aquecendo agora
	get: return calor_alvo > 0.0
var temperatura_sentida: float:
	get: return temperatura_ambiente + calor_atual
var descansando: bool = false                ## deitado numa cama, descansando (o tempo corre normal)
var dormindo: bool = false                   ## dormindo: o relógio do mundo avança e a fome/sede caem a 60%
## Sorteio de 0 a 1 (randf). Os testes trocam por um valor fixo para forçar contágio, cura e morte.
var sorteador: Callable = randf

var _ultimo_dano: String = ""


func _init() -> void:
	inventario.pessoal = true                  # veste mochila; slots do corpo + os da mochila (02.5B)
	inventario.mudou.connect(_atualizar_carga)
	inventario.mudou.connect(_conferir_atalhos)


## Item individual que saiu da mochila: o atalho dele solta (02.5B). Método, não lambda: sem ciclo de referência.
func _conferir_atalhos() -> void:
	atalhos.limpar_invalidos(inventario)


## Peso da mochila → carga (2D: _carga = inventario.sobrecarga()). Afeta velocidade, fôlego e pulo (fórmulas do 2D).
func _atualizar_carga() -> void:
	carga = inventario.sobrecarga()


func avisar(texto: String) -> void:
	if texto != "":
		aviso.emit(texto)


func sortear() -> float:
	return float(sorteador.call())


## Medicina e afins. A Enfermeira(o) já sabe diagnosticar (2D: Medicina.tem).
func tem_habilidade(h: String) -> bool:
	return habilidades.has(h) or (h == "diagnostico" and origem == "enfermeiro")


# =====================================================================
# Identidade e espécie
# =====================================================================

func forma_rato() -> bool:
	return raca == "rat" and forma == "rat"


func nome_raca() -> String:
	return str(NOMES_RACA.get(raca, raca))


func vida_max_atual() -> float:
	return (60.0 if forma_rato() else 100.0) - (SEQUELA_VIDA if sequela_h > 0.0 else 0.0)


## Escolhe a raça. 'reiniciar' = começo de partida (zera vida, fome, sede e doença).
func definir_raca(r: String, reiniciar: bool = true) -> void:
	raca = r
	forma = "rat" if r == "rat" else "human"
	vida_max = vida_max_atual()
	if reiniciar:
		vida = vida_max
		fome = 100.0
		sede = 100.0
		incubacao_h = -1.0
		sol = 0.0
		Condicoes.limpar(self)
		sangue_t = 0.0
		sangue_forca = 0.0
		sangue_vel = 0.0
		inventario.inicial()
	else:
		vida = minf(vida, vida_max)


## Origem do personagem: guarda e entrega o kit (2D). Só no começo da partida; o que não couber sai por
## inventario.sobrou (quem tem o corpo larga no chão).
func definir_origem(o: String) -> void:
	origem = o
	inventario.receber_kit(o)


# =====================================================================
# Fôlego e cansaço
# =====================================================================

func _faixa_cansaco() -> Array:
	for f in TETOS_FOLEGO:
		if descanso >= float(f[0]):
			return f
	return TETOS_FOLEGO[-1]


## Até quanto o fôlego recarrega agora (fração do máximo), pelo cansaço.
func teto_folego() -> float:
	return float(_faixa_cansaco()[1])


func nome_cansaco() -> String:
	return str(_faixa_cansaco()[2])


func pode_correr() -> bool:
	return not morto and not exausto and stamina > 0.0


func pode_pular() -> bool:
	return not morto and stamina >= gasto_pulo


func gastar_pulo() -> void:
	if dev_folego_infinito:
		return
	stamina = maxf(0.0, stamina - gasto_pulo * (1.0 + carga))


## Multiplicador da velocidade do corpo (2D: velocidade_atual sem a postura, que é do corpo).
func fator_velocidade() -> float:
	var v: float = 1.0
	if exausto:
		v *= 0.85
	v *= 1.0 - 0.5 * carga
	if raca == "zombie":
		v *= 0.85
	if forma_rato():
		v *= 1.25
	v *= sintoma(1)
	return v * (1.0 + sangue_vel)


## Fração da taxa de referência que o modo rápido gasta nesta postura (1 em pé, 0,75 agachado, 0,5 deitado).
func fator_esforco(agachado: bool, deitado: bool) -> float:
	if deitado:
		return consumo_deitado
	if agachado:
		return consumo_agachado
	return consumo_em_pe


## Efeito das condições no índice i: 0 fôlego, 1 velocidade, 2 fome, 3 vida perdida por segundo, 4 sede.
## Com várias, vale o pior de cada tipo (Condicoes.COMBINACAO).
func sintoma(i: int) -> float:
	return Condicoes.sintoma(self, i)


# =====================================================================
# Tempo real (chamado pelo corpo a cada quadro de física)
# =====================================================================

## O fôlego e o dano da fome/sede zeradas correm em segundos reais, como no 2D.
## 'rapido' = deslocamento rápido EFETIVO (o corpo andando no modo rápido, não só o Shift apertado).
func atualizar(delta: float, rapido: bool, rapidez_m_s: float, agachado: bool, deitado: bool, calor: float) -> void:
	if morto:
		variacao_folego_s = 0.0
		return
	var antes: float = stamina
	var vida_antes: float = vida
	_atualizar_folego(delta, rapido, rapidez_m_s, agachado, deitado, calor)
	if dev_folego_infinito:
		stamina = maxf(stamina, antes)
		exausto = false
	variacao_folego_s = (stamina - antes) / delta if delta > 0.0 else 0.0
	if fome <= 0.0:
		vida = maxf(0.0, vida - delta * dano_fome_s)
	if raca != "vampire" and sede <= 0.0:
		vida = maxf(0.0, vida - delta * dano_sede_s)
	_atualizar_sol(delta)
	atualizar_calor(delta)
	vida = maxf(0.0, vida - sintoma(3) * delta)   # doença grave: vida por segundo real (2D)
	if dev_invencivel:
		vida = maxf(vida, vida_antes)
	_checar_morte()


## O calor acumulado anda até o alvo: sobe 0,5 °C/s e desce 0,25 °C/s (segundos reais; parado com o jogo pausado,
## porque quem chama é o quadro de física). Independe do FPS: só depende de 'delta'.
func atualizar_calor(delta: float) -> void:
	var r: Dictionary = RegrasSobrevivencia.secao("fogueira")
	var taxa: float = float(r["aquecer_taxa_c_s"]) if calor_alvo > calor_atual else float(r["resfriar_taxa_c_s"])
	calor_atual = move_toward(calor_atual, calor_alvo, taxa * delta)


## Vampiro (ou infectado da Sede em diante) de dia, a céu aberto: acima de 60 s seguidos, queima. Segundos reais (2D).
func exposto_ao_sol() -> bool:
	return Infeccao.sol(self) > 0.0 and ao_sol


func _atualizar_sol(delta: float) -> void:
	var r: Dictionary = RegrasSobrevivencia.secao("sol")
	var k: float = Infeccao.sol(self)
	if k > 0.0 and not noite:
		if ao_sol:
			sol += delta * k
			if sol > float(r["limite_s"]):
				vida = maxf(0.0, vida - delta * float(r["dano_s"]) * k)
		else:
			sol = maxf(0.0, sol - delta * float(r["recupera_sombra_s"]))
	elif noite:
		sol = maxf(0.0, sol - delta * float(r["recupera_noite_s"]))


func _atualizar_folego(delta: float, rapido: bool, rapidez_m_s: float, agachado: bool, deitado: bool, calor: float) -> void:
	if rapido:
		var gasto: float = gasto_correr * fator_esforco(agachado, deitado)
		stamina = maxf(0.0, stamina - gasto * (1.0 + folego_no_calor * calor) * (1.0 + carga) * delta)
		if stamina <= 0.0:
			exausto = true
		return
	var regen: float = regen_andando if rapidez_m_s > LIMIAR_PARADO_M_S else regen_parado
	if deitado:
		regen = regen_deitado
	elif agachado:
		regen = regen_agachado
	if exausto:
		regen *= 0.8
	regen *= sintoma(0)
	if sede < 20.0:
		regen *= 0.6                           # desidratado, o fôlego volta mais devagar
	var teto: float = stamina_max * teto_folego()
	if stamina > teto:
		stamina = maxf(teto, stamina - 6.0 * delta)   # mudou de faixa: o fôlego extra se esvai aos poucos
	else:
		stamina = minf(teto, stamina + regen * delta)
	if exausto and stamina >= minf(limite_exaustao, teto * 0.9):
		exausto = false


# =====================================================================
# Tempo de jogo (vem do Relogio.tempo_passou; nunca contado aqui)
# =====================================================================

## Passaram 'horas' de jogo. 'pulado' = avanço controlado (2D: passar_tempo), sem calor nem esforço.
## 'esforco' = fator_esforco da postura no modo rápido (0 sem modo rápido): escala o extra de sede e cansaço do 2D.
func passar_horas(horas: float, pulado: bool, esforco: float = 0.0, calor: float = 0.0, na_cama: bool = false) -> void:
	if morto or horas <= 0.0:
		return
	var antes: Array[float] = [fome, sede, descanso, vida]
	_passar_horas(horas, pulado, esforco, calor, na_cama)
	if dev_necessidades_congeladas:
		fome = maxf(fome, antes[0])
		sede = maxf(sede, antes[1])
		descanso = maxf(descanso, antes[2])
	if dev_invencivel:
		vida = maxf(vida, antes[3])


func _passar_horas(horas: float, pulado: bool, esforco: float, calor: float, na_cama: bool) -> void:
	var piso: float = RegrasSobrevivencia.num("sono", "piso_doenca_h")
	if dormindo:                               # 2D: _passar_horas_dormindo (fome e sede a 60%, sem sintomas)
		var k_sono: float = RegrasSobrevivencia.num("sono", "fator_fome_sede")
		fome = maxf(0.0, fome - horas * fome_por_hora * k_sono)
		if raca != "vampire":
			sede = maxf(0.0, sede - horas * sede_por_hora * k_sono)
		_passar_saude(horas, piso)
		return
	if pulado:
		descanso = maxf(0.0, descanso - horas * cansaco_por_hora)
		fome = maxf(0.0, fome - horas * fome_por_hora * sintoma(2))
		if raca != "vampire":
			sede = maxf(0.0, sede - horas * sede_por_hora * sintoma(4))
		_passar_saude(horas, piso)
		return
	if na_cama or descansando:
		descanso = minf(100.0, descanso + horas * descanso_na_cama)
	else:
		descanso = maxf(0.0, descanso - horas * cansaco_por_hora * (1.0 + cansaco_correndo * esforco))
	fome = maxf(0.0, fome - horas * fome_por_hora * sintoma(2))
	if raca != "vampire":                      # o vampiro troca fome e sede por sangue (M3D-02.4)
		var k: float = (1.0 + sede_no_calor * calor) * (1.0 + sede_correndo * esforco)
		sede = maxf(0.0, sede - horas * sede_por_hora * k * sintoma(4))
	_passar_saude(horas, 0.0)


## Doença, incubação, sequela e efeito do sangue andam com o relógio. 'piso' > 0: nada se resolve (sono, pulo).
func _passar_saude(horas: float, piso: float) -> void:
	Condicoes.passar(self, horas, piso)
	if sequela_h > 0.0:
		sequela_h -= horas
		if sequela_h <= 0.0:
			sequela_h = 0.0
			vida_max = vida_max_atual()
			avisar("A fraqueza do tratamento passou.")
	if sangue_t > 0.0:
		sangue_t -= horas
		if sangue_t <= 0.0:
			sangue_t = 0.0
			sangue_forca = 0.0
			sangue_vel = 0.0
			avisar("A força do sangue passou.")
	_checar_morte()


# =====================================================================
# Comer, beber e dormir (o uso dos itens fica em UsoItens)
# =====================================================================

## Por que não dá para beber agora ("" = dá). Não muda nada.
func motivo_nao_beber(ignorar_sede: bool = false) -> String:
	if raca == "vampire":
		return "A água não mata mais a sua sede."
	if not ignorar_sede and sede >= RegrasSobrevivencia.num("bebida", "nao_tem_sede"):
		return "Você não está com sede."
	return ""


## Bebe: +'qtd' de sede. 'chance_doenca' = chance de incubar disenteria (aparece de 2 a 5 h depois, sem aviso
## na hora). Devolve false se não bebeu (nada muda).
func beber(qtd: float, chance_doenca: float, de_onde: String, extra: String = "") -> bool:
	var motivo: String = motivo_nao_beber()
	if motivo != "":
		avisar(motivo + extra)
		return false
	sede = minf(100.0, sede + qtd)
	if chance_doenca > 0.0 and not Condicoes.tem(self, "Disenteria") and incubacao_h < 0.0 and sortear() < chance_doenca:
		var b: Dictionary = RegrasSobrevivencia.secao("bebida")
		incubacao_h = lerpf(float(b["incubacao_min_h"]), float(b["incubacao_max_h"]), sortear())
	avisar("Você bebeu %s.%s" % [de_onde, extra])
	return true


## Come: +35 de fome e +8 de vida, menos com a infecção (Infeccao.fator_comida). Sempre come (2D).
func comer(fome_ganha: float, vida_ganha: float) -> void:
	var k: float = Infeccao.fator_comida(self)
	fome = minf(100.0, fome + fome_ganha * k)
	vida = minf(vida_max, vida + vida_ganha * k)
	if k < 0.3:
		avisar("A comida desce mal e enjoa. Quase não matou a fome.")
	elif k < 1.0:
		avisar("Você comeu, mas a fome estranha continua.")
	else:
		avisar("Você comeu e recuperou energia.")


## Por que não dá para dormir ("" = dá). 'perigo' = inimigo acordado por perto (quem tem o corpo sabe).
func motivo_nao_dormir(perigo: bool) -> String:
	if dormindo:
		return "Você já está dormindo."
	if perigo:
		return "Impossível dormir com perigo por perto."
	if descanso >= RegrasSobrevivencia.num("sono", "sem_sono_acima"):
		return "Você não está com sono."
	return ""


## Começa o sono. Quem chama faz o relógio do mundo avançar as horas e depois chama acordar().
func dormir() -> void:
	descansando = false
	dormindo = true


## Acorda descansado (2D: descanso 100, fôlego cheio).
func acordar() -> void:
	if not dormindo:
		return
	dormindo = false
	if morto:
		return
	descanso = 100.0
	stamina = stamina_max
	exausto = false


# =====================================================================
# Dano, morte e renascer
# =====================================================================

func receber_dano(n: float, quem: String = "") -> void:
	if morto or dev_invencivel:
		return
	_ultimo_dano = quem
	if raca == "zombie" and quem == "rat":
		return                                 # zumbi não sente a mordida do rato (V13)
	vida = maxf(0.0, vida - n)
	_checar_morte()


## Causa da morte como no 2D. O fluxo da morte (mochila no corpo, respawn, morte infectada) vem depois.
func causa_morte() -> String:
	if fome <= 0.0:
		return "de fome"
	if sede <= 0.0:
		return "de sede"
	var por: Dictionary = {"zombie": "atacado por um zumbi", "rat": "atacado por um rato gigante",
		"vampire": "atacado por um vampiro", "humano": "atacado por uma pessoa"}
	return str(por.get(_ultimo_dano, "de %s" % _condicao_fatal().to_lower()))


## Que condição matou: a que chegou ao fim; senão a que mais tira vida agora; senão "ferimentos".
func _condicao_fatal() -> String:
	if causa_condicao != "":
		return causa_condicao
	var pior: String = "ferimentos"
	var maior: float = 0.0
	for c in condicoes:
		var v: float = Condicoes._sintoma_de(self, c, 3)
		if v > maior:
			maior = v
			pior = str(c["tipo"])
	return pior


## Morte por regra (doença terminal): zera a vida e avisa.
func matar() -> void:
	if dev_invencivel:
		return
	vida = 0.0
	_checar_morte()


func _checar_morte() -> void:
	if dev_invencivel and vida <= 0.0:
		vida = minf(1.0, vida_max)              # trava de teste: nenhum caminho de regra mata
		return
	if vida <= 0.0 and not morto:
		morto = true
		morreu.emit(causa_morte())


## Renasce com os valores do 2D: vida cheia, fome e sede em 70, descanso em 80, sem doença.
func renascer() -> void:
	morto = false
	vida_max = vida_max_atual()
	vida = vida_max
	fome = 70.0
	sede = 70.0
	descanso = 80.0
	stamina = stamina_max
	exausto = false
	incubacao_h = -1.0
	sol = 0.0
	Condicoes.limpar(self)
	causa_condicao = ""
	sangue_t = 0.0
	sangue_forca = 0.0
	sangue_vel = 0.0
	dormindo = false
	descansando = false
	renasceu.emit()


# =====================================================================
# Serialização (as chaves do save do 2D; a posição e a mochila ficam com quem as tem)
# =====================================================================

func para_dict() -> Dictionary:
	return {"raca": raca, "forma": forma, "vida": vida, "fome": fome, "sede": sede, "origem": origem,
		"genero": genero, "local_inicio": local_inicio, "incubacao": incubacao_h, "stamina": stamina,
		"descanso": descanso, "sol": sol, "condicoes": Condicoes.para_lista(self),
		"sangue": [sangue_t, sangue_forca, sangue_vel], "sequela": sequela_h,
		"habilidades": habilidades.duplicate(), "atalhos": atalhos.para_dict()}.merged(inventario.para_dict())


func de_dict(d: Dictionary) -> void:
	if d.is_empty():
		return
	definir_raca(str(d.get("raca", "human")), false)
	forma = str(d.get("forma", forma))
	sequela_h = maxf(0.0, float(d.get("sequela", 0.0)))
	vida_max = vida_max_atual()
	vida = clampf(float(d.get("vida", vida_max)), 1.0, vida_max)
	fome = clampf(float(d.get("fome", 100.0)), 0.0, 100.0)
	sede = clampf(float(d.get("sede", 100.0)), 0.0, 100.0)
	origem = str(d.get("origem", ""))
	genero = str(d.get("genero", "m"))
	local_inicio = str(d.get("local_inicio", ""))
	incubacao_h = float(d.get("incubacao", -1.0))
	stamina = clampf(float(d.get("stamina", stamina_max)), 0.0, stamina_max)
	descanso = clampf(float(d.get("descanso", 100.0)), 0.0, 100.0)
	sol = maxf(0.0, float(d.get("sol", 0.0)))
	Condicoes.de_salvo(self, d)                # lê "condicoes"; o "doenca" antigo (uma só) vira lista
	var sg: Array = d.get("sangue", [0.0, 0.0, 0.0])
	sangue_t = float(sg[0])
	sangue_forca = float(sg[1])
	sangue_vel = float(sg[2])
	atalhos.de_dict(d.get("atalhos", []) as Array)
	habilidades.clear()
	for h in d.get("habilidades", []) as Array:
		habilidades.append(str(h))
	dormindo = false
	descansando = false
	if d.has("slots"):
		inventario.de_dict(d)
	morto = false
	exausto = false
