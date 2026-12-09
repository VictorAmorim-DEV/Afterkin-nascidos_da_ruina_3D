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
var _escala: float = -1.0
var _coluna: VBoxContainer


func _ready() -> void:
	layer = 90
	Controles.iniciar()
	# 02.5A: uma coluna presa embaixo, acima dos atalhos, que cresce para cima: avisos em cima, a dica embaixo.
	_coluna = VBoxContainer.new()
	_coluna.name = "Coluna"
	_coluna.anchor_left = 0.0
	_coluna.anchor_right = 1.0
	_coluna.anchor_top = 1.0
	_coluna.anchor_bottom = 1.0
	_coluna.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_coluna.alignment = BoxContainer.ALIGNMENT_END
	_coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coluna.theme = TemaAfterkin.tema_hud()          # contorno fino e sombra do tema
	add_child(_coluna)
	_avisos = _rotulo(Color(TemaAfterkin.DESTAQUE.lightened(0.35)))
	_dica = _rotulo(TemaAfterkin.TEXTO)
	_posicionar()
	_menu = PanelContainer.new()
	_menu.set_anchors_preset(Control.PRESET_CENTER)
	var estilo: StyleBoxFlat = TemaAfterkin.painel(TemaAfterkin.FUNDO_FORTE, TemaAfterkin.TRACO, 10.0)
	_menu.theme = TemaAfterkin.tema_hud()
	_menu.add_theme_stylebox_override("panel", estilo)
	_menu_caixa = VBoxContainer.new()
	_menu.add_child(_menu_caixa)
	_menu.visible = false
	add_child(_menu)
	Interacoes.abrir_menu = abrir_menu


func _exit_tree() -> void:
	if Interacoes.abrir_menu == Callable(self, "abrir_menu"):
		Interacoes.abrir_menu = Callable()


## A base da coluna fica acima das barras de atalhos e habilidades (HudJogo.topo_atalhos) e acompanha a escala da
## interface; o texto maior só empurra a coluna para cima, nunca sobre os atalhos.
func _posicionar() -> void:
	_escala = EscalaInterface.valor
	var e: float = _escala
	_coluna.offset_bottom = -HudJogo.topo_atalhos() - 14.0 * e
	_coluna.offset_top = _coluna.offset_bottom
	_coluna.add_theme_constant_override("separation", roundi(8.0 * e))
	_dica.add_theme_font_size_override("font_size", roundi(20.0 * e))
	_avisos.add_theme_font_size_override("font_size", roundi(17.0 * e))


## Faixa da dica e dos avisos (para os testes de sobreposição).
func faixa() -> Rect2:
	return _coluna.get_global_rect()


func _rotulo(cor: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", cor)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coluna.add_child(l)
	return l


func _process(delta: float) -> void:
	Interacoes.menu_aberto = _menu.visible        # 02.5B: com o menu aberto, 1–9 escolhem opção, não acionam atalho
	if EscalaInterface.valor != _escala:
		_posicionar()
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
