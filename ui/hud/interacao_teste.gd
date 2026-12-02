class_name InteracaoTeste
extends CanvasLayer
## PROVISÓRIO (M3D-02.4): o que dá para fazer perto (E — ...), os avisos do personagem local e o menu de opções
## (a cama). Não é o HUD definitivo (M3D-02.5). Lê só a ponte (Interacoes, Jogadores) e escuta PersonagemDados.aviso.

const DURACAO_AVISO: float = 6.0
const MAX_AVISOS: int = 4

var _dica: Label
var _avisos: Label
var _menu: PanelContainer
var _menu_caixa: VBoxContainer
var _ops: Array = []
var _lista: Array = []                     ## [[texto, segundos restantes]]
var _ligado: PersonagemDados = null


func _ready() -> void:
	layer = 90
	Controles.iniciar()
	_dica = _rotulo(-90.0, 18, Color(1, 1, 1))
	_avisos = _rotulo(-200.0, 15, Color(1, 0.88, 0.5))
	_menu = PanelContainer.new()
	_menu.set_anchors_preset(Control.PRESET_CENTER)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0, 0, 0, 0.8)
	estilo.set_content_margin_all(10)
	_menu.add_theme_stylebox_override("panel", estilo)
	_menu_caixa = VBoxContainer.new()
	_menu.add_child(_menu_caixa)
	_menu.visible = false
	add_child(_menu)
	Interacoes.abrir_menu = abrir_menu


func _exit_tree() -> void:
	if Interacoes.abrir_menu == Callable(self, "abrir_menu"):
		Interacoes.abrir_menu = Callable()


func _rotulo(y: float, tam: int, cor: Color) -> Label:
	var l := Label.new()
	l.anchor_left = 0.0
	l.anchor_right = 1.0
	l.anchor_top = 1.0
	l.anchor_bottom = 1.0
	l.offset_top = y
	l.offset_bottom = y + 100.0
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _process(delta: float) -> void:
	var corpo: Node3D = Jogadores.local()
	var d: PersonagemDados = Jogadores.dados_de(corpo) if corpo != null else null
	if d != _ligado and d != null:
		_ligado = d
		d.aviso.connect(aviso)
	_dica.text = "" if _menu.visible else Interacoes.texto(corpo)
	for a in _lista:
		a[1] = float(a[1]) - delta
	_lista = _lista.filter(func(a: Array) -> bool: return float(a[1]) > 0.0)
	_avisos.text = "\n".join(_lista.map(func(a: Array) -> String: return str(a[0])))


func aviso(texto: String) -> void:
	_lista.append([texto, DURACAO_AVISO])
	while _lista.size() > MAX_AVISOS:
		_lista.pop_front()


## Menu de opções [{texto, acao}]: clique ou teclas 1–9; Esc cancela.
func abrir_menu(ops: Array) -> void:
	_ops = ops
	for c in _menu_caixa.get_children():
		c.queue_free()
	for i in ops.size():
		var b := Button.new()
		b.text = "%d — %s" % [i + 1, str((ops[i] as Dictionary)["texto"])]
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_escolher.bind(i))
		_menu_caixa.add_child(b)
	_menu.visible = true


func _escolher(i: int) -> void:
	_menu.visible = false
	if i >= 0 and i < _ops.size():
		((_ops[i] as Dictionary)["acao"] as Callable).call()
	_ops = []


func _unhandled_input(evento: InputEvent) -> void:
	if not _menu.visible or not evento is InputEventKey or not evento.pressed:
		return
	var k: int = (evento as InputEventKey).keycode
	if k == KEY_ESCAPE:
		_menu.visible = false
		get_viewport().set_input_as_handled()
	elif k >= KEY_1 and k <= KEY_9:
		_escolher(k - KEY_1)
		get_viewport().set_input_as_handled()
