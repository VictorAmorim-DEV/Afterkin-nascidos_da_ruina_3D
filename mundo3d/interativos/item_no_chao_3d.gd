# Portado de: scripts/items/item_no_chao.gd (2D v2d-final): pegar o que couber, o resto fica. Antecipado da 02.5 só
# o básico (largar e recolher, visual provisório), com autorização do Victor; o save desses itens fica na 02.5.
class_name ItemNoChao3D
extends Interativo
## Um item solto no mundo, com a instância inteira ({id, quantidade, maximo} + estado individual, como no slot).
## E pega o que couber. Tronco (madeira) + machado na mão: rachar em 2 lenhas (interação PROVISÓRIA; o golpe do
## machado, a animação e o desgaste entram no M3D-03).

## Posto no mapa (cena ou AWE): o item com que nasce. Criado em jogo, 'item' já vem preenchido.
@export var id_inicial: String = ""
@export var qtd_inicial: int = 1

var item: Dictionary = {}
var _inv_mochila: Inventario = null


## Larga 'qtd' de 'id' em 'pos' (com estado individual em 'extra'). origem: "partida" (largado em jogo) ou "mapa".
static func largar(pai: Node, pos: Vector3, id: String, qtd: int, extra: Dictionary = {}, origem_: String = "partida") -> ItemNoChao3D:
	var n := ItemNoChao3D.new()
	n.item = Itens.instancia(id, qtd, extra)
	n.origem = origem_
	pai.add_child(n)
	n.global_position = pos
	return n


func _ready() -> void:
	super()
	if item.is_empty() and Itens.existe(id_inicial):
		item = Itens.instancia(id_inicial, maxi(1, qtd_inicial))
	prioridade = PRIORIDADE_PRINCIPAL            # loot; só desempata (a distância vem antes)
	alcance_m = RegrasSobrevivencia.num("itens_no_chao", "alcance_m")
	add_to_group("item_no_chao")
	_visual()


func _visual() -> void:
	var id: String = str(item.get("id", ""))
	var m: Mesh
	var cor: Color = Color.from_hsv(float(hash(id) % 360) / 360.0, 0.45, 0.75)
	if id == "madeira" or id == "lenha":
		var c := CylinderMesh.new()
		c.top_radius = 0.09 if id == "madeira" else 0.05
		c.bottom_radius = c.top_radius
		c.height = 0.6 if id == "madeira" else 0.4
		m = c
		cor = Color(0.45, 0.3, 0.17) if id == "madeira" else Color(0.55, 0.38, 0.22)
		malha(m, cor, Vector3(0, c.top_radius, 0)).rotation.z = PI * 0.5
		return
	var b := BoxMesh.new()
	b.size = Vector3(0.22, 0.14, 0.22)
	malha(b, cor, Vector3(0, 0.07, 0))


## Mochila no chão abre como armazenamento no inventário (02.5B, Victor): um Inventario cujos slots SÃO o
## "conteudo" da instância (mesma lista), então mexer nele muda o item no chão. null = não é mochila.
func inventario_mochila() -> Inventario:
	if not Inventario.eh_mochila(id()):
		return null
	if _inv_mochila == null:
		var n: int = maxi(0, int(Inventario.mochila(id()).get("slots", 0)) - Inventario.SLOTS_BASE)
		var c: Array = item.get("conteudo", []) as Array
		c.resize(n)
		item["conteudo"] = c
		_inv_mochila = Inventario.new(0)
		_inv_mochila.tamanho = n
		_inv_mochila.slots = c
	return _inv_mochila


func id() -> String:
	return str(item.get("id", ""))


func quantidade() -> int:
	return int(item.get("quantidade", 0))


func texto(corpo: Node3D) -> String:
	var d: PersonagemDados = _dados(corpo)
	if d == null or d.morto or quantidade() <= 0:
		return ""
	return "E — pegar %s%s" % [Itens.nome(id()).to_lower(), " ×%d" % quantidade() if quantidade() > 1 else ""]


func opcoes(corpo: Node3D) -> Array:
	var d: PersonagemDados = _dados(corpo)
	if d == null:
		return []
	var ops: Array = [opcao("Pegar %s" % Itens.nome(id()).to_lower(), func() -> void: pegar(d))]
	if Fogo.motivo_nao_rachar(d, id()) == "":
		ops.append(opcao("Rachar o tronco (provisório: depois será o golpe do machado)", func() -> void: rachar(d)))
		ops.append(opcao("Cancelar", func() -> void: pass))
	return ops


## Pega o que couber; o resto fica no chão. Devolve quantos pegou. 'j' (arrastar para um slot): vai para esse slot.
## 'qtd' (Shift + arrastar): só essa quantidade (0 = tudo).
func pegar(d: PersonagemDados, j: int = -1, qtd: int = 0) -> int:
	var n: int = guardar_em(d.inventario, j, qtd)
	if n <= 0:
		d.avisar("Inventário cheio! Libere espaço para pegar.")
		return 0
	d.avisar("Você pegou %d %s." % [n, Itens.nome(id()).to_lower()])
	return n


## Guarda 'qtd' (0 = tudo) num inventário (a mochila de quem pega, ou um contêiner): no slot 'j' ou no primeiro
## lugar. O que não couber fica no chão. Devolve quanto passou.
func guardar_em(inv: Inventario, j: int = -1, qtd: int = 0) -> int:
	var q: int = quantidade()
	var n: int = q if qtd <= 0 else mini(qtd, q)
	var resto: int = inv.colocar(j, id(), n, Itens.extras(item)) if j >= 0 else inv.adicionar_parcial(id(), n, Itens.extras(item))
	item["quantidade"] = q - (n - resto)
	if quantidade() <= 0:
		_sumir()
	return n - resto


## Racha UM tronco desta pilha: ele vira 2 lenhas no chão, no mesmo lugar. Devolve o aviso.
func rachar(d: PersonagemDados) -> String:
	var m: String = Fogo.motivo_nao_rachar(d, id())
	if m != "":
		d.avisar(m)
		return m
	var res: Array = Fogo.resultado_rachar()
	item["quantidade"] = quantidade() - 1
	ItemNoChao3D.largar(get_parent(), global_position + Vector3(0.25, 0, 0.1), str(res[0]), int(res[1]), {}, "partida")
	if quantidade() <= 0:
		_sumir()
	var msg: String = "O tronco rachou em %d %s." % [int(res[1]), Itens.nome(str(res[0])).to_lower()]
	d.avisar(msg)
	return msg


## Sai do chão inteiro sem passar pelo inventário (ex.: mochila vestida direto do chão). Devolve a instância.
func retirar_tudo() -> Dictionary:
	var x: Dictionary = item.duplicate(true)
	item["quantidade"] = 0
	_sumir()
	return x


func _sumir() -> void:
	remove_from_group("interativo")
	remove_from_group("item_no_chao")
	queue_free()


func para_dict() -> Dictionary:
	return super().merged({"item": item.duplicate(true)})
