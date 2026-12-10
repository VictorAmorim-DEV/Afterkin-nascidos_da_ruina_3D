class_name TelaControles
extends CanvasLayer
## Tela avulsa de controles: só a cena de benchmark a usa (abre com a ação "menu", ESC). No jogo, as teclas ficam na
## categoria CONTROLES das configurações (M3D-02.5C2); as duas usam a mesma ListaControles.
## Pausa o jogo se ninguém pausou antes e só despausa o que pausou.

signal fechou

var lista: ListaControles
var _aviso: Label
var _pausou: bool = false


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	Controles.iniciar()
	_montar()
	visible = false


func abrir() -> void:
	visible = true
	lista.esperando = ""
	_aviso.text = "Clique numa tecla para trocar."
	lista.atualizar()
	_pausou = not get_tree().paused
	get_tree().paused = true


func fechar() -> void:
	visible = false
	lista.cancelar()
	if _pausou:
		get_tree().paused = false
	_pausou = false
	fechou.emit()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("menu"):
		if visible:
			fechar()
		else:
			abrir()
		get_viewport().set_input_as_handled()


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.55)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	centro.theme = TemaAfterkin.tema_telas()
	add_child(centro)
	var painel := PanelContainer.new()
	centro.add_child(painel)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 6)
	painel.add_child(caixa)
	var titulo := Label.new()
	titulo.text = "Controles"
	titulo.add_theme_font_size_override("font_size", 22)
	caixa.add_child(titulo)
	var rolagem := ScrollContainer.new()
	rolagem.custom_minimum_size = Vector2(560, 640)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	caixa.add_child(rolagem)
	lista = ListaControles.new(Dev.ativo())
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_child(lista)
	_aviso = Label.new()
	caixa.add_child(_aviso)
	lista.avisou.connect(func(t: String, _alerta: bool) -> void: _aviso.text = t)
	var linha := HBoxContainer.new()
	caixa.add_child(linha)
	var restaurar := Button.new()
	restaurar.text = "Restaurar padrões"
	restaurar.pressed.connect(func() -> void:
		lista.restaurar()
		_aviso.text = "Teclas padrão restauradas.")
	linha.add_child(restaurar)
	var sair := Button.new()
	sair.text = "Voltar (ESC)"
	sair.pressed.connect(fechar)
	linha.add_child(sair)
