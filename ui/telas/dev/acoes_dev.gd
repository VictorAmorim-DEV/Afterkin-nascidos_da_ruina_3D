class_name AcoesDev
extends RefCounted
## Comandos DEV que MUDAM o estado do jogo (M3D-02.5C4). Uma fonte só para o painel DEV (Ctrl+F5) e o diagnóstico
## (Ctrl+F8). Cada comando confere Dev.ativo() antes de tudo: fora da build de depuração ele não faz nada, mesmo se
## for chamado por outro caminho que não um botão. Só chamam funções que o core já tem (nada de regra nova aqui);
## os valores ficam dentro das faixas válidas. Devolvem o texto do resultado ("" = recusado, sem efeito; começando
## por RECUSA = recusado com o motivo).
## Condições (C4): passam pelas regras de Condicoes (várias coexistem, sem duplicar; incompatível só por regra).

const RECUSADO: String = ""
const RECUSA: String = "Recusado: "
const TRAVAS: Array = [["invencivel", "Invencível"], ["necessidades", "Necessidades congeladas"], ["folego", "Fôlego infinito"]]
const HABILIDADES_TESTE: Array = [["diagnostico", "Diagnóstico"], ["tratar_ferimentos", "Tratar ferimentos"],
	["cirurgia", "Cirurgia"], ["preparar_remedios", "Preparar remédios"]]
const DOENCAS_TESTE: Array = [["Leptospirose", "Lepto"], ["Febre da carniça", "Febre"], ["Disenteria", "Disent."]]
const PASTA_CAPTURAS: String = "user://capturas/"


static func dados_local() -> PersonagemDados:
	var j: Node3D = Jogadores.local()
	return Jogadores.dados_de(j) if j != null else null


static func _pode() -> bool:
	return Dev.ativo()


# ---------------------------------------------------------------- relógio do mundo

static func pausar_relogio() -> String:
	if not _pode() or Relogio.do_mundo == null:
		return RECUSADO
	Relogio.do_mundo.pausado = not Relogio.do_mundo.pausado
	return "Relógio pausado." if Relogio.do_mundo.pausado else "Relógio andando."


static func escala_relogio(e: float) -> String:
	if not _pode() or Relogio.do_mundo == null:
		return RECUSADO
	Relogio.do_mundo.escala = e
	return "Velocidade do relógio ×%s." % str(e)


static func avancar_horas(h: float) -> String:
	if not _pode() or Relogio.do_mundo == null:
		return RECUSADO
	Relogio.do_mundo.avancar_horas(h)
	return "+%s h." % str(h)


## Hora certa sem fazer o tempo passar (para testar o sol).
static func definir_hora(h: float) -> String:
	if not _pode() or Relogio.do_mundo == null:
		return RECUSADO
	Relogio.do_mundo.definir(Relogio.do_mundo.dia, h * 60.0)
	return "Hora: %02d:00." % int(h)


# ---------------------------------------------------------------- necessidades e vida

static func reduzir(d: PersonagemDados, campo: String, qtd: float = 25.0) -> String:
	if not _pode() or d == null or not campo in ["fome", "sede", "descanso"]:
		return RECUSADO
	d.set(campo, clampf(float(d.get(campo)) - qtd, 0.0, 100.0))
	return "%s −%d." % [campo.capitalize(), int(qtd)]


static func dano(d: PersonagemDados, n: float = 20.0) -> String:
	if not _pode() or d == null or d.morto:
		return RECUSADO
	d.receber_dano(n)
	return "Dano %d." % int(n)


static func renascer(d: PersonagemDados) -> String:
	if not _pode() or d == null or not d.morto:
		return RECUSADO
	d.renascer()
	return "Renasceu."


# ---------------------------------------------------------------- condições (doenças, infecção, sangue)

static func doenca(d: PersonagemDados, tipo: String) -> String:
	if not _pode() or d == null or not Doencas.tipos().has(tipo):
		return RECUSADO
	return _aplicar(d, tipo)


## Aplica pelas regras de Condicoes: coexiste com as outras, não duplica, recusa por incompatibilidade explícita.
static func _aplicar(d: PersonagemDados, tipo: String) -> String:
	match Condicoes.aplicar(d, tipo):
		Condicoes.Resultado.JA_ATIVA:
			return RECUSA + "já está com %s (não duplica nem reinicia o prazo)." % tipo
		Condicoes.Resultado.INCOMPATIVEL:
			return RECUSA + Condicoes.motivo_incompativel(d, tipo)
	d.avisar("[teste] %s." % tipo)
	return "%s aplicada (%d ativa%s)." % [tipo, d.condicoes.size(), "s" if d.condicoes.size() > 1 else ""]


static func incubar(d: PersonagemDados) -> String:
	if not _pode() or d == null or d.morto:
		return RECUSADO
	if d.incubacao_h >= 0.0:
		return RECUSA + "a disenteria já está incubando (não duplica)."
	if Condicoes.tem(d, "Disenteria"):
		return RECUSA + "já está com disenteria; a incubação não teria o que trazer."
	d.incubacao_h = RegrasSobrevivencia.num("bebida", "incubacao_min_h")
	d.avisar("[teste] disenteria incubando (2 h).")
	return "Disenteria incubando."


## Sem infecção: começa uma (as doenças ficam). Já infectado: a regra do core adianta o prazo (não duplica).
static func mordida(d: PersonagemDados) -> String:
	if not _pode() or d == null or d.morto:
		return RECUSADO
	var motivo: String = Condicoes.motivo_incompativel(d, Infeccao.tipo())
	if motivo != "" and not Infeccao.ativa(d):
		return RECUSA + motivo
	var msg: String = Infeccao.morder(d)
	d.avisar(msg)
	return msg if msg != "" else "Mordida."


## Só o personagem passa 12 h (todas as condições, a incubação e as necessidades andam); o relógio do mundo não.
static func avancar_corpo(d: PersonagemDados) -> String:
	if not _pode() or d == null or d.morto:
		return RECUSADO
	d.passar_horas(12.0, false)
	return "+12 h no personagem."


## Tira só esta condição; as outras e a incubação ficam. Mesma regra do remédio que cura (Infeccao.curar zera o sol).
static func remover_condicao(d: PersonagemDados, tipo: String) -> String:
	if not _pode() or d == null:
		return RECUSADO
	if not Condicoes.tem(d, tipo):
		return RECUSA + "%s não está ativa." % tipo
	if tipo == Infeccao.tipo():
		Infeccao.curar(d)
	else:
		Condicoes.remover(d, tipo)
	return "%s removida (%d ativa%s)." % [tipo, d.condicoes.size(), "s" if d.condicoes.size() != 1 else ""]


## Ferramenta DEV: tira todas as condições de uma vez (a incubação tem comando próprio).
static func remover_todas(d: PersonagemDados) -> String:
	if not _pode() or d == null:
		return RECUSADO
	if not Condicoes.alguma(d):
		return RECUSA + "nenhuma condição ativa."
	var n: int = d.condicoes.size()
	if Infeccao.ativa(d):
		Infeccao.curar(d)
	Condicoes.limpar(d)
	return "DEV: %d condição(ões) removida(s)." % n


static func cancelar_incubacao(d: PersonagemDados) -> String:
	if not _pode() or d == null:
		return RECUSADO
	if d.incubacao_h < 0.0:
		return RECUSA + "nada incubando."
	d.incubacao_h = -1.0
	return "Incubação cancelada."


# ---------------------------------------------------------------- travas de teste (C4)

## Liga ou desliga uma trava ("invencivel", "necessidades", "folego"). Só na memória, nunca no save.
static func definir_trava(d: PersonagemDados, trava: String, lig: bool) -> String:
	if not _pode() or d == null:
		return RECUSADO
	match trava:
		"invencivel":
			d.dev_invencivel = lig
		"necessidades":
			d.dev_necessidades_congeladas = lig
		"folego":
			d.dev_folego_infinito = lig
			if lig:
				d.stamina = maxf(d.stamina, d.stamina_max * d.teto_folego())
				d.exausto = false
		_:
			return RECUSADO
	return "%s: %s." % [_nome_trava(trava), "LIGADO" if lig else "desligado"]


static func trava(d: PersonagemDados, nome: String) -> bool:
	if d == null:
		return false
	match nome:
		"invencivel": return d.dev_invencivel
		"necessidades": return d.dev_necessidades_congeladas
		"folego": return d.dev_folego_infinito
	return false


## Travas ligadas do personagem, para o aviso na tela ("" = nenhuma).
static func travas_ligadas(d: PersonagemDados) -> String:
	var l: PackedStringArray = []
	for t in TRAVAS:
		if trava(d, str(t[0])):
			l.append(str(t[1]).to_lower())
	return " · ".join(l)


static func _nome_trava(t: String) -> String:
	for par in TRAVAS:
		if str(par[0]) == t:
			return str(par[1])
	return t


static func sangue(d: PersonagemDados, fonte: String) -> String:
	if not _pode() or d == null or d.morto:
		return RECUSADO
	var msg: String = Sangue.beber(d, fonte)
	d.avisar(msg if msg != "" else "Você não tem por que beber sangue.")
	return msg if msg != "" else "Sem efeito nesta espécie."


# ---------------------------------------------------------------- espécie e habilidades

## Troca a espécie sem reiniciar o personagem (a mesma chamada do diagnóstico desde a 02.4).
static func definir_especie(d: PersonagemDados, raca: String) -> String:
	if not _pode() or d == null or d.morto or not PersonagemDados.NOMES_RACA.has(raca):
		return RECUSADO
	d.definir_raca(raca, false)
	d.avisar("[teste] espécie: %s." % d.nome_raca())
	return "Espécie: %s." % d.nome_raca()


static func proxima_especie(d: PersonagemDados) -> String:
	if d == null:
		return RECUSADO
	var ordem: Array = PersonagemDados.NOMES_RACA.keys()
	return definir_especie(d, str(ordem[(ordem.find(d.raca) + 1) % ordem.size()]))


static func definir_habilidade(d: PersonagemDados, h: String, lig: bool) -> String:
	if not _pode() or d == null:
		return RECUSADO
	if lig and not d.habilidades.has(h):
		d.habilidades.append(h)
	elif not lig:
		d.habilidades.erase(h)
	return "%s: %s." % [h, "simulada" if lig else "removida"]


static func alternar_habilidade(d: PersonagemDados, h: String) -> String:
	if d == null:
		return RECUSADO
	return definir_habilidade(d, h, not d.habilidades.has(h))


# ---------------------------------------------------------------- inventário e fabricação

static func adicionar_item(d: PersonagemDados, id: String, qtd: int) -> String:
	if not _pode() or d == null or not Itens.existe(id) or qtd < 1:
		return RECUSADO
	var resto: int = d.inventario.adicionar_parcial(id, qtd)
	return "Sem espaço para %d." % resto if resto > 0 else "Adicionado: %d × %s." % [qtd, Itens.nome(id)]


## Novo personagem da mesma espécie: kit inicial + kit da origem ("" = sem origem).
static func gerar_kit(d: PersonagemDados, origem: String) -> String:
	if not _pode() or d == null:
		return RECUSADO
	d.definir_raca(d.raca, true)
	d.definir_origem(origem)
	return "Kit inicial + kit da origem."


static func simular_bancada(lig: bool) -> String:
	if not _pode():
		return RECUSADO
	Itens.bancada_ate = Time.get_ticks_msec() + 3600000 if lig else 0
	return "Bancada simulada (1 h)." if lig else "Fora da bancada."


static func na_bancada() -> bool:
	return Time.get_ticks_msec() < Itens.bancada_ate


# ---------------------------------------------------------------- capturas

## Salva a imagem atual do viewport em user://capturas/dev_<data>.png. Devolve o caminho.
static func capturar(vp: Viewport) -> String:
	if not _pode() or vp == null:
		return RECUSADO
	var img: Image = vp.get_texture().get_image()
	if img == null or img.is_empty():
		return RECUSADO
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA_CAPTURAS))
	var nome: String = "dev_%s.png" % Time.get_datetime_string_from_system().replace(":", "").replace("-", "").replace("T", "_")
	var caminho: String = PASTA_CAPTURAS + nome
	return caminho if img.save_png(caminho) == OK else RECUSADO
