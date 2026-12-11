class_name CapaDiario
extends PanelContainer
## Capa do Diário do Sobrevivente (M3D-02.5C3; refinamento artístico de 11/12/2026, alvo visual aprovado pelo Victor):
## couro envelhecido de verdade (textura rasterizada `couro_fundo`, gerada pelo projeto), vinheta escurecendo as
## bordas, moldura de metal gasto com rebites nos cantos (9-patch `moldura_janela`) e duas alças de couro com costura
## atravessando a borda esquerda. Sem marca do jogo. Só redesenha ao mudar de tamanho.

const SOMBRA := Color(0, 0, 0, 0.55)

var _moldura: StyleBox = null


func _init() -> void:
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var sombra := StyleBoxFlat.new()
	sombra.bg_color = Color("120d0a")
	sombra.set_corner_radius_all(6)
	sombra.shadow_color = SOMBRA
	sombra.shadow_size = 22
	sombra.shadow_offset = Vector2(0, 6)
	draw_style_box(sombra, r.grow(-2.0))
	TexturasDiario.desenhar_couro(self, r.grow(-6.0))
	draw_texture_rect(TexturasDiario.vinheta(), r.grow(-6.0), false)
	if _moldura == null:
		_moldura = TexturasDiario.caixa("moldura_janela", Vector4(40, 40, 40, 40), Vector4.ZERO)
	draw_style_box(_moldura, r)
	for y in [size.y * 0.24, size.y * 0.7]:        # alças de couro presas na borda esquerda
		TexturasDiario.desenhar_alca(self, Rect2(Vector2(-4.0, y), Vector2(34, 26)))
