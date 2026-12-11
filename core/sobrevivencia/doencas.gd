# Portado de: scripts/player/player.gd (2D v2d-final): SINTOMAS, AVISOS_ESTAGIO, nova_disenteria,
# nova_febre_carnica, infectar, sintoma, _estagio_doenca, _atualizar_doenca, _atualizar_incubacao e texto_doenca.
# As tabelas viraram dados (data/sobrevivencia/regras.json, "doencas"); doença nova = só dados.
class_name Doencas
extends RefCounted
## Regras das doenças comuns (Leptospirose, Febre da carniça, Disenteria). Desde a C4 cada doença é uma entrada da
## lista de condições do personagem (Condicoes): {tipo, categoria "doenca", horas (restam), total, estagio, origem}.
## Várias doenças distintas coexistem; o tempo e os fins passam por Condicoes.passar.


static func nova(tipo: String) -> Dictionary:
	var def: Dictionary = RegrasSobrevivencia.doenca(tipo)
	if def.is_empty():
		return {}
	var total: float = float(def["total_h"])
	return {"tipo": tipo, "categoria": Condicoes.DOENCA, "horas": total, "total": total, "estagio": 0.0,
		"origem": str(def.get("origem", ""))}


static func tipos() -> Array:
	return RegrasSobrevivencia.secao("doencas").keys()


## Fator do sintoma 'i' (0 fôlego, 1 velocidade, 2 fome, 3 vida perdida por segundo, 4 sede) desta doença, no
## estágio dela. O personagem combina as condições em Condicoes.sintoma.
static func sintoma_de(c: Dictionary, i: int) -> float:
	var def: Dictionary = RegrasSobrevivencia.doenca(str(c.get("tipo", "")))
	if def.is_empty():
		return Condicoes.NEUTRO[i]
	var t: Array = (def["sintomas"] as Array)[clampi(int(c.get("estagio", 0.0)), 0, 3)]
	return float(t[i])


## Estágio agora. As doenças seguem 4 quartos do prazo; a disenteria sobe rápido (1 h → 1, 3 h → 2) e fica no 2.
static func estagio_de(c: Dictionary) -> float:
	var total: float = float(c.get("total", 48.0))
	var passou: float = total - float(c.get("horas", total))
	var def: Dictionary = RegrasSobrevivencia.doenca(str(c.get("tipo", "")))
	if def.has("estagio_por_horas"):
		var lim: Array = def["estagio_por_horas"]
		return 0.0 if passou < float(lim[0]) else (1.0 if passou < float(lim[1]) else 2.0)
	return clampf(passou / total * 4.0, 0.0, 3.0)


## Contágio por mordida ou golpe de bicho (2D: infectar). Devolve true se pegou alguma coisa nova. Já com a mesma
## doença: não reinicia o prazo (C4; no 2D a mordida nova zerava o relógio da doença, efeito do campo único).
static func infectar(d: PersonagemDados, origem: String) -> bool:
	if d.morto:
		return false
	if d.raca == "zombie" and origem == "rat":
		return false
	if d.raca == origem and origem != "rat":
		return false                             # já é dessa raça: a mutação não faria nada
	var ia: Dictionary = RegrasSobrevivencia.secao("infeccao_animal")
	var chance: float = float((ia["chance"] as Dictionary).get(origem, 0.5))
	if d.raca == "human":
		chance += float(ia["bonus_humano"])
	if d.sortear() >= chance:
		return false
	if origem == "vampire":
		d.avisar(Infeccao.morder(d))
		return true
	var tipo: String = str((ia["doenca"] as Dictionary).get(origem, "Febre da carniça"))
	if Condicoes.aplicar(d, tipo) != Condicoes.Resultado.APLICADA:
		return false
	d.avisar(str(RegrasSobrevivencia.doenca(tipo).get("contraiu", "")))
	return true


## A incubação (água contaminada) anda; quando acaba, a disenteria aparece, se ainda não estiver ativa. Coexiste com
## as outras condições (até a C4 só aparecia com o personagem sem nenhuma).
static func passar_incubacao(d: PersonagemDados, horas: float, piso: float) -> void:
	if d.incubacao_h < 0.0:
		return
	d.incubacao_h -= horas
	if piso > 0.0:
		d.incubacao_h = maxf(piso, d.incubacao_h)  # a disenteria aparece logo depois de acordar
	if d.incubacao_h > 0.0:
		return
	d.incubacao_h = -1.0
	if Condicoes.aplicar(d, "Disenteria") == Condicoes.Resultado.APLICADA:
		d.avisar(str(RegrasSobrevivencia.doenca("Disenteria")["contraiu"]))


## Devolve 'h' horas ao prazo desta condição (sem passar do total) e recalcula o estágio.
static func aliviar(c: Dictionary, h: float) -> void:
	var total: float = float(c.get("total", 48.0))
	c["horas"] = minf(total, float(c["horas"]) + h)
	c["estagio"] = float(Condicoes.estagio(c))
