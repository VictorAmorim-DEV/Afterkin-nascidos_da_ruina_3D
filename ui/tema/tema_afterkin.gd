class_name TemaAfterkin
extends RefCounted
## Identidade visual do Afterkin 3D (M3D-02.5A, aprovada pelo Victor): sombria, fina e discreta. Fundos quase pretos
## translúcidos, traço de 1 px cinza quente, texto cor de osso e um único destaque ferrugem/âmbar. As cores das barras
## são funcionais e apagadas. Tudo o que é visual da interface sai daqui (paleta, tamanhos, Theme); nenhuma regra
## de jogo mora neste arquivo. O Theme é feito em código (StyleBoxFlat, sem texturas), uma vez só, e reaproveitado.

# --- paleta ---
const FUNDO := Color("0e0d0c", 0.78)
const FUNDO_FORTE := Color("0e0d0c", 0.92)
const FUNDO_SLOT := Color("16140f", 0.84)
const TRACO := Color("8a8273")
const TRACO_FRACO := Color("8a8273", 0.35)
const TEXTO := Color("d9d2c3")
const TEXTO_FRACO := Color("d9d2c3", 0.55)
const DESTAQUE := Color("b5652b")             ## ferrugem/âmbar: seleção e alerta
const ALERTA := Color("c0463a")
const SOMBRA_TEXTO := Color(0, 0, 0, 0.7)

# --- cores funcionais (barras e ícones) ---
const VIDA := Color("8e2a2a")
const FOME := Color("a8582a")
const SEDE := Color("4f7286")
const FOLEGO := Color("a88a3a")
const FADIGA := Color("6d6282")
const SOL := Color("c9a046")
const SANGUE := Color("7a1f24")
const FRIO := Color("6f8fa6")
const CALOR := Color("c06a32")
const DOENCA := Color("7d8a4a")
const AGUA := Color("5d8fb0")

const FUNDO_TEXTO := Color("0e0d0c", 0.5)    ## fundo sutil atrás de textos sobre o 3D (objetivo, condições)

# --- medidas (base 1920×1080 a 100%; o stretch "canvas_items" acompanha a resolução e EscalaInterface multiplica) ---
const MARGEM: float = 32.0                    ## margem de segurança em cima e dos lados
const MARGEM_INFERIOR: float = 32.0           ## igual às outras (rev. 4: os 48 px eram por causa do jogo integrado ao editor)
const FONTE_PEQUENA: int = 15
const FONTE: int = 17
const FONTE_GRANDE: int = 22
const CONTORNO: int = 2                       ## contorno fino + sombra: lê no claro e no escuro sem engrossar a letra

static var _tema: Theme = null


static func tema() -> Theme:
	if _tema != null:
		return _tema
	var t := Theme.new()
	t.default_font_size = FONTE
	# rótulos: osso, com contorno escuro fino para ler sobre o 3D sem caixa atrás
	t.set_color("font_color", "Label", TEXTO)
	t.set_color("font_outline_color", "Label", SOMBRA_TEXTO)
	t.set_constant("outline_size", "Label", CONTORNO)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.6))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 2)
	t.set_constant("shadow_outline_size", "Label", 3)
	# painéis
	t.set_stylebox("panel", "PanelContainer", painel())
	t.set_stylebox("panel", "Panel", painel())
	# botões: fundo escuro, traço fino; destaque ferrugem no foco e no passar o mouse
	var b_normal := painel(FUNDO, TRACO_FRACO, 6.0)
	var b_hover := painel(FUNDO_FORTE, DESTAQUE, 6.0)
	var b_press := painel(Color(DESTAQUE, 0.25), DESTAQUE, 6.0)
	t.set_stylebox("normal", "Button", b_normal)
	t.set_stylebox("hover", "Button", b_hover)
	t.set_stylebox("pressed", "Button", b_press)
	t.set_stylebox("focus", "Button", painel(Color(0, 0, 0, 0), DESTAQUE, 6.0))
	t.set_stylebox("disabled", "Button", painel(Color(FUNDO, 0.4), TRACO_FRACO, 6.0))
	t.set_color("font_color", "Button", TEXTO)
	t.set_color("font_hover_color", "Button", TEXTO)
	t.set_color("font_pressed_color", "Button", TEXTO)
	t.set_color("font_disabled_color", "Button", TEXTO_FRACO)
	# barras de progresso (telas): fundo escuro, preenchimento destaque
	var pb_fundo := StyleBoxFlat.new()
	pb_fundo.bg_color = Color(0, 0, 0, 0.55)
	var pb_cheio := StyleBoxFlat.new()
	pb_cheio.bg_color = DESTAQUE
	t.set_stylebox("background", "ProgressBar", pb_fundo)
	t.set_stylebox("fill", "ProgressBar", pb_cheio)
	t.set_color("font_color", "ProgressBar", TEXTO)
	_tema = t
	return t


## Caixa padrão: fundo escuro translúcido, traço de 1 px e cantos levemente chanfrados.
static func painel(fundo: Color = FUNDO, traco: Color = TRACO_FRACO, margem: float = 10.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = traco
	s.set_border_width_all(1)
	s.set_corner_radius_all(2)
	s.corner_detail = 2                        # cantos quase retos: lembra chanfro, sem arredondar
	s.set_content_margin_all(margem)
	s.anti_aliasing = false
	return s


## Rótulo leve com a cor e o tamanho dados (o resto vem do tema).
static func rotulo(texto: String = "", tam: int = FONTE, cor: Color = TEXTO) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# =====================================================================
# telas (inventário, fabricação…) — revisão visual da 02.5B. Nada aqui muda a HUD aprovada na 02.5A.
# =====================================================================

const FUNDO_JANELA := Color("0c0b0a", 0.94)
const FUNDO_SECAO := Color("13110f", 0.78)
const FUNDO_CABECALHO := Color("1d1a16", 0.92)
const FUNDO_SLOT_CHEIO := Color("1e1b16", 0.94)
const OK := Color("93ad7c")                   ## verde apagado: "pode", "tem"
const FONTE_TITULO: int = 16                  ## títulos de seção (caixa alta, espaçada)

static var _tema_telas: Theme = null
static var _fonte_titulo: FontVariation = null


## Fonte dos títulos: a padrão, um pouco mais grossa e espaçada (caixa alta "de painel"), sem arquivo novo.
static func fonte_titulo() -> FontVariation:
	if _fonte_titulo == null:
		_fonte_titulo = FontVariation.new()
		_fonte_titulo.base_font = ThemeDB.fallback_font
		_fonte_titulo.variation_embolden = 0.45
		_fonte_titulo.spacing_glyph = 1
	return _fonte_titulo


static func titulo(texto: String, tam: int = FONTE_TITULO, cor: Color = Color("d9d2c3", 0.82)) -> Label:
	var l: Label = rotulo(texto.to_upper(), tam, cor)
	l.add_theme_font_override("font", fonte_titulo())
	return l


## Tema das telas: o mesmo da HUD, mais menu de contexto, campo de texto, deslizante, rolagem e dica.
static func tema_telas() -> Theme:
	if _tema_telas != null:
		return _tema_telas
	var t: Theme = tema().duplicate() as Theme
	# menu do botão direito
	var mp := painel(Color(FUNDO_JANELA, 0.99), TRACO, 0.0)
	mp.set_content_margin_all(6)
	t.set_stylebox("panel", "PopupMenu", mp)
	var mh := StyleBoxFlat.new()
	mh.bg_color = Color(DESTAQUE, 0.20)
	mh.border_color = DESTAQUE
	mh.border_width_left = 2
	t.set_stylebox("hover", "PopupMenu", mh)
	var sep := StyleBoxLine.new()
	sep.color = TRACO_FRACO
	sep.grow_begin = -4
	sep.grow_end = -4
	t.set_stylebox("separator", "PopupMenu", sep)
	t.set_stylebox("labeled_separator_left", "PopupMenu", sep)
	t.set_stylebox("labeled_separator_right", "PopupMenu", sep)
	t.set_color("font_color", "PopupMenu", TEXTO)
	t.set_color("font_hover_color", "PopupMenu", Color("f0e9da"))
	t.set_color("font_disabled_color", "PopupMenu", Color(TEXTO, 0.38))
	t.set_color("font_separator_color", "PopupMenu", Color(DESTAQUE, 1.0).lightened(0.25))
	t.set_constant("v_separation", "PopupMenu", 8)
	t.set_constant("item_start_padding", "PopupMenu", 12)
	t.set_constant("item_end_padding", "PopupMenu", 16)
	t.set_font("font_separator", "PopupMenu", fonte_titulo())
	# campo de texto (pesquisa)
	t.set_stylebox("normal", "LineEdit", painel(Color(0, 0, 0, 0.45), TRACO_FRACO, 8.0))
	t.set_stylebox("focus", "LineEdit", painel(Color(0, 0, 0, 0), Color(DESTAQUE, 0.8), 8.0))
	t.set_color("font_color", "LineEdit", TEXTO)
	t.set_color("font_placeholder_color", "LineEdit", Color(TEXTO, 0.4))
	t.set_color("caret_color", "LineEdit", DESTAQUE.lightened(0.3))
	# deslizante (dividir pilha)
	var trilho := StyleBoxFlat.new()
	trilho.bg_color = Color(0, 0, 0, 0.6)
	trilho.border_color = TRACO_FRACO
	trilho.set_border_width_all(1)
	trilho.content_margin_top = 3
	trilho.content_margin_bottom = 3
	t.set_stylebox("slider", "HSlider", trilho)
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = Color(DESTAQUE, 0.7)
	cheio.content_margin_top = 3
	cheio.content_margin_bottom = 3
	t.set_stylebox("grabber_area", "HSlider", cheio)
	t.set_stylebox("grabber_area_highlight", "HSlider", cheio)
	# rolagem fina
	var trilho_r := StyleBoxFlat.new()
	trilho_r.bg_color = Color(0, 0, 0, 0.3)
	trilho_r.content_margin_left = 3
	trilho_r.content_margin_right = 3
	var pega := StyleBoxFlat.new()
	pega.bg_color = Color(TRACO, 0.45)
	pega.content_margin_left = 3
	pega.content_margin_right = 3
	t.set_stylebox("scroll", "VScrollBar", trilho_r)
	t.set_stylebox("grabber", "VScrollBar", pega)
	var pega_h := pega.duplicate() as StyleBoxFlat
	pega_h.bg_color = Color(DESTAQUE, 0.7)
	t.set_stylebox("grabber_highlight", "VScrollBar", pega_h)
	t.set_stylebox("grabber_pressed", "VScrollBar", pega_h)
	_tema_telas = t
	return t


## Cantoneiras: quatro "L" pequenos nos cantos de 'r' (acabamento de painel, sem textura).
static func cantos(ci: CanvasItem, r: Rect2, cor: Color, tam: float = 6.0, w: float = 1.0) -> void:
	var a: Vector2 = r.position
	var b: Vector2 = r.end
	for c in [[a, Vector2(1, 1)], [Vector2(b.x, a.y), Vector2(-1, 1)], [Vector2(a.x, b.y), Vector2(1, -1)], [b, Vector2(-1, -1)]]:
		var p: Vector2 = c[0]
		var d: Vector2 = c[1]
		ci.draw_line(p, p + Vector2(d.x * tam, 0), cor, w)
		ci.draw_line(p, p + Vector2(0, d.y * tam), cor, w)


## Estilo de linha de lista (receitas, categorias): normal quase invisível, hover claro, marcado com barra ferrugem.
static func estilo_linha(marcado: bool, hover: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(DESTAQUE, 0.16) if marcado else (Color(1, 1, 1, 0.05) if hover else Color(1, 1, 1, 0.015))
	s.border_color = DESTAQUE if marcado else (Color(TRACO, 0.6) if hover else Color(TRACO, 0.14))
	s.border_width_left = 3 if marcado or hover else 0
	s.border_width_bottom = 0 if marcado or hover else 1
	s.content_margin_left = 10
	s.content_margin_right = 8
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	return s


static func estilizar_linha(b: Button) -> void:
	b.add_theme_stylebox_override("normal", estilo_linha(false))
	b.add_theme_stylebox_override("hover", estilo_linha(false, true))
	b.add_theme_stylebox_override("pressed", estilo_linha(true))
	b.add_theme_stylebox_override("hover_pressed", estilo_linha(true))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
