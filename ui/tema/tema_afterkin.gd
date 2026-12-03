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
