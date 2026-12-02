class_name Fogo
extends RefCounted
## Regras de combustível, acendedores e rachar lenha (02.4 rev. 2, valores EXPERIMENTAIS em
## data/sobrevivencia/regras.json: "fogueira" e "rachar"). Não são do 2D: o 2D não tinha combustível nem ignição.


static func r() -> Dictionary:
	return RegrasSobrevivencia.secao("fogueira")


## Horas de fogo de uma unidade do item (0 = não é combustível).
static func horas_combustivel(id: String) -> float:
	return float((r()["combustiveis_h"] as Dictionary).get(id, 0.0))


static func combustiveis() -> Array:
	return (r()["combustiveis_h"] as Dictionary).keys()


static func acendedor(id: String) -> Dictionary:
	return (r()["acendedores"] as Dictionary).get(id, {}) as Dictionary


static func acendedores() -> Array:
	return (r()["acendedores"] as Dictionary).keys()


## Quanto resta do acendedor (cargas do isqueiro, usos da broca). Instância nova, sem a chave = cheio.
static func recurso(inst: Dictionary) -> int:
	var a: Dictionary = acendedor(str(inst.get("id", "")))
	if a.is_empty():
		return 0
	return int(inst.get(str(a["chave"]), int(a["maximo"])))


## Slot do acendedor 'id' com recurso (o primeiro), ou -1.
static func slot_acendedor(inv: Inventario, id: String) -> int:
	for i in inv.tamanho:
		var x: Variant = inv.slots[i]
		if x != null and str(x["id"]) == id and recurso(x) > 0:
			return i
	return -1


## Gasta 1 do acendedor do slot. Acabou: o isqueiro vazio e a broca gasta saem da mochila (proposta).
## Devolve o aviso extra ("" se ainda tem).
static func gastar_acendedor(inv: Inventario, i: int) -> String:
	var x: Dictionary = inv.slots[i]
	var a: Dictionary = acendedor(str(x["id"]))
	var resta: int = recurso(x) - 1
	x[str(a["chave"])] = resta
	if resta <= 0:
		var nome: String = Itens.nome(str(x["id"]))
		inv.retirar(i, 1)
		return " %s acabou." % nome
	inv.mudou.emit()
	return ""


## Por que não dá para rachar ("" = dá): o item no chão tem de ser um tronco e a mão, um machado.
static func motivo_nao_rachar(d: PersonagemDados, id_no_chao: String) -> String:
	var rr: Dictionary = RegrasSobrevivencia.secao("rachar")
	if id_no_chao != str(rr["tronco"]):
		return "Isso não se racha."
	if d.inventario.id_equipado() != str(rr["ferramenta"]):
		return "Equipe um machado na mão para rachar o tronco."
	return ""


## O que um tronco rachado vira: [id, quantidade].
static func resultado_rachar() -> Array:
	var rr: Dictionary = RegrasSobrevivencia.secao("rachar")
	return [str(rr["produz"]), int(rr["quantidade"])]


## "1 h 20 min" a partir de horas.
static func texto_horas(h: float) -> String:
	var m: int = roundi(h * 60.0)
	return "%d min" % m if m < 60 else "%d h %02d min" % [m / 60, m % 60]
