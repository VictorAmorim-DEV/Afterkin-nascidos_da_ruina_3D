class_name PainelConfiguracoes
extends Control
## Tela de configurações (M3D-02.5C2), uma só para o menu principal, o menu de pausa e a engrenagem da HUD (que abre
## a pausa já aqui). Categorias à esquerda (JOGO, GRÁFICOS, ÁUDIO, CONTROLES) e o conteúdo da escolhida à direita,
## com rolagem quando não cabe. Ocupa a tela inteira, com véu, e usa a escala da interface escolhida pelo jogador
## SEM reduzi-la: o que não cabe rola.
## Comportamento (sem botão "Aplicar" geral):
## - Tudo vale na hora e fica salvo em user://configuracoes.cfg (escala, preferências, perfis e opções gráficas,
##   limite de FPS, V-Sync, volumes, teclas). Por isso Voltar/ESC nunca descartam nada em silêncio.
## - Modo de exibição e resolução são os únicos que esperam: o jogador escolhe, aperta "Aplicar exibição" e confirma
##   em 15 s; sem confirmar, volta ao anterior. Sair com uma escolha de exibição não aplicada pergunta antes.
## - "Restaurar padrões" vale só para a categoria aberta, pede confirmação e não toca personagens nem mundos.
## Hierarquia do ESC: espera de tecla → confirmação aberta → exibição não aplicada (pergunta) → volta a quem abriu.

signal voltar

const CATEGORIAS: Array = [
	["jogo", "Jogo", "cfg_jogo", "Interface, partida atual e menu principal."],
	["graficos", "Gráficos", "cfg_graficos", "Exibição e qualidade. Nada muda sozinho."],
	["audio", "Áudio", "cfg_audio", "Volume geral e da música."],
	["controles", "Controles", "cfg_controles", "Clique numa tecla e aperte a nova. ESC cancela."],
]
const NOMES_PERFIL: Dictionary = {"baixo": "Baixo", "medio": "Médio", "alto": "Alto"}
const ROTULOS_GRAFICOS: Dictionary = {
	"sombras": "Sombras", "escala_render": "Escala de renderização", "modo_escala": "Modo de escala",
	"antialiasing": "Antialiasing", "distancia_render": "Distância de renderização",
	"oclusao_ambiental": "Oclusão ambiental (SSAO)", "brilho": "Brilho (glow)", "neblina": "Neblina simples",
}
const SEGUNDOS_CONFIRMAR: float = 15.0
const TAM_JANELA: Vector2 = Vector2(1180, 780)
const MARGEM_TELA: float = 20.0
const AVISO_PADRAO: String = "As alterações valem na hora e ficam salvas. Modo de exibição e resolução pedem confirmação."

var categoria: String = "jogo"
var botoes_categoria: Dictionary = {}        ## id -> Button
var paginas: Dictionary = {}                 ## id -> VBoxContainer
var janela: Moldura
var rolagem: ScrollContainer
var confirmacao: Confirmacao
var aviso: Label
var restaurar_btn: Button
var voltar_btn: Button
var subtitulo: Label
var _titulo_cat: Label
var _descricao_cat: Label
var _veu: ColorRect
var _escala: float = -1.0
var _tam: Vector2 = Vector2.ZERO
# JOGO
var escala_interface: Segmentos
var barra_ao_iniciar: Segmentos               ## 0 = Sim, 1 = Não
var orientacao_minimapa: Segmentos            ## 0 = Norte fixo (padrão), 1 = Acompanhar câmera
var animacoes_menu: Segmentos                 ## 0 = Ativadas, 1 = Desativadas
var secao_partida: VBoxContainer              ## só com uma partida aberta (há HUD na árvore)
var mostrar_barra: Button
var mostrar_missoes: Button                   ## provisório até o diário de missões (J, C3), que também o terá
# GRÁFICOS
var perfil: Segmentos
var perfil_nome: Label
var seletores: Dictionary = {}               ## chave -> OptionButton
var avisos_graficos: Label
var modo_exibicao: Segmentos
var resolucao: OptionButton
var aplicar_exibicao: Button
var vsync: Segmentos                          ## 0 = Ligado, 1 = Desligado
var limite_fps: OptionButton
var _resolucoes: Array[Vector2i] = []
var _confirmando_exibicao: bool = false
var _contagem: float = 0.0
# ÁUDIO
var volumes: Dictionary = {}                 ## id -> HSlider
var _rotulos_volume: Dictionary = {}         ## id -> Label
# CONTROLES
var lista_controles: ListaControles


func _init() -> void:
	name = "Configuracoes"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP     # nada passa para o que está por baixo
	process_mode = Node.PROCESS_MODE_ALWAYS      # a contagem da confirmação corre com o jogo pausado
	theme = tema()
	_montar()


func _ready() -> void:
	_ajustar(true)


func _process(delta: float) -> void:
	if not visible:
		return
	_ajustar()
	if _confirmando_exibicao:
		_contagem -= delta
		if _contagem <= 0.0:
			confirmacao.cancelar()             # sem resposta: volta ao anterior
		else:
			confirmacao.definir_texto(_texto_contagem())


## Escala da interface do jogador, sem redução: a tela inteira é dividida por ela e a janela cabe no que sobra.
func _ajustar(forcar: bool = false) -> void:
	if not is_inside_tree():
		return
	var tam: Vector2 = get_viewport().get_visible_rect().size
	if not forcar and is_equal_approx(_escala, EscalaInterface.valor) and tam == _tam:
		return
	_escala = EscalaInterface.valor
	_tam = tam
	position = Vector2.ZERO
	scale = Vector2(_escala, _escala)
	size = tam / _escala
	var j: Vector2 = Vector2(minf(TAM_JANELA.x, size.x - MARGEM_TELA * 2.0), minf(TAM_JANELA.y, size.y - MARGEM_TELA * 2.0))
	janela.custom_minimum_size = Vector2.ZERO
	janela.size = j
	janela.position = ((size - j) * 0.5).floor()


# ---------------------------------------------------------------- abrir, categorias e ESC

## Mostra a tela na categoria pedida (ou na última), com os valores atuais.
func abrir(cat: String = "") -> void:
	visible = true
	_ajustar(true)
	if cat != "":
		categoria = cat
	_atualizar_tudo()
	mostrar_categoria(categoria)


## Compatível com quem chamava o painel antigo: atualiza e foca a categoria aberta.
func focar() -> void:
	_atualizar_tudo()
	mostrar_categoria(categoria)


func mostrar_categoria(id: String) -> void:
	if not paginas.has(id):
		return
	if lista_controles != null:
		lista_controles.cancelar()
		lista_controles._tirar_destaque()
	categoria = id
	for c in CATEGORIAS:
		var cid: String = c[0]
		(paginas[cid] as Control).visible = cid == id
		var b: Button = botoes_categoria[cid]
		b.set_pressed_no_signal(cid == id)
		_cor_categoria(b, cid == id)
		if cid == id:
			_titulo_cat.text = str(c[1]).to_upper()
			_descricao_cat.text = str(c[3])
	rolagem.scroll_vertical = 0
	aviso.text = AVISO_PADRAO
	aviso.add_theme_color_override("font_color", TemaAfterkin.TEXTO_FRACO)
	if is_inside_tree() and visible:
		(botoes_categoria[id] as Button).grab_focus()


## ESC vindo de quem abriu (menu principal ou pausa). A espera de tecla trata o próprio ESC antes (ListaControles).
func tratar_esc() -> void:
	if confirmacao.visible:
		confirmacao.cancelar()
	else:
		pedir_voltar()


func pedir_voltar() -> void:
	if exibicao_pendente():
		confirmacao.perguntar("Descartar a exibição?", "O modo de exibição ou a resolução escolhidos ainda não foram aplicados.",
			"Descartar", func() -> void:
				_atualizar_exibicao()
				voltar.emit())
		return
	if lista_controles != null:
		lista_controles.cancelar()
	voltar.emit()


func _avisar(texto: String, alerta: bool = false) -> void:
	aviso.text = texto
	aviso.tooltip_text = texto
	aviso.add_theme_color_override("font_color", TemaAfterkin.ALERTA.lightened(0.3) if alerta else Color(TemaAfterkin.OURO, 0.95))


func _partida_aberta() -> bool:
	return is_inside_tree() and get_tree().get_first_node_in_group("hud_jogo") != null


func _atualizar_tudo() -> void:
	EscalaInterface.carregar()
	PreferenciasJogo.carregar()
	if Graficos.atual.is_empty():
		Graficos.carregar()
	escala_interface.selecionar(_indice_escala())
	barra_ao_iniciar.selecionar(0 if PreferenciasJogo.barra_ao_iniciar else 1)
	orientacao_minimapa.selecionar(0 if PreferenciasJogo.minimapa_norte_fixo else 1)
	animacoes_menu.selecionar(0 if PreferenciasJogo.animacoes_menu else 1)
	var em_jogo: bool = _partida_aberta()
	secao_partida.visible = em_jogo
	subtitulo.text = "Partida pausada" if em_jogo else "Menu principal"
	_atualizar_graficos()
	_atualizar_exibicao()
	for id in volumes:
		(volumes[id] as HSlider).set_value_no_signal(roundf(AudioJogo.volume(id) * 100.0))
		_texto_volume(id)
	lista_controles.atualizar()


# ---------------------------------------------------------------- montagem

func _montar() -> void:
	_veu = ColorRect.new()
	_veu.name = "Veu"
	_veu.color = Color(0.02, 0.02, 0.02, 0.6)
	_veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_veu)
	janela = Moldura.nova(TemaAfterkin.FUNDO_JANELA, Color(TemaAfterkin.TRACO, 0.45), 0.0)
	janela.name = "Janela"
	janela.grao = Moldura.ruido()
	janela.cor_cantos = Color(TemaAfterkin.METAL_CLARO, 0.9)
	add_child(janela)
	var m := MarginContainer.new()
	for lado in ["left", "right"]:
		m.add_theme_constant_override("margin_" + lado, 26)
	m.add_theme_constant_override("margin_top", 18)
	m.add_theme_constant_override("margin_bottom", 16)
	janela.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	m.add_child(v)
	# cabeçalho
	var cab := HBoxContainer.new()
	cab.name = "Cabecalho"
	cab.add_theme_constant_override("separation", 14)
	v.add_child(cab)
	var tit: Label = TemaAfterkin.rotulo("CONFIGURAÇÕES", 26, TemaAfterkin.TEXTO)
	tit.add_theme_font_override("font", TemaAfterkin.fonte_hud_peso("SemiBold"))
	cab.add_child(tit)
	subtitulo = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA, TemaAfterkin.TEXTO_FRACO)
	subtitulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	subtitulo.size_flags_vertical = Control.SIZE_SHRINK_END
	cab.add_child(subtitulo)
	cab.add_child(_botao_fechar())
	v.add_child(_traco(Color(TemaAfterkin.OURO, 0.35)))
	# corpo: categorias | conteúdo
	var corpo := HBoxContainer.new()
	corpo.name = "Corpo"
	corpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	corpo.add_theme_constant_override("separation", 0)
	v.add_child(corpo)
	var cats := VBoxContainer.new()
	cats.name = "Categorias"
	cats.custom_minimum_size = Vector2(212, 0)
	cats.add_theme_constant_override("separation", 4)
	corpo.add_child(cats)
	for c in CATEGORIAS:
		cats.add_child(_botao_categoria(c))
	var sep := ColorRect.new()
	sep.color = Color(TemaAfterkin.TRACO, 0.22)
	sep.custom_minimum_size = Vector2(1, 0)
	corpo.add_child(sep)
	var vao := Control.new()
	vao.custom_minimum_size = Vector2(24, 0)
	corpo.add_child(vao)
	var dir := VBoxContainer.new()
	dir.name = "Conteudo"
	dir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dir.add_theme_constant_override("separation", 4)
	corpo.add_child(dir)
	_titulo_cat = TemaAfterkin.rotulo("", 22, TemaAfterkin.TEXTO)
	_titulo_cat.add_theme_font_override("font", TemaAfterkin.fonte_hud_peso("SemiBold"))
	dir.add_child(_titulo_cat)
	_descricao_cat = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA, TemaAfterkin.TEXTO_FRACO)
	dir.add_child(_descricao_cat)
	var vao2 := Control.new()
	vao2.custom_minimum_size = Vector2(0, 6)
	dir.add_child(vao2)
	rolagem = ScrollContainer.new()
	rolagem.name = "Rolagem"
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolagem.follow_focus = true
	dir.add_child(rolagem)
	var folga := MarginContainer.new()             # respiro entre o conteúdo e a barra de rolagem
	folga.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	folga.add_theme_constant_override("margin_right", 18)
	rolagem.add_child(folga)
	var pilha := VBoxContainer.new()
	pilha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	folga.add_child(pilha)
	for c in CATEGORIAS:
		var p := VBoxContainer.new()
		p.name = "Pagina_" + str(c[0])
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.add_theme_constant_override("separation", 10)
		pilha.add_child(p)
		paginas[c[0]] = p
	_pagina_jogo(paginas["jogo"])
	_pagina_graficos(paginas["graficos"])
	_pagina_audio(paginas["audio"])
	_pagina_controles(paginas["controles"])
	# rodapé
	v.add_child(_traco(Color(TemaAfterkin.TRACO, 0.22)))
	var rod := HBoxContainer.new()
	rod.name = "Rodape"
	rod.add_theme_constant_override("separation", 10)
	v.add_child(rod)
	aviso = TemaAfterkin.rotulo(AVISO_PADRAO, TemaAfterkin.FONTE_PEQUENA, TemaAfterkin.TEXTO_FRACO)
	aviso.name = "Aviso"
	aviso.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	aviso.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	aviso.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS   # uma linha só: o rodapé nunca cresce
	aviso.clip_text = true
	aviso.custom_minimum_size = Vector2(120, 0)
	aviso.mouse_filter = Control.MOUSE_FILTER_PASS
	rod.add_child(aviso)
	restaurar_btn = _botao("Restaurar padrões", _pedir_restaurar)
	restaurar_btn.name = "Restaurar"
	rod.add_child(restaurar_btn)
	voltar_btn = _botao("Voltar", pedir_voltar)
	voltar_btn.name = "Voltar"
	rod.add_child(voltar_btn)
	confirmacao = Confirmacao.new()
	add_child(confirmacao)
	confirmacao.respondeu.connect(_respondeu)


func _botao_categoria(c: Array) -> Button:
	var b := Button.new()
	b.name = "Cat_" + str(c[0])
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(0, 48)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text = "        " + str(c[1]).to_upper()
	b.add_theme_font_override("font", TemaAfterkin.fonte_hud_peso("SemiBold"))
	b.add_theme_font_size_override("font_size", 18)
	for estado in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		b.add_theme_stylebox_override(estado, _estilo_categoria(estado))
	var ic: IconeInterface = IconeInterface.novo(str(c[2]), TemaAfterkin.TEXTO_FRACO, 20.0)
	ic.name = "Icone"
	ic.position = Vector2(14, 14)
	ic.size = Vector2(20, 20)
	b.add_child(ic)
	b.pressed.connect(mostrar_categoria.bind(str(c[0])))
	botoes_categoria[c[0]] = b
	return b


func _cor_categoria(b: Button, marcado: bool) -> void:
	(b.get_node("Icone") as IconeInterface).cor = TemaAfterkin.OURO if marcado else TemaAfterkin.TEXTO_FRACO


func _estilo_categoria(estado: String) -> StyleBox:
	if estado == "focus":
		var f := StyleBoxFlat.new()
		f.draw_center = false
		f.border_color = Color(TemaAfterkin.OURO, 0.55)
		f.set_border_width_all(1)
		return f
	var marcado: bool = estado.contains("pressed")
	var hover: bool = estado.contains("hover")
	var s := StyleBoxFlat.new()
	s.bg_color = Color(TemaAfterkin.OURO, 0.13) if marcado else (Color(1, 1, 1, 0.05) if hover else Color(0, 0, 0, 0))
	s.border_color = TemaAfterkin.OURO if marcado else Color(TemaAfterkin.TRACO, 0.6)
	s.border_width_left = 3 if marcado or hover else 0
	s.content_margin_left = 12
	s.content_margin_right = 10
	return s


func _traco(cor: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = cor
	r.custom_minimum_size = Vector2(0, 1)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _botao(texto: String, acao: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(150, 38)
	b.pressed.connect(acao)
	return b


func _secao(p: VBoxContainer, texto: String) -> VBoxContainer:
	var s := VBoxContainer.new()
	s.name = "Secao_" + texto
	s.add_theme_constant_override("separation", 12)
	if p.get_child_count() > 0:
		var vao := Control.new()
		vao.custom_minimum_size = Vector2(0, 6)
		s.add_child(vao)
	s.add_child(TemaAfterkin.titulo(texto, TemaAfterkin.FONTE_PEQUENA, Color(TemaAfterkin.OURO, 0.85)))
	s.add_child(_traco(Color(TemaAfterkin.TRACO, 0.16)))
	p.add_child(s)
	return s


## Linha "rótulo (e descrição) à esquerda, controle à direita".
func _linha(p: Control, rotulo: String, descricao: String, controle: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Linha_" + rotulo
	h.add_theme_constant_override("separation", 16)
	var t := VBoxContainer.new()
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_constant_override("separation", 0)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if rotulo != "":
		t.add_child(TemaAfterkin.rotulo(rotulo, TemaAfterkin.FONTE, TemaAfterkin.TEXTO))
	if descricao != "":
		var d: Label = TemaAfterkin.rotulo(descricao, TemaAfterkin.FONTE_PEQUENA - 1, TemaAfterkin.TEXTO_FRACO)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(180, 0)
		t.add_child(d)
	h.add_child(t)
	controle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(controle)
	p.add_child(h)
	return h


func _nota(p: Control, texto: String) -> Label:
	var l: Label = TemaAfterkin.rotulo(texto, TemaAfterkin.FONTE_PEQUENA - 1, Color(TemaAfterkin.TEXTO, 0.45))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(200, 0)
	p.add_child(l)
	return l


func _opcoes(itens: Array, largura: float = 230.0) -> OptionButton:
	var o := OptionButton.new()
	o.focus_mode = Control.FOCUS_ALL
	o.custom_minimum_size = Vector2(largura, 36)
	o.fit_to_longest_item = false
	for it in itens:
		o.add_item(str(it))
	return o


# ---------------------------------------------------------------- JOGO

func _pagina_jogo(p: VBoxContainer) -> void:
	var s: VBoxContainer = _secao(p, "Interface")
	var rot: Array = []
	for e in EscalaInterface.OPCOES:
		rot.append("%d%%" % roundi(e * 100.0))
	escala_interface = Segmentos.novo(rot, 62.0)
	escala_interface.name = "Escala"
	escala_interface.escolheu.connect(func(i: int) -> void:
		EscalaInterface.definir(EscalaInterface.OPCOES[i])
		_avisar("Escala da interface: %s." % rot[i]))
	_linha(s, "Escala da interface", "HUD, menus e telas. Vale na hora.", escala_interface)
	barra_ao_iniciar = Segmentos.novo(["Sim", "Não"], 70.0)
	barra_ao_iniciar.name = "BarraAoIniciar"
	barra_ao_iniciar.escolheu.connect(func(i: int) -> void: PreferenciasJogo.definir_barra_ao_iniciar(i == 0))
	_linha(s, "Barra de acesso rápido ao iniciar", "Como a barra aparece ao entrar numa partida.", barra_ao_iniciar)
	orientacao_minimapa = Segmentos.novo(["Norte fixo", "Acompanhar câmera"])
	orientacao_minimapa.name = "OrientacaoMinimapa"
	orientacao_minimapa.escolheu.connect(func(i: int) -> void: PreferenciasJogo.definir_minimapa_norte_fixo(i == 0))
	_linha(s, "Orientação do minimapa", "Norte sempre no topo, ou girar junto com a câmera.", orientacao_minimapa)
	secao_partida = _secao(p, "Partida atual")
	secao_partida.name = "SecaoPartida"
	mostrar_barra = _botao("Mostrar agora", func() -> void:
		var hud: Node = get_tree().get_first_node_in_group("hud_jogo")
		if hud != null:
			hud.call("restaurar_barra")
			_avisar("Barra de acesso rápido de volta na tela."))
	mostrar_barra.name = "MostrarBarra"
	_linha(secao_partida, "Barra de acesso rápido", "Reexibe a barra fechada nesta partida. A preferência de início não muda.", mostrar_barra)
	mostrar_missoes = _botao("Ativar", func() -> void:
		var hud: Node = get_tree().get_first_node_in_group("hud_jogo")
		if hud != null:
			hud.call("ativar_painel_missoes")
			_avisar("Painel de missões ativado."))
	mostrar_missoes.name = "MostrarMissoes"
	_linha(secao_partida, "Painel de missões", "Mostra de novo o painel fechado. O diário (J) também terá esta opção.", mostrar_missoes)
	var sm: VBoxContainer = _secao(p, "Menu principal")
	animacoes_menu = Segmentos.novo(["Ativadas", "Desativadas"])
	animacoes_menu.name = "AnimacoesMenu"
	animacoes_menu.escolheu.connect(func(i: int) -> void:
		PreferenciasJogo.definir_animacoes_menu(i == 0)
		get_tree().call_group("menu_principal", "definir_animacao", i == 0))
	_linha(sm, "Animações do menu", "Fundo vivo, brasas e brilho do logo. Desativadas: imagem parada; a música continua.", animacoes_menu)


func _indice_escala() -> int:
	for i in EscalaInterface.OPCOES.size():
		if is_equal_approx(EscalaInterface.OPCOES[i], EscalaInterface.valor):
			return i
	return 1


# ---------------------------------------------------------------- GRÁFICOS

func _pagina_graficos(p: VBoxContainer) -> void:
	var se: VBoxContainer = _secao(p, "Exibição")
	modo_exibicao = Segmentos.novo(Exibicao.ROTULOS_MODO)
	modo_exibicao.name = "ModoExibicao"
	modo_exibicao.escolheu.connect(func(_i: int) -> void: _marcar_exibicao())
	_linha(se, "Modo de exibição", "Janela, janela sem bordas (cobre o monitor) ou tela cheia exclusiva.", modo_exibicao)
	resolucao = _opcoes([])
	resolucao.name = "Resolucao"
	resolucao.item_selected.connect(func(_i: int) -> void: _marcar_exibicao())
	_linha(se, "Resolução da janela", "Só no modo Janela. Em tela inteira vale a do monitor.", resolucao)
	aplicar_exibicao = _botao("Aplicar exibição", _aplicar_exibicao)
	aplicar_exibicao.name = "AplicarExibicao"
	_linha(se, "", "Modo e resolução pedem confirmação; sem confirmar em 15 s, voltam ao anterior.", aplicar_exibicao)
	vsync = Segmentos.novo(["Ligado", "Desligado"], 92.0)
	vsync.name = "VSync"
	vsync.escolheu.connect(func(i: int) -> void: _definir_grafico("vsync", i == 0))
	_linha(se, "V-Sync", "Sincroniza com o monitor (evita cortes na imagem).", vsync)
	var rf: Array = []
	for f in Exibicao.FPS:
		rf.append("Sem limite" if f == 0 else "%d FPS" % f)
	limite_fps = _opcoes(rf)
	limite_fps.name = "LimiteFps"
	limite_fps.item_selected.connect(func(i: int) -> void:
		Exibicao.definir_fps(Exibicao.FPS[i])
		_avisar("Limite de FPS: %s." % rf[i]))
	_linha(se, "Limite de FPS", "Teto de quadros por segundo. Vale na hora.", limite_fps)
	var sq: VBoxContainer = _secao(p, "Qualidade")
	var nomes: Array = []
	for pf in Graficos.perfis():
		nomes.append(NOMES_PERFIL.get(pf, str(pf).capitalize()))
	perfil = Segmentos.novo(nomes, 92.0)
	perfil.name = "Perfil"
	perfil.escolheu.connect(func(i: int) -> void:
		Graficos.aplicar_perfil(Graficos.perfis()[i])
		Graficos.aplicar(get_viewport())
		_atualizar_graficos()
		_avisar("Perfil %s aplicado." % nomes[i]))
	var lp: HBoxContainer = _linha(sq, "Perfil", "Muda todas as opções abaixo de uma vez.", perfil)
	perfil_nome = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA, Color(TemaAfterkin.OURO, 0.9))
	perfil_nome.name = "PerfilNome"
	perfil_nome.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lp.add_child(perfil_nome)
	lp.move_child(perfil_nome, 1)
	for chave in ROTULOS_GRAFICOS:
		var itens: Array = []
		for val in Graficos.opcoes(chave):
			itens.append(_texto_grafico(chave, val))
		var o: OptionButton = _opcoes(itens, 200.0)
		o.name = "Op_" + chave
		o.item_selected.connect(func(i: int) -> void: _definir_grafico(chave, Graficos.opcoes(chave)[i]))
		_linha(sq, str(ROTULOS_GRAFICOS[chave]), "", o)
		seletores[chave] = o
	avisos_graficos = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA - 1, TemaAfterkin.FOME)
	avisos_graficos.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	avisos_graficos.custom_minimum_size = Vector2(200, 0)
	sq.add_child(avisos_graficos)
	_nota(sq, "Renderizador: %s (padrão do projeto). Sombras, texturas, vegetação, água, reflexos, iluminação, partículas e pós-processamento ganham opções próprias quando esses sistemas existirem; Ultra e o modo Personalizado completo vêm com eles." % \
		{"forward_plus": "Forward+", "mobile": "Mobile", "gl_compatibility": "Compatibilidade"}.get(Graficos.metodo_render(), Graficos.metodo_render()))


func _texto_grafico(chave: String, v: Variant) -> String:
	if v is bool:
		return "Ligado" if v else "Desligado"
	if chave == "distancia_render":
		return "%d m" % int(v)
	if v is float and float(v) <= 1.0:
		return "%d%%" % roundi(float(v) * 100.0)
	var nomes: Dictionary = {"desligadas": "Desligadas", "desligada": "Desligada", "baixa": "Baixa", "media": "Média", "alta": "Alta",
		"bilinear": "Bilinear", "fsr1": "AMD FSR 1.0", "nenhum": "Nenhum", "fxaa": "FXAA", "msaa2": "MSAA 2x", "msaa4": "MSAA 4x", "taa": "TAA"}
	return str(nomes.get(str(v), str(v)))


func _definir_grafico(chave: String, valor: Variant) -> void:
	Graficos.definir(chave, valor)
	Graficos.aplicar(get_viewport())
	_atualizar_graficos()
	_avisar("%s: %s." % [ROTULOS_GRAFICOS.get(chave, "V-Sync"), _texto_grafico(chave, valor)])


func _atualizar_graficos() -> void:
	var lista_p: Array[String] = Graficos.perfis()
	perfil.selecionar(lista_p.find(Graficos.perfil_atual))
	perfil_nome.text = "" if Graficos.perfil_atual != "" else "Personalizado"
	var av: PackedStringArray = []
	for chave in seletores:
		(seletores[chave] as OptionButton).select(Graficos.opcoes(chave).find(Graficos.atual[chave]))
		var a: String = Graficos.efeito_nao_suportado(chave)
		if a != "":
			av.append(a)
	avisos_graficos.text = "\n".join(av)
	avisos_graficos.visible = not av.is_empty()
	vsync.selecionar(0 if bool(Graficos.atual.get("vsync", true)) else 1)
	limite_fps.select(maxi(0, Exibicao.FPS.find(Exibicao.fps_max)))


## Modo e resolução escolhidos na tela (ainda não aplicados).
func _modo_escolhido() -> String:
	return Exibicao.MODOS[maxi(0, modo_exibicao.selecionado)]


func _resolucao_escolhida() -> Vector2i:
	var i: int = resolucao.selected
	return _resolucoes[i] if i >= 0 and i < _resolucoes.size() else Exibicao.resolucao


func exibicao_pendente() -> bool:
	if _confirmando_exibicao:
		return false
	return _modo_escolhido() != Exibicao.modo or (_modo_escolhido() == "janela" and _resolucao_escolhida() != Exibicao.resolucao)


## Volta a tela para o modo e a resolução em uso.
func _atualizar_exibicao() -> void:
	modo_exibicao.selecionar(maxi(0, Exibicao.MODOS.find(Exibicao.modo)))
	_resolucoes = Exibicao.resolucoes_disponiveis()
	resolucao.clear()
	for r in _resolucoes:
		resolucao.add_item(Exibicao.texto_resolucao(r))
	resolucao.select(maxi(0, _resolucoes.find(Exibicao.resolucao)))
	_marcar_exibicao()


func _marcar_exibicao() -> void:
	resolucao.disabled = _modo_escolhido() != "janela"
	aplicar_exibicao.disabled = not exibicao_pendente()


func _aplicar_exibicao() -> void:
	if not exibicao_pendente():
		return
	Exibicao.experimentar(_modo_escolhido(), _resolucao_escolhida())
	_confirmando_exibicao = true
	_contagem = SEGUNDOS_CONFIRMAR
	confirmacao.perguntar("Manter esta exibição?", _texto_contagem(), "Manter", Callable())


func _texto_contagem() -> String:
	return "%s%s. Sem confirmação, volta ao anterior em %d s." % [Exibicao.ROTULOS_MODO[Exibicao.MODOS.find(Exibicao.modo)],
		(" " + Exibicao.texto_resolucao(Exibicao.resolucao)) if Exibicao.modo == "janela" else "", ceili(maxf(_contagem, 0.0))]


func _respondeu(ok: bool) -> void:
	if _confirmando_exibicao:
		_confirmando_exibicao = false
		if ok:
			Exibicao.confirmar()
			_avisar("Exibição mantida.")
		else:
			Exibicao.reverter()
			_avisar("Exibição anterior restaurada.", true)
		_atualizar_exibicao()
	if visible and botoes_categoria.has(categoria):
		(botoes_categoria[categoria] as Button).grab_focus()


# ---------------------------------------------------------------- ÁUDIO

func _pagina_audio(p: VBoxContainer) -> void:
	var s: VBoxContainer = _secao(p, "Volume")
	for c in AudioJogo.disponiveis():
		var id: String = c["id"]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		var sl := HSlider.new()
		sl.name = "Volume_" + id
		sl.min_value = 0
		sl.max_value = 100
		sl.step = 1
		sl.focus_mode = Control.FOCUS_ALL
		sl.custom_minimum_size = Vector2(280, 28)
		sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sl.value_changed.connect(func(v: float) -> void:
			AudioJogo.definir(id, v / 100.0)
			_texto_volume(id))
		h.add_child(sl)
		var val: Label = TemaAfterkin.rotulo("", TemaAfterkin.FONTE, TemaAfterkin.TEXTO)
		val.custom_minimum_size = Vector2(58, 0)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h.add_child(val)
		volumes[id] = sl
		_rotulos_volume[id] = val
		_linha(s, str(c["rotulo"]), "Tudo o que o jogo toca." if id == "geral" else "Trilhas (hoje, a do menu principal).", h)
	_nota(s, "0% silencia a categoria. Ambiente, efeitos sonoros, interface e vozes ganham controle próprio quando o jogo tiver sons dessas categorias.")


func _texto_volume(id: String) -> void:
	var v: int = roundi(AudioJogo.volume(id) * 100.0)
	(_rotulos_volume[id] as Label).text = "Mudo" if v == 0 else "%d%%" % v


# ---------------------------------------------------------------- CONTROLES

func _pagina_controles(p: VBoxContainer) -> void:
	lista_controles = ListaControles.new(Dev.ativo())
	lista_controles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista_controles.avisou.connect(_avisar)
	lista_controles.perguntar = func(titulo: String, texto: String, ao_confirmar: Callable) -> void:
		confirmacao.perguntar(titulo, texto, "Sim", ao_confirmar, "Não")
	p.add_child(lista_controles)


# ---------------------------------------------------------------- restaurar padrões

func _pedir_restaurar() -> void:
	var nome: String = ""
	var extra: String = ""
	for c in CATEGORIAS:
		if c[0] == categoria:
			nome = c[1]
	match categoria:
		"graficos":
			extra = " Volta ao perfil %s (com V-Sync) e sem limite de FPS; modo de exibição e resolução não mudam." % NOMES_PERFIL.get(str(Graficos.dados().get("padrao", "medio")), "Médio")
		"controles":
			extra = " Todas as teclas voltam ao padrão."
		"jogo":
			extra = " Escala 100%, barra ao iniciar, Norte fixo e animações do menu ativadas."
		"audio":
			extra = " Volume geral 70% e música 100%."
	confirmacao.perguntar("Restaurar %s?" % nome, "Só esta categoria muda; personagens e mundos não são afetados." + extra,
		"Restaurar", restaurar_categoria.bind(categoria))


## Padrões de uma categoria (sem pergunta; a tela pergunta antes).
func restaurar_categoria(id: String) -> void:
	match id:
		"jogo":
			EscalaInterface.definir(1.0)
			PreferenciasJogo.restaurar()
			if is_inside_tree():
				get_tree().call_group("menu_principal", "definir_animacao", true)
		"graficos":
			Graficos.aplicar_perfil(str(Graficos.dados().get("padrao", "medio")))
			Exibicao.definir_fps(0)
			if is_inside_tree():
				Graficos.aplicar(get_viewport())
		"audio":
			AudioJogo.restaurar()
		"controles":
			lista_controles.restaurar()
	_atualizar_tudo()
	mostrar_categoria(id)
	_avisar("Padrões restaurados.")


# ---------------------------------------------------------------- tema

static var _tema: Theme = null


## Tema das telas com a Barlow Semi Condensed (a mesma da HUD) e os controles em grafite, metal e dourado envelhecido.
## Só esta tela usa este tema (as outras interfaces não mudam nesta etapa).
static func tema() -> Theme:
	if _tema != null:
		return _tema
	var t: Theme = TemaAfterkin.tema_telas().duplicate() as Theme
	t.default_font = TemaAfterkin.fonte_hud_media()
	t.default_font_size = TemaAfterkin.FONTE
	for cls in ["Button", "OptionButton"]:
		t.set_stylebox("normal", cls, _caixa(Color(TemaAfterkin.FUNDO_SLOT, 0.9), Color(TemaAfterkin.TRACO, 0.35)))
		t.set_stylebox("hover", cls, _caixa(Color("221f1a", 0.95), Color(TemaAfterkin.TRACO, 0.8)))
		t.set_stylebox("pressed", cls, _caixa(Color(TemaAfterkin.OURO, 0.16), TemaAfterkin.OURO))
		t.set_stylebox("hover_pressed", cls, _caixa(Color(TemaAfterkin.OURO, 0.22), TemaAfterkin.OURO))
		t.set_stylebox("disabled", cls, _caixa(Color(0, 0, 0, 0.25), Color(TemaAfterkin.TRACO, 0.15)))
		var f := StyleBoxFlat.new()
		f.draw_center = false
		f.border_color = Color(TemaAfterkin.OURO, 0.7)
		f.set_border_width_all(1)
		f.set_expand_margin_all(2)
		t.set_stylebox("focus", cls, f)
		t.set_color("font_color", cls, TemaAfterkin.TEXTO)
		t.set_color("font_hover_color", cls, Color("f0e9da"))
		t.set_color("font_pressed_color", cls, Color("f3dfae"))
		t.set_color("font_hover_pressed_color", cls, Color("f3dfae"))
		t.set_color("font_focus_color", cls, Color("f0e9da"))
		t.set_color("font_disabled_color", cls, Color(TemaAfterkin.TEXTO, 0.35))
		t.set_constant("outline_size", cls, 0)
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = Color(TemaAfterkin.OURO, 0.75)
	cheio.content_margin_top = 3
	cheio.content_margin_bottom = 3
	t.set_stylebox("grabber_area", "HSlider", cheio)
	t.set_stylebox("grabber_area_highlight", "HSlider", cheio)
	var foco_s := StyleBoxFlat.new()
	foco_s.draw_center = false
	foco_s.border_color = Color(TemaAfterkin.OURO, 0.7)
	foco_s.set_border_width_all(1)
	foco_s.set_expand_margin_all(4)
	t.set_stylebox("focus", "HSlider", foco_s)
	t.set_font_size("font_size", "TooltipLabel", TemaAfterkin.FONTE_PEQUENA)
	_tema = t
	return t


static func _caixa(fundo: Color, traco: Color) -> StyleBoxFlat:
	var s: StyleBoxFlat = TemaAfterkin.painel(fundo, traco, 0.0)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	return s


## X de fechar (como o do Diário): área clicável de 40x40, quadrado visível de 30x30 no meio dela e o X centrado
## exatamente no quadrado. Estilo do tema; clareia ao passar o mouse e escurece ao apertar.
func _botao_fechar() -> Button:
	const LADO: float = 40.0
	const PLACA: float = 30.0
	const LADO_X: float = 14.0
	var b := Button.new()
	b.name = "Fechar"
	b.tooltip_text = "Voltar (ESC)"
	b.custom_minimum_size = Vector2(LADO, LADO)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for estado in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(estado, StyleBoxEmpty.new())
	b.pressed.connect(pedir_voltar)
	var placa := Control.new()
	placa.name = "Placa"
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.size = Vector2(PLACA, PLACA)
	placa.position = Vector2.ONE * (LADO - PLACA) * 0.5
	var estilos: Dictionary = {"normal": TemaAfterkin.painel(TemaAfterkin.FUNDO_SECAO, TemaAfterkin.TRACO_FRACO, 0.0),
		"hover": TemaAfterkin.painel(TemaAfterkin.FUNDO_CABECALHO, TemaAfterkin.TRACO, 0.0),
		"pressed": TemaAfterkin.painel(TemaAfterkin.FUNDO_JANELA, TemaAfterkin.OURO, 0.0)}
	placa.draw.connect(func() -> void:
		var e: String = "pressed" if b.is_pressed() else ("hover" if b.is_hovered() else "normal")
		placa.draw_style_box(estilos[e], Rect2(Vector2.ZERO, placa.size)))
	for sinal in [b.mouse_entered, b.mouse_exited, b.button_down, b.button_up]:
		(sinal as Signal).connect(placa.queue_redraw)
	b.add_child(placa)
	var xi: IconeInterface = IconeInterface.novo("fechar", TemaAfterkin.TEXTO_FRACO, LADO_X)
	xi.name = "X"
	xi.size = Vector2(LADO_X, LADO_X)
	xi.position = Vector2.ONE * (PLACA - LADO_X) * 0.5
	placa.add_child(xi)
	return b
