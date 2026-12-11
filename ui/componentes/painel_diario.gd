class_name PainelDiario
extends PanelContainer
## Painel rebaixado do Diário do Sobrevivente (M3D-02.5C3, refinamento artístico): couro mais escuro que a capa,
## vinheta nas bordas e a moldura de metal gasto (9-patch `moldura_painel`). Usado na área de conteúdo, na lista de
## missões e na prévia de alterações. Só redesenha ao mudar de tamanho.

var tom: float = 0.62          ## brilho do couro (menor = mais fundo)
var moldura: bool = true
var _caixa: StyleBox = null


static func novo(t: float = 0.62, com_moldura: bool = true, respiro: Vector4 = Vector4(18, 16, 18, 16)) -> PainelDiario:
	var p := PainelDiario.new()
	p.tom = t
	p.moldura = com_moldura
	var s := StyleBoxEmpty.new()
	s.content_margin_left = respiro.x
	s.content_margin_top = respiro.y
	s.content_margin_right = respiro.z
	s.content_margin_bottom = respiro.w
	p.add_theme_stylebox_override("panel", s)
	return p


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	TexturasDiario.desenhar_couro(self, r.grow(-3.0), Color(tom, tom, tom))
	draw_texture_rect(TexturasDiario.vinheta(), r.grow(-3.0), false, Color(1, 1, 1, 0.8))
	if moldura:
		if _caixa == null:
			_caixa = TexturasDiario.caixa("moldura_painel", Vector4(24, 24, 24, 24), Vector4.ZERO)
		draw_style_box(_caixa, r)
