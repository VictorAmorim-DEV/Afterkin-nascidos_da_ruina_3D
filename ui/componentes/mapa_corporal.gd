class_name MapaCorporal
extends Control
## Mapa corporal do Diário (Personagem > Status; M3D-02.5C3, refinamento artístico de 11/12/2026). Corpo de frente
## dividido em dez regiões (cabeça, tronco, braços, mãos, pernas e pés; esquerda e direita do personagem, ou seja,
## espelhadas para quem olha). Só a INTERFACE: ainda não existe dano localizado, então toda região fica num tom
## neutro "sem registro" (nunca verde/"saudável", que seria um diagnóstico). A integração futura usa
## `definir_estado(id, cor, texto)` respeitando as regras de Diagnóstico. Passar o mouse destaca a região; clicar ou
## usar as setas (com foco) seleciona e emite `regiao_escolhida`. Os nomes vêm de data/ui/diario_personagem.json.
## Também desenha a silhueta neutra usada no retrato e no diagrama de atributos (`desenhar_silhueta`).

signal regiao_escolhida(id: String)

const LARGURA: float = 120.0                 ## espaço de desenho das regiões (escalado para o tamanho do controle)
const ALTURA: float = 246.0
## Regiões do lado esquerdo de quem olha (lado DIREITO do personagem); o outro lado é espelhado.
const LADO: Dictionary = {
	"braco": [[34, 50], [27, 54], [23, 64], [21, 86], [17, 108], [14, 128], [23, 129], [26, 108], [30, 88], [33, 68], [36, 58]],
	"mao": [[13, 132], [23, 132], [25, 141], [22, 151], [15, 152], [11, 143]],
	"perna": [[39, 131], [59, 131], [58, 160], [56, 192], [56, 226], [46, 226], [44, 192], [40, 160]],
	"pe": [[45, 229], [56, 229], [57, 241], [40, 243], [40, 236]]}
const TRONCO: Array = [[52, 40], [68, 40], [69, 46], [84, 51], [87, 58], [83, 80], [80, 108], [83, 128], [37, 128],
	[40, 108], [37, 80], [33, 58], [36, 51], [51, 46]]
const NEUTRO_CIMA := Color(0.66, 0.6, 0.5, 0.5)
const NEUTRO_BAIXO := Color(0.42, 0.37, 0.3, 0.5)
const LINHA := Color(0.06, 0.045, 0.035, 0.95)

static var _poligonos: Dictionary = {}

var regiao_sel: String = ""
var _hover: String = ""
var estados: Dictionary = {}                 ## id -> {"cor": Color, "texto": String}; vazio = sem registro
var nomes: Dictionary = {}                   ## id -> nome em português


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(LARGURA, ALTURA) * 1.0
	tooltip_text = "Mapa do corpo"


func _ready() -> void:
	resized.connect(queue_redraw)
	mouse_exited.connect(func() -> void:
		_hover = ""
		queue_redraw())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


## As dez regiões em ordem (cabeça, tronco, braços, mãos, pernas, pés), cada uma com o polígono no espaço 120x246.
static func poligonos() -> Dictionary:
	if _poligonos.is_empty():
		var cab := PackedVector2Array()
		for k in 20:
			cab.append(Vector2(60, 21) + Vector2(cos(TAU * k / 20.0) * 13.0, sin(TAU * k / 20.0) * 17.0))
		_poligonos["cabeca"] = cab
		_poligonos["tronco"] = _pts(TRONCO, false)
		for parte in [["braco", "braco_direito", "braco_esquerdo"], ["mao", "mao_direita", "mao_esquerda"],
				["perna", "perna_direita", "perna_esquerda"], ["pe", "pe_direito", "pe_esquerdo"]]:
			_poligonos[parte[1]] = _pts(LADO[parte[0]], false)      # direita do personagem = esquerda de quem olha
			_poligonos[parte[2]] = _pts(LADO[parte[0]], true)
	return _poligonos


static func _pts(lista: Array, espelhar: bool) -> PackedVector2Array:
	var v := PackedVector2Array()
	for q in lista:
		v.append(Vector2(LARGURA - float(q[0]) if espelhar else float(q[0]), float(q[1])))
	if espelhar:
		v.reverse()
	return v


## Silhueta neutra (todas as regiões numa cor só), cabendo no retângulo e centrada.
static func desenhar_silhueta(ci: CanvasItem, r: Rect2, cor: Color) -> void:
	var s: float = minf(r.size.x / LARGURA, r.size.y / ALTURA)
	var o: Vector2 = r.position + (r.size - Vector2(LARGURA, ALTURA) * s) * 0.5
	for id in poligonos():
		var p: PackedVector2Array = _poligonos[id]
		var v := PackedVector2Array()
		for q in p:
			v.append(o + q * s)
		ci.draw_colored_polygon(v, cor)


## Futuro (dano localizado): pinta a região e guarda o texto que o diário pode mostrar (já filtrado pelo Diagnóstico).
func definir_estado(id: String, cor: Color, texto: String) -> void:
	estados[id] = {"cor": cor, "texto": texto}
	queue_redraw()


func texto_da(id: String) -> String:
	var nome: String = str(nomes.get(id, id))
	if estados.has(id):
		return "%s: %s" % [nome, str(estados[id]["texto"])]
	return "%s: sem registro." % nome


func _escala() -> Array:
	var s: float = minf(size.x / LARGURA, size.y / ALTURA)
	var o: Vector2 = (size - Vector2(LARGURA, ALTURA) * s) * 0.5
	return [s, o]


func regiao_em(pos: Vector2) -> String:
	var e: Array = _escala()
	var local: Vector2 = (pos - (e[1] as Vector2)) / float(e[0])
	for id in poligonos():
		if Geometry2D.is_point_in_polygon(local, _poligonos[id]):
			return id
	return ""


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		var h: String = regiao_em((evento as InputEventMouseMotion).position)
		if h != _hover:
			_hover = h
			queue_redraw()
	elif evento is InputEventMouseButton and (evento as InputEventMouseButton).pressed \
			and (evento as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var id: String = regiao_em((evento as InputEventMouseButton).position)
		if id != "":
			selecionar(id)
			accept_event()
	elif evento.is_action_pressed("ui_right") or evento.is_action_pressed("ui_down"):
		_andar(1)
		accept_event()
	elif evento.is_action_pressed("ui_left") or evento.is_action_pressed("ui_up"):
		_andar(-1)
		accept_event()


func _andar(passo: int) -> void:
	var ids: Array = poligonos().keys()
	var i: int = ids.find(regiao_sel)
	selecionar(str(ids[posmod(i + passo, ids.size())]) if i >= 0 else str(ids[0]))


func selecionar(id: String) -> void:
	regiao_sel = id
	queue_redraw()
	regiao_escolhida.emit(id)


func _get_tooltip(pos: Vector2) -> String:
	var id: String = regiao_em(pos)
	return texto_da(id) if id != "" else ""


func _draw() -> void:
	var e: Array = _escala()
	var s: float = e[0]
	var o: Vector2 = e[1]
	# halo discreto atrás do corpo
	draw_circle(size * 0.5, minf(size.x, size.y) * 0.46, Color(0.85, 0.72, 0.52, 0.05))
	for id in poligonos():
		var p: PackedVector2Array = _poligonos[id]
		var v := PackedVector2Array()
		var cores := PackedColorArray()
		var base_cima: Color = NEUTRO_CIMA
		var base_baixo: Color = NEUTRO_BAIXO
		if estados.has(id):
			base_cima = Color(estados[id]["cor"] as Color, 0.75)
			base_baixo = (estados[id]["cor"] as Color).darkened(0.35)
		if id == _hover or id == regiao_sel:
			base_cima = base_cima.lerp(Color(TexturasDiario.DOURADO, 0.75), 0.45 if id == regiao_sel else 0.3)
			base_baixo = base_baixo.lerp(Color(TexturasDiario.DOURADO, 0.6), 0.45 if id == regiao_sel else 0.3)
		for q in p:
			v.append(o + q * s)
			cores.append(base_cima.lerp(base_baixo, q.y / ALTURA))
		draw_polygon(v, cores)
		var fechado := PackedVector2Array(v)
		fechado.append(v[0])
		draw_polyline(fechado, LINHA, 1.6, true)
		if id == regiao_sel:
			draw_polyline(fechado, TexturasDiario.DOURADO, 1.6, true)
	if has_focus():
		draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), Color(TexturasDiario.OURO_VELHO, 0.6), false, 1.0)
