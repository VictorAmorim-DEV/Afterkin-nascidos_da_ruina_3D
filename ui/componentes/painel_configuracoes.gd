class_name PainelConfiguracoes
extends VBoxContainer
## Acesso às configurações que já têm efeito real (M3D-02.5C1): gráficos (tela de perfis do 02.1), controles
## (troca de teclas) e escala da interface (80–150%). Serve ao menu principal e ao menu de pausa. A tela
## completa de configurações é da 02.5C2 e substitui o miolo daqui sem mudar quem a abre.

signal voltar

var camada_base: int = 96                       ## as telas abertas daqui ficam acima de quem abriu
var lista: MenuOpcoes
var _telas: Dictionary = {}                     ## "graficos"/"controles" -> CanvasLayer
var _escala: Dictionary = {}                    ## valor -> Button


func _init() -> void:
	add_theme_constant_override("separation", 10)
	lista = MenuOpcoes.new()
	add_child(lista)
	lista.opcao("Gráficos", abrir_tela.bind("graficos"), "", "Perfis Baixo, Médio e Alto e cada opção à mão.")
	lista.opcao("Controles", abrir_tela.bind("controles"), "", "Trocar as teclas de cada ação.")
	add_child(TemaAfterkin.titulo("Escala da interface", TemaAfterkin.FONTE_PEQUENA))
	var linha := HBoxContainer.new()
	linha.name = "Escala"
	linha.add_theme_constant_override("separation", 6)
	add_child(linha)
	for e in EscalaInterface.OPCOES:
		var b := Button.new()
		b.text = "%d%%" % roundi(e * 100.0)
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(70, 34)
		b.focus_mode = Control.FOCUS_ALL
		b.pressed.connect(_definir_escala.bind(e))
		linha.add_child(b)
		_escala[e] = b
	var fim := MenuOpcoes.new()
	fim.name = "Fim"
	add_child(fim)
	fim.opcao("Voltar", func() -> void: voltar.emit())


func _ready() -> void:
	EscalaInterface.carregar()
	_marcar_escala()


func focar() -> void:
	lista.focar_primeira()


## Gráficos ou controles, por cima do menu. Fecham com o botão Voltar delas ou com ESC (quem abriu chama fechar_tela).
func abrir_tela(qual: String) -> void:
	var t: CanvasLayer = _tela(qual)
	t.call("abrir")


func tela_aberta() -> bool:
	for t in _telas.values():
		if (t as CanvasLayer).visible:
			return true
	return false


## Fecha a tela aberta por cima; devolve true se havia uma.
func fechar_tela() -> bool:
	for t in _telas.values():
		if (t as CanvasLayer).visible:
			t.call("fechar")
			focar()
			return true
	return false


func _tela(qual: String) -> CanvasLayer:
	if _telas.has(qual):
		return _telas[qual]
	var t: CanvasLayer = TelaGraficos.new() if qual == "graficos" else TelaControles.new()
	t.name = "TelaGraficos" if qual == "graficos" else "TelaControles"
	t.set_meta("embutida", true)                # sem atalho próprio: quem manda é o menu
	add_child(t)
	t.layer = camada_base + (2 if qual == "graficos" else 1)
	t.connect("fechou", focar)
	_telas[qual] = t
	return t


func _definir_escala(e: float) -> void:
	EscalaInterface.definir(e)
	_marcar_escala()


func _marcar_escala() -> void:
	for e in _escala:
		(_escala[e] as Button).set_pressed_no_signal(is_equal_approx(float(e), EscalaInterface.valor))
