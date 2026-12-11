class_name TexturasDiario
extends RefCounted
## Materiais do Diário do Sobrevivente (M3D-02.5C3, refinamento artístico de 11/12/2026): carrega as texturas
## rasterizadas geradas por `tools/ui/gerar_texturas_diario.gd` (`assets/ui/diario/`, licença própria) e monta as
## peças reutilizáveis: caixas 9-patch (StyleBoxTexture), placas de botão e aba, rebites, alças de couro e a vinheta.
## Sem a textura (arquivo ausente), cai num StyleBoxFlat escuro equivalente: a tela nunca quebra.

const PASTA: String = "res://assets/ui/diario/"
const CLARO := Color("e8dcc0")             ## texto claro sobre o couro
const CLARO_FRACO := Color("e8dcc0", 0.64) ## notas sobre o couro
const DOURADO := Color("d9b25a")           ## títulos e seções sobre o couro
const OURO_VELHO := Color("c9a24e")        ## filetes e foco (paleta aprovada, Bíblia §9.3)
const TEXTO_ACESO := Color("fff0c8")       ## texto sobre a placa dourada (aba e categoria abertas)
const MARGEM_PLACA: float = 10.0           ## margem 9-patch das placas (aro e cantos)

static var _tex: Dictionary = {}
static var _vinheta: GradientTexture2D = null


static func tex(nome: String) -> Texture2D:
	if not _tex.has(nome):
		var c: String = PASTA + nome + ".png"
		_tex[nome] = load(c) as Texture2D if ResourceLoader.exists(c) else null
	return _tex[nome]


## Caixa 9-patch: `margem` = cantos da textura que não esticam; `conteudo` = respiro (esquerda, cima, direita, baixo).
static func caixa(nome: String, margem: Vector4, conteudo: Vector4, modulacao: Color = Color.WHITE) -> StyleBox:
	var t: Texture2D = tex(nome)
	if t == null:
		var f := StyleBoxFlat.new()
		f.bg_color = Color(0.1, 0.08, 0.06, 0.9) * modulacao
		f.border_color = Color(0.3, 0.28, 0.25)
		f.set_border_width_all(1)
		f.set_corner_radius_all(3)
		_respiro(f, conteudo)
		return f
	var s := StyleBoxTexture.new()
	s.texture = t
	s.texture_margin_left = margem.x
	s.texture_margin_top = margem.y
	s.texture_margin_right = margem.z
	s.texture_margin_bottom = margem.w
	s.modulate_color = modulacao
	_respiro(s, conteudo)
	return s


static func _respiro(s: StyleBox, c: Vector4) -> void:
	s.content_margin_left = c.x
	s.content_margin_top = c.y
	s.content_margin_right = c.z
	s.content_margin_bottom = c.w


## Placa de botão/aba (couro, ouro, ferrugem, oliva) ou o campo rebaixado ("campo").
static func placa(tipo: String, modulacao: Color = Color.WHITE, conteudo: Vector4 = Vector4(14, 4, 14, 4)) -> StyleBox:
	var m: float = MARGEM_PLACA
	return caixa("campo" if tipo == "campo" else "placa_" + tipo, Vector4(m, m, m, m), conteudo, modulacao)


## Botão em placa: `normal` em repouso, `aceso` quando marcado (abas e categorias). Passar o mouse clareia; desligado
## escurece a placa e apaga o texto (lê como indisponível sem sumir).
static func estilizar_placa(b: Button, normal: String = "couro", aceso: String = "ouro", tam_fonte: int = 16,
		conteudo: Vector4 = Vector4(14, 4, 14, 4)) -> void:
	b.add_theme_stylebox_override("normal", placa(normal, Color.WHITE, conteudo))
	b.add_theme_stylebox_override("hover", placa(normal, Color(1.3, 1.24, 1.12), conteudo))
	b.add_theme_stylebox_override("pressed", placa(aceso, Color.WHITE, conteudo))
	b.add_theme_stylebox_override("hover_pressed", placa(aceso, Color(1.12, 1.1, 1.05), conteudo))
	b.add_theme_stylebox_override("disabled", placa(normal, Color(0.58, 0.56, 0.54), conteudo))
	var f := StyleBoxFlat.new()
	f.draw_center = false
	f.border_color = Color(OURO_VELHO, 0.8)
	f.set_border_width_all(1)
	f.set_corner_radius_all(4)
	f.set_expand_margin_all(2)
	b.add_theme_stylebox_override("focus", f)
	b.add_theme_font_override("font", PapelDiario.fonte_espacada("SemiBold", 1))
	b.add_theme_font_size_override("font_size", tam_fonte)
	for k in ["font_color", "font_focus_color"]:
		b.add_theme_color_override(k, CLARO)
	b.add_theme_color_override("font_hover_color", Color("fff6e0"))
	for k in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, TEXTO_ACESO)
	b.add_theme_color_override("font_disabled_color", Color(CLARO, 0.36))
	b.add_theme_constant_override("outline_size", 0)
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	b.add_theme_constant_override("shadow_offset_x", 0)
	b.add_theme_constant_override("shadow_offset_y", 1)


## Rótulo claro sobre o couro, com uma sombra curta (sem o contorno grosso da HUD).
static func rotulo(texto: String, tam: int, cor: Color = CLARO, peso: String = "Regular") -> Label:
	var l: Label = PapelDiario.tinta(texto, tam, cor, peso)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l


static func desenhar_rebite(ci: CanvasItem, centro: Vector2, lado: float = 14.0) -> void:
	var t: Texture2D = tex("rebite")
	if t != null:
		ci.draw_texture_rect(t, Rect2(centro - Vector2(lado, lado) * 0.5, Vector2(lado, lado)), false)
	else:
		ci.draw_circle(centro, lado * 0.3, Color(0.5, 0.47, 0.42))


## Couro ladrilhado num retângulo (tom < 1 escurece).
static func desenhar_couro(ci: CanvasItem, r: Rect2, tom: Color = Color.WHITE) -> void:
	var t: Texture2D = tex("couro_fundo")
	if t != null:
		ci.draw_texture_rect(t, r, true, tom)
	else:
		ci.draw_rect(r, Color(0.11, 0.08, 0.06) * tom, true)


## Alça de couro avermelhado com costura nas duas bordas e um rebite (decoração das bordas da capa e da navegação).
static func desenhar_alca(ci: CanvasItem, r: Rect2, rebite: bool = true) -> void:
	ci.draw_rect(Rect2(r.position + Vector2(0, 3), r.size), Color(0, 0, 0, 0.45), true)
	desenhar_couro(ci, r, Color(1.55, 0.95, 0.72))
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x, 1.5)), Color(1, 0.85, 0.7, 0.12), true)
	ci.draw_rect(Rect2(Vector2(r.position.x, r.end.y - 1.5), Vector2(r.size.x, 1.5)), Color(0, 0, 0, 0.4), true)
	var costura := Color("c8a878", 0.55)
	ci.draw_dashed_line(r.position + Vector2(3, 4), Vector2(r.end.x - 3, r.position.y + 4), costura, 1.2, 4.0)
	ci.draw_dashed_line(Vector2(r.position.x + 3, r.end.y - 4), r.end - Vector2(3, 4), costura, 1.2, 4.0)
	if rebite:
		desenhar_rebite(ci, Vector2(r.end.x - 10.0, r.get_center().y), 13.0)


## Vinheta: escurece as bordas de um painel para dar profundidade (desenhada por cima do couro).
static func vinheta() -> GradientTexture2D:
	if _vinheta == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.08), Color(0, 0, 0, 0.6)])
		_vinheta = GradientTexture2D.new()
		_vinheta.gradient = g
		_vinheta.fill = GradientTexture2D.FILL_RADIAL
		_vinheta.fill_from = Vector2(0.5, 0.5)
		_vinheta.fill_to = Vector2(1.18, 0.5)
		_vinheta.width = 256
		_vinheta.height = 256
	return _vinheta
