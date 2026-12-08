class_name MenuOpcoes
extends VBoxContainer
## Lista vertical de opções dos menus (principal, submenus, pausa, configurações) — M3D-02.5C1.
## Mouse e teclado andam juntos: passar o mouse foca a opção; setas/Tab navegam; Enter/Espaço confirmam.
## Três estados visíveis: disponível (texto claro), selecionada (barra ferrugem + fundo) e bloqueada (texto
## apagado + marca "INDISPONÍVEL"). A opção bloqueada também recebe foco, para a 'nota' explicar o porquê.

signal destacou(texto: String)                 ## a descrição (ou o motivo do bloqueio) da opção em foco

const ALTURA: float = 44.0
const LARGURA: float = 380.0
const FONTE_OPCAO: int = 22
## Os menus precisam de 720 px lógicos de altura: a escala da interface vale neles até onde a tela comporta
## (ex.: 1366×768 a 150% fica em ~107%), para nada sair da margem de segurança.
const ALTURA_LOGICA: float = 720.0

var nota: Label = null                          ## opcional: recebe o texto de 'destacou'


func _init() -> void:
	add_theme_constant_override("separation", 2)


## Acrescenta uma opção. 'motivo' não vazio = bloqueada (não executa nada; a nota mostra o motivo).
## 'marca': etiqueta à direita de uma opção livre (ex.: "DEV"); a bloqueada sempre mostra "INDISPONÍVEL".
func opcao(texto: String, acao: Callable, motivo: String = "", descricao: String = "", marca: String = "") -> Button:
	var b := Button.new()
	b.text = texto
	b.name = "Op_" + texto.validate_node_name().replace(" ", "_")
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(LARGURA, ALTURA)
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", FONTE_OPCAO)
	_estilizar(b)
	b.disabled = motivo != ""
	b.set_meta("nota", motivo if motivo != "" else descricao)
	if not b.disabled:
		b.pressed.connect(acao)
	if b.disabled or marca != "":
		var cor: Color = Color(TemaAfterkin.TEXTO, 0.38) if b.disabled else Color(TemaAfterkin.DESTAQUE, 1.0).lightened(0.25)
		var et: Label = TemaAfterkin.rotulo("INDISPONÍVEL" if b.disabled else marca, TemaAfterkin.FONTE_PEQUENA - 3, cor)
		et.name = "Marca"
		et.add_theme_font_override("font", TemaAfterkin.fonte_titulo())
		et.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
		et.offset_left = -130
		et.offset_right = -12
		et.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.add_child(et)
	b.focus_entered.connect(_ao_focar.bind(b))
	b.mouse_entered.connect(b.grab_focus)
	add_child(b)
	return b


## Escala efetiva dos menus: a da interface, limitada pela altura da tela.
static func escala_menu(tam: Vector2) -> float:
	return minf(EscalaInterface.valor, tam.y / ALTURA_LOGICA)


## Foca a primeira opção disponível (ou a primeira, se todas estiverem bloqueadas).
func focar_primeira() -> void:
	var primeira: Button = null
	for c in get_children():
		if c is Button and (c as Button).visible:
			if primeira == null:
				primeira = c
			if not (c as Button).disabled:
				(c as Button).grab_focus()
				return
	if primeira != null:
		primeira.grab_focus()


func botao(texto: String) -> Button:
	for c in get_children():
		if c is Button and (c as Button).text == texto:
			return c
	return null


func _ao_focar(b: Button) -> void:
	var t: String = str(b.get_meta("nota", ""))
	if nota != null:
		nota.text = t
	destacou.emit(t)


static func _estilizar(b: Button) -> void:
	var normal: StyleBoxFlat = TemaAfterkin.estilo_linha(false)
	normal.border_width_bottom = 0
	normal.bg_color = Color(0, 0, 0, 0)
	normal.content_margin_left = 16
	var foco: StyleBoxFlat = TemaAfterkin.estilo_linha(true)
	foco.content_margin_left = 16
	var foco_bloq: StyleBoxFlat = foco.duplicate() as StyleBoxFlat
	foco_bloq.bg_color = Color(1, 1, 1, 0.04)
	foco_bloq.border_color = Color(TemaAfterkin.TRACO, 0.5)
	for s in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(s, normal)
	b.add_theme_stylebox_override("pressed", foco)
	b.add_theme_stylebox_override("hover_pressed", foco)
	b.add_theme_stylebox_override("focus", foco)
	b.set_meta("foco_bloqueado", foco_bloq)
	b.add_theme_color_override("font_color", TemaAfterkin.TEXTO)
	b.add_theme_color_override("font_hover_color", Color("f0e9da"))
	b.add_theme_color_override("font_focus_color", Color("f0e9da"))
	b.add_theme_color_override("font_pressed_color", Color("f0e9da"))
	b.add_theme_color_override("font_disabled_color", Color(TemaAfterkin.TEXTO, 0.36))
	b.focus_entered.connect(func() -> void:
		b.add_theme_stylebox_override("focus", foco_bloq if b.disabled else foco))
