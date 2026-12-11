class_name PainelDev
extends CanvasLayer
## Painel DEV (M3D-02.5C4; ação "painel_dev", Ctrl+F5 por padrão). Ferramenta interna, só na build de depuração.
## Junta num lugar o que já existia espalhado: as ferramentas do inventário (02.5B), os botões do diagnóstico
## (02.2/02.4), o monitor e o relógio. É o acesso às ferramentas DEV da partida: o monitor e o diagnóstico não têm
## mais atalho próprio e ligam por aqui (continuam na tela depois de fechar o painel). Abre sempre na Visão geral.
## Travas de teste do personagem (invencível, necessidades congeladas, fôlego infinito): começam desligadas, ficam
## só na memória e, ligadas, aparecem num selo no alto da tela mesmo com o painel fechado. Cinco páginas, cada uma com LEITURA (não muda nada) e AÇÕES (mudam o estado do
## jogo, todas por AcoesDev, que confere Dev.ativo() de novo). Não pausa o jogo e não toma as teclas de jogo: só o
## próprio atalho e o ESC (fecha o painel antes de qualquer outra tela). Cliques e a rodinha em cima dele não chegam
## ao mundo. Fechado, não roda nada por frame. Fora da build de depuração o nó se remove ao entrar na árvore.
## Visual técnico e escuro de propósito (não usa o acabamento do diário). Acompanha a escala da interface do jogador,
## sem reduzir; o que não cabe rola.

const LARGURA: float = 540.0
const MARGEM: float = 32.0
const INTERVALO: float = 0.25                 ## leitura atualizada 4 vezes por segundo, só da página aberta
const FONTE_DEV: int = 15
const COR_LEITURA := Color("8fb3c9")          ## azul apagado: o que só lê
const COR_ACAO := Color("d08a4a")             ## âmbar: o que muda o estado
const PAGINAS: Array = [["geral", "Visão geral"], ["personagem", "Personagem"], ["inventario", "Inventário"],
	["mundo", "Mundo"], ["desempenho", "Desempenho"]]

var raiz: Control
var janela: PanelContainer
var rolagem: ScrollContainer
var aviso: Label
var pagina: String = "geral"
var paginas: Dictionary = {}                  ## id -> VBoxContainer
var botoes_pagina: Dictionary = {}            ## id -> Button
var leituras: Dictionary = {}                 ## id -> [Label, Callable que devolve o texto]
var botoes_trava: Dictionary = {}            ## trava -> Button de alternar
var botoes_sobreposicao: Array = []           ## [Button, grupo]: aceso = sobreposição visível
var selo: CanvasLayer                         ## aviso das travas ligadas (fica fora do painel, visível com ele fechado)
var selo_texto: Label
var lista_condicoes: VBoxContainer           ## uma linha por condição ativa, com "Remover"
var _assin_condicoes: String = "-"
var caixas_hab: Dictionary = {}               ## habilidade -> Button de alternar (aceso = ligada)
var bancada: Button
var especies: OptionButton
var itens: OptionButton
var quantidade: SpinBox
var origens: OptionButton
var botao_kit: Button
var _kit_armado: bool = false                 ## "Novo personagem" pede um segundo clique (reinicia o personagem)
var _acumulado: float = 0.0
var _frames: int = 0
var _soma_ms: float = 0.0
var _pior_ms: float = 0.0
var _media_ms: float = 0.0
var _escala: float = -1.0
var _tam: Vector2 = Vector2.ZERO


func _ready() -> void:
	layer = 95
	add_to_group("painel_dev")
	if not Dev.ativo():
		queue_free()                           # build de lançamento: o painel nem existe
		return
	Controles.iniciar()
	_montar()
	_montar_selo()
	visible = false
	set_process(false)


# ---------------------------------------------------------------- abrir, fechar, entrada

func abrir() -> void:
	if not Dev.ativo() or get_tree().paused:   # com a pausa aberta o painel não abre por cima
		return
	visible = true
	set_process(true)
	_kit_armado = false
	mostrar_pagina("geral")                    # sempre começa na Visão geral, seja qual for a última página
	_ajustar(true)
	_sincronizar()
	_atualizar_leitura()


func fechar() -> void:
	visible = false
	set_process(false)
	_desarmar_kit()
	var f: Control = janela.get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if f != null and janela.is_ancestor_of(f):
		f.release_focus()                      # o foco não fica num campo escondido


func alternar() -> void:
	if visible:
		fechar()
	else:
		abrir()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("painel_dev"):
		if Dev.ativo():
			alternar()
			get_viewport().set_input_as_handled()
		return
	if visible and evento.is_action_pressed("menu"):
		fechar()                               # o painel está por cima: o ESC fecha ele primeiro
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_ajustar()
	var ms: float = delta * 1000.0
	_frames += 1
	_soma_ms += ms
	_pior_ms = maxf(_pior_ms, ms)
	_acumulado += delta
	if _acumulado >= INTERVALO:
		_media_ms = _soma_ms / float(_frames) if _frames > 0 else 0.0
		_atualizar_leitura()
		_acumulado = 0.0
		_frames = 0
		_soma_ms = 0.0
		_pior_ms = 0.0


## A rodinha em cima do painel rola o painel e nunca chega à câmera (zoom).
func _ao_input_janela(evento: InputEvent) -> void:
	if TelaInventario._eh_rodinha(evento):
		janela.accept_event()


# ---------------------------------------------------------------- escala e posição

## Escala da interface do jogador, sem reduzir: a tela é dividida por ela; o painel fica à direita, na altura toda.
func _ajustar(forcar: bool = false) -> void:
	if raiz == null or not is_inside_tree():
		return
	var tam: Vector2 = raiz.get_viewport().get_visible_rect().size
	if not forcar and is_equal_approx(_escala, EscalaInterface.valor) and tam == _tam:
		return
	_escala = EscalaInterface.valor
	_tam = tam
	raiz.position = Vector2.ZERO
	raiz.scale = Vector2(_escala, _escala)
	raiz.size = tam / _escala
	var larg: float = minf(LARGURA, raiz.size.x - MARGEM * 2.0)
	janela.size = Vector2(larg, raiz.size.y - MARGEM * 2.0)
	janela.position = Vector2(raiz.size.x - MARGEM - larg, MARGEM).floor()


# ---------------------------------------------------------------- montagem

func _montar() -> void:
	raiz = Control.new()
	raiz.name = "Raiz"
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.theme = TemaAfterkin.tema_telas()
	add_child(raiz)
	janela = PanelContainer.new()
	janela.name = "Janela"
	janela.add_theme_stylebox_override("panel", TemaAfterkin.painel(Color("0b0c0d", 0.95), Color(COR_ACAO, 0.55), 10.0))
	janela.gui_input.connect(_ao_input_janela)
	raiz.add_child(janela)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	janela.add_child(v)
	# cabeçalho
	var cab := HBoxContainer.new()
	v.add_child(cab)
	var titulo := TemaAfterkin.titulo("Painel DEV", 17, Color(COR_ACAO, 1.0).lightened(0.2))
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(titulo)
	var nota := _rotulo("só na build de depuração · %s ou ESC fecha" % Controles.nome("painel_dev"), 13, TemaAfterkin.TEXTO_FRACO)
	nota.name = "NotaAtalho"
	cab.add_child(nota)
	var x := _botao("×", fechar)
	x.name = "Fechar"
	x.tooltip_text = "Fechar o painel DEV."
	cab.add_child(x)
	# abas
	var abas := HFlowContainer.new()
	abas.add_theme_constant_override("h_separation", 4)
	v.add_child(abas)
	var grupo := ButtonGroup.new()
	for p in PAGINAS:
		var b := _botao(str(p[1]), mostrar_pagina.bind(str(p[0])))
		b.name = "Aba_" + str(p[0])
		b.toggle_mode = true
		b.button_group = grupo
		abas.add_child(b)
		botoes_pagina[str(p[0])] = b
	v.add_child(HSeparator.new())
	# páginas
	rolagem = ScrollContainer.new()
	rolagem.name = "Rolagem"
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(rolagem)
	var corpo := VBoxContainer.new()
	corpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_child(corpo)
	for p in PAGINAS:
		var pg := VBoxContainer.new()
		pg.name = "Pagina_" + str(p[0])
		pg.add_theme_constant_override("separation", 6)
		pg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		corpo.add_child(pg)
		paginas[str(p[0])] = pg
	_pagina_geral(paginas["geral"])
	_pagina_personagem(paginas["personagem"])
	_pagina_inventario(paginas["inventario"])
	_pagina_mundo(paginas["mundo"])
	_pagina_desempenho(paginas["desempenho"])
	# rodapé: resultado da última ação
	v.add_child(HSeparator.new())
	aviso = _rotulo("Pronto.", 13, TemaAfterkin.TEXTO_FRACO)
	aviso.name = "Aviso"
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(aviso)
	mostrar_pagina("geral")


func mostrar_pagina(id: String) -> void:
	if not paginas.has(id):
		return
	pagina = id
	for k in paginas:
		(paginas[k] as Control).visible = k == id
		(botoes_pagina[k] as Button).set_pressed_no_signal(k == id)
	rolagem.scroll_vertical = 0
	_atualizar_leitura()


# ---------------------------------------------------------------- páginas

func _pagina_geral(pg: VBoxContainer) -> void:
	_leitura(pg, "geral", "Estado", _texto_geral)
	_leitura(pg, "geral_teclas", "Atalhos DEV (os configurados agora)", _texto_teclas)
	var a := _acoes(pg, "Sobreposições", "ficam na tela depois de fechar o painel; não mudam o jogo")
	var fl := HFlowContainer.new()
	fl.add_theme_constant_override("h_separation", 4)
	a.add_child(fl)
	fl.add_child(_botao_sobreposicao("Monitor de desempenho", "monitor_desempenho"))
	fl.add_child(_botao_sobreposicao("Diagnóstico do personagem", "diagnostico_dev"))


func _pagina_personagem(pg: VBoxContainer) -> void:
	_leitura(pg, "personagem", "Personagem local", func() -> String: return DiagnosticoPersonagem.texto_personagem(AcoesDev.dados_local()))
	var n := _acoes(pg, "Necessidades e vida")
	_linha(n, [["Fome −25", _com_dados.bind(AcoesDev.reduzir, ["fome"])], ["Sede −25", _com_dados.bind(AcoesDev.reduzir, ["sede"])],
		["Descanso −25", _com_dados.bind(AcoesDev.reduzir, ["descanso"])]])
	_linha(n, [["Dano 20", _com_dados.bind(AcoesDev.dano, [])], ["Renascer", _com_dados.bind(AcoesDev.renascer, [])]])
	var c := _acoes(pg, "Condições", "várias coexistem; reaplicar não duplica")
	var aplicar: Array = []
	for dz in AcoesDev.DOENCAS_TESTE:
		aplicar.append([str(dz[1]), _com_dados.bind(AcoesDev.doenca, [str(dz[0])])])
	aplicar.append(["Mordida vamp.", _com_dados.bind(AcoesDev.mordida, [])])
	aplicar.append(["Incubar", _com_dados.bind(AcoesDev.incubar, [])])
	_linha(c, aplicar)
	_linha(c, [["+12 h no personagem", _com_dados.bind(AcoesDev.avancar_corpo, [])], ["Cancelar incubação", _com_dados.bind(AcoesDev.cancelar_incubacao, [])],
		["Sangue bicho", _com_dados.bind(AcoesDev.sangue, ["bicho"])], ["Sangue corpo", _com_dados.bind(AcoesDev.sangue, ["corpo"])]])
	c.add_child(_rotulo("Ativas (remover uma por vez):", 13, TemaAfterkin.TEXTO_FRACO))
	lista_condicoes = VBoxContainer.new()
	lista_condicoes.name = "CondicoesAtivas"
	lista_condicoes.add_theme_constant_override("separation", 2)
	c.add_child(lista_condicoes)
	var todas := _botao("Remover todas (ferramenta DEV)", func() -> void: _com_dados(AcoesDev.remover_todas, []))
	todas.name = "RemoverTodas"
	c.add_child(todas)
	var tv := _acoes(pg, "Travas de teste", "começam desligadas; só na memória, fora do save")
	var ft := HFlowContainer.new()
	ft.add_theme_constant_override("h_separation", 4)
	tv.add_child(ft)
	for t in AcoesDev.TRAVAS:
		var bt := _alternador(str(t[1]))
		bt.name = "Trava_" + str(t[0])
		bt.toggled.connect(func(lig: bool) -> void: _com_dados(AcoesDev.definir_trava, [str(t[0]), lig]))
		ft.add_child(bt)
		botoes_trava[str(t[0])] = bt
	var e := _acoes(pg, "Espécie", "troca sem reiniciar o personagem")
	var le := HBoxContainer.new()
	e.add_child(le)
	especies = OptionButton.new()
	especies.name = "Especies"
	_preparar(especies)
	for r in PersonagemDados.NOMES_RACA:
		especies.add_item(str(PersonagemDados.NOMES_RACA[r]))
		especies.set_item_metadata(especies.item_count - 1, str(r))
	le.add_child(especies)
	le.add_child(_botao("Aplicar", func() -> void: _com_dados(AcoesDev.definir_especie, [str(especies.get_item_metadata(especies.selected))])))
	var h := _acoes(pg, "Habilidades (simular)", "liga ou desliga sem o sistema de habilidades do M3D-03")
	var fluxo := HFlowContainer.new()
	h.add_child(fluxo)
	for hb in AcoesDev.HABILIDADES_TESTE:
		var cx := _alternador(str(hb[1]))
		cx.name = "Hab_" + str(hb[0])
		cx.toggled.connect(func(lig: bool) -> void: _com_dados(AcoesDev.definir_habilidade, [str(hb[0]), lig]))
		fluxo.add_child(cx)
		caixas_hab[str(hb[0])] = cx


func _pagina_inventario(pg: VBoxContainer) -> void:
	_leitura(pg, "inventario", "Mochila", _texto_inventario)
	var a := _acoes(pg, "Itens")
	var l1 := HBoxContainer.new()
	a.add_child(l1)
	itens = OptionButton.new()
	itens.name = "Itens"
	_preparar(itens)
	itens.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	itens.fit_to_longest_item = false
	var lista: Array = Itens.ids()
	lista.sort()
	for id in lista:
		itens.add_item(Itens.nome(str(id)))
		itens.set_item_metadata(itens.item_count - 1, str(id))
	l1.add_child(itens)
	quantidade = SpinBox.new()
	quantidade.name = "Quantidade"
	quantidade.min_value = 1
	quantidade.max_value = 99
	quantidade.value = 1
	quantidade.get_line_edit().text_submitted.connect(func(_t: String) -> void: quantidade.get_line_edit().release_focus())
	l1.add_child(quantidade)
	l1.add_child(_botao("Adicionar", adicionar_item))
	var k := _acoes(pg, "Personagem novo", "reinicia o personagem (vitais, mochila e condições) com o kit")
	var l2 := HBoxContainer.new()
	k.add_child(l2)
	origens = OptionButton.new()
	origens.name = "Origens"
	_preparar(origens)
	origens.add_item("sem origem")
	origens.set_item_metadata(0, "")
	for o in Origens.IDS:
		origens.add_item(Origens.nome(o))
		origens.set_item_metadata(origens.item_count - 1, o)
	l2.add_child(origens)
	botao_kit = _botao("Novo personagem (kit)", gerar_kit)
	botao_kit.name = "Kit"
	l2.add_child(botao_kit)
	var f := _acoes(pg, "Fabricação")
	bancada = _alternador("Simular: na bancada da comunidade (1 h)")
	bancada.name = "Bancada"
	bancada.toggled.connect(func(lig: bool) -> void: _mostrar(AcoesDev.simular_bancada(lig)))
	f.add_child(bancada)


func _pagina_mundo(pg: VBoxContainer) -> void:
	_leitura(pg, "mundo", "Relógio e ambiente", _texto_mundo)
	var a := _acoes(pg, "Relógio do mundo", "o relógio do mundo; a pausa do jogo (ESC) não muda")
	_linha(a, [["Pausar / retomar", _feito.bind(AcoesDev.pausar_relogio)], ["×1", _feito.bind(AcoesDev.escala_relogio.bind(1.0))],
		["×10", _feito.bind(AcoesDev.escala_relogio.bind(10.0))], ["×60", _feito.bind(AcoesDev.escala_relogio.bind(60.0))]])
	_linha(a, [["+1 h", _feito.bind(AcoesDev.avancar_horas.bind(1.0))], ["+6 h", _feito.bind(AcoesDev.avancar_horas.bind(6.0))],
		["+24 h", _feito.bind(AcoesDev.avancar_horas.bind(24.0))]])
	_linha(a, [["Meio-dia", _feito.bind(AcoesDev.definir_hora.bind(12.0))], ["Noite (22 h)", _feito.bind(AcoesDev.definir_hora.bind(22.0))]])


func _pagina_desempenho(pg: VBoxContainer) -> void:
	_leitura(pg, "desempenho", "Frame (média e pior dos últimos 0,25 s)", func() -> String: return "\n".join(MonitorDesempenho.linhas(_media_ms, _pior_ms)))
	_leitura(pg, "desempenho_video", "Vídeo e interface (preferências do jogador; só leitura)", _texto_video)
	var a := _acoes(pg, "Ferramentas", "a captura sai sem o painel, em user://capturas/")
	var fl := HFlowContainer.new()
	fl.add_theme_constant_override("h_separation", 4)
	a.add_child(fl)
	fl.add_child(_botao("Capturar tela", capturar))
	fl.add_child(_botao_sobreposicao("Monitor de desempenho", "monitor_desempenho"))


# ---------------------------------------------------------------- textos de leitura

func _texto_geral() -> String:
	var cena: Node = get_tree().current_scene if is_inside_tree() else null
	var s: String = "Build: %s · %s\n" % ["depuração" if OS.is_debug_build() else "lançamento (DEV forçado)", Graficos.metodo_render()]
	s += "Cena: %s\n" % (cena.scene_file_path.get_file() if cena != null and cena.scene_file_path != "" else "—")
	s += "FPS: %d\n" % int(Performance.get_monitor(Performance.TIME_FPS))
	var r: Relogio = Relogio.do_mundo
	s += "Relógio: %s\n" % (r.texto_relogio() + (" [pausado]" if r.pausado else "") if r != null else "sem relógio nesta cena")
	var d: PersonagemDados = AcoesDev.dados_local()
	if d == null:
		s += "Personagem: —\n"
	else:
		s += "Personagem: %s · vida %.0f/%.0f%s\n" % [d.nome_raca(), d.vida, d.vida_max, " · MORTO" if d.morto else ""]
		var tr: String = AcoesDev.travas_ligadas(d)
		s += "Travas de teste: %s\n" % (tr.to_upper() if tr != "" else "nenhuma")
	s += "Telas abertas: %s" % _telas_abertas()
	return s


func _telas_abertas() -> String:
	var abertas: PackedStringArray = []
	for par in [["menu_pausa", "pausa"], ["tela_diario", "diário"], ["tela_inventario", "inventário"]]:
		var n: Node = get_tree().get_first_node_in_group(str(par[0]))
		if n != null and (bool(n.get("aberto")) if n.get("aberto") != null else bool(n.get("visible"))):
			abertas.append(str(par[1]))
	if get_tree().paused:
		abertas.append("(jogo pausado)")
	return ", ".join(abertas) if not abertas.is_empty() else "nenhuma"


func _texto_teclas() -> String:
	var s: String = ""
	s += "%s: %s\n" % [_nome_acao("painel_dev"), Controles.nome("painel_dev")]
	s += "Monitor e diagnóstico: pelos botões abaixo (sem atalho próprio)\n"
	s += "%s: %s (só no laboratório de benchmark)\n" % [_nome_acao("graficos").get_slice(" (", 0), Controles.nome("graficos")]
	s += "Diagnóstico de áudio: Ctrl+F8, só no menu principal\n"
	s += "Salvar / carregar rápido (%s / %s): sem efeito até a 02.5E" % [Controles.nome("salvar_rapido"), Controles.nome("carregar_rapido")]
	return s


static func _nome_acao(a: String) -> String:
	for par in Controles.ACOES:
		if str(par[0]) == a:
			return str(par[1])
	return a


func _texto_inventario() -> String:
	var d: PersonagemDados = AcoesDev.dados_local()
	if d == null:
		return "sem personagem"
	return "Peso: %.1f kg · sobrecarga %d%%\nOrigem: %s · bancada simulada: %s" % [d.inventario.peso_total(), roundi(d.carga * 100.0),
		Origens.nome(d.origem) if d.origem != "" else "—", "sim" if AcoesDev.na_bancada() else "não"]


func _texto_mundo() -> String:
	var s: String = DiagnosticoPersonagem.texto_relogio()
	var d: PersonagemDados = AcoesDev.dados_local()
	if d != null:
		s += "Ar %.1f °C · sentida %.1f °C · %s" % [d.temperatura_ambiente, d.temperatura_sentida, "ao sol" if d.ao_sol else ("noite" if d.noite else "coberto")]
	return s.strip_edges()


func _texto_video() -> String:
	var vp: Vector2 = get_viewport().get_visible_rect().size if is_inside_tree() else Vector2.ZERO
	var jan: Vector2i = DisplayServer.window_get_size()
	return "Perfil gráfico: %s · %s\nJanela %dx%d · área lógica %dx%d · escala da interface %d%%" % [
		Graficos.perfil_atual if Graficos.perfil_atual != "" else "personalizado", Graficos.metodo_render(),
		jan.x, jan.y, int(vp.x), int(vp.y), roundi(EscalaInterface.valor * 100.0)]


# ---------------------------------------------------------------- ações (todas passam por AcoesDev)

func _com_dados(f: Callable, args: Array) -> void:
	_mostrar(str(f.callv([AcoesDev.dados_local()] + args)))


func _feito(f: Callable) -> void:
	_mostrar(str(f.call()))


func adicionar_item() -> void:
	_com_dados(AcoesDev.adicionar_item, [str(itens.get_item_metadata(itens.selected)), int(quantidade.value)])
	quantidade.get_line_edit().release_focus()


## Primeiro clique arma, o segundo executa (o kit reinicia o personagem inteiro).
func gerar_kit() -> void:
	if not _kit_armado:
		_kit_armado = true
		botao_kit.text = "Confirmar: reinicia o personagem"
		_mostrar("Clique de novo para confirmar. Mexer em outra coisa cancela.")
		return
	_desarmar_kit()
	_com_dados(AcoesDev.gerar_kit, [str(origens.get_item_metadata(origens.selected))])


func _desarmar_kit() -> void:
	_kit_armado = false
	if botao_kit != null:
		botao_kit.text = "Novo personagem (kit)"


func capturar() -> void:
	janela.visible = false
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var caminho: String = AcoesDev.capturar(get_viewport())
	janela.visible = true
	_mostrar("Captura: %s" % ProjectSettings.globalize_path(caminho) if caminho != "" else "")


func _alternar_sobreposicao(grupo: String) -> void:
	var n: Node = get_tree().get_first_node_in_group(grupo) if is_inside_tree() else null
	if n == null or not Dev.ativo():
		_mostrar("Não existe nesta cena.")
		return
	n.call("alternar")
	_mostrar("%s: %s." % ["Monitor" if grupo == "monitor_desempenho" else "Diagnóstico", "visível" if bool(n.get("visible")) else "escondido"])


func _botao_sobreposicao(texto: String, grupo: String) -> Button:
	var b := _alternador(texto)
	b.name = "Sobreposicao_" + grupo
	b.toggled.connect(func(_lig: bool) -> void: _alternar_sobreposicao(grupo))
	botoes_sobreposicao.append([b, grupo])
	return b


## Selo no alto da tela com as travas ligadas. CanvasLayer irmã do painel: continua visível com ele fechado.
func _montar_selo() -> void:
	selo = CanvasLayer.new()
	selo.name = "SeloTravasDev"
	selo.layer = 95
	selo.visible = false
	selo_texto = _rotulo("", 15, Color(COR_ACAO, 1.0).lightened(0.15))
	selo_texto.name = "Texto"
	selo_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	selo_texto.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	selo_texto.grow_horizontal = Control.GROW_DIRECTION_BOTH
	selo_texto.offset_top = 112.0
	var fundo := TemaAfterkin.painel(Color(0, 0, 0, 0.7), Color(COR_ACAO, 0.6), 6.0)
	selo_texto.add_theme_stylebox_override("normal", fundo)
	selo.add_child(selo_texto)
	tree_exiting.connect(func() -> void: if is_instance_valid(selo): selo.queue_free())
	get_parent().add_child.call_deferred(selo)


func _atualizar_selo() -> void:
	if selo == null:
		return
	var t: String = AcoesDev.travas_ligadas(AcoesDev.dados_local())
	selo.visible = t != "" and Dev.ativo()
	selo_texto.text = "DEV · " + t.to_upper() if t != "" else ""


func _mostrar(resultado: String) -> void:
	if resultado != "" and not resultado.begins_with("Clique de novo"):
		_desarmar_kit()
	var recusa: bool = resultado == "" or resultado.begins_with(AcoesDev.RECUSA)
	aviso.text = resultado if resultado != "" else "Sem efeito agora (sem personagem, morto ou condição que não se aplica)."
	aviso.add_theme_color_override("font_color", Color(TemaAfterkin.ALERTA, 1.0).lightened(0.3) if recusa else TemaAfterkin.TEXTO_FRACO)
	_atualizar_selo()
	_sincronizar()
	_atualizar_leitura()


func _sincronizar() -> void:
	var d: PersonagemDados = AcoesDev.dados_local()
	for h in caixas_hab:
		(caixas_hab[h] as Button).set_pressed_no_signal(d != null and d.habilidades.has(str(h)))
	if bancada != null:
		bancada.set_pressed_no_signal(AcoesDev.na_bancada())
	for t in botoes_trava:
		(botoes_trava[t] as Button).set_pressed_no_signal(AcoesDev.trava(d, str(t)))
	_montar_condicoes(d)
	for par in botoes_sobreposicao:
		var n: Node = get_tree().get_first_node_in_group(str(par[1])) if is_inside_tree() else null
		(par[0] as Button).set_pressed_no_signal(n != null and bool(n.get("visible")))
	if especies != null and d != null:
		for i in especies.item_count:
			if str(especies.get_item_metadata(i)) == d.raca:
				especies.select(i)


## Lista das condições ativas: refeita só quando o conjunto muda; o texto (estágio, horas) a cada leitura.
func _montar_condicoes(d: PersonagemDados) -> void:
	if lista_condicoes == null:
		return
	var tipos: PackedStringArray = []
	if d != null:
		for c in Condicoes.ativas(d):
			tipos.append(str(c["tipo"]))
	var assin: String = "|".join(tipos)
	if assin != _assin_condicoes:
		_assin_condicoes = assin
		for f in lista_condicoes.get_children():
			lista_condicoes.remove_child(f)        # sai já: a linha nova pode ter o mesmo nome
			f.queue_free()
		if tipos.is_empty():
			var nada := _rotulo("nenhuma", FONTE_DEV, TemaAfterkin.TEXTO_FRACO)
			nada.name = "Nenhuma"
			lista_condicoes.add_child(nada)
		for t in tipos:
			var h := HBoxContainer.new()
			h.name = "Cond_" + t.validate_node_name()
			var l := _rotulo("", FONTE_DEV, TemaAfterkin.TEXTO)
			l.name = "Texto"
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(l)
			var b := _botao("Remover", func() -> void: _com_dados(AcoesDev.remover_condicao, [t]))
			b.name = "Remover"
			h.add_child(b)
			lista_condicoes.add_child(h)
	if d == null:
		return
	for c in Condicoes.ativas(d):
		var linha: Node = lista_condicoes.get_node_or_null("Cond_" + str(c["tipo"]).validate_node_name())
		if linha != null:
			(linha.get_node("Texto") as Label).text = "%s · estágio %d · %.1f h%s" % [str(c["tipo"]), Condicoes.estagio(c), float(c["horas"]),
				" · soro %.1f h" % float(c["pausa_h"]) if c.has("pausa_h") else ""]


func _atualizar_leitura() -> void:
	if lista_condicoes != null and lista_condicoes.is_visible_in_tree():
		_montar_condicoes(AcoesDev.dados_local())
	for k in leituras:
		var par: Array = leituras[k]
		var rot: Label = par[0]
		if rot.is_visible_in_tree():
			var t: String = str((par[1] as Callable).call())
			if rot.text != t:
				rot.text = t


# ---------------------------------------------------------------- peças

func _leitura(pai: VBoxContainer, id: String, titulo: String, fonte: Callable) -> void:
	pai.add_child(_cabecalho("LEITURA · " + titulo, COR_LEITURA, ""))
	var caixa := PanelContainer.new()
	caixa.add_theme_stylebox_override("panel", TemaAfterkin.painel(Color(0, 0, 0, 0.45), Color(COR_LEITURA, 0.25), 8.0))
	pai.add_child(caixa)
	var rot := _rotulo("", FONTE_DEV, TemaAfterkin.TEXTO)
	rot.name = "Leitura_" + id
	rot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caixa.add_child(rot)
	leituras[id] = [rot, fonte]


func _acoes(pai: VBoxContainer, titulo: String, nota: String = "muda o estado do jogo") -> VBoxContainer:
	pai.add_child(_cabecalho("AÇÕES · " + titulo, COR_ACAO, nota))
	var caixa := PanelContainer.new()
	caixa.add_theme_stylebox_override("panel", TemaAfterkin.painel(Color(COR_ACAO, 0.06), Color(COR_ACAO, 0.3), 8.0))
	pai.add_child(caixa)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	caixa.add_child(v)
	return v


func _cabecalho(texto: String, cor: Color, nota: String) -> Control:
	var h := HBoxContainer.new()
	var t := _rotulo(texto, 13, cor)
	h.add_child(t)
	if nota != "":
		var n := _rotulo(nota, 12, TemaAfterkin.TEXTO_FRACO)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		n.tooltip_text = nota
		n.mouse_filter = Control.MOUSE_FILTER_PASS
		h.add_child(n)
	return h


func _linha(pai: Node, botoes: Array) -> void:
	var h := HFlowContainer.new()
	h.add_theme_constant_override("h_separation", 4)
	h.add_theme_constant_override("v_separation", 4)
	pai.add_child(h)
	for b in botoes:
		h.add_child(_botao(str(b[0]), b[1] as Callable))


func _botao(t: String, f: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_size_override("font_size", FONTE_DEV)
	_preparar(b)
	b.pressed.connect(f)
	return b


## Botão de ligar/desligar: aceso (ferrugem, como a aba aberta) quando ligado. Lê melhor que a caixinha no fundo escuro.
func _alternador(t: String) -> Button:
	var b := Button.new()
	b.text = t
	b.toggle_mode = true
	_preparar(b)
	return b


## Sem foco de teclado (Espaço continua sendo pulo, não "clicar no botão"); a rodinha passa para a rolagem.
static func _preparar(c: Control) -> void:
	c.focus_mode = Control.FOCUS_NONE
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	c.add_theme_font_size_override("font_size", FONTE_DEV)


static func _rotulo(t: String, tam: int, cor: Color) -> Label:
	var l := TemaAfterkin.rotulo(t, tam, cor)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
