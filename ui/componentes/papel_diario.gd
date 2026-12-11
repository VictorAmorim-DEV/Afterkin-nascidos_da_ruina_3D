class_name PapelDiario
extends PanelContainer
## Folha do diário do sobrevivente (M3D-02.5C3; refino visual C3B, 10/12/2026): papel envelhecido desenhado em
## código, sem textura baixada. Base creme com grão leve (o mesmo ruído das molduras), bordas levemente irregulares
## e escurecidas, uma folha por baixo (espessura), pautas e margem quase apagadas, uma mancha antiga bem fraca, dois
## riscos finos, o canto de baixo dobrado e uma fita marcadora ferrugem. Tudo discreto: a leitura vem primeiro
## (Bíblia de Arte §9.1). Os detalhes são fixos (semente própria), não mudam a cada abertura. Só redesenha ao mudar
## de tamanho.

const PAPEL := Color("d6c9a8")
const PAPEL_BORDA := Color("5a4630")
const PAUTA := Color("4d5a66", 0.085)
const MARGEM_PAUTA := Color("8a3a2a", 0.15)
const TINTA := Color("2b2219")                ## texto principal (tinta)
const TINTA_FRACA := Color("2b2219", 0.72)    ## notas e textos secundários
const TINTA_TITULO := Color("6a2c1b")         ## títulos e seções: ferrugem escura, contraste alto no papel
const FITA := Color("7a2e22")                 ## fita marcadora
const ESPACO_PAUTA: float = 34.0
const X_MARGEM: float = 30.0                  ## linha vertical da margem
const ESPESSURA: float = 4.0                  ## quanto a folha de baixo aparece (direita e embaixo)
const DOBRA: float = 22.0                     ## canto de baixo dobrado
const FITA_X: float = 64.0                    ## distância da fita até a borda direita
const FITA_ALTURA: float = 44.0

static var _espacadas: Dictionary = {}

var grao: Texture2D = null


func _init() -> void:
	var s := StyleBoxEmpty.new()
	s.content_margin_left = 54.0
	s.content_margin_right = 26.0 + ESPESSURA
	s.content_margin_top = 22.0
	s.content_margin_bottom = 18.0 + ESPESSURA
	add_theme_stylebox_override("panel", s)
	grao = Moldura.ruido()


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	var folha := Rect2(Vector2.ZERO, size - Vector2(ESPESSURA, ESPESSURA))
	# folha de baixo e a sombra curta da página sobre ela
	draw_rect(Rect2(Vector2(ESPESSURA, ESPESSURA), folha.size), PAPEL.darkened(0.38), true)
	draw_rect(Rect2(Vector2(ESPESSURA * 0.5, ESPESSURA * 0.5), folha.size), PAPEL.darkened(0.2), true)
	# a folha, com a borda levemente irregular (só para dentro, poucos pixels)
	draw_rect(folha, PAPEL.darkened(0.22), true)   # a ondulação revela a borda gasta, nunca o fundo
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	draw_colored_polygon(_contorno(folha, rng), PAPEL)
	var dentro: Rect2 = folha.grow(-1.5)
	if grao != null:                           # fibras do papel, bem fraco
		draw_texture_rect(grao, dentro, true, Color(PAPEL_BORDA, 0.1))
	var y: float = 78.0
	while y < folha.size.y - 10.0:              # pautas quase apagadas
		draw_line(Vector2(8.0, y), Vector2(folha.size.x - 8.0, y), PAUTA, 1.0)
		y += ESPACO_PAUTA
	draw_line(Vector2(X_MARGEM, 4.0), Vector2(X_MARGEM, folha.size.y - 4.0), MARGEM_PAUTA, 1.0)
	_mancha(Vector2(folha.size.x * 0.78, folha.size.y * 0.8), minf(folha.size.x, folha.size.y) * 0.16)
	for k in 3:                                 # riscos finos de uso
		var p := Vector2(rng.randf_range(0.2, 0.9) * folha.size.x, rng.randf_range(0.25, 0.95) * folha.size.y)
		var d := Vector2.from_angle(rng.randf_range(-0.5, 0.5)) * rng.randf_range(18.0, 40.0)
		draw_line(p, p + d, Color(PAPEL_BORDA, 0.07), 1.0)
	for k in 12:                                # bordas envelhecidas, sem desenho chamativo
		var a: float = 0.06 * (1.0 - float(k) / 12.0)
		draw_rect(dentro.grow(-float(k) * 2.0), Color(PAPEL_BORDA, a), false, 2.0)
	# canto de baixo dobrado: a folha de baixo aparece no recorte, a ponta dobrada com uma sombra curta
	var e: Vector2 = folha.end
	var c: float = DOBRA
	draw_colored_polygon(PackedVector2Array([e - Vector2(c, 0), e, e - Vector2(0, c)]), PAPEL.darkened(0.38))
	var ponta := PackedVector2Array([e - Vector2(c, 0), e - Vector2(0, c), e - Vector2(c, c)])
	draw_colored_polygon(PackedVector2Array([ponta[0] + Vector2(-2, 1), ponta[1] + Vector2(1, -2), ponta[2] + Vector2(-1, -1)]),
		Color(0, 0, 0, 0.12))
	draw_colored_polygon(ponta, PAPEL.darkened(0.1))
	draw_polyline(PackedVector2Array([ponta[0], ponta[1]]), Color(PAPEL_BORDA, 0.4), 1.0)
	draw_polyline(_contorno_aberto(folha, c), Color(PAPEL_BORDA, 0.45), 1.0)
	_fita(folha)


## Contorno da folha com uma ondulação suave para dentro (o papel não fica reto demais, sem dentes) e o canto da
## dobra cortado.
func _contorno(r: Rect2, rng: RandomNumberGenerator) -> PackedVector2Array:
	var fase: float = rng.randf() * TAU
	var onda := func(t: float) -> float:
		return 0.6 + 0.6 * sin(t * 0.021 + fase) * sin(t * 0.0067 + fase * 0.5)
	var pts := PackedVector2Array()
	var passo: float = 8.0
	var x: float = 0.0
	while x < r.size.x:                        # em cima
		pts.append(Vector2(x, onda.call(x)))
		x += passo
	var y: float = 0.0
	while y < r.size.y - DOBRA:                # direita
		pts.append(Vector2(r.size.x - onda.call(y + 900.0), y))
		y += passo
	pts.append(Vector2(r.size.x, r.size.y - DOBRA))
	pts.append(Vector2(r.size.x - DOBRA, r.size.y))
	x = r.size.x - DOBRA - passo
	while x > 0.0:                             # embaixo
		pts.append(Vector2(x, r.size.y - onda.call(x + 1800.0)))
		x -= passo
	y = r.size.y
	while y > 0.0:                             # esquerda
		pts.append(Vector2(onda.call(y + 2700.0), y))
		y -= passo
	return pts


func _contorno_aberto(r: Rect2, c: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(r.size.x - c, r.size.y), Vector2(0.5, r.size.y), Vector2(0.5, 0.5),
		Vector2(r.size.x, 0.5), Vector2(r.size.x, r.size.y - c)])


## Mancha antiga de umidade: um halo quase apagado com a borda um pouco mais marcada. Bem fraca.
func _mancha(centro: Vector2, raio: float) -> void:
	for k in 6:
		draw_circle(centro, raio * (1.0 - float(k) * 0.12), Color(PAPEL_BORDA, 0.012))
	draw_arc(centro, raio, 0.0, TAU, 48, Color(PAPEL_BORDA, 0.035), 2.0, true)
	draw_arc(centro + Vector2(3, -2), raio * 0.96, 0.6, 4.4, 32, Color(PAPEL_BORDA, 0.03), 1.0, true)


## Fita marcadora presa no alto da folha, com o corte em V na ponta.
func _fita(r: Rect2) -> void:
	var x: float = r.size.x - FITA_X
	var w: float = 14.0
	var h: float = FITA_ALTURA
	var corpo := PackedVector2Array([Vector2(x, -2), Vector2(x + w, -2), Vector2(x + w, h), Vector2(x + w * 0.5, h - 7),
		Vector2(x, h)])
	var sombra := PackedVector2Array()
	for p in corpo:
		sombra.append(p + Vector2(1.5, 2))
	draw_colored_polygon(sombra, Color(0, 0, 0, 0.14))
	draw_colored_polygon(corpo, FITA)
	draw_rect(Rect2(x + w - 4, -2, 4, h - 2), Color(0, 0, 0, 0.12), true)       # dobra do tecido
	draw_line(Vector2(x + 2.5, 0), Vector2(x + 2.5, h - 3), Color(1, 0.85, 0.7, 0.1), 1.0)


## Rótulo em tinta sobre o papel: sem o contorno e a sombra que o tema põe nos textos sobre o 3D.
static func tinta(texto: String, tam: int, cor: Color = TINTA, peso: String = "Regular") -> Label:
	var l: Label = TemaAfterkin.rotulo(texto, tam, cor)
	l.add_theme_font_override("font", TemaAfterkin.fonte_hud_peso(peso))
	l.add_theme_constant_override("outline_size", 0)
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 0)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## A fonte aprovada (Barlow) com espaço entre as letras: dá aos títulos um ar de letreiro gravado sem trocar a fonte.
static func fonte_espacada(peso: String, espaco: int) -> Font:
	var k: String = "%s_%d" % [peso, espaco]
	if not _espacadas.has(k):
		var f := FontVariation.new()
		f.base_font = TemaAfterkin.fonte_hud_peso(peso)
		f.spacing_glyph = espaco
		_espacadas[k] = f
	return _espacadas[k]


## Traço de pena: grosso no começo e se apagando para a direita (sublinha títulos e seções).
static func traco(cor: Color, espessura: float, comprimento: float = 0.0) -> Control:
	var t := Control.new()
	t.custom_minimum_size = Vector2(comprimento, espessura + 2.0)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.draw.connect(func() -> void:
		var w: float = t.size.x if comprimento <= 0.0 else minf(comprimento, t.size.x)
		var y: float = t.size.y * 0.5
		draw_traco(t, Vector2(0, y), w, cor, espessura))
	return t


static func draw_traco(ci: CanvasItem, ini: Vector2, w: float, cor: Color, espessura: float) -> void:
	var n: int = 12
	for k in n:
		var f: float = float(k) / float(n)
		var a: float = cor.a * (1.0 - f * f)
		var e: float = maxf(1.0, espessura * (1.0 - f * 0.6))
		ci.draw_line(ini + Vector2(w * f, 0), ini + Vector2(w * (f + 1.0 / float(n)), 0), Color(cor, a), e, true)


## Botão de ação sobre o papel: placa de couro escuro com texto claro e um relevo de 1 px; desligado, só o contorno
## em tinta apagada (lê como indisponível sem virar um cinza lavado).
static func estilizar_botao(b: Button) -> void:
	var cores: Dictionary = {"normal": [Color("3b2a1e"), TINTA_TITULO], "hover": [Color("4a3424"), Color("8a4a2a")],
		"pressed": [Color("2a1d14"), TINTA_TITULO], "hover_pressed": [Color("2a1d14"), TINTA_TITULO],
		"disabled": [Color(TINTA, 0.04), Color(TINTA, 0.28)]}
	for estado in cores:
		var s := StyleBoxFlat.new()
		s.bg_color = cores[estado][0]
		s.border_color = cores[estado][1]
		s.set_border_width_all(1)
		s.set_corner_radius_all(3)
		s.content_margin_left = 14
		s.content_margin_right = 14
		if estado in ["normal", "hover"]:
			s.shadow_color = Color(0, 0, 0, 0.22)
			s.shadow_size = 2
			s.shadow_offset = Vector2(0, 2)
		b.add_theme_stylebox_override(estado, s)
	var f := StyleBoxFlat.new()
	f.draw_center = false
	f.border_color = Color(TINTA_TITULO, 0.8)
	f.set_border_width_all(1)
	f.set_expand_margin_all(3)
	b.add_theme_stylebox_override("focus", f)
	b.add_theme_font_override("font", fonte_espacada("SemiBold", 1))
	b.add_theme_font_size_override("font_size", 16)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, Color("eadfc6"))
	b.add_theme_color_override("font_disabled_color", Color(TINTA, 0.42))
