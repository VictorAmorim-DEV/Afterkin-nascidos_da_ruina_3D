class_name MenuPausa
extends CanvasLayer
## Menu de pausa (ESC) da cena de jogo — M3D-02.5C1.
## Hierarquia do ESC: quem está por cima fecha primeiro. Menus de contexto, menu do E e inventário/fabricação tratam
## o ESC antes (este nó fica ANTES deles na cena, e o _unhandled_input corre do último irmão para o primeiro). Com o
## jogo livre, ESC abre; com o menu aberto, ESC fecha a confirmação, a tela de configurações aberta, o submenu, e
## por fim volta ao jogo.
## Pausa: hoje só existe a campanha solo offline, e nela o mundo para de verdade (get_tree().paused: relógio, física,
## necessidades, fogueiras, doenças e tudo o que roda por quadro). Este nó e as telas abertas daqui ficam ALWAYS.
## Futuro (A9.1): no co-op online e no MMORPG o ESC abre o menu SEM pausar — a decisão fica em _deve_pausar().

const MENU_PRINCIPAL: String = "res://ui/telas/menu_principal/menu_principal.tscn"
const MOTIVO_SAVE: String = "Disponível com o salvamento (M3D-02.5E)."
const MOTIVO_COOP: String = "Disponível com o cooperativo (M3D-06)."
## Enquanto o salvamento não existe (02.5E), sair perde a sessão. A 02.5E troca isto por "salvar antes de sair".
const AVISO_PERDA: String = "O salvamento ainda não existe (chega na M3D-02.5E): o progresso desta sessão de teste será perdido."

var raiz: Control
var lista: MenuOpcoes
var config: PainelConfiguracoes
var confirmacao: Confirmacao
var nota: Label
var aberto: bool = false
var _pausou: bool = false
var sair_do_jogo: Callable = func() -> void: get_tree().quit()   ## os testes trocam por outra coisa
var _escala: float = -1.0
var _tam: Vector2 = Vector2.ZERO


func _ready() -> void:
	layer = 96
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("menu_pausa")
	Controles.iniciar()
	EscalaInterface.carregar()
	_montar()
	raiz.visible = false


## Só a campanha solo offline existe hoje: pausa sempre. (Co-op online e MMORPG: false, quando existirem.)
func _deve_pausar() -> bool:
	return true


func abrir() -> void:
	if aberto:
		return
	aberto = true
	raiz.visible = true
	_ajustar(true)
	_mostrar_lista()
	_pausou = _deve_pausar() and not get_tree().paused
	if _pausou:
		get_tree().paused = true


## Engrenagem da barra de acesso rápido (revisão da HUD): abre o menu já nas configurações. A hierarquia do ESC
## continua a mesma (fecha a tela aberta, volta à lista e por fim ao jogo).
func abrir_configuracoes() -> void:
	if get_tree().paused and not aberto:      # alguém já parou o jogo: não empilha (igual ao ESC)
		return
	abrir()
	_mostrar_config()


## Volta ao jogo: o mundo retoma de onde parou (nada acumulou durante a pausa).
func fechar() -> void:
	if not aberto:
		return
	config.visible = false
	confirmacao.visible = false
	aberto = false
	raiz.visible = false
	if _pausou:
		get_tree().paused = false
	_pausou = false


func _process(_delta: float) -> void:
	if aberto:
		_ajustar()


## A raiz ocupa a tela dividida pela escala da interface e é ampliada de volta (como a HUD).
func _ajustar(forcar: bool = false) -> void:
	var tam: Vector2 = raiz.get_viewport().get_visible_rect().size
	if forcar or MenuOpcoes.escala_menu(tam) != _escala or tam != _tam:
		_escala = MenuOpcoes.escala_menu(tam)
		_tam = tam
		raiz.scale = Vector2(_escala, _escala)
		raiz.size = tam / _escala


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_action_pressed("menu"):
		return
	if not aberto:
		if get_tree().paused:                  # alguém já parou o jogo (ex.: uma tela de teste): não empilha
			return
		abrir()
	elif confirmacao.visible:
		confirmacao.cancelar()
	elif config.visible:
		config.tratar_esc()                    # espera de tecla e confirmações internas primeiro; depois volta à lista
	else:
		fechar()
	get_viewport().set_input_as_handled()


func _mostrar_lista() -> void:
	config.visible = false
	raiz.visible = aberto
	lista.visible = true
	nota.text = ""
	lista.focar_primeira()


## A tela de configurações (C2) é inteira e fica no lugar do painel da pausa (o mundo continua parado).
func _mostrar_config() -> void:
	raiz.visible = false
	nota.text = ""
	config.abrir()


func _pedir_menu_principal() -> void:
	confirmacao.perguntar("Voltar ao menu principal?", AVISO_PERDA, "Voltar ao menu", voltar_ao_menu)


func _pedir_sair() -> void:
	confirmacao.perguntar("Sair do jogo?", AVISO_PERDA, "Sair do jogo", func() -> void: sair_do_jogo.call())


func voltar_ao_menu() -> void:
	aberto = false
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_PRINCIPAL)


func _montar() -> void:
	raiz = Control.new()
	raiz.name = "Raiz"
	raiz.theme = TemaAfterkin.tema_telas()
	raiz.mouse_filter = Control.MOUSE_FILTER_STOP     # nada passa para o jogo por baixo
	add_child(raiz)
	var veu := ColorRect.new()
	veu.name = "Veu"
	veu.color = Color(0.02, 0.02, 0.02, 0.62)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(veu)
	var painel: Moldura = Moldura.nova(Color(TemaAfterkin.FUNDO_JANELA, 0.9), Color(TemaAfterkin.TRACO, 0.4), 26.0)
	painel.name = "Painel"
	painel.position = Vector2(TemaAfterkin.MARGEM * 2.0, TemaAfterkin.MARGEM * 2.0)   # altura do conteúdo
	painel.custom_minimum_size = Vector2(MenuOpcoes.LARGURA + 120, 0)
	raiz.add_child(painel)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 6)
	painel.add_child(caixa)
	caixa.add_child(TemaAfterkin.titulo("Afterkin", 40, TemaAfterkin.TEXTO))
	caixa.add_child(TemaAfterkin.titulo("Jogo pausado", TemaAfterkin.FONTE_PEQUENA, Color(TemaAfterkin.DESTAQUE, 1.0).lightened(0.2)))
	caixa.add_child(TemaAfterkin.rotulo("Campanha solo: o mundo está parado.", TemaAfterkin.FONTE_PEQUENA, TemaAfterkin.TEXTO_FRACO))
	var vao := Control.new()
	vao.custom_minimum_size = Vector2(0, 12)
	caixa.add_child(vao)
	lista = MenuOpcoes.new()
	lista.name = "Lista"
	lista.opcao("Continuar", fechar, "", "Voltar ao jogo (ESC).")
	lista.opcao("Salvar jogo", Callable(), MOTIVO_SAVE)
	lista.opcao("Carregar jogo", Callable(), MOTIVO_SAVE)
	lista.opcao("Convidar amigos", Callable(), MOTIVO_COOP)
	lista.opcao("Configurações", _mostrar_config, "", "Jogo, gráficos, áudio e controles.")
	lista.opcao("Voltar ao menu principal", _pedir_menu_principal)
	lista.opcao("Sair do jogo", _pedir_sair)
	caixa.add_child(lista)
	config = PainelConfiguracoes.new()
	config.name = "Config"
	config.voltar.connect(_mostrar_lista)
	add_child(config)
	var vao2 := Control.new()
	vao2.custom_minimum_size = Vector2(0, 10)
	caixa.add_child(vao2)
	nota = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA, Color(TemaAfterkin.TEXTO, 0.62))
	nota.name = "Nota"
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nota.custom_minimum_size = Vector2(MenuOpcoes.LARGURA + 60, 0)
	caixa.add_child(nota)
	lista.destacou.connect(func(s: String) -> void: nota.text = s)
	confirmacao = Confirmacao.new()
	raiz.add_child(confirmacao)
	confirmacao.respondeu.connect(func(ok: bool) -> void:
		if not ok and aberto:
			lista.focar_primeira())
