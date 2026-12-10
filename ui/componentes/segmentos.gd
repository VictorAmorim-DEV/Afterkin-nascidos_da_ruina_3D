class_name Segmentos
extends HBoxContainer
## Escolha única em botões lado a lado (M3D-02.5C2): Sim/Não, 80%…150%, Baixo/Médio/Alto, modos de exibição.
## O estilo vem do tema de quem o usa (Button com toggle). Selecionar por código não emite o sinal.

signal escolheu(indice: int)

var botoes: Array[Button] = []
var _grupo: ButtonGroup = ButtonGroup.new()
var selecionado: int = -1


static func novo(rotulos: Array, largura: float = 0.0) -> Segmentos:
	var s := Segmentos.new()
	s.add_theme_constant_override("separation", 4)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for i in rotulos.size():
		var b := Button.new()
		b.name = "Seg_%d" % i
		b.text = str(rotulos[i])
		b.toggle_mode = true
		b.button_group = s._grupo
		b.focus_mode = Control.FOCUS_ALL
		b.custom_minimum_size = Vector2(largura, 36)
		b.pressed.connect(s._ao_apertar.bind(i))
		s.add_child(b)
		s.botoes.append(b)
	return s


func selecionar(i: int) -> void:
	selecionado = i
	for k in botoes.size():
		botoes[k].set_pressed_no_signal(k == i)


func _ao_apertar(i: int) -> void:
	selecionado = i
	escolheu.emit(i)
