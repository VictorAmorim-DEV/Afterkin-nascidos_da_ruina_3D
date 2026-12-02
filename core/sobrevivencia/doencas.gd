# Portado de: scripts/player/player.gd (2D v2d-final): SINTOMAS, AVISOS_ESTAGIO, nova_disenteria,
# nova_febre_carnica, infectar, sintoma, _estagio_doenca, _atualizar_doenca, _atualizar_incubacao e texto_doenca.
# As tabelas viraram dados (data/sobrevivencia/regras.json, "doencas"); doença nova = só dados.
class_name Doencas
extends RefCounted
## Regras das doenças comuns (Leptospirose, Febre da carniça, Disenteria) e a ponte com a infecção vampírica.
## O estado fica no personagem: doenca = {tipo, horas (restam), total, estagio, origem[, pausa_h]}.


static func nova(tipo: String) -> Dictionary:
	var def: Dictionary = RegrasSobrevivencia.doenca(tipo)
	if def.is_empty():
		return {}
	var total: float = float(def["total_h"])
	return {"tipo": tipo, "horas": total, "total": total, "estagio": 0.0, "origem": str(def.get("origem", ""))}


static func tipos() -> Array:
	return RegrasSobrevivencia.secao("doencas").keys()


## Fator do sintoma 'i' (0 fôlego, 1 velocidade, 2 fome, 3 vida perdida por segundo, 4 sede); 1 (ou 0) sem doença.
static func sintoma(d: PersonagemDados, i: int) -> float:
	if Infeccao.ativa(d):
		return Infeccao.sintoma(d, i)
	var def: Dictionary = RegrasSobrevivencia.doenca(str(d.doenca.get("tipo", "")))
	if d.doenca.is_empty() or def.is_empty():
		return 0.0 if i == 3 else 1.0
	var t: Array = (def["sintomas"] as Array)[clampi(int(d.doenca.get("estagio", 0.0)), 0, 3)]
	return float(t[i])


## Estágio agora. As doenças seguem 4 quartos do prazo; a disenteria sobe rápido (1 h → 1, 3 h → 2) e fica no 2.
static func estagio(d: PersonagemDados) -> float:
	if Infeccao.ativa(d):
		return float(Infeccao.estagio_por_horas(float(d.doenca["horas"])))
	var total: float = float(d.doenca.get("total", 48.0))
	var passou: float = total - float(d.doenca.get("horas", total))
	var def: Dictionary = RegrasSobrevivencia.doenca(str(d.doenca.get("tipo", "")))
	if def.has("estagio_por_horas"):
		var lim: Array = def["estagio_por_horas"]
		return 0.0 if passou < float(lim[0]) else (1.0 if passou < float(lim[1]) else 2.0)
	return clampf(passou / total * 4.0, 0.0, 3.0)


## Contágio por mordida ou golpe de bicho (2D: infectar). Devolve true se pegou alguma coisa.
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
	d.doenca = nova(tipo)
	d.avisar(str(RegrasSobrevivencia.doenca(tipo).get("contraiu", "")))
	return true


## Passaram 'horas' de jogo. 'piso' > 0 = avanço pulado ou dormindo: a doença anda, mas nada se resolve.
static func passar(d: PersonagemDados, horas: float, piso: float) -> void:
	var tinha: bool = not d.doenca.is_empty()
	_passar_incubacao(d, horas, piso)
	if d.doenca.is_empty() or not tinha:         # a disenteria que acabou de aparecer começa do zero
		return
	if Infeccao.ativa(d):
		Infeccao.passar(d, horas)                # o soro de contenção segura antes
	else:
		d.doenca["horas"] = float(d.doenca["horas"]) - horas
	if piso > 0.0:
		d.doenca["horas"] = maxf(piso, float(d.doenca["horas"]))
	var antes: int = int(d.doenca.get("estagio", 0.0))
	d.doenca["estagio"] = estagio(d)
	if int(d.doenca["estagio"]) > antes:
		var avisos: Array = (Infeccao.r()["avisos"] if Infeccao.ativa(d) else RegrasSobrevivencia.doenca(str(d.doenca["tipo"])).get("avisos", [])) as Array
		var i: int = int(d.doenca["estagio"])
		if i < avisos.size() and str(avisos[i]) != "":
			d.avisar(str(avisos[i]))
	if float(d.doenca["horas"]) <= 0.0:
		_terminar(d)


static func _passar_incubacao(d: PersonagemDados, horas: float, piso: float) -> void:
	if d.incubacao_h < 0.0:
		return
	d.incubacao_h -= horas
	if piso > 0.0:
		d.incubacao_h = maxf(piso, d.incubacao_h)  # a disenteria aparece logo depois de acordar
	if d.incubacao_h > 0.0:
		return
	d.incubacao_h = -1.0
	if d.doenca.is_empty():
		d.doenca = nova("Disenteria")
		d.avisar(str(RegrasSobrevivencia.doenca("Disenteria")["contraiu"]))


## O prazo acabou: a doença passa, mata ou (na infecção) chega ao fim.
static func _terminar(d: PersonagemDados) -> void:
	if Infeccao.ativa(d):
		# Virar vampiro é transformação, fora do M3D-02.4: o personagem fica no Limiar, com 0 h (pendência).
		d.doenca["horas"] = 0.0
		d.infeccao_completa.emit()
		return
	var def: Dictionary = RegrasSobrevivencia.doenca(str(d.doenca["tipo"]))
	var morte: float = float(def.get("chance_morte_fim", 1.0))
	d.doenca = {}
	if morte > 0.0 and (morte >= 1.0 or d.sortear() < morte):
		d.avisar(str(def.get("fim_morte", "A doença foi fatal.")))
		d.matar()
	else:
		d.avisar(str(def.get("fim_resistiu", "")))


## Devolve 'h' horas ao prazo (sem passar do total) e recalcula o estágio.
static func aliviar(d: PersonagemDados, h: float) -> void:
	var total: float = float(d.doenca.get("total", 48.0))
	d.doenca["horas"] = minf(total, float(d.doenca["horas"]) + h)
	d.doenca["estagio"] = estagio(d)


## "Saudável" ou a doença com os sintomas (2D: texto_doenca). Horas e estágio só com Diagnóstico.
static func texto(d: PersonagemDados) -> String:
	if d.doenca.is_empty():
		return "Saudável"                       # a incubação não se sente (2D): só o diagnóstico de teste mostra
	var txt: String = str(d.doenca["tipo"])
	if Infeccao.ativa(d):
		txt += " — " + Infeccao.nome_estagio(int(d.doenca["estagio"]))
		if d.sangue_t > 0.0:
			txt += " · sangue: força +%d%%" % roundi(d.sangue_forca * 100.0) + (", velocidade +%d%%" % roundi(d.sangue_vel * 100.0) if d.sangue_vel > 0.0 else "")
	if d.tem_habilidade("diagnostico"):
		txt += " · estágio %d · %dh restantes" % [int(d.doenca["estagio"]), maxi(0, ceili(float(d.doenca["horas"])))]
	var s: PackedStringArray = []
	if sintoma(d, 0) < 1.0:
		s.append("fôlego −%d%%" % roundi((1.0 - sintoma(d, 0)) * 100.0))
	if sintoma(d, 1) < 1.0:
		s.append("velocidade −%d%%" % roundi((1.0 - sintoma(d, 1)) * 100.0))
	if sintoma(d, 2) > 1.0:
		s.append("fome +%d%%" % roundi((sintoma(d, 2) - 1.0) * 100.0))
	if sintoma(d, 4) > 1.0:
		s.append("sede +%d%%" % roundi((sintoma(d, 4) - 1.0) * 100.0))
	if sintoma(d, 3) > 0.0:
		s.append("perdendo vida")
	if Infeccao.sol(d) > 0.0 and d.raca != "vampire":
		s.append("o sol queima")
	if not s.is_empty():
		txt += " · " + ", ".join(s)
	return txt
