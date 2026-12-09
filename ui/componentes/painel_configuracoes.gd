class_name PainelConfiguracoes
extends VBoxContainer
## Acesso às configurações que já têm efeito real (M3D-02.5C1): gráficos (tela de perfis do 02.1), controles
## (troca de teclas), escala da interface (80–150%) e, desde a revisão da HUD (08/12/2026), "Jogo": a barra de
## acesso rápido ao iniciar (Sim/Não) e reexibi-la agora. Serve ao menu principal e ao menu de pausa. A tela
## completa de configurações é da 02.5C2 e substitui o miolo daqui sem mudar quem a abre.

signal voltar

var camada_base: int = 96                       ## as telas abertas daqui ficam acima de quem abriu
var lista: MenuOpcoes
var _telas: Dictionary = {}                     ## "graficos"/"controles" -> CanvasLayer
var _escala: Dictionary = {}                    ## valor -> Button
var barra_ao_iniciar: CheckButton
var mostrar_barra: Button                       ## só aparece com uma partida aberta (há HUD na árvore)
var mostrar_missoes: Button                     ## provisório até o diário de missões (J, C3); mesma linha da barra
var linha_restaurar: HBoxContainer
var orientacao_minimapa: OptionButton           ## 0 = Norte fixo (padrão), 1 = Acompanhar câmera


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
	# JOGO (provisório até a categoria "JOGO" da C2): barra de acesso rápido da HUD
	# a orientação do minimapa fica na linha do título (sem crescer o painel: o menu a 150% continua sem sobrepor)
	var linha_jogo := HBoxContainer.new()
	linha_jogo.add_theme_constant_override("separation", 12)
	var tit: Label = TemaAfterkin.titulo("Jogo", TemaAfterkin.FONTE_PEQUENA)
	tit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tit.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha_jogo.add_child(tit)
	var rot_mm: Label = TemaAfterkin.rotulo("Orientação do minimapa", TemaAfterkin.FONTE_PEQUENA, TemaAfterkin.TEXTO)
	rot_mm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha_jogo.add_child(rot_mm)
	orientacao_minimapa = OptionButton.new()
	orientacao_minimapa.name = "OrientacaoMinimapa"
	orientacao_minimapa.focus_mode = Control.FOCUS_ALL
	orientacao_minimapa.add_item("Norte fixo", 0)
	orientacao_minimapa.add_item("Acompanhar câmera", 1)
	orientacao_minimapa.item_selected.connect(func(i: int) -> void: PreferenciasJogo.definir_minimapa_norte_fixo(i == 0))
	linha_jogo.add_child(orientacao_minimapa)
	add_child(linha_jogo)
	barra_ao_iniciar = CheckButton.new()
	barra_ao_iniciar.name = "BarraAoIniciar"
	barra_ao_iniciar.text = "Mostrar a barra de acesso rápido ao iniciar a partida"
	barra_ao_iniciar.focus_mode = Control.FOCUS_ALL
	barra_ao_iniciar.toggled.connect(func(v: bool) -> void: PreferenciasJogo.definir_barra_ao_iniciar(v))
	add_child(barra_ao_iniciar)
	mostrar_barra = Button.new()
	mostrar_barra.name = "MostrarBarra"
	mostrar_barra.text = "Mostrar a barra de acesso rápido agora"
	mostrar_barra.focus_mode = Control.FOCUS_ALL
	mostrar_barra.pressed.connect(_mostrar_barra)
	linha_restaurar = HBoxContainer.new()
	linha_restaurar.name = "LinhaRestaurar"
	linha_restaurar.add_theme_constant_override("separation", 12)
	linha_restaurar.add_child(mostrar_barra)
	mostrar_missoes = Button.new()
	mostrar_missoes.name = "MostrarMissoes"
	mostrar_missoes.text = "Ativar painel de missões"
	mostrar_missoes.focus_mode = Control.FOCUS_ALL
	mostrar_missoes.pressed.connect(func() -> void:
		var hud: Node = get_tree().get_first_node_in_group("hud_jogo")
		if hud != null:
			hud.call("ativar_painel_missoes"))
	linha_restaurar.add_child(mostrar_missoes)
	add_child(linha_restaurar)
	var fim := MenuOpcoes.new()
	fim.name = "Fim"
	add_child(fim)
	fim.opcao("Voltar", func() -> void: voltar.emit())


func _ready() -> void:
	EscalaInterface.carregar()
	PreferenciasJogo.carregar()
	_marcar_escala()
	barra_ao_iniciar.set_pressed_no_signal(PreferenciasJogo.barra_ao_iniciar)
	orientacao_minimapa.select(0 if PreferenciasJogo.minimapa_norte_fixo else 1)
	mostrar_barra.visible = get_tree().get_first_node_in_group("hud_jogo") != null
	linha_restaurar.visible = mostrar_barra.visible


## Reexibe a barra na partida aberta, sem reiniciar; a preferência de início não muda.
func _mostrar_barra() -> void:
	var hud: Node = get_tree().get_first_node_in_group("hud_jogo")
	if hud != null:
		hud.call("restaurar_barra")


func focar() -> void:
	if is_inside_tree():
		mostrar_barra.visible = get_tree().get_first_node_in_group("hud_jogo") != null
		linha_restaurar.visible = mostrar_barra.visible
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
