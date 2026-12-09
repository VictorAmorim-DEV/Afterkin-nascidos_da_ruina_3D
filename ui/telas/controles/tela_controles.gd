class_name TelaControles
extends CanvasLayer
## Tela provisória de controles. Desde a 02.5C1 abre pelas Configurações (menu principal e menu de pausa); sozinha
## (cena de benchmark) ainda abre com a ação "menu" (ESC). Pausa o jogo se ninguém pausou antes e só despausa o que pausou.
## Clique numa tecla, aperte a nova (tecla ou botão do mouse). ESC cancela a troca. A tela completa é da 02.5C2.

signal fechou

## Só as ações que já fazem algo neste marco. As outras continuam com as teclas do 2D, guardadas no arquivo.
const ACOES_VISIVEIS: Array[String] = ["move_up", "move_down", "move_left", "move_right", "run", "crouch", "prone", "jump",
	"camera_girar_esq", "camera_girar_dir", "camera_zoom_mais", "camera_zoom_menos", "inventory", "fabricacao", "graficos", "painel_dev", "monitor_desempenho", "diagnostico"]

var _botoes: Dictionary = {}       ## ação -> Button
var _esperando: String = ""        ## ação que espera a tecla nova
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
	_esperando = ""
	_aviso.text = "Clique numa tecla para trocar."
	_atualizar_botoes()
	_pausou = not get_tree().paused
	get_tree().paused = true


func fechar() -> void:
	visible = false
	_esperando = ""
	if _pausou:
		get_tree().paused = false
	_pausou = false
	fechou.emit()


func _input(evento: InputEvent) -> void:
	if not visible or _esperando == "":
		return
	var tecla: bool = evento is InputEventKey and (evento as InputEventKey).pressed and not (evento as InputEventKey).echo
	if evento is InputEventKey and Controles._eh_modificador((evento as InputEventKey).physical_keycode):
		# modificador: espera a outra tecla da combinação; se soltar sozinho, ele mesmo é a tecla (o Ctrl do agachar)
		tecla = not (evento as InputEventKey).pressed
		if not tecla:
			get_viewport().set_input_as_handled()
			return
	var mouse: bool = evento is InputEventMouseButton and (evento as InputEventMouseButton).pressed
	if not (tecla or mouse):
		return
	get_viewport().set_input_as_handled()
	if tecla and (evento as InputEventKey).physical_keycode == KEY_ESCAPE:
		_aviso.text = "Troca cancelada."
	else:
		var tirada: String = Controles.trocar(_esperando, evento)
		_aviso.text = "Ok." if tirada == "" else "\"%s\" ficou sem tecla." % tirada
	_esperando = ""
	_atualizar_botoes()


func _unhandled_input(evento: InputEvent) -> void:
	if has_meta("embutida"):                  # dentro das Configurações: o ESC é do menu que abriu
		return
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
	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 24)
	caixa.add_child(grade)
	for acao in ACOES_VISIVEIS:
		var r := Label.new()
		r.text = Controles.rotulo(acao)
		grade.add_child(r)
		var b := Button.new()
		b.custom_minimum_size = Vector2(180, 0)
		b.pressed.connect(_pedir_tecla.bind(acao))
		grade.add_child(b)
		_botoes[acao] = b
	_aviso = Label.new()
	caixa.add_child(_aviso)
	var linha := HBoxContainer.new()
	caixa.add_child(linha)
	var restaurar := Button.new()
	restaurar.text = "Restaurar padrões"
	restaurar.pressed.connect(_restaurar)
	linha.add_child(restaurar)
	var sair := Button.new()
	sair.text = "Voltar (ESC)"
	sair.pressed.connect(fechar)
	linha.add_child(sair)


func _pedir_tecla(acao: String) -> void:
	_esperando = acao
	_aviso.text = "Aperte a nova tecla para \"%s\" (ESC cancela)." % Controles.rotulo(acao)
	(_botoes[acao] as Button).text = "..."


func _restaurar() -> void:
	Controles.restaurar()
	_aviso.text = "Teclas padrão restauradas."
	_atualizar_botoes()


func _atualizar_botoes() -> void:
	for acao in _botoes:
		(_botoes[acao] as Button).text = Controles.nome(acao)
