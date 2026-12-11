class_name CartaoDiario
extends PanelContainer
## Cartão de papel envelhecido do Diário (M3D-02.5C3C; refinamento artístico de 11/12/2026): textura rasterizada
## `cartao_papel` (9-patch, gerada pelo projeto) com bordas rasgadas e queimadas, manchas nos cantos e a sombra curta já
## na imagem; pedaços de fita adesiva (`fita`) nos cantos de cima, quando pedidos. Também guarda as peças pequenas que
## as páginas compartilham: a faixa pintada de cabeçalho, o medalhão e a moldura de foto com clipe.

var fitas: bool = true


func _init() -> void:
	add_theme_stylebox_override("panel", TexturasDiario.caixa("cartao_papel", Vector4(64, 64, 64, 64), Vector4(30, 26, 36, 32)))


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	if fitas:
		_fita(Vector2(30, 19), -0.62)
		_fita(Vector2(size.x - 40, 19), 0.58)


func _fita(centro: Vector2, angulo: float) -> void:
	var t: Texture2D = TexturasDiario.tex("fita")
	if t == null:
		return
	draw_set_transform(centro, angulo, Vector2(0.55, 0.55))
	draw_texture(t, -t.get_size() * 0.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Cartão já com o miolo (VBox) e, se pedido, a faixa vermelha pintada no topo.
static func com_faixa(titulo: String, com_fitas: bool = false) -> CartaoDiario:
	var c := CartaoDiario.new()
	c.fitas = com_fitas
	var v := VBoxContainer.new()
	v.name = "Miolo"
	v.add_theme_constant_override("separation", 6)
	c.add_child(v)
	if titulo != "":
		v.add_child(faixa(titulo))
	return c


## Faixa de tinta vermelha com o título em letras claras (cabeçalho de cartão, como na referência aprovada).
static func faixa(titulo: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "Faixa"
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.add_theme_stylebox_override("panel", TexturasDiario.caixa("faixa_vermelha", Vector4(18, 10, 18, 10), Vector4(16, 5, 26, 7)))
	var l: Label = TexturasDiario.rotulo(titulo, 17, Color("f3e6c8"), "SemiBold")
	l.add_theme_font_override("font", PapelDiario.fonte_espacada("SemiBold", 1))
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	p.add_child(l)
	return p


## Medalhão com aro de ferro e miolo de couro (textura `medalhao`).
static func desenhar_medalhao(ci: CanvasItem, centro: Vector2, raio: float) -> void:
	var t: Texture2D = TexturasDiario.tex("medalhao")
	if t == null:
		ci.draw_circle(centro, raio, Color("2a2018"))
		ci.draw_arc(centro, raio - 1.0, 0.0, TAU, 48, Color("6a645a"), 3.0, true)
		return
	var lado: float = raio * 2.0 * t.get_width() / (t.get_width() - 6.0)
	ci.draw_texture_rect(t, Rect2(centro - Vector2(lado, lado) * 0.5, Vector2(lado, lado)), false)


## Moldura de foto colada (borda clara, foto sépia) presa por um clipe. Sem foto real ainda: só o espaço, com a câmera
## apagada e a legenda.
static func moldura_foto(tam: Vector2, legenda: String) -> Control:
	var f := Control.new()
	f.name = "Foto"
	f.custom_minimum_size = tam
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.tooltip_text = legenda
	f.draw.connect(func() -> void:
		f.draw_set_transform(f.size * 0.5, -0.04, Vector2.ONE)
		var r := Rect2(-f.size * 0.5, f.size)
		f.draw_rect(Rect2(r.position + Vector2(2, 4), r.size), Color(0, 0, 0, 0.3), true)
		f.draw_rect(r, Color("e9e0c9"), true)
		var foto := Rect2(r.position + Vector2(7, 7), f.size - Vector2(14, 26))
		f.draw_rect(foto, Color("6f6450"), true)
		for k in 7:
			f.draw_rect(foto.grow(-float(k) * 3.0), Color(0, 0, 0, 0.06), false, 3.0)
		f.draw_rect(r, Color(0.3, 0.22, 0.14, 0.35), false, 1.0)
		f.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_clipe(f, Vector2(f.size.x * 0.72, -8.0)))
	var ic: IconeInterface = IconeInterface.novo("foto", Color("e9e0c9", 0.4), 30.0)
	ic.size = ic.custom_minimum_size
	ic.position = Vector2((tam.x - 30.0) * 0.5, (tam.y - 19.0 - 30.0) * 0.5)
	f.add_child(ic)
	var l: Label = PapelDiario.tinta(legenda, 11, Color(PapelDiario.TINTA, 0.6))
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, tam.y - 19.0)
	l.size = Vector2(tam.x, 16)
	f.add_child(l)
	return f


## Clipe de metal prendendo a foto (duas voltas de arame com brilho).
static func _clipe(ci: CanvasItem, topo: Vector2) -> void:
	var voltas: Array = [[Vector2(0, 0), Vector2(0, 30), 5.0], [Vector2(-5, 6), Vector2(-5, 36), 7.5]]
	for v in voltas:
		var a: Vector2 = topo + (v[0] as Vector2)
		var b: Vector2 = topo + (v[1] as Vector2)
		var r: float = v[2]
		var pts := PackedVector2Array()
		pts.append(b)
		pts.append(a + Vector2(0, r))
		for k in 9:
			pts.append(a + Vector2(r, r) + Vector2.from_angle(PI + PI * k / 8.0) * r)
		pts.append(a + Vector2(r * 2.0, r))
		pts.append(b + Vector2(r * 2.0, -4.0))
		ci.draw_polyline(pts, Color(0, 0, 0, 0.4), 3.4, true)
		ci.draw_polyline(pts, Color("8d8678"), 2.2, true)
		ci.draw_polyline(pts, Color(1, 1, 1, 0.35), 0.8, true)
