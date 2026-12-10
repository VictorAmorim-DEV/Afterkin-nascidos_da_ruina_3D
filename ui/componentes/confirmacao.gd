class_name Confirmacao
extends Control
## Pergunta de confirmação por cima de um menu (M3D-02.5C1): véu, painel no centro, título, texto e dois botões.
## "Cancelar" começa focado (Enter por engano não confirma). ESC cancela: quem abriu chama cancelar().

signal respondeu(confirmou: bool)

var _titulo: Label
var _texto: Label
var _ok: Button
var _cancelar: Button
var _acao: Callable = Callable()


func _init() -> void:
	name = "Confirmacao"
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var veu := ColorRect.new()
	veu.color = Color(0, 0, 0, 0.55)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(veu)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	var painel: Moldura = Moldura.nova(TemaAfterkin.FUNDO_JANELA, Color(TemaAfterkin.TRACO, 0.5), 22.0)
	painel.custom_minimum_size = Vector2(560, 0)
	centro.add_child(painel)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 14)
	painel.add_child(caixa)
	_titulo = TemaAfterkin.titulo("", TemaAfterkin.FONTE_GRANDE, TemaAfterkin.TEXTO)
	caixa.add_child(_titulo)
	_texto = TemaAfterkin.rotulo("", TemaAfterkin.FONTE, Color(TemaAfterkin.TEXTO, 0.85))
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size = Vector2(516, 0)
	caixa.add_child(_texto)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_END
	linha.add_theme_constant_override("separation", 10)
	caixa.add_child(linha)
	_cancelar = Button.new()
	_cancelar.name = "Cancelar"
	_cancelar.text = "Cancelar"
	_cancelar.custom_minimum_size = Vector2(150, 40)
	_cancelar.pressed.connect(cancelar)
	linha.add_child(_cancelar)
	_ok = Button.new()
	_ok.name = "Confirmar"
	_ok.custom_minimum_size = Vector2(190, 40)
	_ok.pressed.connect(_confirmar)
	linha.add_child(_ok)


func perguntar(titulo: String, texto: String, rotulo_ok: String, acao: Callable, rotulo_cancelar: String = "Cancelar") -> void:
	_cancelar.text = rotulo_cancelar
	_titulo.text = titulo.to_upper()
	_texto.text = texto
	_ok.text = rotulo_ok
	_acao = acao
	visible = true
	_cancelar.grab_focus()


## Troca o texto com a pergunta aberta (contagem regressiva da confirmação de exibição, C2).
func definir_texto(texto: String) -> void:
	_texto.text = texto


func cancelar() -> void:
	visible = false
	_acao = Callable()
	respondeu.emit(false)


func _confirmar() -> void:
	var a: Callable = _acao
	visible = false
	_acao = Callable()
	respondeu.emit(true)
	if a.is_valid():
		a.call()
