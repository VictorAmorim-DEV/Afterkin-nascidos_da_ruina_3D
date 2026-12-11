# Portado de: scripts/systems/inventario.gd (2D v2d-final, usar) e scripts/player/player.gd (comer, beber_garrafa,
# usar_bandagem, beber_soro, usar_kit_cirurgico, usar_antibiotico, usar_antidoto, usar_soro_contencao,
# acender_fogueira). Os números vêm de data/sobrevivencia/regras.json ("consumiveis").
class_name UsoItens
extends RefCounted
## Usar um item da mochila. Primeiro avalia (requisitos e efeito, sem mudar nada); só consome se o uso valer.
## O item sai do slot escolhido; o recipiente (garrafa) volta para a mochila ou, sem espaço, vai para o chão
## (02.4 rev. 2). Sem chão (só o core), a falta de espaço recusa ANTES de consumir: nada se perde nem se duplica.
## O que depende do mundo chega por 'ctx':
##   "perigo": bool        inimigo acordado por perto (cirurgia)
##   "colocar": Callable   (estrutura: String) -> String, monta a fogueira/cama no mundo ("" = montou)
##   "largar": Callable    (id: String, qtd: int, extra: Dictionary) -> void, põe no chão perto do personagem
## Devolve {ok, msg, horas}: 'horas' > 0 pede a quem chama que o tempo passe (cirurgia: 1 h).


## O que acontece se usar o item do slot 'i' agora: {pode, motivo, efeito, id}. Não muda nada.
static func avaliar(d: PersonagemDados, i: int, ctx: Dictionary = {}) -> Dictionary:
	var out: Dictionary = {"pode": false, "motivo": "", "efeito": "", "id": ""}
	if i < 0 or i >= d.inventario.tamanho or d.inventario.slots[i] == null:
		out["motivo"] = "Slot vazio."
		return out
	var id: String = str(d.inventario.slots[i]["id"])
	out["id"] = id
	var c: Dictionary = RegrasSobrevivencia.consumivel(id)
	if c.is_empty():
		out["motivo"] = "%s não se usa." % Itens.nome(id)
		return out
	if d.morto:
		out["motivo"] = "Você está morto."
		return out
	if d.dormindo:
		out["motivo"] = "Você está dormindo."
		return out
	out["efeito"] = _efeito(d, id, c)
	out["motivo"] = _motivo(d, i, id, c, ctx)
	out["pode"] = out["motivo"] == ""
	return out


static func usar(d: PersonagemDados, i: int, ctx: Dictionary = {}) -> Dictionary:
	var av: Dictionary = avaliar(d, i, ctx)
	if not bool(av["pode"]):
		d.avisar(str(av["motivo"]))
		return {"ok": false, "msg": str(av["motivo"]), "horas": 0.0}
	var id: String = str(av["id"])
	var c: Dictionary = RegrasSobrevivencia.consumivel(id)
	var inv: Inventario = d.inventario
	var horas: float = 0.0
	var msg: String = ""
	match str(c["efeito"]):
		"comer":
			inv.retirar(i, 1)
			d.comer(float(c["fome"]), float(c["vida"]))
		"beber":
			inv.retirar(i, 1)
			d.beber(float(c["sede"]), float(c["chance_doenca"]), str(c["de_onde"]))
			msg = _devolver(inv, c, ctx)
		"soro":
			var disenteria: Dictionary = Condicoes.de(d, "Disenteria")   # age só na disenteria
			inv.retirar(i, 1)
			d.sede = minf(100.0, d.sede + float(c["sede"]))
			var no_chao: String = _devolver(inv, c, ctx)
			if not disenteria.is_empty():
				disenteria["horas"] = maxf(0.05, float(disenteria["horas"]) * 0.5)
				msg = "O soro repõe o que a disenteria levou. Ela vai passar mais cedo."
			else:
				msg = "Você bebeu o soro caseiro."
			msg = (msg + " " + no_chao).strip_edges()
		"curativo":
			inv.retirar(i, 1)
			var cura: float = _cura_bandagem(d, c)
			d.vida = minf(d.vida_max, d.vida + cura)
			msg = "Você fez um curativo (+%d de vida)." % int(cura)
		"antibiotico":
			msg = _antibiotico(d, i, c)
		"antidoto":
			inv.retirar(i, 1)
			if Infeccao.estagio(d) == 2:
				msg = Infeccao.tratar_sede(d, float(Infeccao.r()["chance_sede_sozinho"]))
			else:
				Infeccao.curar(d)
				msg = "O antídoto interrompeu a infecção vampírica."
		"soro_contencao":
			inv.retirar(i, 1)
			var pausa: float = float(Infeccao.r()["pausa_soro_h"])
			var inf: Dictionary = Infeccao.entrada(d)
			inf["pausa_h"] = maxf(float(inf.get("pausa_h", 0.0)), pausa)
			msg = "O soro desce queimando. A febre para de subir: a infecção está segura por %d horas." % int(pausa)
		"cirurgia":
			inv.retirar(i, 1)
			d.vida = maxf(d.vida, d.vida_max * float(c["vida_depois"]))
			horas = float(c["horas"])
			msg = "Você se costurou sozinho. Levou uma hora."
		"colocar":
			var colocar: Callable = ctx.get("colocar", Callable()) as Callable
			var erro: String = str(colocar.call(str(c["estrutura"])))
			if erro != "":
				d.avisar(erro)
				return {"ok": false, "msg": erro, "horas": 0.0}
			inv.retirar(i, 1)
			msg = "Você montou a fogueira. Acenda com isqueiro ou broca manual." if str(c["estrutura"]) == "fogueira" else "Cama montada."
	d.avisar(msg)
	return {"ok": true, "msg": msg, "horas": horas}


## Guarda o recipiente vazio; sem espaço, larga no chão (avaliar já garantiu que há chão quando não cabe).
## Devolve o aviso de quando foi para o chão.
static func _devolver(inv: Inventario, c: Dictionary, ctx: Dictionary) -> String:
	var dev: String = str(c.get("devolve", ""))
	if dev == "":
		return ""
	var sobra: int = inv.adicionar_parcial(dev, 1)
	if sobra <= 0:
		return ""
	(ctx["largar"] as Callable).call(dev, sobra, {})
	return "Sem espaço na mochila: a %s vazia ficou no chão." % Itens.nome(dev).to_lower()


static func _cura_bandagem(d: PersonagemDados, c: Dictionary) -> float:
	return float(c["vida_tratar_ferimentos"]) if d.tem_habilidade("tratar_ferimentos") else float(c["vida"])


## Antibiótico (2D): leptospirose pede 2 para curar (1 só alivia 12 h); disenteria e febre da carniça curam;
## a infecção vampírica só retarda (+6 h). Cada dose age numa condição só (alvo_antibiotico).
static func _antibiotico(d: PersonagemDados, i: int, c: Dictionary) -> String:
	var inv: Inventario = d.inventario
	inv.retirar(i, 1)
	var alvo: Dictionary = alvo_antibiotico(d)
	var tipo: String = str(alvo["tipo"])
	if Condicoes.categoria(alvo) == Condicoes.INFECCAO:
		Doencas.aliviar(alvo, float(c["alivio_h"]))
		return "O antibiótico só retardou a infecção (+6h). Ela não se cura assim."
	var def: Dictionary = RegrasSobrevivencia.doenca(tipo)
	var precisa: int = int(def.get("antibioticos_cura", 1))
	if precisa >= 2:
		if inv.contar("antibiotico") >= precisa - 1:
			inv.remover("antibiotico", precisa - 1)
			Condicoes.remover(d, tipo)
			return "Dois antibióticos eliminaram a leptospirose."
		Doencas.aliviar(alvo, float(c["alivio_leptospirose_h"]))
		return "Um antibiótico reduziu os sintomas e prolongou o prazo em 12h."
	if def.is_empty():
		Doencas.aliviar(alvo, float(c["alivio_h"]))
		return "O antibiótico aliviou um pouco (+6h)."
	Condicoes.remover(d, tipo)
	return "O antibiótico curou a %s." % tipo.to_lower()


## Em que condição a dose age (PROVISÓRIO, C4; aguarda a decisão do Victor): a doença comum mais perto do fim
## (menos horas restando; empate, a mais antiga). Sem doença comum, a infecção vampírica (só retarda), se ela ainda
## aceita remédio. Com uma condição só, é sempre ela, como no 2D. {} = nada em que agir.
static func alvo_antibiotico(d: PersonagemDados) -> Dictionary:
	var alvo: Dictionary = {}
	for x in Condicoes.doencas(d):
		if alvo.is_empty() or float(x["horas"]) < float(alvo["horas"]):
			alvo = x
	if alvo.is_empty() and Infeccao.ativa(d) and not Infeccao.no_limiar(d):
		alvo = Infeccao.entrada(d)
	return alvo


## Por que não dá para usar ("" = dá). Mesmas recusas do 2D; nada é gasto quando recusa.
static func _motivo(d: PersonagemDados, i: int, id: String, c: Dictionary, ctx: Dictionary) -> String:
	var inv: Inventario = d.inventario
	var dev: String = str(c.get("devolve", ""))
	match str(c["efeito"]):
		"beber":
			var m: String = d.motivo_nao_beber()
			if m != "":
				return m
		"soro":
			var m2: String = d.motivo_nao_beber(Condicoes.tem(d, "Disenteria"))
			if m2 != "":
				return m2
		"curativo":
			if d.vida >= d.vida_max:
				return "Você não está ferido."
		"antibiotico":
			if not Condicoes.alguma(d):
				return "Você não possui uma doença ativa."
			if alvo_antibiotico(d).is_empty():
				return "O antibiótico não faz mais nada. A infecção passou do ponto."
		"antidoto":
			if not Infeccao.ativa(d):
				return "O antídoto só age contra a infecção vampírica."
			var e: int = Infeccao.estagio(d)
			if e >= 3:
				return "O antídoto não funciona mais. Algo dentro de você parou de lutar."
			if e == 2 and not d.tem_habilidade("cirurgia"):
				return "Na Sede, o antídoto sozinho não segura. Precisa de um médico para o tratamento."
		"soro_contencao":
			if not Infeccao.ativa(d):
				return "Não há o que segurar: você não está infectado."
			if Infeccao.no_limiar(d):
				return "O soro não segura mais nada. A infecção passou do ponto."
		"cirurgia":
			if not d.tem_habilidade("cirurgia"):
				return "Você não sabe usar isto. Só quem aprendeu Cirurgia de campo."
			if d.vida > d.vida_max * float(c["vida_max_para_usar"]):
				return "Não é caso de cirurgia. Use uma bandagem."
			if bool(ctx.get("perigo", false)):
				return "Impossível operar com perigo por perto."
		"colocar":
			if not ctx.has("colocar"):
				return "Precisa estar no mundo para montar isto."
		"pendente":
			return str(c.get("motivo", "Ainda não existe no 3D."))
	if dev != "" and not ctx.has("largar") and not inv.cabe_ao_trocar(i, 1, dev, 1):
		return "Mochila cheia: não há onde guardar a %s vazia." % Itens.nome(dev).to_lower()
	return ""


## Texto do efeito, para ver antes de usar (com a infecção e as habilidades de agora).
static func _efeito(d: PersonagemDados, id: String, c: Dictionary) -> String:
	match str(c["efeito"]):
		"comer":
			var k: float = Infeccao.fator_comida(d)
			return "Fome +%d, vida +%d%s" % [roundi(float(c["fome"]) * k), roundi(float(c["vida"]) * k), " (a infecção reduz)" if k < 1.0 else ""]
		"beber":
			var risco: float = float(c["chance_doenca"])
			return "Sede +%d · devolve a %s vazia%s" % [roundi(float(c["sede"])), Itens.nome(str(c["devolve"])).to_lower(),
				" · pode causar disenteria (%d%%)" % roundi(risco * 100.0) if risco > 0.0 else ""]
		"soro":
			return "Sede +%d · devolve a garrafa vazia · com disenteria, corta pela metade o que falta dela" % roundi(float(c["sede"]))
		"curativo":
			return "Vida +%d" % roundi(_cura_bandagem(d, c))
		"antibiotico":
			return "Cura disenteria e febre da carniça; leptospirose pede 2 (1 alivia 12 h); só retarda a infecção vampírica (+6 h)"
		"antidoto":
			return "Cura a infecção vampírica na Marca e na Fome; na Sede, só com Cirurgia de campo (50%); no Limiar, nada"
		"soro_contencao":
			return "Segura a infecção vampírica por %d h (não cura)" % int(Infeccao.r()["pausa_soro_h"])
		"cirurgia":
			return "Com a vida até %d%%: volta a %d%% · leva %d h · precisa de Cirurgia de campo" % [roundi(float(c["vida_max_para_usar"]) * 100.0), roundi(float(c["vida_depois"]) * 100.0), int(c["horas"])]
		"colocar":
			return "Monta %s à sua frente" % ("a fogueira, apagada, com %s de combustível" % Fogo.texto_horas(float(Fogo.r()["combustivel_inicial_h"])) if str(c["estrutura"]) == "fogueira" else "a cama (só em lugar coberto)")
		"pendente":
			return str(c.get("motivo", ""))
	return ""
