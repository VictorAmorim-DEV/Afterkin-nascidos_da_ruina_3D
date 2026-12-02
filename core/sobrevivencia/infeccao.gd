# Portado de: scripts/systems/infeccao.gd (2D v2d-final). Mesmas regras e números (agora em
# data/sobrevivencia/regras.json, seção "infeccao"); o estado continua no personagem (doenca), por jogador.
# Fica de fora: o diário, o diário da partida e o fim da infecção (virar vampiro), que é transformação (pendência).
class_name Infeccao
extends RefCounted
## Infecção vampírica: 48 h de jogo em 4 estágios: Marca (0–12 h), Fome (12–24 h), Sede (24–40 h), Limiar (40–48 h).
## No Limiar nada cura. O antídoto cura na Marca e na Fome; na Sede, só com tratamento (Cirurgia de campo ou médico).


static func r() -> Dictionary:
	return RegrasSobrevivencia.secao("infeccao")


static func tipo() -> String:
	return str(r()["tipo"])


static func total_h() -> float:
	return float(r()["total_h"])


static func nova() -> Dictionary:
	return {"tipo": tipo(), "horas": total_h(), "total": total_h(), "estagio": 0.0, "origem": "vampire"}


static func ativa(d: PersonagemDados) -> bool:
	return str(d.doenca.get("tipo", "")) == tipo()


## Estágio (0 Marca … 3 Limiar) pelas horas que restam; -1 sem a infecção.
static func estagio(d: PersonagemDados) -> int:
	if not ativa(d):
		return -1
	return estagio_por_horas(float(d.doenca["horas"]))


static func estagio_por_horas(restam: float) -> int:
	var passou: float = total_h() - restam
	var fins: Array = r()["fim_estagio_h"]
	for i in fins.size():
		if passou < float(fins[i]):
			return i
	return 3


static func nome_estagio(e: int) -> String:
	return str((r()["estagios"] as Array)[clampi(e, 0, 3)])


static func horas_ate_proximo(d: PersonagemDados) -> float:
	var e: int = estagio(d)
	if e < 0:
		return 0.0
	return float((r()["fim_estagio_h"] as Array)[e]) - (total_h() - float(d.doenca["horas"]))


static func no_limiar(d: PersonagemDados) -> bool:
	return estagio(d) >= 3


## Passa 'h' horas de jogo na infecção: o soro de contenção (pausa_h) segura primeiro.
static func passar(d: PersonagemDados, h: float) -> void:
	var pausa: float = float(d.doenca.get("pausa_h", 0.0))
	if pausa > 0.0:
		var usa: float = minf(pausa, h)
		d.doenca["pausa_h"] = pausa - usa
		h -= usa
		if float(d.doenca["pausa_h"]) <= 0.0:
			d.doenca.erase("pausa_h")
			d.avisar("O efeito do soro de contenção passou. A infecção volta a andar.")
	d.doenca["horas"] = maxf(0.0, float(d.doenca["horas"]) - h)


## Fator do sintoma 'i' (0 fôlego, 1 velocidade, 2 fome, 3 vida/s, 4 sede) no estágio atual.
static func sintoma(d: PersonagemDados, i: int) -> float:
	var e: int = estagio(d)
	var v: float = float(((r()["sintomas"] as Array)[e] as Array)[i])
	if i == 3 and d.sangue_t > 0.0:
		v = 0.0                                  # Limiar: com sangue no corpo, a vida não cai
	if i == 0 and e >= 1 and d.ao_sol:
		v *= float(r()["sol_cansa"])
	return v


## 0 a 1: quanto a noite clareia para este personagem (usado pela visão no M3D-03).
static func visao_escuro(d: PersonagemDados) -> float:
	if d.raca == "vampire":
		return float(r()["visao_escuro_vampiro"])
	var e: int = estagio(d)
	return 0.0 if e < 0 else float((r()["visao_escuro"] as Array)[e])


static func fator_comida(d: PersonagemDados) -> float:
	var e: int = estagio(d)
	return 1.0 if e < 0 else float((r()["comida"] as Array)[e])


## Quanto o sol queima: 1 para o vampiro, pelo estágio para o infectado, 0 para os outros.
static func sol(d: PersonagemDados) -> float:
	if d.raca == "vampire":
		return 1.0
	var e: int = estagio(d)
	return 0.0 if e < 0 else float((r()["sol"] as Array)[e])


## Os olhos já mudaram (Sede em diante): os NPCs notam no M3D-03.
static func olhos_mudados(d: PersonagemDados) -> bool:
	return estagio(d) >= 2


static func curar(d: PersonagemDados) -> void:
	d.doenca = {}
	d.sol = 0.0


## Tratamento da Sede (o antídoto já foi gasto): com 'chance', cura; falhando, a infecção segue e fica a sequela.
static func tratar_sede(d: PersonagemDados, chance: float) -> String:
	if d.sortear() < chance:
		curar(d)
		return "O tratamento deu certo. A febre cede, os olhos voltam ao normal. Você está curado."
	d.sequela_h = float(r()["sequela_h"])
	d.vida_max = d.vida_max_atual()
	d.vida = minf(d.vida, d.vida_max)
	return "O tratamento não pegou. O antídoto se perdeu, a infecção continua, e o corpo ficou fraco (vida máxima −%d por 3 dias)." % int(PersonagemDados.SEQUELA_VIDA)


## Começa a infecção, ou adianta +6 h se já estiver infectado. Devolve o aviso.
static func morder(d: PersonagemDados) -> String:
	if ativa(d):
		var antes: int = estagio(d)
		d.doenca["horas"] = maxf(0.01, float(d.doenca["horas"]) - float(r()["avanco_mordida_h"]))
		d.doenca["estagio"] = float(estagio(d))
		var txt: String = "A mordida rompeu fundo de novo: a infecção avançou."
		if estagio(d) > antes:
			txt += " " + str((r()["avisos"] as Array)[estagio(d)])
		return txt
	d.doenca = nova()
	return "Ele cravou os dentes fundo. Você sente o veneno entrando: você foi infectado."


## Chance de a mordida romper fundo. 'caido' = dormindo ou descansando; 'abaixado' = agachado/deitado;
## 'por_tras' = o vampiro veio por trás (quem tem o corpo calcula a direção).
static func chance_mordida(d: PersonagemDados, caido: bool, abaixado: bool, por_tras: bool) -> float:
	var c: float = float(r()["chance_frente"])
	if caido:
		c = float(r()["chance_caido"])
	elif abaixado or por_tras:
		c = float(r()["chance_costas"])
	if protegido(d):
		c -= float(r()["protecao_pescoco"])
	return clampf(c, 0.0, 1.0)


## Cachecol de couro vestido: cobre a mordida e protege o pescoço.
static func protegido(d: PersonagemDados) -> bool:
	return d.inventario.veste("cachecol_couro")


## Olhos mudados escondidos? De dia, óculos escuros; de noite, capuz (ou os óculos).
static func olhos_cobertos(d: PersonagemDados, noite: bool) -> bool:
	if d.inventario.veste("oculos_escuros"):
		return true
	return d.inventario.veste("capuz") and noite


## O que o médico diz ao examinar a mordida (estágio e horas). Serve à Medicina do M3D-03.
static func diagnostico(d: PersonagemDados) -> String:
	var e: int = estagio(d)
	if e < 0:
		return "Não vejo mordida nenhuma. Você está limpo."
	var pausa: String = " O soro está segurando, por enquanto." if float(d.doenca.get("pausa_h", 0.0)) > 0.0 else ""
	var falta: int = ceili(horas_ate_proximo(d))
	match e:
		0:
			return "A marca ainda está fresca. Você tem umas %d horas antes de a coisa começar a mandar em você.%s Com o antídoto, isso se resolve." % [falta, pausa]
		1:
			return "Já é a fome. Faltam umas %d horas para a sede. Até lá, o antídoto sozinho ainda cura.%s" % [falta, pausa]
		2:
			return "É a sede: os olhos já mudaram. Faltam umas %d horas para não ter mais volta. Agora só o antídoto com tratamento, e pode dar errado.%s" % [falta, pausa]
	return "Passou do ponto. Eu sinto muito. Faltam umas %d horas, e não há nada que eu possa fazer." % ceili(float(d.doenca["horas"]))
