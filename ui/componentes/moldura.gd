class_name Moldura
extends PanelContainer
## Painel das telas (revisão visual da 02.5B): fundo escuro, traço de 1 px, cantoneiras discretas e, se pedido,
## uma faixa de cabeçalho no topo com um traço ferrugem que se apaga para a direita, e um grão leve de desgaste
## (textura de ruído gerada em código, sem arquivo). Só desenha quando muda de tamanho.

var faixa: float = 0.0                     ## altura da faixa de cabeçalho (0 = sem faixa)
var grao: Texture2D = null                 ## ruído que dá o aspecto gasto (só na janela)
var cor_cantos: Color = Color(TemaAfterkin.TRACO, 0.7)


static func nova(fundo: Color = TemaAfterkin.FUNDO_SECAO, traco: Color = Color(TemaAfterkin.TRACO, 0.32),
		margem: float = 10.0, faixa_: float = 0.0) -> Moldura:
	var m := Moldura.new()
	m.faixa = faixa_
	var s: StyleBoxFlat = TemaAfterkin.painel(fundo, traco, margem)
	s.set_corner_radius_all(0)
	if faixa_ > 0.0:
		s.content_margin_top = 0.0
	m.add_theme_stylebox_override("panel", s)
	return m


## Grão de desgaste: ruído sem emendas, quase imperceptível, para os fundos grandes não ficarem "chapados".
static func ruido() -> ImageTexture:
	var n := FastNoiseLite.new()
	n.seed = 20
	n.frequency = 0.035
	n.fractal_octaves = 4
	var img: Image = n.get_seamless_image(192, 192)
	return ImageTexture.create_from_image(img)


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	if grao != null:
		draw_texture_rect(grao, r.grow(-1.0), true, Color(0.75, 0.68, 0.55, 0.07))
		# vinheta leve nas bordas de cima e de baixo
		draw_rect(Rect2(1, 1, size.x - 2, 3), Color(1, 1, 1, 0.025))
	if faixa > 0.0:
		draw_rect(Rect2(1, 1, size.x - 2, faixa - 1), TemaAfterkin.FUNDO_CABECALHO)
		draw_line(Vector2(1, faixa), Vector2(size.x - 1, faixa), Color(TemaAfterkin.TRACO, 0.22), 1.0)
		var ate: float = minf(size.x * 0.45, 220.0)
		draw_polyline_colors(PackedVector2Array([Vector2(1, faixa), Vector2(ate, faixa)]),
			PackedColorArray([Color(TemaAfterkin.DESTAQUE, 0.85), Color(TemaAfterkin.DESTAQUE, 0.0)]), 1.0)
	TemaAfterkin.cantos(self, r.grow(-0.5), cor_cantos, 7.0 if grao != null else 5.0)
