class_name SlotHud
extends Panel
## Slot quadrado do tema (atalhos, habilidades, equipamento). Tecla no canto, ícone no centro, quantidade embaixo.
## Na 02.5A os atalhos ficam vazios e as habilidades bloqueadas; o inventário (02.5B) é quem vai preenchê-los.
## Refinamento visual (08/12/2026): todos os slots da HUD ganham a mesma moldura (traço fino + cantos marcados) e as
## habilidades têm estados visuais prontos (disponível, sem recurso, recarga, bloqueada). Não há sistema de habilidades
## ainda (M3D-03): hoje todas ficam BLOQUEADA, que é o estado real.

enum Estado { DISPONIVEL, SEM_RECURSO, RECARGA, BLOQUEADA }

var estado: int = Estado.DISPONIVEL
var recarga: float = 0.0                       ## fração que falta (1 = acabou de usar, 0 = pronta)
var selecionado: bool = false                  ## destaque dourado (o item do atalho está na mão)

var _tecla: Label
var _icone: TextureRect
var _qtd: Label
var _tempo: Label


static func novo(lado: float, tecla: String = "", bloqueado: bool = false) -> SlotHud:
	var s := SlotHud.new()
	s.custom_minimum_size = Vector2(lado, lado)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo: Color = Color(TemaAfterkin.FUNDO_SLOT, 0.62) if bloqueado else TemaAfterkin.FUNDO_SLOT
	var estilo: StyleBoxFlat = TemaAfterkin.painel(fundo, Color(0, 0, 0, 0), 0.0)
	estilo.set_border_width_all(0)                 # a moldura é desenhada em _draw (metal gasto, igual em toda a HUD)
	s.add_theme_stylebox_override("panel", estilo)
	s._icone = TextureRect.new()
	s._icone.set_anchors_preset(Control.PRESET_FULL_RECT)
	s._icone.offset_left = lado * 0.14
	s._icone.offset_top = lado * 0.14
	s._icone.offset_right = -lado * 0.14
	s._icone.offset_bottom = -lado * 0.14
	s._icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s._icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	s._icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(s._icone)
	s._tecla = TemaAfterkin.rotulo(tecla, clampi(roundi(lado * 0.22) + 1, 12, 17), Color(TemaAfterkin.TEXTO, 0.75))
	s._tecla.position = Vector2(4, 1)
	s.add_child(s._tecla)
	s._qtd = TemaAfterkin.rotulo("", clampi(roundi(lado * 0.22) + 1, 12, 17), TemaAfterkin.TEXTO)
	s._qtd.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	s._qtd.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	s._qtd.grow_vertical = Control.GROW_DIRECTION_BEGIN
	s._qtd.offset_right = -4
	s._qtd.offset_bottom = 0
	s.add_child(s._qtd)
	s._tempo = TemaAfterkin.rotulo("", clampi(roundi(lado * 0.3), 13, 20), TemaAfterkin.TEXTO)
	s._tempo.set_anchors_preset(Control.PRESET_FULL_RECT)
	s._tempo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s._tempo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	s.add_child(s._tempo)
	if bloqueado:
		s.modulate = Color(1, 1, 1, 0.8)
	return s


## Estado visual da habilidade: recarga com a fração que falta e os segundos (só mostra se > 0).
func definir_estado(e: int, fracao: float = 0.0, segundos: float = 0.0) -> void:
	var f: float = clampf(fracao, 0.0, 1.0) if e == Estado.RECARGA else 0.0
	var t: String = str(ceili(segundos)) if e == Estado.RECARGA and segundos > 0.0 else ""
	if e == estado and is_equal_approx(f, recarga) and _tempo.text == t:
		return
	estado = e
	recarga = f
	_tempo.text = t
	_icone.modulate = Color.WHITE if e == Estado.DISPONIVEL else (Color(0.55, 0.62, 0.75, 0.6) if e == Estado.SEM_RECURSO else Color(1, 1, 1, 0.45))
	_tecla.add_theme_color_override("font_color", TemaAfterkin.ALERTA if e == Estado.SEM_RECURSO else Color(TemaAfterkin.TEXTO, 0.75))
	queue_redraw()


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var c: float = clampf(size.x * 0.14, 5.0, 11.0)
	draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(r.size.x - 4, r.size.y * 0.45)), Color(1, 1, 1, 0.025), true)   # leve volume
	TemaAfterkin.moldura(self, r, Color(TemaAfterkin.METAL_CLARO, 0.8), c)
	if selecionado:
		draw_rect(r.grow(-1.0), TemaAfterkin.OURO, false, 2.0)
		TemaAfterkin.cantos(self, r.grow(-1.0), TemaAfterkin.OURO.lightened(0.25), c + 2.0, 2.0)
	if estado == Estado.RECARGA and recarga > 0.0:       # varredura escura no sentido horário, a partir do topo
		var centro: Vector2 = size * 0.5
		var raio: float = size.length()
		var pts := PackedVector2Array([centro])
		var passos: int = 24
		for i in passos + 1:
			var a: float = -PI * 0.5 + TAU * (1.0 - recarga) + TAU * recarga * float(i) / float(passos)
			pts.append(centro + Vector2(cos(a), sin(a)) * raio)
		for p in Geometry2D.intersect_polygons(pts, PackedVector2Array([Vector2(1, 1), Vector2(size.x - 1, 1), size - Vector2(1, 1), Vector2(1, size.y - 1)])):
			draw_colored_polygon(p, Color(0, 0, 0, 0.62))
	elif estado == Estado.BLOQUEADA:                     # cadeado pequeno e discreto no centro
		var u: float = size.x * 0.11
		var o: Vector2 = size * 0.5 + Vector2(0, u * 0.5)
		var cor: Color = Color(TemaAfterkin.TRACO, 0.75)
		draw_rect(Rect2(o - Vector2(u * 1.1, u * 0.8), Vector2(u * 2.2, u * 1.7)), cor, false, 1.5)
		draw_arc(o - Vector2(0, u * 0.8), u * 0.7, PI, TAU, 10, cor, 1.5)
		draw_line(o + Vector2(0, -u * 0.1), o + Vector2(0, u * 0.35), cor, 1.5)


func definir_selecionado(v: bool) -> void:
	if v != selecionado:
		selecionado = v
		_tecla.add_theme_color_override("font_color", TemaAfterkin.OURO if v else Color(TemaAfterkin.TEXTO, 0.75))
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func definir_tecla(t: String) -> void:
	if _tecla.text != t:
		_tecla.text = t


func definir_item(icone: Texture2D, qtd: int = 0, disponivel: bool = true) -> void:
	_icone.texture = icone
	_qtd.text = str(qtd) if qtd > 1 or not disponivel else ""
	_icone.modulate = Color.WHITE if disponivel else Color(1, 1, 1, 0.35)   # 02.5B: atalho de item que acabou


func tecla() -> String:
	return _tecla.text
