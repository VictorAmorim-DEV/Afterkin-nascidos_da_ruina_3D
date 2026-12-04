class_name SlotHud
extends Panel
## Slot quadrado do tema (atalhos, habilidades, equipamento). Tecla no canto, ícone no centro, quantidade embaixo.
## Na 02.5A os atalhos ficam vazios e as habilidades bloqueadas; o inventário (02.5B) é quem vai preenchê-los.

var _tecla: Label
var _icone: TextureRect
var _qtd: Label


static func novo(lado: float, tecla: String = "", bloqueado: bool = false) -> SlotHud:
	var s := SlotHud.new()
	s.custom_minimum_size = Vector2(lado, lado)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo: Color = Color(TemaAfterkin.FUNDO_SLOT, 0.62) if bloqueado else TemaAfterkin.FUNDO_SLOT
	s.add_theme_stylebox_override("panel", TemaAfterkin.painel(fundo, TemaAfterkin.TRACO_FRACO, 0.0))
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
	s._tecla = TemaAfterkin.rotulo(tecla, clampi(roundi(lado * 0.22), 11, 16), Color(TemaAfterkin.TEXTO, 0.75))
	s._tecla.position = Vector2(4, 1)
	s.add_child(s._tecla)
	s._qtd = TemaAfterkin.rotulo("", clampi(roundi(lado * 0.22), 11, 16), TemaAfterkin.TEXTO)
	s._qtd.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	s._qtd.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	s._qtd.grow_vertical = Control.GROW_DIRECTION_BEGIN
	s._qtd.offset_right = -4
	s._qtd.offset_bottom = 0
	s.add_child(s._qtd)
	if bloqueado:
		s.modulate = Color(1, 1, 1, 0.8)
	return s


func definir_tecla(t: String) -> void:
	if _tecla.text != t:
		_tecla.text = t


func definir_item(icone: Texture2D, qtd: int = 0, disponivel: bool = true) -> void:
	_icone.texture = icone
	_qtd.text = str(qtd) if qtd > 1 or not disponivel else ""
	_icone.modulate = Color.WHITE if disponivel else Color(1, 1, 1, 0.35)   # 02.5B: atalho de item que acabou


func tecla() -> String:
	return _tecla.text
