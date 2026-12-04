class_name Atalhos
extends RefCounted
## Os 8 atalhos (teclas 1–8) de um personagem (M3D-02.5B). Cada vínculo APONTA para um item real da mochila, sem
## cópia: item individual (pilha de 1, com "uid") pelo uid; item empilhável pelo id (vale a soma de todas as pilhas).
## Item individual que sumiu da mochila desfaz o vínculo; empilhável que acabou fica indisponível (quantidade 0) até
## voltar. Arremessáveis não entram: têm lugar próprio na HUD (tecla G, M3D-03). Pessoal (regra do co-op): mora no
## PersonagemDados e vai no save do personagem (para_dict).

const QUANTIDADE: int = 8

var vinculos: Array = []                   ## QUANTIDADE posições: {} = vazio, ou {"id": String, "uid": String}


func _init() -> void:
	vinculos.resize(QUANTIDADE)
	vinculos.fill({})


## Pode ir para um atalho? Ferramentas/armas, itens de usar (consumíveis, remédios, estruturas) e vestíveis.
static func aceita(id: String) -> bool:
	if not Itens.existe(id) or bool(Itens.dados(id).get("arremessavel", false)):
		return false
	return Itens.eh_ferramenta(id) or Itens.tem_uso(id) or Itens.encaixe(id) != ""


## Motivo para não vincular o slot 'i' de 'inv' ao atalho 'n' ("" = pode).
func motivo_nao_vincular(n: int, inv: Inventario, i: int) -> String:
	if n < 0 or n >= QUANTIDADE:
		return "Atalho inexistente."
	if i < 0 or i >= inv.tamanho or inv.slots[i] == null:
		return "Nada nesse espaço."
	var id: String = str(inv.slots[i]["id"])
	if bool(Itens.dados(id).get("arremessavel", false)):
		return "Arremessáveis ficam no espaço próprio (G)."
	if not aceita(id):
		return "%s não se usa nem se equipa." % Itens.nome(id)
	return ""


## Vincula o item do slot 'i' ao atalho 'n'. O mesmo item em outro atalho sai de lá (um vínculo por item).
func vincular(n: int, inv: Inventario, i: int) -> String:
	var m: String = motivo_nao_vincular(n, inv, i)
	if m != "":
		return m
	var x: Dictionary = inv.slots[i]
	var v: Dictionary = {"id": str(x["id"]), "uid": str(x.get("uid", "")) if Itens.individual(str(x["id"])) else ""}
	for k in QUANTIDADE:
		if k != n and _mesmo(vinculos[k], v):
			vinculos[k] = {}
	vinculos[n] = v
	return ""


func remover(n: int) -> void:
	if n >= 0 and n < QUANTIDADE:
		vinculos[n] = {}


func trocar(a: int, b: int) -> void:
	if a >= 0 and b >= 0 and a < QUANTIDADE and b < QUANTIDADE:
		var t: Dictionary = vinculos[a]
		vinculos[a] = vinculos[b]
		vinculos[b] = t


static func _mesmo(a: Dictionary, b: Dictionary) -> bool:
	return not a.is_empty() and str(a["id"]) == str(b.get("id", "")) and str(a.get("uid", "")) == str(b.get("uid", ""))


## Slot da mochila que o atalho 'n' usa agora (-1 = nenhum). Empilhável: o primeiro slot com o item (acendedor: o
## primeiro que ainda tem carga).
func slot_de(n: int, inv: Inventario) -> int:
	var v: Dictionary = vinculos[n]
	if v.is_empty():
		return -1
	var reserva: int = -1
	for i in inv.tamanho:
		var x: Variant = inv.slots[i]
		if x == null or str(x["id"]) != str(v["id"]):
			continue
		if str(v.get("uid", "")) != "":
			if str(x.get("uid", "")) == str(v["uid"]):
				return i
			continue
		if Fogo.acendedor(str(x["id"])).is_empty() or Fogo.recurso(x) > 0:
			return i
		if reserva < 0:
			reserva = i
	return reserva


## Desfaz vínculos de itens individuais que não estão mais na mochila. Devolve quantos saíram.
func limpar_invalidos(inv: Inventario) -> int:
	var n: int = 0
	for k in QUANTIDADE:
		var v: Dictionary = vinculos[k]
		if not v.is_empty() and str(v.get("uid", "")) != "" and slot_de(k, inv) < 0:
			vinculos[k] = {}
			n += 1
	return n


## Para a HUD e a tela: {id, qtd, disponivel, slot, equipado}. Vazio = {}.
func estado(n: int, inv: Inventario) -> Dictionary:
	var v: Dictionary = vinculos[n]
	if v.is_empty():
		return {}
	var i: int = slot_de(n, inv)
	var qtd: int = 0
	if i >= 0:
		qtd = 1 if str(v.get("uid", "")) != "" else inv.contar(str(v["id"]))
	return {"id": str(v["id"]), "qtd": qtd, "disponivel": i >= 0, "slot": i, "equipado": i >= 0 and inv.equipado == i}


func para_dict() -> Array:
	return vinculos.duplicate(true)


func de_dict(a: Array) -> void:
	_init()
	for k in mini(a.size(), QUANTIDADE):
		var v: Variant = a[k]
		if v is Dictionary and not (v as Dictionary).is_empty() and Itens.existe(str((v as Dictionary).get("id", ""))):
			vinculos[k] = {"id": str(v["id"]), "uid": str((v as Dictionary).get("uid", ""))}
