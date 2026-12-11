class_name TelaInventario
extends CanvasLayer
## Inventário visual e fabricação (M3D-02.5B; ação "inventory", I; fabricação, B, desde 09/12/2026). Substitui a tela provisória da 02.3/02.4.
## Aba Inventário (revisão 2, playtest do Victor): equipamento (silhueta provisória com os encaixes ligados ao
## corpo), mochila (15 slots do corpo + os da mochila vestida, até 40; os que faltam aparecem com cadeado) com peso e
## sobrecarga pela capacidade atual, e o armazenamento externo à direita, estilo "chão + contêineres por perto": uma
## coluna de ícones escolhe entre o chão (padrão) e cada baú ou mochila no chão ao alcance. Os detalhes do item
## aparecem numa dica flutuante depois de 1 s com o mouse parado sobre ele. Os atalhos 1–8 são os da própria HUD:
## enquanto a tela está aberta, slots invisíveis por cima deles recebem o arraste, o menu e a dica (a HUD não muda).
## Aba Fabricação: categorias | pesquisa e receitas | detalhe com materiais, requisitos, descontos, devolve e Fabricar.
## Não tem regra própria: tudo chama o core (Inventario, Atalhos, UsoItens pela ponte Interacoes, ItemNoChao3D).

const RAIO_CHAO_M: float = 2.5                 ## itens no chão (e mochilas no chão) que aparecem à direita
const MAX_CHAO: int = 12
const LADO_MOCHILA: float = 55.0              ## revisão 3: slots e ícones ~15% maiores
const LADO_ENCAIXE: float = 53.0
const LADO_ARMAZEM: float = 55.0
const COLUNAS_ARMAZEM: int = 4
const FAIXA: float = 36.0                      ## altura do cabeçalho das seções
const LARG_CORPO: float = 300.0
const ATRASO_DICA: float = 0.5                 ## segundos com o mouse parado no item até a dica aparecer
## Encaixes aprovados (DECISOES_DESIGN A8, equipamento modular): [id, nome, coluna, âncora no corpo (unid. de cabeça)].
## Ativos hoje: os três do 2D, a mão principal e as costas (mochila); os outros aparecem tracejados ("em breve").
const ENCAIXES_TELA: Array = [
	["cabeca", "Cabeça", 0, Vector2(-0.22, 0.3)], ["rosto", "Rosto", 0, Vector2(-0.12, 0.74)],
	["tronco", "Tronco", 0, Vector2(-0.35, 2.3)], ["protecao", "Proteção", 0, Vector2(-0.45, 2.95)],
	["cintura", "Cintura", 0, Vector2(-0.6, 3.86)], ["mao", "Mão principal", 0, Vector2(-1.18, 4.4)],
	["pernas", "Pernas", 0, Vector2(-0.42, 5.4)],
	["olhos", "Olhos", 1, Vector2(0.15, 0.5)], ["pescoco", "Pescoço", 1, Vector2(0.1, 1.12)],
	["roupa_externa", "Roupa externa", 1, Vector2(0.62, 1.85)], ["costas", "Costas (mochila)", 1, Vector2(0.72, 2.6)],
	["maos", "Mãos", 1, Vector2(1.08, 3.95)], ["mao2", "Mão secundária", 1, Vector2(1.18, 4.4)],
	["pes", "Pés", 1, Vector2(0.35, 7.5)]]
const ICONES_CATEGORIA: Dictionary = {"": "todas", "Construção": "construcao", "Ferramentas": "martelo", "Cura": "cura", "Vestuário": "tronco"}

var conteiner: Node3D = null               ## armazenamento escolhido à direita (Conteiner3D ou mochila no chão); null = chão
var aba: int = 0
var raiz: Control
var _janela: PanelContainer
var _grao: Texture2D
var _paginas: Array[Control] = []
var _abas: Array[Button] = []
var _aviso: Label
var _aviso_painel: PanelContainer          ## aviso temporário (só erro/impedimento), por cima da borda de baixo
var _aviso_t: float = 0.0
const TEMPO_AVISO: float = 3.5
var _peso: Label
var _peso_barra: BarraHud
var _ocupados: Label
var _slots_mochila: Array[SlotItem] = []
var _slots_conteiner: Array[SlotItem] = []
var _slots_encaixe: Dictionary = {}        ## encaixe -> SlotItem
var _slots_atalho: Array[SlotItem] = []    ## invisíveis, por cima dos atalhos da HUD
var _camada_atalhos: Control
var _slots_chao: Array[SlotItem] = []
var _chao_nos: Array = []
var _armazens: Array = []                  ## nós ao alcance (sem o chão), na ordem da coluna de ícones
var _coluna: VBoxContainer
var _botao_chao: Button
var _botoes_armazem: Array[Button] = []
var _titulo_armazem: Label
var _info_armazem: Label
var _icone_armazem: IconeInterface
var _vista_chao: Control
var _vista_conteiner: ScrollContainer
var _grade_conteiner: GridContainer
var _chao_vazio: Label
# dica flutuante
var _dica: PanelContainer
var _dica_icone: TextureRect
var _dica_sigla: Label
var _dica_nome: Label
var _dica_tipo: Label
var _dica_chaves: Array[Label] = []
var _dica_vals: Array[Label] = []
var _dica_desc: Label
var _dica_efeito: RichTextLabel
var _tip_origem: Dictionary = {}           ## slot sob o mouse
var _tip_slot: Control = null
var _tip_t: float = 0.0
var _tip_bloq: bool = false                ## clicou: não mostra de novo até sair e voltar
var _foco: Dictionary = {}                 ## item selecionado (clique)
var _foco_fixo: bool = false
var _alvo: Control = null                  ## slot/área destacado como destino do arraste
var _menu: PopupMenu
var _menu_acoes: Array[Callable] = []
var _divisao: PanelContainer
var _div_slider: HSlider
var _div_rotulo: Label
var _div_origem: Dictionary = {}
# fabricação
var _busca: LineEdit
var _categoria: String = ""
var _botoes_cat: Array[Button] = []
var _botoes_receita: Dictionary = {}       ## id -> Button
var _linhas_receita: Dictionary = {}       ## id -> [Label nome, Label sub, IconeInterface marca, TextureRect ícone]
var _receita: String = ""
var _rec_icone: TextureRect
var _rec_nome: Label
var _rec_cat: Label
var _rec_produz: Label
var _rec_desc: Label
var _rec_texto: RichTextLabel
var _rec_materiais: GridContainer
var _rec_estado: Label
var _btn_fabricar: Button
var _btn_organizar: Button
var _sep_mochila: Label                    ## separação entre os 15 do corpo e os da mochila ("Mochila: nome")
var _qtd_fab: LineEdit                     ## quantidade a fabricar (1..99)
var qtd_fabricar: int = 1
var _escala: float = -1.0                  ## EscalaInterface.valor da última arrumação
var escala_efetiva: float = 1.0            ## a usada: a da interface, ou menor se a janela não couber na tela
var _pg: Control
var _ligado: Inventario = null
var _sujo: bool = true
var _acc: float = 0.0


func _ready() -> void:
	layer = 92
	add_to_group("tela_inventario")
	Controles.iniciar()
	EscalaInterface.carregar()
	_montar()
	visible = false
	Interacoes.abrir_conteiner = abrir_conteiner
	get_viewport().size_changed.connect(_ao_redimensionar)   # método, não lambda: a conexão sai junto com a tela


func _exit_tree() -> void:
	_desligar()
	if Interacoes.abrir_conteiner == Callable(self, "abrir_conteiner"):
		Interacoes.abrir_conteiner = Callable()


func _ao_redimensionar() -> void:
	_escala = -1.0


func _desligar() -> void:
	if _ligado != null and _ligado.mudou.is_connected(_ao_mudar):
		_ligado.mudou.disconnect(_ao_mudar)
		_ligado.sobrou.disconnect(_ao_sobrar)
	_ligado = null


func _ao_mudar() -> void:
	_sujo = true


func _ao_sobrar(id: String, q: int, _e: Dictionary) -> void:
	_avisar("Não coube: %d %s (foi para o chão)." % [q, Itens.nome(id).to_lower()])


func _corpo() -> Node3D:
	return Jogadores.local()


func _dados() -> PersonagemDados:
	var j: Node3D = _corpo()
	return Jogadores.dados_de(j) if j != null else null


func _inv() -> Inventario:
	var d: PersonagemDados = _dados()
	return d.inventario if d != null else null


# =====================================================================
# abrir, fechar, entrada
# =====================================================================

## Abre a tela; 'cont' (baú aberto com E) já fica escolhido à direita. Sem ele, mostra o chão.
func abrir(cont: Node3D = null) -> void:
	var diario: Node = get_tree().get_first_node_in_group("tela_diario") if is_inside_tree() else null
	if diario != null and (diario as CanvasLayer).visible:   # uma tela por vez: o diário fecha (C3)
		diario.call("fechar")
	conteiner = cont
	visible = true
	_foco = {}
	_foco_fixo = false
	_tip_origem = {}
	_sujo = true
	_atualizar_armazens()
	_sincronizar_atalhos()
	_atualizar()


func fechar() -> void:
	visible = false
	conteiner = null
	_busca.release_focus()
	_qtd_fab.release_focus()
	_avisar("")
	_menu.hide()
	_divisao.visible = false
	_esconder_dica()
	_tip_origem = {}
	_camada_atalhos.visible = false


func abrir_conteiner(_quem: Node3D, cont: Node3D) -> void:
	abrir(cont)


func _unhandled_input(evento: InputEvent) -> void:
	var tecla_inv: bool = evento.is_action_pressed("inventory")
	if tecla_inv or evento.is_action_pressed("fabricacao"):   # I = Inventário, B = Fabricação (padrões; remapeáveis); a da aba atual fecha
		if _digitando():
			return
		alternar_aba(0 if tecla_inv else 1)
		get_viewport().set_input_as_handled()
		return
	if not visible:
		return
	if _eh_rodinha(evento):                  # a rodinha nunca chega à câmera com a tela aberta
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("menu"):
		fechar()
		get_viewport().set_input_as_handled()
		return
	for n in Atalhos.QUANTIDADE:          # mouse sobre um item da mochila + 1–8 = vincular; com a tela aberta, não aciona
		if evento.is_action_pressed("atalho_%d" % (n + 1), false, true):
			if str(_tip_origem.get("tipo", "")) == "inv" and str(_tip_origem.get("dono", "")) == "mochila" \
					and not _item_de(_tip_origem).is_empty():
				_vincular(n, int(_tip_origem["i"]))
			get_viewport().set_input_as_handled()
			return


## Abre na aba pedida, troca de aba, ou fecha se ela já está aberta (teclas I/B e a barra de acesso rápido da HUD).
func alternar_aba(n: int) -> void:
	if visible and aba == n:
		fechar()
	else:
		if not visible:
			abrir()
		_trocar_aba(n)


## Digitando na pesquisa: B e I são texto, não abrem nem fecham nada.
func _digitando() -> bool:
	return visible and get_viewport().gui_get_focus_owner() is LineEdit


static func _eh_rodinha(evento: InputEvent) -> bool:
	return evento is InputEventMouseButton and (evento as InputEventMouseButton).button_index in \
		[MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]


## A rodinha que sobra de uma lista no fim da rolagem sobe até a janela: ela consome (não vira zoom da câmera).
func _ao_input_janela(evento: InputEvent) -> void:
	if _eh_rodinha(evento):
		_janela.accept_event()


func _ao_input_veu(evento: InputEvent) -> void:
	if _eh_rodinha(evento):
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	var inv: Inventario = _inv()
	if inv != _ligado and inv != null:
		_desligar()
		_ligado = inv
		inv.mudou.connect(_ao_mudar)
		inv.sobrou.connect(_ao_sobrar)
	if not visible:
		return
	if EscalaInterface.valor != _escala:
		_aplicar_escala()
	var arrastando: bool = get_viewport().gui_is_dragging()
	if _alvo != null:
		if not is_instance_valid(_alvo):
			_alvo = null
		elif not arrastando or not _alvo.get_global_rect().has_point(_alvo.get_global_mouse_position()):
			_alvo.call("destacar", 0)
			_alvo = null
	# dica: 1 s parado no item; some no arraste e com o menu aberto
	if arrastando or _menu.visible:
		_esconder_dica()
	elif not _tip_origem.is_empty() and not _tip_bloq:
		if _dica.visible:
			_posicionar_dica()
		else:
			_tip_t += delta
			if _tip_t >= ATRASO_DICA and _preencher_dica(_tip_origem):
				_dica.visible = true
				_dica.move_to_front()
				_posicionar_dica()
	if _aviso_t > 0.0:
		_aviso_t -= delta
		if _aviso_t <= 0.0:
			_aviso_painel.visible = false
	_acc += delta
	if _acc >= 0.25:                           # chão, contêineres e bancada mudam no mundo: confere 4×/s
		_acc = 0.0
		_atualizar_armazens()
		_sincronizar_atalhos()
		_sujo = true
	if _sujo:
		_atualizar()


## Escala da interface (EscalaInterface) e lugar da janela: centrada entre a margem de cima e os atalhos da HUD,
## que continuam à vista (e recebem o arraste). Se na escala escolhida a janela não couber (tela pequena com escala
## alta), ela usa a maior escala que cabe — só ela, a HUD não muda.
func _aplicar_escala() -> void:
	_escala = EscalaInterface.valor
	var e: float = _escala
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var pmin: Vector2 = Vector2.ZERO
	for p in _paginas:
		pmin = pmin.max(p.get_combined_minimum_size())
	_pg.custom_minimum_size = pmin
	var minc: Vector2 = _janela.get_combined_minimum_size()
	var m: float = TemaAfterkin.MARGEM * e
	var baixo_px: float = vp.y - _topo_atalhos() - 8.0 * e
	var livre: Vector2 = Vector2(vp.x - 2.0 * m, baixo_px - m)
	escala_efetiva = minf(e, minf(livre.x / minc.x, livre.y / minc.y))
	var k: float = escala_efetiva
	raiz.scale = Vector2(k, k)
	raiz.size = vp / k
	var area: Rect2 = Rect2(m / k, m / k, livre.x / k, livre.y / k)
	_janela.size = minc                         # janela justa no conteúdo (compacta)
	_janela.position = area.position + (area.size - minc) * 0.5
	_menu.add_theme_font_size_override("font_size", roundi(TemaAfterkin.FONTE * k))
	_menu.add_theme_font_size_override("font_separator_size", roundi(TemaAfterkin.FONTE_PEQUENA * k))
	_menu.add_theme_constant_override("v_separation", roundi(8.0 * k))
	_sincronizar_atalhos()


## Altura que os atalhos da HUD ocupam embaixo (0 sem HUD). Pelo nó, não pela classe HudJogo: citar a classe
## daqui fazia o Godot vazar scripts ao sair da cena (ordem de carga dos scripts da cena).
func _topo_atalhos() -> float:
	var hud: Node = _hud()
	return float(hud.call("topo_atalhos")) if hud != null else 0.0


func _hud() -> Node:
	return get_tree().get_first_node_in_group("hud_jogo") if is_inside_tree() else null


## Põe os slots invisíveis exatamente por cima dos atalhos 1–8 da HUD (só lê a posição deles; a HUD não muda).
func _sincronizar_atalhos() -> void:
	var hud: Node = _hud()
	var lista: Array = hud.get("atalhos") if hud != null else []
	_camada_atalhos.visible = visible and lista.size() >= Atalhos.QUANTIDADE
	if not _camada_atalhos.visible:
		return
	for n in Atalhos.QUANTIDADE:
		var r: Rect2 = (lista[n] as Control).get_global_rect()
		_slots_atalho[n].position = r.position
		_slots_atalho[n].size = r.size


## Retângulo da janela na tela (pixels), para os testes de encaixe.
func retangulo() -> Rect2:
	return _janela.get_global_rect()


# =====================================================================
# montagem (uma vez)
# =====================================================================

func _montar() -> void:
	_grao = Moldura.ruido()
	raiz = Control.new()
	raiz.name = "Raiz"
	raiz.theme = TemaAfterkin.tema_telas()
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	var veu := ColorRect.new()
	veu.color = Color(0, 0, 0, 0.5)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.mouse_filter = Control.MOUSE_FILTER_STOP
	veu.gui_input.connect(_ao_input_veu)
	raiz.add_child(veu)
	var fora := AreaSoltar.new()               # soltar fora da janela = largar no chão perto do personagem
	fora.tela = self
	fora.origem = {"tipo": "fora"}
	fora.com_destaque = false
	fora.gui_input.connect(_ao_input_veu)
	veu.add_child(fora)
	var jan: Moldura = Moldura.nova(TemaAfterkin.FUNDO_JANELA, Color(TemaAfterkin.TRACO, 0.55), 16.0)
	jan.grao = _grao
	jan.cor_cantos = Color(TemaAfterkin.TRACO, 0.95)
	jan.name = "Janela"
	jan.mouse_filter = Control.MOUSE_FILTER_STOP
	jan.gui_input.connect(_ao_input_janela)
	_janela = jan
	raiz.add_child(_janela)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_janela.add_child(v)
	# cabeçalho: abas sublinhadas à esquerda, fechar à direita, traço fino embaixo
	var topo := VBoxContainer.new()
	topo.add_theme_constant_override("separation", 0)
	v.add_child(topo)
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 4)
	topo.add_child(cab)
	for par in [["Inventário", "mochila"], ["Fabricação", "martelo"]]:
		var b := Button.new()
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(196, 42)
		_estilo_aba(b)
		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 10)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.set_anchors_preset(Control.PRESET_FULL_RECT)
		var ic: IconeInterface = IconeInterface.novo(str(par[1]), TemaAfterkin.TEXTO, 20)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(ic)
		var tl: Label = TemaAfterkin.titulo(str(par[0]), TemaAfterkin.FONTE + 1, TemaAfterkin.TEXTO)
		tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(tl)
		b.add_child(hb)
		b.pressed.connect(_trocar_aba.bind(_abas.size()))
		_abas.append(b)
		cab.add_child(b)
	var vao := Control.new()
	vao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(vao)
	var fechar_b := Button.new()
	fechar_b.focus_mode = Control.FOCUS_NONE
	fechar_b.custom_minimum_size = Vector2(38, 38)
	fechar_b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fechar_b.tooltip_text = "Fechar (ESC)"
	fechar_b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	fechar_b.add_theme_stylebox_override("hover", TemaAfterkin.painel(Color(TemaAfterkin.ALERTA, 0.15), Color(TemaAfterkin.ALERTA, 0.6), 0.0))
	fechar_b.add_theme_stylebox_override("pressed", TemaAfterkin.painel(Color(TemaAfterkin.ALERTA, 0.3), TemaAfterkin.ALERTA, 0.0))
	var xf: IconeInterface = IconeInterface.novo("fechar", Color(TemaAfterkin.TEXTO, 0.8), 16)
	xf.size = Vector2(16, 16)
	xf.position = Vector2(11, 11)
	fechar_b.add_child(xf)
	fechar_b.pressed.connect(fechar)
	cab.add_child(fechar_b)
	topo.add_child(_linha_fina())
	var pg := Control.new()
	pg.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(pg)
	_pg = pg
	_paginas.append(_montar_pagina_inventario())
	_paginas.append(_montar_pagina_fabricacao())
	for p in _paginas:
		p.set_anchors_preset(Control.PRESET_FULL_RECT)
		pg.add_child(p)
	# sem rodapé (revisão 5): o aviso aparece só quando há erro ou impedimento, e some sozinho
	_aviso_painel = PanelContainer.new()
	var sa: StyleBoxFlat = TemaAfterkin.painel(Color(TemaAfterkin.FUNDO_JANELA, 0.96), Color(TemaAfterkin.ALERTA, 0.7), 6.0)
	sa.content_margin_left = 14
	sa.content_margin_right = 14
	sa.content_margin_top = 6
	sa.content_margin_bottom = 6
	_aviso_painel.add_theme_stylebox_override("panel", sa)
	_aviso_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aviso_painel.visible = false
	_aviso = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA, TemaAfterkin.ALERTA.lightened(0.45))
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aviso_painel.add_child(_aviso)
	raiz.add_child(_aviso_painel)
	_montar_dica()
	_menu = PopupMenu.new()
	_menu.theme = TemaAfterkin.tema_telas()
	_menu.id_pressed.connect(_ao_escolher_menu)
	raiz.add_child(_menu)
	_montar_divisao()
	# atalhos da HUD: slots invisíveis por cima deles (fora da 'raiz', que tem a escala da janela)
	_camada_atalhos = Control.new()
	_camada_atalhos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_camada_atalhos.visible = false
	add_child(_camada_atalhos)
	for n in Atalhos.QUANTIDADE:
		var s: SlotItem = SlotItem.novo_fantasma(40.0, {"tipo": "atalho", "n": n}, self)
		s.custom_minimum_size = Vector2.ZERO
		_slots_atalho.append(s)
		_camada_atalhos.add_child(s)
	_trocar_aba(0)
	_aplicar_escala()


func _ao_escolher_menu(k: int) -> void:
	if k >= 0 and k < _menu_acoes.size():
		_menu_acoes[k].call()
		_sujo = true


func _estilo_aba(b: Button) -> void:
	var n := StyleBoxFlat.new()
	n.bg_color = Color(0, 0, 0, 0)
	n.set_content_margin_all(6)
	var h: StyleBoxFlat = n.duplicate() as StyleBoxFlat
	h.bg_color = Color(1, 1, 1, 0.035)
	var p: StyleBoxFlat = n.duplicate() as StyleBoxFlat
	p.bg_color = Color(TemaAfterkin.DESTAQUE, 0.12)
	p.border_color = TemaAfterkin.DESTAQUE
	p.border_width_bottom = 2
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("hover_pressed", p)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


func _linha_fina() -> ColorRect:
	var l := ColorRect.new()
	l.color = Color(TemaAfterkin.TRACO, 0.28)
	l.custom_minimum_size = Vector2(0, 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Seção com faixa de cabeçalho (ícone, título, controle opcional à direita). Devolve [painel, corpo, título, ícone].
func _secao(titulo: String, icone: String, direita: Control = null) -> Array:
	var m: Moldura = Moldura.nova(TemaAfterkin.FUNDO_SECAO, Color(TemaAfterkin.TRACO, 0.3), 12.0, FAIXA if titulo != "" else 0.0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	if titulo == "":
		return [m, v, null, null]
	var cab := HBoxContainer.new()
	cab.custom_minimum_size.y = FAIXA
	cab.add_theme_constant_override("separation", 8)
	var ic: IconeInterface = null
	if icone != "":
		ic = IconeInterface.novo(icone, TemaAfterkin.DESTAQUE.lightened(0.25), 18)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cab.add_child(ic)
	var t: Label = TemaAfterkin.titulo(titulo)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.clip_text = true
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	cab.add_child(t)
	if direita != null:
		direita.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cab.add_child(direita)
	v.add_child(cab)
	return [m, v, t, ic]


func _grade(colunas: int, lado: float, de: int, ate: int, lista: Array) -> GridContainer:
	var g := GridContainer.new()
	g.columns = colunas
	g.add_theme_constant_override("h_separation", 5)
	g.add_theme_constant_override("v_separation", 5)
	for i in range(de, ate):
		var s: SlotItem = SlotItem.novo(lado, {"tipo": "inv", "dono": "mochila", "i": i}, self)
		lista.append(s)
		g.add_child(s)
	return g


func _montar_pagina_inventario() -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	# A) equipamento: silhueta com os encaixes ligados ao corpo
	var sa: Array = _secao("Equipamento", "tronco")
	var corpo := Control.new()
	var passo: float = LADO_ENCAIXE + 10.0
	corpo.custom_minimum_size = Vector2(LARG_CORPO, 7.0 * passo - 10.0)
	var sil := Silhueta.new()
	sil.set_anchors_preset(Control.PRESET_FULL_RECT)
	sil.area = Rect2(LADO_ENCAIXE + 26.0, 2.0, LARG_CORPO - 2.0 * (LADO_ENCAIXE + 26.0), corpo.custom_minimum_size.y - 4.0)
	corpo.add_child(sil)
	var linhas: Array = [0, 0]
	var lig: Array = []
	for e in ENCAIXES_TELA:
		var col: int = int(e[2])
		var id: String = str(e[0])
		var s: SlotItem = SlotItem.novo(LADO_ENCAIXE, {"tipo": "encaixe", "enc": id}, self)
		s.definir_glifo(id)
		var y: float = float(linhas[col]) * passo
		s.position = Vector2(0.0 if col == 0 else LARG_CORPO - LADO_ENCAIXE, y)
		var ativo: bool = _encaixe_ativo(id)
		s.rotulo_vazio = str(e[1]) if ativo else "%s · em breve" % str(e[1])
		s.tooltip_text = s.rotulo_vazio
		linhas[col] = int(linhas[col]) + 1
		lig.append([Vector2(LADO_ENCAIXE if col == 0 else LARG_CORPO - LADO_ENCAIXE, y + LADO_ENCAIXE * 0.5), e[3], ativo])
		_slots_encaixe[id] = s
		corpo.add_child(s)
	sil.ligacoes = lig
	(sa[1] as VBoxContainer).add_child(corpo)
	h.add_child(sa[0])
	# B) mochila: 15 do corpo + até 25 da mochila vestida (os que faltam, com cadeado); peso embaixo
	_ocupados = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA, TemaAfterkin.TEXTO_FRACO)
	var dir := HBoxContainer.new()
	dir.add_theme_constant_override("separation", 8)
	dir.add_child(_ocupados)
	_btn_organizar = Button.new()
	_btn_organizar.focus_mode = Control.FOCUS_NONE
	_btn_organizar.custom_minimum_size = Vector2(28, 28)
	_btn_organizar.tooltip_text = "Auto-organizar"
	_btn_organizar.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_btn_organizar.add_theme_stylebox_override("hover", TemaAfterkin.painel(Color(TemaAfterkin.DESTAQUE, 0.15), Color(TemaAfterkin.DESTAQUE, 0.6), 0.0))
	_btn_organizar.add_theme_stylebox_override("pressed", TemaAfterkin.painel(Color(TemaAfterkin.DESTAQUE, 0.3), TemaAfterkin.DESTAQUE, 0.0))
	_btn_organizar.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var ic_o: IconeInterface = IconeInterface.novo("organizar", Color(TemaAfterkin.TEXTO, 0.75), 16)
	ic_o.size = Vector2(16, 16)
	ic_o.position = Vector2(6, 6)
	_btn_organizar.add_child(ic_o)
	_btn_organizar.pressed.connect(organizar)
	dir.add_child(_btn_organizar)
	var sm: Array = _secao("Mochila", "mochila", dir)
	var mv: VBoxContainer = sm[1]
	mv.add_theme_constant_override("separation", 6)
	mv.add_child(_grade(5, LADO_MOCHILA, 0, Inventario.SLOTS_BASE, _slots_mochila))   # 15 do corpo
	_sep_mochila = TemaAfterkin.rotulo("", 13, TemaAfterkin.TEXTO_FRACO)   # revisão 4: separação discreta, só o nome
	_sep_mochila.custom_minimum_size.y = 16
	_sep_mochila.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mv.add_child(_sep_mochila)
	mv.add_child(_grade(5, LADO_MOCHILA, Inventario.SLOTS_BASE, Inventario.SLOTS_MAX, _slots_mochila))   # até 25 da mochila
	var vao := Control.new()
	vao.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mv.add_child(vao)
	var hp := HBoxContainer.new()
	hp.add_theme_constant_override("separation", 8)
	var ic_p: IconeInterface = IconeInterface.novo("peso", TemaAfterkin.TEXTO_FRACO, 18)
	ic_p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hp.add_child(ic_p)
	_peso_barra = BarraHud.new()
	_peso_barra.custom_minimum_size = Vector2(60, 6)
	_peso_barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_peso_barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_peso_barra.cor = Color(TemaAfterkin.TRACO, 0.9)
	hp.add_child(_peso_barra)
	_peso = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA)
	_peso.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hp.add_child(_peso)
	mv.add_child(hp)
	h.add_child(sm[0])
	# C) armazenamento externo (chão ou contêiner escolhido) + coluna de ícones
	_info_armazem = TemaAfterkin.rotulo("", 14, TemaAfterkin.TEXTO_FRACO)
	var sc: Array = _secao("Chão", "chao", _info_armazem)
	_titulo_armazem = sc[2]
	_icone_armazem = sc[3]
	var cv: VBoxContainer = sc[1]
	cv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var larg: float = COLUNAS_ARMAZEM * (LADO_ARMAZEM + 5.0) - 5.0
	# chão: área de soltar (largar) com os itens por perto
	var chao := PanelContainer.new()
	chao.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	chao.custom_minimum_size = Vector2(larg + 10.0, 3.0 * (LADO_ARMAZEM + 5.0))   # mesma largura da vista do contêiner
	chao.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var area := AreaSoltar.new()
	area.tela = self
	area.origem = {"tipo": "chao_area"}
	area.mouse_filter = Control.MOUSE_FILTER_PASS
	chao.add_child(area)
	var av := VBoxContainer.new()
	av.add_theme_constant_override("separation", 10)
	av.mouse_filter = Control.MOUSE_FILTER_PASS
	area.add_child(av)
	av.set_anchors_preset(Control.PRESET_FULL_RECT)
	var gc := GridContainer.new()
	gc.columns = COLUNAS_ARMAZEM
	gc.mouse_filter = Control.MOUSE_FILTER_PASS
	gc.add_theme_constant_override("h_separation", 5)
	gc.add_theme_constant_override("v_separation", 5)
	for k in MAX_CHAO:
		var s3: SlotItem = SlotItem.novo(LADO_ARMAZEM, {"tipo": "chao", "k": k}, self)
		_slots_chao.append(s3)
		gc.add_child(s3)
	av.add_child(gc)
	_chao_vazio = TemaAfterkin.rotulo("", 14, Color(TemaAfterkin.TEXTO, 0.4))
	_chao_vazio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chao_vazio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_chao_vazio.custom_minimum_size.x = larg
	av.add_child(_chao_vazio)
	_vista_chao = chao
	cv.add_child(chao)
	# contêiner: grade com rolagem
	_vista_conteiner = ScrollContainer.new()
	_vista_conteiner.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_vista_conteiner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_vista_conteiner.custom_minimum_size = Vector2(larg + 10.0, 0)
	_vista_conteiner.visible = false
	_grade_conteiner = GridContainer.new()
	_grade_conteiner.columns = COLUNAS_ARMAZEM
	_grade_conteiner.add_theme_constant_override("h_separation", 5)
	_grade_conteiner.add_theme_constant_override("v_separation", 5)
	_vista_conteiner.add_child(_grade_conteiner)
	cv.add_child(_vista_conteiner)
	h.add_child(sc[0])
	# coluna de ícones: chão sempre; um por armazenamento ao alcance
	_coluna = VBoxContainer.new()
	_coluna.add_theme_constant_override("separation", 6)
	_botao_chao = _botao_armazem("chao", "Chão (itens por perto)")
	_botao_chao.pressed.connect(selecionar_armazem.bind(null))
	_area_no_botao(_botao_chao, {"tipo": "chao_area"})
	_coluna.add_child(_botao_chao)
	h.add_child(_coluna)
	return h


func _botao_armazem(icone: String, nome: String) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(42, 42)
	b.tooltip_text = nome
	b.add_theme_stylebox_override("normal", TemaAfterkin.painel(TemaAfterkin.FUNDO_SECAO, Color(TemaAfterkin.TRACO, 0.3), 0.0))
	b.add_theme_stylebox_override("hover", TemaAfterkin.painel(TemaAfterkin.FUNDO_SECAO, Color(TemaAfterkin.TRACO, 0.85), 0.0))
	var sel: StyleBoxFlat = TemaAfterkin.painel(Color(TemaAfterkin.DESTAQUE, 0.2), TemaAfterkin.DESTAQUE, 0.0)
	b.add_theme_stylebox_override("pressed", sel)
	b.add_theme_stylebox_override("hover_pressed", sel)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var ic: IconeInterface = IconeInterface.novo(icone, TemaAfterkin.TEXTO, 22)
	ic.size = Vector2(22, 22)
	ic.position = Vector2(10, 10)
	b.add_child(ic)
	return b


## Ícone da coluna também recebe o arraste (revisão 4): transfere sem precisar escolher o armazenamento antes.
func _area_no_botao(b: Button, origem: Dictionary) -> void:
	var a := AreaSoltar.new()
	a.tela = self
	a.origem = origem
	a.mouse_filter = Control.MOUSE_FILTER_PASS     # o clique continua indo para o botão
	b.add_child(a)


func _rich() -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_size_override("normal_font_size", TemaAfterkin.FONTE_PEQUENA)
	r.add_theme_font_size_override("bold_font_size", TemaAfterkin.FONTE_PEQUENA)
	r.add_theme_color_override("default_color", TemaAfterkin.TEXTO)
	r.add_theme_constant_override("line_separation", 3)
	return r


## Dica flutuante do item (substitui o painel fixo de detalhes).
func _montar_dica() -> void:
	var m: Moldura = Moldura.nova(Color(TemaAfterkin.FUNDO_JANELA, 0.98), Color(TemaAfterkin.TRACO, 0.7), 12.0)
	m.cor_cantos = Color(TemaAfterkin.DESTAQUE, 0.9)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.visible = false
	_dica = m
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(v)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 12)
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fr: Moldura = Moldura.nova(Color(0, 0, 0, 0.35), Color(TemaAfterkin.TRACO, 0.35), 4.0)
	fr.custom_minimum_size = Vector2(56, 56)
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dica_icone = TextureRect.new()
	_dica_icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dica_icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fr.add_child(_dica_icone)
	_dica_sigla = TemaAfterkin.rotulo("", TemaAfterkin.FONTE, TemaAfterkin.TEXTO_FRACO)
	_dica_sigla.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dica_sigla.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fr.add_child(_dica_sigla)
	topo.add_child(fr)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 2)
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dica_nome = TemaAfterkin.rotulo("", TemaAfterkin.FONTE + 1)
	_dica_tipo = TemaAfterkin.rotulo("", 14, TemaAfterkin.DESTAQUE.lightened(0.4))
	tv.add_child(_dica_nome)
	tv.add_child(_dica_tipo)
	topo.add_child(tv)
	v.add_child(topo)
	v.add_child(_linha_fina())
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 1)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for chave in ["Quantidade", "Peso un.", "Peso total", "Condição", "Capacidade"]:
		var lk: Label = TemaAfterkin.rotulo(chave, 14, TemaAfterkin.TEXTO_FRACO)
		var lv: Label = TemaAfterkin.rotulo("", 14, TemaAfterkin.TEXTO)
		_dica_chaves.append(lk)
		_dica_vals.append(lv)
		g.add_child(lk)
		g.add_child(lv)
	v.add_child(g)
	_dica_desc = TemaAfterkin.rotulo("", 14, Color(TemaAfterkin.TEXTO, 0.75))
	_dica_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dica_desc.custom_minimum_size.x = 280
	v.add_child(_dica_desc)
	_dica_efeito = _rich()
	_dica_efeito.custom_minimum_size.x = 280
	_dica_efeito.add_theme_font_size_override("normal_font_size", 14)
	v.add_child(_dica_efeito)
	raiz.add_child(m)


## Linha de lista (categoria ou receita): botão marcável com ícone, título e subtítulo opcionais.
func _botao_linha(icone: Control, titulo: String, altura: float) -> Array:
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, altura)
	TemaAfterkin.estilizar_linha(b)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 12
	hb.offset_right = -8
	icone.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(icone)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 0)
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t: Label = TemaAfterkin.rotulo(titulo, TemaAfterkin.FONTE_PEQUENA + 1)
	t.clip_text = true
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tv.add_child(t)
	hb.add_child(tv)
	b.add_child(hb)
	return [b, hb, tv, t]


## Fabricação (revisão 2): categorias | pesquisa e lista | detalhe e Fabricar. Sem a mochila repetida.
func _montar_pagina_fabricacao() -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	# A) categorias
	var sa: Array = _secao("", "")
	(sa[0] as Control).custom_minimum_size.x = 200
	var cats: VBoxContainer = sa[1]
	cats.add_theme_constant_override("separation", 4)
	var nomes_cat: Array = [""]
	for r in Itens.receitas()["receitas"]:
		var ct: String = str(r.get("categoria", ""))
		if ct != "" and not nomes_cat.has(ct):
			nomes_cat.append(ct)
	for ct in nomes_cat:
		var ic: IconeInterface = IconeInterface.novo(str(ICONES_CATEGORIA.get(ct, "todas")), TemaAfterkin.TEXTO_FRACO, 18)
		var lb: Array = _botao_linha(ic, "Todas" if ct == "" else str(ct), 42)
		var bc: Button = lb[0]
		bc.set_meta("categoria", ct)
		bc.pressed.connect(_ao_escolher_categoria.bind(str(ct)))
		_botoes_cat.append(bc)
		cats.add_child(bc)
	h.add_child(sa[0])
	# B) pesquisa (só acima da lista) e receitas
	var sb: Array = _secao("", "")
	(sb[0] as Control).custom_minimum_size.x = 330
	var bv: VBoxContainer = sb[1]
	_busca = LineEdit.new()
	_busca.placeholder_text = "Pesquisar receita…"
	_busca.clear_button_enabled = true
	_busca.text_changed.connect(_ao_buscar)
	bv.add_child(_busca)
	var rol := ScrollContainer.new()
	rol.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 3)
	for r in Itens.receitas()["receitas"]:
		var id: String = str(r["id"])
		var mold := Control.new()
		mold.custom_minimum_size = Vector2(40, 40)
		var tr := TextureRect.new()
		tr.texture = Itens.icone(id)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		mold.add_child(tr)
		var lb2: Array = _botao_linha(mold, Itens.nome(id), 54)
		var br: Button = lb2[0]
		var sub: Label = TemaAfterkin.rotulo("", 14, TemaAfterkin.TEXTO_FRACO)
		sub.clip_text = true
		sub.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		(lb2[2] as VBoxContainer).add_child(sub)
		var marca: IconeInterface = IconeInterface.novo("ok", TemaAfterkin.OK, 14)
		marca.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		(lb2[1] as HBoxContainer).add_child(marca)
		br.pressed.connect(_ao_escolher_receita.bind(id))
		_botoes_receita[id] = br
		_linhas_receita[id] = [lb2[3], sub, marca, tr]
		lista.add_child(br)
	rol.add_child(lista)
	bv.add_child(rol)
	h.add_child(sb[0])
	# C) detalhe da receita
	var sc: Array = _secao("", "")
	(sc[0] as Control).custom_minimum_size.x = 340
	var dv: VBoxContainer = sc[1]
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 12)
	var mi: Moldura = Moldura.nova(Color(0, 0, 0, 0.35), Color(TemaAfterkin.TRACO, 0.35), 6.0)
	mi.custom_minimum_size = Vector2(72, 72)
	_rec_icone = TextureRect.new()
	_rec_icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rec_icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mi.add_child(_rec_icone)
	topo.add_child(mi)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 2)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	_rec_nome = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_GRANDE)
	_rec_cat = TemaAfterkin.rotulo("", 14, TemaAfterkin.DESTAQUE.lightened(0.4))
	_rec_produz = TemaAfterkin.rotulo("", 14, Color(TemaAfterkin.TEXTO, 0.8))
	tv.add_child(_rec_nome)
	tv.add_child(_rec_cat)
	tv.add_child(_rec_produz)
	topo.add_child(tv)
	dv.add_child(topo)
	_rec_desc = TemaAfterkin.rotulo("", 14, Color(TemaAfterkin.TEXTO, 0.75))
	_rec_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rec_desc.custom_minimum_size.x = 300
	dv.add_child(_rec_desc)
	dv.add_child(_linha_fina())
	dv.add_child(TemaAfterkin.titulo("Materiais", 14, Color(TemaAfterkin.TEXTO, 0.6)))
	_rec_materiais = GridContainer.new()
	_rec_materiais.columns = 1
	_rec_materiais.add_theme_constant_override("v_separation", 6)
	dv.add_child(_rec_materiais)
	dv.add_child(TemaAfterkin.titulo("Requisitos", 14, Color(TemaAfterkin.TEXTO, 0.6)))
	_rec_texto = _rich()
	_rec_texto.add_theme_font_size_override("normal_font_size", 14)
	_rec_texto.custom_minimum_size.x = 300
	dv.add_child(_rec_texto)
	var vao := Control.new()
	vao.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dv.add_child(vao)
	_rec_estado = TemaAfterkin.rotulo("", 14)
	_rec_estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rec_estado.custom_minimum_size.x = 300
	dv.add_child(_rec_estado)
	_btn_fabricar = Button.new()
	_btn_fabricar.text = "FABRICAR"
	_btn_fabricar.focus_mode = Control.FOCUS_NONE
	_btn_fabricar.custom_minimum_size = Vector2(0, 46)
	_btn_fabricar.add_theme_font_override("font", TemaAfterkin.fonte_titulo())
	_btn_fabricar.add_theme_font_size_override("font_size", TemaAfterkin.FONTE + 1)
	_btn_fabricar.add_theme_stylebox_override("normal", TemaAfterkin.painel(Color(TemaAfterkin.DESTAQUE, 0.16), Color(TemaAfterkin.DESTAQUE, 0.85), 8.0))
	_btn_fabricar.add_theme_stylebox_override("hover", TemaAfterkin.painel(Color(TemaAfterkin.DESTAQUE, 0.3), TemaAfterkin.DESTAQUE.lightened(0.2), 8.0))
	_btn_fabricar.add_theme_stylebox_override("pressed", TemaAfterkin.painel(Color(TemaAfterkin.DESTAQUE, 0.45), TemaAfterkin.DESTAQUE.lightened(0.2), 8.0))
	_btn_fabricar.add_theme_stylebox_override("disabled", TemaAfterkin.painel(Color(0, 0, 0, 0.3), Color(TemaAfterkin.TRACO, 0.25), 8.0))
	_btn_fabricar.add_theme_color_override("font_disabled_color", Color(TemaAfterkin.TEXTO, 0.3))
	_btn_fabricar.pressed.connect(fabricar)
	_btn_fabricar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lf := HBoxContainer.new()                  # revisão 4: [-] [1] [+] FABRICAR
	lf.add_theme_constant_override("separation", 4)
	lf.add_child(_botao_qtd("−", -1))
	_qtd_fab = LineEdit.new()
	_qtd_fab.text = "1"
	_qtd_fab.max_length = 3
	_qtd_fab.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_qtd_fab.custom_minimum_size = Vector2(52, 46)
	_qtd_fab.tooltip_text = "Quantidade (1 a %d)" % Inventario.QTD_FABRICAR_MAX
	_qtd_fab.add_theme_font_size_override("font_size", TemaAfterkin.FONTE + 1)
	_qtd_fab.text_changed.connect(_ao_digitar_qtd)
	_qtd_fab.text_submitted.connect(func(_t: String) -> void: _confirmar_qtd(); _qtd_fab.release_focus())
	_qtd_fab.focus_exited.connect(_confirmar_qtd)
	lf.add_child(_qtd_fab)
	lf.add_child(_botao_qtd("+", 1))
	lf.add_child(_btn_fabricar)
	dv.add_child(lf)
	h.add_child(sc[0])
	return h


func _botao_qtd(t: String, passo: int) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(36, 46)
	b.add_theme_font_size_override("font_size", TemaAfterkin.FONTE + 3)
	b.pressed.connect(func() -> void: definir_qtd_fabricar(qtd_fabricar + passo))
	return b


## Quantidade a fabricar, sempre entre 1 e 99 (o campo mostra o valor ajustado).
func definir_qtd_fabricar(n: int) -> void:
	qtd_fabricar = clampi(n, 1, Inventario.QTD_FABRICAR_MAX)
	_qtd_fab.text = str(qtd_fabricar)
	_sujo = true


## Digitando: só algarismos; vazio é permitido enquanto edita (vale o último número); acima de 99 vira 99.
func _ao_digitar_qtd(t: String) -> void:
	var so: String = ""
	for c in t:
		if c >= "0" and c <= "9":
			so += c
	if so != t:
		var cur: int = _qtd_fab.caret_column
		_qtd_fab.text = so
		_qtd_fab.caret_column = mini(cur, so.length())
	if so == "":
		return
	if int(so) > Inventario.QTD_FABRICAR_MAX:
		definir_qtd_fabricar(Inventario.QTD_FABRICAR_MAX)
		_qtd_fab.caret_column = _qtd_fab.text.length()
		return
	qtd_fabricar = clampi(int(so), 1, Inventario.QTD_FABRICAR_MAX)
	_sujo = true


## Confirmou (Enter) ou saiu do campo: vazio ou 0 volta para 1.
func _confirmar_qtd() -> void:
	var t: String = _qtd_fab.text
	definir_qtd_fabricar(1 if t == "" else int(t))


func _ao_buscar(_t: String) -> void:
	_sujo = true


func _ao_escolher_categoria(ct: String) -> void:
	_categoria = ct
	_sujo = true


func _ao_escolher_receita(id: String) -> void:
	_receita = id
	_sujo = true


func _montar_divisao() -> void:
	var m: Moldura = Moldura.nova(TemaAfterkin.FUNDO_JANELA, Color(TemaAfterkin.DESTAQUE, 0.8), 16.0, FAIXA)
	_divisao = m
	_divisao.visible = false
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	var cab := HBoxContainer.new()
	cab.custom_minimum_size.y = FAIXA
	var t: Label = TemaAfterkin.titulo("Dividir pilha")
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(t)
	v.add_child(cab)
	_div_rotulo = TemaAfterkin.rotulo("", TemaAfterkin.FONTE)
	_div_slider = HSlider.new()
	_div_slider.custom_minimum_size = Vector2(320, 24)
	_div_slider.step = 1
	_div_slider.value_changed.connect(_ao_mudar_divisao)
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_END
	hb.add_theme_constant_override("separation", 8)
	for par in [["Dividir", _confirmar_divisao], ["Cancelar", _cancelar_divisao]]:
		var bt := Button.new()
		bt.text = str(par[0])
		bt.focus_mode = Control.FOCUS_NONE
		bt.custom_minimum_size = Vector2(110, 34)
		bt.pressed.connect(par[1] as Callable)
		hb.add_child(bt)
	v.add_child(_div_rotulo)
	v.add_child(_div_slider)
	v.add_child(hb)
	_divisao.add_child(v)
	raiz.add_child(_divisao)


func _ao_mudar_divisao(_x: float) -> void:
	_rotulo_divisao()


func _cancelar_divisao() -> void:
	_divisao.visible = false


## Número com vírgula (pt-BR).
static func _num(v: float, casas: int = 1) -> String:
	return (("%." + str(casas) + "f") % v).replace(".", ",")


func _trocar_aba(n: int) -> void:
	aba = n
	for k in _abas.size():
		_abas[k].button_pressed = k == n
		_abas[k].modulate = Color.WHITE if k == n else Color(1, 1, 1, 0.6)
		_paginas[k].visible = k == n
	_esconder_dica()
	_sujo = true


# =====================================================================
# atualização (só quando algo muda; 4×/s enquanto aberta, pelo mundo)
# =====================================================================

func _atualizar() -> void:
	_sujo = false
	var d: PersonagemDados = _dados()
	if d == null or not visible:
		return
	var inv: Inventario = d.inventario
	var kg: float = inv.peso_total()
	var cap: float = inv.capacidade_kg()
	var sob: float = inv.sobrecarga()
	_peso.text = "%s / %s kg" % [_num(kg), _num(cap, 0)] + ("  SOBRECARGA %d%%" % roundi(sob * 100.0) if sob > 0.0 else "")
	_peso.add_theme_color_override("font_color", TemaAfterkin.ALERTA.lightened(0.25) if sob > 0.0 else TemaAfterkin.TEXTO)
	_peso_barra.definir(kg / cap, sob > 0.0)
	var usados: int = inv.slots.filter(func(s: Variant) -> bool: return s != null).size()
	_ocupados.text = "%d / %d" % [usados, inv.tamanho]
	var mc: Dictionary = inv.acessorios.get("costas", {})
	_sep_mochila.text = "Sem mochila equipada" if mc.is_empty() else "Mochila: %s" % Itens.nome(str(mc["id"]))
	for i in Inventario.SLOTS_MAX:
		var s: SlotItem = _slots_mochila[i]
		if i >= inv.tamanho:
			s.definir_glifo("cadeado")
			s.mostrar("", 0, "bloqueado")
			s.tooltip_text = "Bloqueado: vista uma mochila maior para liberar"
			continue
		s.definir_glifo("")
		s.tooltip_text = ""
		var x: Variant = inv.slots[i]
		s.mostrar("" if x == null else str(x["id"]), 0 if x == null else int(x["quantidade"]),
			"equipado" if x != null and inv.equipado == i else "", _condicao(x))
	for e in _slots_encaixe:
		var s2: SlotItem = _slots_encaixe[e]
		var vazio: bool = true
		if e == "mao":
			vazio = inv.id_equipado() == ""
			s2.mostrar(inv.id_equipado(), 1, "equipado" if not vazio else "",
				_condicao(null if inv.equipado < 0 else inv.slots[inv.equipado]))
		elif Inventario.ENCAIXES.has(e):
			var peca: Dictionary = inv.acessorios[e]
			vazio = peca.is_empty()
			s2.mostrar("" if vazio else str(peca["id"]), 1, "", _condicao(peca))
		else:
			s2.mostrar("", 0, "futuro")
		s2.tooltip_text = s2.rotulo_vazio if vazio else ""       # ocupado: a dica do item mostra tudo
	for n in Atalhos.QUANTIDADE:
		var st: Dictionary = d.atalhos.estado(n, inv)
		_slots_atalho[n].mostrar(str(st.get("id", "")), int(st.get("qtd", 0)),
			"" if st.is_empty() else ("indisponivel" if not bool(st["disponivel"]) else ("equipado" if bool(st["equipado"]) else "")))
	_atualizar_armazem()
	_marcar_selecao()
	if _dica.visible and not _preencher_dica(_tip_origem):
		_esconder_dica()
	if aba == 1:
		_atualizar_fabricacao(d)


## Condição 0..1 de uma instância (carga do acendedor ou durabilidade), ou -1 se o item não tem.
func _condicao(x: Variant) -> float:
	if x == null or (x as Dictionary).is_empty():
		return -1.0
	var id: String = str(x["id"])
	var ac: Dictionary = Fogo.acendedor(id)
	if not ac.is_empty():
		return float(Fogo.recurso(x)) / maxf(1.0, float(ac["maximo"]))
	var dmax: int = int(Itens.dados(id).get("durabilidade_max", 0))
	if dmax > 0:
		return float((x as Dictionary).get("durabilidade", dmax)) / float(dmax)
	return -1.0


## O slot do item fixado (clique) fica com o traço de seleção.
func _marcar_selecao() -> void:
	for lista in [_slots_mochila, _slots_conteiner, _slots_atalho, _slots_chao, _slots_encaixe.values()]:
		for s in lista:
			(s as SlotItem).selecionado = _foco_fixo and (s as SlotItem).origem == _foco


# --- armazenamento externo: chão + contêineres ao alcance ---

func _inv_armazem(no: Node) -> Inventario:
	if no == null or not is_instance_valid(no):
		return null
	if no.has_method("inventario_mochila"):
		return no.call("inventario_mochila")
	return no.get("inventario")


## Baú/contêiner do mundo (não uma mochila no chão). Pelo método, não pela classe Conteiner3D: citar classes do
## mundo daqui fazia o Godot vazar scripts ao sair (mesmo caso do HudJogo).
static func _eh_bau(no: Node) -> bool:
	return no != null and not no.has_method("inventario_mochila")


func _nome_armazem(no: Node) -> String:
	if no == null:
		return "Chão"
	return str(no.get("nome")) if _eh_bau(no) else "%s (no chão)" % Itens.nome(str(no.call("id")))


## Confere o que está ao alcance (4×/s): refaz a coluna de ícones quando muda e volta ao chão se o escolhido sumiu.
func _atualizar_armazens() -> void:
	var lista: Array = Interacoes.armazens_perto(_corpo(), RAIO_CHAO_M)
	if conteiner != null and not lista.has(conteiner):
		_avisar("Você se afastou de %s." % _nome_armazem(conteiner).to_lower() if is_instance_valid(conteiner) else "O armazenamento não está mais aqui.")
		conteiner = null
		_sujo = true
	if lista == _armazens:
		return
	_armazens = lista
	for b in _botoes_armazem:
		b.queue_free()
	_botoes_armazem.clear()
	for no in lista:
		var b2: Button = _botao_armazem("bau" if _eh_bau(no) else "mochila", _nome_armazem(no))
		b2.pressed.connect(selecionar_armazem.bind(no))
		_area_no_botao(b2, {"tipo": "armazem", "no": no})
		_botoes_armazem.append(b2)
		_coluna.add_child(b2)


## Escolhe o que aparece à direita: null = chão; senão, um armazenamento ao alcance.
func selecionar_armazem(no: Node3D) -> void:
	if no != null and not Interacoes.armazens_perto(_corpo(), RAIO_CHAO_M).has(no):
		_avisar("Longe demais.")
		no = null
	conteiner = no
	_sujo = true
	_atualizar()


func _atualizar_armazem() -> void:
	if conteiner != null and not _armazens.has(conteiner):
		_atualizar_armazens()
	_botao_chao.button_pressed = conteiner == null
	for k in _botoes_armazem.size():
		_botoes_armazem[k].button_pressed = k < _armazens.size() and _armazens[k] == conteiner
	_titulo_armazem.text = _nome_armazem(conteiner).to_upper()
	_icone_armazem.tipo = "chao" if conteiner == null else ("bau" if _eh_bau(conteiner) else "mochila")
	_vista_chao.visible = conteiner == null
	_vista_conteiner.visible = conteiner != null
	_chao_nos = Interacoes.itens_perto(_corpo(), RAIO_CHAO_M).slice(0, MAX_CHAO)
	if conteiner == null:
		_info_armazem.text = "até %s m" % _num(RAIO_CHAO_M)
		_chao_vazio.text = "Nada por perto. Solte aqui para largar." if _chao_nos.is_empty() else "Solte aqui para largar."
		for k in MAX_CHAO:
			var s: SlotItem = _slots_chao[k]
			if k < _chao_nos.size():
				var no: Node = _chao_nos[k]
				s.mostrar(str(no.call("id")), int(no.call("quantidade")), "", _condicao(no.get("item")))
			else:
				s.mostrar("", 0)
		return
	var inv_c: Inventario = _inv_armazem(conteiner)
	var n: int = inv_c.tamanho if inv_c != null else 0
	_info_armazem.text = "%d / %d" % [inv_c.slots.filter(func(s: Variant) -> bool: return s != null).size(), n] if inv_c != null else ""
	while _slots_conteiner.size() < n:
		var s2: SlotItem = SlotItem.novo(LADO_ARMAZEM, {"tipo": "inv", "dono": "conteiner", "i": _slots_conteiner.size()}, self)
		_slots_conteiner.append(s2)
		_grade_conteiner.add_child(s2)
	for i in _slots_conteiner.size():
		var s3: SlotItem = _slots_conteiner[i]
		s3.visible = i < n
		if i < n:
			var x: Variant = inv_c.slots[i]
			s3.mostrar("" if x == null else str(x["id"]), 0 if x == null else int(x["quantidade"]), "", _condicao(x))


# =====================================================================
# dica flutuante (1 s parado no item; some ao sair, ao clicar, no arraste e com o menu)
# =====================================================================

## Mouse entrou num slot (fixar = false) ou clicou nele (fixar = true: seleciona e esconde a dica até sair e voltar).
func focar(origem: Dictionary, fixar: bool = false, slot: Control = null) -> void:
	if fixar:
		_foco = origem
		_foco_fixo = not _item_de(origem).is_empty()
		_tip_origem = origem
		_tip_bloq = true
		_esconder_dica()
		_marcar_selecao()
		return
	_tip_origem = origem
	_tip_slot = slot
	_tip_t = 0.0
	_tip_bloq = false
	_esconder_dica()


## Mouse saiu do slot: a dica some na hora e o "clicou" é esquecido.
func desfocar(origem: Dictionary) -> void:
	if _tip_origem == origem:
		_tip_origem = {}
		_tip_slot = null
		_tip_bloq = false
		_esconder_dica()


func _esconder_dica() -> void:
	if _dica != null:
		_dica.visible = false
	_tip_t = 0.0


func dica_visivel() -> bool:
	return _dica.visible


## Ao lado do slot (sem cobrir o item); vira para a esquerda/para cima se passaria da tela.
func _posicionar_dica() -> void:
	_dica.reset_size()
	var tam: Vector2 = _dica.size
	var inv_t: Transform2D = raiz.get_global_transform().affine_inverse()
	var r: Rect2
	if _tip_slot != null and is_instance_valid(_tip_slot):
		var g: Rect2 = _tip_slot.get_global_rect()
		r = Rect2(inv_t * g.position, (inv_t * g.end) - (inv_t * g.position))
	else:
		r = Rect2(raiz.get_local_mouse_position(), Vector2.ONE)
	var lim: Vector2 = raiz.size
	var p := Vector2(r.end.x + 8.0, r.position.y)
	if p.x + tam.x > lim.x - 8.0:
		p.x = r.position.x - tam.x - 8.0
	p.y = clampf(p.y, 8.0, maxf(8.0, lim.y - tam.y - 8.0))
	p.x = clampf(p.x, 8.0, maxf(8.0, lim.x - tam.x - 8.0))
	_dica.position = p


## Tipo do item, só para exibir (vem das marcas dos dados: mochila, ferramenta, acessório, uso).
static func _tipo_item(id: String) -> String:
	if Inventario.eh_mochila(id):
		return "Mochila"
	if Itens.eh_ferramenta(id):
		return "Ferramenta"
	if Itens.encaixe(id) != "":
		return "Vestível (%s)" % str(Inventario.NOMES_ENCAIXE.get(Itens.encaixe(id), Itens.encaixe(id))).to_lower()
	if Itens.tem_uso(id):
		return "Consumível"
	return "Material"


## Preenche a dica com o item da origem. false = não há item.
func _preencher_dica(origem: Dictionary) -> bool:
	var x: Dictionary = _item_de(origem)
	if x.is_empty():
		return false
	var id: String = str(x["id"])
	var q: int = int(x.get("quantidade", 1))
	var p: float = Itens.peso(id)
	_dica_icone.texture = Itens.icone(id)
	_dica_sigla.text = "" if _dica_icone.texture != null else Itens.nome(id).left(3).to_upper()
	_dica_nome.text = Itens.nome(id)
	var partes: Array = [_tipo_item(id)]
	var tipo: String = str(origem.get("tipo", ""))
	match tipo:
		"inv":
			if str(origem.get("dono", "")) == "mochila":
				partes.append("bolso" if int(origem["i"]) < Inventario.SLOTS_BASE else "mochila")
				if _inv().equipado == int(origem["i"]):
					partes.append("na mão")
			else:
				partes.append(_nome_armazem(conteiner))
		"encaixe":
			partes.append("na mão" if str(origem["enc"]) == "mao" else "vestido")
		"chao":
			partes.append("no chão")
		"atalho":
			partes.append("atalho %d" % (int(origem["n"]) + 1))
	_dica_tipo.text = "  ·  ".join(partes)
	var vals: Array = [str(q), _num(p, 2) + " kg", _num(Inventario.peso_instancia(x), 2) + " kg", "", ""]
	var ac: Dictionary = Fogo.acendedor(id)
	if not ac.is_empty():
		vals[3] = "%d / %d %s" % [Fogo.recurso(x), int(ac["maximo"]), str(ac["nome_recurso"])]
	var dmax: int = int(Itens.dados(id).get("durabilidade_max", 0))
	if dmax > 0:
		vals[3] = "%d / %d" % [int(x.get("durabilidade", dmax)), dmax]
	var m: Dictionary = Inventario.mochila(id)
	if not m.is_empty():
		vals[4] = "%d espaços · %s kg" % [int(m["slots"]), _num(float(m["kg"]), 0)]
	for k in vals.size():
		_dica_vals[k].text = str(vals[k])
		_dica_vals[k].visible = str(vals[k]) != ""
		_dica_chaves[k].visible = str(vals[k]) != ""
	_dica_desc.text = str(Itens.dados(id).get("desc", ""))
	var t: String = ""
	if Inventario.mochila_cheia(x):
		var n_dentro: int = (x["conteudo"] as Array).filter(func(y: Variant) -> bool: return y != null).size()
		t = "[color=#%s]Fechada, com %d %s dentro. Vista para usar.[/color]" % [TemaAfterkin.DESTAQUE.lightened(0.4).to_html(false),
			n_dentro, "item" if n_dentro == 1 else "itens"]
	if tipo == "inv" and str(origem.get("dono", "")) == "mochila" and Itens.tem_uso(id):
		var av: Dictionary = Interacoes.avaliar_item(_corpo(), int(origem["i"]))
		t = "[color=#%s]Ao usar:[/color] %s" % [TemaAfterkin.TEXTO_FRACO.to_html(false), str(av["efeito"])]
		if not bool(av["pode"]):
			t += "\n[color=#%s]Agora não: %s[/color]" % [TemaAfterkin.ALERTA.lightened(0.3).to_html(false), str(av["motivo"])]
	_dica_efeito.text = t
	_dica_efeito.visible = t != ""
	return true


## A instância que um slot mostra ({} = vazio).
func _item_de(origem: Dictionary) -> Dictionary:
	var d: PersonagemDados = _dados()
	if d == null or origem.is_empty():
		return {}
	match str(origem.get("tipo", "")):
		"inv":
			var inv: Inventario = _inv_de(origem)
			if inv == null or int(origem["i"]) >= inv.tamanho:
				return {}
			var x: Variant = inv.slots[int(origem["i"])]
			return {} if x == null else x
		"encaixe":
			var e: String = str(origem["enc"])
			if e == "mao":
				return {} if d.inventario.equipado < 0 else d.inventario.slots[d.inventario.equipado]
			return d.inventario.acessorios.get(e, {}) as Dictionary
		"chao":
			var k: int = int(origem["k"])
			return {} if k >= _chao_nos.size() or not is_instance_valid(_chao_nos[k]) else _chao_nos[k].get("item")
		"atalho":
			var st: Dictionary = d.atalhos.estado(int(origem["n"]), d.inventario)
			return {} if st.is_empty() or not bool(st["disponivel"]) else d.inventario.slots[int(st["slot"])]
	return {}


func _inv_de(origem: Dictionary) -> Inventario:
	if str(origem.get("dono", "")) == "conteiner":
		return _inv_armazem(conteiner)
	return _inv()


func _encaixe_ativo(e: String) -> bool:
	return e == "mao" or Inventario.ENCAIXES.has(e)


# =====================================================================
# arrastar e soltar (contrato do SlotItem)
# =====================================================================

func pode_arrastar(origem: Dictionary) -> bool:
	return not _item_de(origem).is_empty() or (str(origem.get("tipo", "")) == "atalho" and not _dados().atalhos.vinculos[int(origem["n"])].is_empty())


## Shift ao começar o arraste: só 1 unidade (pilha de mais de uma, na mochila, no contêiner ou no chão).
## Devolve a quantidade capturada no início (0 = a pilha inteira). 'shift' -1 = lê o teclado.
func qtd_do_arraste(origem: Dictionary, shift: int = -1) -> int:
	var com_shift: bool = Input.is_key_pressed(KEY_SHIFT) if shift < 0 else shift == 1
	var x: Dictionary = _item_de(origem)
	if not com_shift or x.is_empty() or not str(origem.get("tipo", "")) in ["inv", "chao"]:
		return 0
	return 1 if int(x["quantidade"]) > 1 else 0


## A parte da instância 'x' que vai no arraste: 'qtd' unidades (cópia) ou ela inteira.
static func _parte(x: Dictionary, qtd: int) -> Dictionary:
	if x.is_empty() or qtd <= 0 or qtd >= int(x["quantidade"]):
		return x
	var p: Dictionary = x.duplicate(true)
	p["quantidade"] = qtd
	return p


func _no_chao(de: Dictionary) -> Node:
	var k: int = int(de.get("k", -1))
	return _chao_nos[k] if k >= 0 and k < _chao_nos.size() and is_instance_valid(_chao_nos[k]) else null


## O que sai da origem, como ficaria no destino (o encaixe das costas leva o conteúdo junto).
func _peca_de(de: Dictionary, qtd: int) -> Dictionary:
	if str(de.get("tipo", "")) == "encaixe":
		return _inv().peca_do_encaixe(str(de["enc"]))
	return _parte(_item_de(de), qtd)


func pode_soltar(de: Dictionary, para: Dictionary, qtd: int = 0) -> bool:
	var td: String = str(de.get("tipo", ""))
	var tp: String = str(para.get("tipo", ""))
	var x: Dictionary = _item_de(de)
	match tp:
		"inv":
			var dest: Inventario = _inv_de(para)
			var j: int = int(para["i"])
			if dest == null or j >= dest.tamanho:
				return false
			if td == "inv":
				var orig: Inventario = _inv_de(de)
				if orig == null or not dest.aceita(j, x):
					return false
				if _parte(x, qtd) != x:                  # Shift: a unidade vai para um slot vazio ou pilha igual
					return (orig != dest or j != int(de["i"])) and dest.cabe_inteiro(_parte(x, qtd), j)
				return orig != dest or dest.slots[j] == null or orig.aceita(int(de["i"]), dest.slots[j])
			if td == "atalho":
				return true
			if td == "encaixe":                      # para a mochila: a regra de sempre; para fora: só se couber inteira
				return dest == _inv() or dest.cabe_inteiro(_peca_de(de, 0), j)
			if td == "chao":
				var no: Node = _no_chao(de)
				if no == null or x.is_empty() or _inv_armazem(no) == dest:
					return false
				return dest == _inv() or dest.cabe_inteiro(_parte(_parte(x, qtd), 1), j)
			return false
		"encaixe":
			var e: String = str(para["enc"])
			if x.is_empty():
				return false
			if td == "chao" or (td == "inv" and str(de.get("dono", "")) == "conteiner"):
				return _veste_de_fora(e) and Itens.encaixe(str(x["id"])) == e
			if td != "inv" or str(de.get("dono", "")) != "mochila":
				return false
			return (e == "mao" and Itens.eh_ferramenta(str(x["id"]))) or (Inventario.ENCAIXES.has(e) and Itens.encaixe(str(x["id"])) == e)
		"atalho":
			return (td == "inv" and str(de.get("dono", "")) == "mochila" and not x.is_empty() and Atalhos.aceita(str(x["id"]))) or td == "atalho"
		"chao_area", "chao", "fora":
			return not x.is_empty() and (td == "inv" or td == "encaixe")
		"armazem":
			var no2: Node = para.get("no")
			if no2 == null or not is_instance_valid(no2) or not _armazens.has(no2) or x.is_empty() or td == "atalho":
				return false
			var dest2: Inventario = _inv_armazem(no2)
			if dest2 == null or (td == "inv" and _inv_de(de) == dest2) or (td == "chao" and _no_chao(de) == no2):
				return false
			return dest2.cabe_inteiro(_peca_de(de, qtd), -1)
	return false


## 'qtd' > 0: só essa quantidade (Shift + arrastar); o resto da pilha fica na origem.
func soltar(de: Dictionary, para: Dictionary, qtd: int = 0) -> void:
	var d: PersonagemDados = _dados()
	if d == null or not pode_soltar(de, para, qtd):
		return
	var td: String = str(de["tipo"])
	var tp: String = str(para["tipo"])
	if tp == "inv":
		var dest: Inventario = _inv_de(para)
		var j: int = int(para["i"])
		if td == "inv":
			var orig: Inventario = _inv_de(de)
			var A: Dictionary = _item_de(de)
			var B: Variant = dest.slots[j]
			if _parte(A, qtd) != A:
				if orig == dest:
					var y: Dictionary = orig.retirar(int(de["i"]), qtd)
					orig.colocar(j, str(y["id"]), int(y["quantidade"]), y["extra"] as Dictionary)
				else:
					orig.transferir(int(de["i"]), dest, qtd, j)
			elif orig == dest:
				orig.mover(int(de["i"]), j)
			elif B != null and (str(B["id"]) != str(A["id"]) or Itens.individual(str(A["id"])) or Itens.extras(B) != Itens.extras(A)):
				if not orig.trocar_com(int(de["i"]), dest, j):
					_avisar("Não dá para trocar esses itens de lugar.")
			elif orig.transferir(int(de["i"]), dest, 0, j) == 0:
				_avisar("Não cabe.")
		elif td == "encaixe":
			if dest == _inv():
				_tirar(str(de["enc"]), j)
			elif not d.inventario.tirar_para(str(de["enc"]), dest, j):
				_avisar("Não cabe aí.")
		elif td == "atalho":
			d.atalhos.remover(int(de["n"]))
		elif td == "chao":
			if dest == _inv():
				_pegar(int(de["k"]), j, qtd)
			elif int(_no_chao(de).call("guardar_em", dest, j, qtd)) <= 0:
				_avisar("Não cabe.")
	elif tp == "encaixe" and (td == "chao" or str(de.get("dono", "")) == "conteiner"):
		_vestir_de_fora(de)
	elif tp == "encaixe":
		var i: int = int(de["i"])
		if str(para["enc"]) == "mao":
			if d.inventario.equipado != i:
				d.inventario.alternar_equipado(i)
		elif not d.inventario.vestir(i, d.raca, d.forma):
			_avisar("Não serve neste corpo.")
	elif tp == "atalho":
		if td == "atalho":
			d.atalhos.trocar(int(de["n"]), int(para["n"]))
		else:
			_vincular(int(para["n"]), int(de["i"]))     # vincular não move nada, mesmo com Shift
	elif tp in ["chao_area", "chao", "fora"]:
		if td == "encaixe":
			_largar_encaixe(str(de["enc"]))
		else:
			_largar(de, qtd)
	elif tp == "armazem":
		_guardar_no_armazem(de, para["no"], qtd)
	_sujo = true


## Soltar sobre o ícone de um armazenamento: vai para o primeiro lugar compatível dele (pilha igual ou vazio).
## pode_soltar já conferiu que a quantidade inteira cabe: sem isso, nada sai da origem.
func _guardar_no_armazem(de: Dictionary, no: Node, qtd: int) -> void:
	var dest: Inventario = _inv_armazem(no)
	match str(de["tipo"]):
		"inv":
			_inv_de(de).transferir(int(de["i"]), dest, qtd, -1)
		"encaixe":
			_inv().tirar_para(str(de["enc"]), dest, -1)
		"chao":
			_no_chao(de).call("guardar_em", dest, -1, qtd)


## Desequipar direto para o chão (arrastar o encaixe para o chão ou para fora da janela). Sem onde largar, nada sai.
func _largar_encaixe(enc: String) -> void:
	if enc == "costas":
		_largar_mochila()
		return
	if not Interacoes.largar.is_valid():
		_avisar("Não há onde largar aqui.")
		return
	if enc == "mao":
		Interacoes.largar_do_slot(_corpo(), _inv().equipado, 0)
		return
	var p: Dictionary = _inv().retirar_encaixe(enc)
	if not p.is_empty():
		Interacoes.largar_item(_corpo(), str(p["id"]), 1, Itens.extras(p))


## Destino do arraste sob o mouse (chamado pelo SlotItem/AreaSoltar): destaca válido ou inválido; um por vez.
func marcar_alvo(c: Control, ok: bool) -> void:
	if _alvo != c and is_instance_valid(_alvo):
		_alvo.call("destacar", 0)
	_alvo = c
	c.call("destacar", 1 if ok else 2)


# =====================================================================
# ações (todas pelo core / ponte)
# =====================================================================

## Aviso temporário de erro/impedimento ("" esconde). Confirmações não passam por aqui.
func _avisar(t: String) -> void:
	_aviso.text = t
	_aviso_t = TEMPO_AVISO if t != "" else 0.0
	_aviso_painel.visible = t != "" and visible
	if _aviso_painel.visible:
		_aviso_painel.reset_size()
		_posicionar_aviso()
		_aviso_painel.move_to_front()


## Centrado sobre a borda de baixo da janela, por dentro (não ocupa espaço fixo).
func _posicionar_aviso() -> void:
	var r: Rect2 = Rect2(_janela.position, _janela.size)
	var t: Vector2 = _aviso_painel.get_combined_minimum_size()
	_aviso_painel.size = t
	_aviso_painel.position = Vector2(r.position.x + (r.size.x - t.x) * 0.5, r.end.y - t.y - 12.0)


func _vincular(n: int, i: int) -> void:
	var m: String = _dados().atalhos.vincular(n, _inv(), i)
	if m != "":                                 # deu certo: o slot da HUD já mostra; só o impedimento vira aviso
		_avisar(m)
	_sujo = true


## 'j' (arrastou para um slot): o item fica nesse slot, se couber ali.
func _tirar(enc: String, j: int = -1) -> void:
	var inv: Inventario = _inv()
	if enc == "mao":
		if inv.equipado >= 0:
			if j >= 0 and j != inv.equipado:
				inv.mover(inv.equipado, j)
			inv.alternar_equipado(inv.equipado)
	elif enc == "costas":
		if not inv.tirar("costas", j):
			_avisar("Sem espaço nos bolsos para a mochila. Arraste-a para o chão para largar.")
	elif not inv.tirar(enc, j):
		_avisar("Sem espaço na mochila para tirar.")


func _largar_mochila() -> void:
	if not Interacoes.largar_mochila_vestida(_corpo()):
		_avisar("Não há onde largar aqui.")


func _pegar(k: int, j: int = -1, qtd: int = 0) -> void:
	if k < _chao_nos.size() and is_instance_valid(_chao_nos[k]):
		_chao_nos[k].call("pegar", _dados(), j, qtd)


## Encaixes que já aceitam peça vinda de fora (chão ou contêiner). Hoje só as costas (mochila); as roupas entram
## aqui quando existirem, usando o mesmo Inventario.vestir_de_fora.
static func _veste_de_fora(enc: String) -> bool:
	return enc == "costas"


## Veste direto do chão ou de um contêiner ao alcance, sem passar por um espaço da mochila. A que estava vestida
## vai para onde a nova estava (chão; contêiner, se vazia) ou, cheia e vinda de contêiner, para um espaço livre do
## corpo. Sem destino seguro, nada muda.
func _vestir_de_fora(de: Dictionary) -> void:
	var d: PersonagemDados = _dados()
	var inv: Inventario = d.inventario
	if str(de["tipo"]) == "chao":
		var no: Node = _chao_nos[int(de["k"])] if int(de["k"]) < _chao_nos.size() else null
		if no == null or not is_instance_valid(no):
			return
		var r: Dictionary = inv.vestir_de_fora(no.get("item"), d.raca, d.forma, Interacoes.largar.is_valid())
		if not bool(r["ok"]):
			_avisar("Sem espaço nos bolsos para a mochila que você usa.")
			return
		if no == conteiner:
			conteiner = null
		no.call("retirar_tudo")
		var antiga: Dictionary = r["antiga"]
		if not antiga.is_empty():
			Interacoes.largar_item(_corpo(), str(antiga["id"]), 1, Itens.extras(antiga))
	else:
		var inv_c: Inventario = _inv_de(de)
		var i: int = int(de["i"])
		var cheia: bool = false
		for k in range(Inventario.SLOTS_BASE, inv.tamanho):
			cheia = cheia or inv.slots[k] != null
		var vestida: bool = not (inv.acessorios.get("costas", {}) as Dictionary).is_empty()
		var r2: Dictionary = inv.vestir_de_fora(inv_c.slots[i], d.raca, d.forma, vestida and not cheia)
		if not bool(r2["ok"]):
			_avisar("Sem espaço nos bolsos para a mochila que você usa (ela tem coisas dentro).")
			return
		var antiga2: Dictionary = r2["antiga"]
		inv_c.slots[i] = null if antiga2.is_empty() else antiga2
		inv_c.mudou.emit()
	_sujo = true


## Botão do cabeçalho da mochila (só pelo clique).
func organizar() -> void:
	_inv().organizar()
	_sujo = true


## Largar 'qtd' (0 = tudo) da origem: da mochila pela ponte (Interacoes.largar_do_slot); do contêiner, retira e larga.
func _largar(de: Dictionary, qtd: int) -> void:
	if str(de.get("dono", "")) == "conteiner":
		var inv_c: Inventario = _inv_de(de)
		if inv_c != null and inv_c.slots[int(de["i"])] != null and Interacoes.largar.is_valid():
			var x: Dictionary = inv_c.retirar(int(de["i"]), qtd)
			Interacoes.largar_item(_corpo(), str(x["id"]), int(x["quantidade"]), x["extra"] as Dictionary)
	elif not Interacoes.largar_do_slot(_corpo(), int(de["i"]), qtd):
		_avisar("Não há onde largar aqui.")


func usar(i: int) -> void:
	var r: Dictionary = Interacoes.usar_item(_corpo(), i)
	if not bool(r.get("ok", false)):             # só o impedimento; o efeito já aparece nas barras
		_avisar(str(r["msg"]))
	_sujo = true


## Duplo clique: o que o item faz pela mochila (usar, equipar, vestir); no chão, pegar; no encaixe, tirar.
func acionar(origem: Dictionary) -> void:
	var x: Dictionary = _item_de(origem)
	match str(origem.get("tipo", "")):
		"inv":
			if x.is_empty():
				return
			if str(origem.get("dono", "")) == "conteiner":
				if _inv_de(origem).transferir(int(origem["i"]), _inv()) == 0:
					_avisar("Não cabe.")
				return
			var id: String = str(x["id"])
			var i: int = int(origem["i"])
			if Itens.eh_ferramenta(id):
				_inv().alternar_equipado(i)
			elif Itens.encaixe(id) != "":
				soltar(origem, {"tipo": "encaixe", "enc": Itens.encaixe(id)})
			elif Itens.tem_uso(id):
				usar(i)
		"chao":
			_pegar(int(origem["k"]))
		"encaixe":
			_tirar(str(origem["enc"]))
		"atalho":
			Interacoes.usar_atalho(_corpo(), int(origem["n"]))
	_sujo = true


## Menu do botão direito: o nome do item no topo e só as ações possíveis para aquele item ali.
func menu(origem: Dictionary, pos: Vector2) -> void:
	var ops: Array = acoes(origem)
	if ops.is_empty():
		return
	_esconder_dica()
	_menu.clear()
	_menu_acoes.clear()
	var x: Dictionary = _item_de(origem)
	var cab: String = Itens.nome(str(x["id"])) if not x.is_empty() else ""
	if cab == "" and str(origem.get("tipo", "")) == "atalho":
		cab = "Atalho %d" % (int(origem["n"]) + 1)
	if cab != "":
		_menu.add_separator(cab.to_upper())
	for o in ops:
		_menu.add_item(str(o[0]), _menu_acoes.size())
		if o.size() > 2 and not bool(o[2]):
			_menu.set_item_disabled(_menu.item_count - 1, true)
		_menu_acoes.append(o[1] as Callable)
	_menu.reset_size()
	_menu.position = Vector2i(pos)
	_menu.popup()


## [texto, Callable, habilitado?] para a origem. Público para os testes.
func acoes(origem: Dictionary) -> Array:
	var d: PersonagemDados = _dados()
	var x: Dictionary = _item_de(origem)
	var ops: Array = []
	var tipo: String = str(origem.get("tipo", ""))
	if tipo == "atalho":
		if not d.atalhos.vinculos[int(origem["n"])].is_empty():
			ops.append(["Remover do atalho %d" % (int(origem["n"]) + 1), d.atalhos.remover.bind(int(origem["n"]))])
		return ops
	if x.is_empty():
		return ops
	var id: String = str(x["id"])
	var q: int = int(x.get("quantidade", 1))
	match tipo:
		"inv":
			var i: int = int(origem["i"])
			if str(origem.get("dono", "")) == "conteiner":
				var inv_c: Inventario = _inv_de(origem)
				ops.append(["Pegar 1", func() -> void: inv_c.transferir(i, _inv(), 1)])
				if q > 1:
					ops.append(["Pegar tudo", func() -> void: inv_c.transferir(i, _inv(), 0)])
				if q > 1:
					ops.append(["Dividir…", func() -> void: _abrir_divisao(origem)])
				if Inventario.eh_mochila(id):
					ops.append(["Vestir (costas)", _vestir_de_fora.bind(origem)])
				ops.append(["Largar no chão", func() -> void: _largar(origem, 0)])
				return ops
			if Itens.tem_uso(id):
				var av: Dictionary = Interacoes.avaliar_item(_corpo(), i)
				ops.append(["Usar" if bool(av["pode"]) else "Usar (%s)" % str(av["motivo"]), usar.bind(i), bool(av["pode"])])
			if Itens.eh_ferramenta(id):
				ops.append(["Desequipar" if d.inventario.equipado == i else "Equipar na mão", func() -> void: d.inventario.alternar_equipado(i)])
			if Itens.encaixe(id) != "":
				ops.append(["Vestir (%s)" % str(Inventario.NOMES_ENCAIXE.get(Itens.encaixe(id), Itens.encaixe(id))).to_lower(), func() -> void:
					soltar(origem, {"tipo": "encaixe", "enc": Itens.encaixe(id)})])
			var inv_dest: Inventario = _inv_armazem(conteiner)
			if inv_dest != null and not Inventario.mochila_cheia(x):
				var nome_c: String = _nome_armazem(conteiner).to_lower()
				ops.append(["Guardar 1 em %s" % nome_c if q > 1 else "Guardar em %s" % nome_c, func() -> void:
					if d.inventario.transferir(i, inv_dest, 1) == 0:
						_avisar("Não cabe.")])
				if q > 1:
					ops.append(["Guardar tudo em %s" % nome_c, func() -> void:
						if d.inventario.transferir(i, inv_dest, 0) == 0:
							_avisar("Não cabe.")])
			if q > 1:
				ops.append(["Dividir…", func() -> void: _abrir_divisao(origem)])
			if Atalhos.aceita(id):
				var livre: int = d.atalhos.vinculos.find({})
				ops.append(["Pôr no atalho %d" % (livre + 1) if livre >= 0 else "Atalhos cheios (arraste para trocar)", func() -> void: _vincular(livre, i), livre >= 0])
			ops.append(["Largar 1" if q > 1 else "Largar", func() -> void: _largar(origem, 1)])
			if q > 1:
				ops.append(["Largar tudo", func() -> void: _largar(origem, 0)])
		"encaixe":
			var enc: String = str(origem["enc"])
			if enc == "costas":
				ops.append(["Tirar (guardar nos bolsos)", func() -> void: _tirar(enc)])
				ops.append(["Largar no chão (com o que tem dentro)", _largar_mochila])
			else:
				ops.append(["Desequipar" if enc == "mao" else "Tirar", func() -> void: _tirar(enc)])
		"chao":
			var no: Node = _chao_nos[int(origem["k"])]
			ops.append(["Pegar", func() -> void: _pegar(int(origem["k"]))])
			if Inventario.eh_mochila(id):
				ops.append(["Vestir (costas)", _vestir_de_fora.bind(origem)])
			if no.call("inventario_mochila") != null:
				ops.append(["Abrir", selecionar_armazem.bind(no)])
	return ops


func _abrir_divisao(origem: Dictionary) -> void:
	var x: Dictionary = _item_de(origem)
	if x.is_empty() or int(x["quantidade"]) < 2:
		return
	_div_origem = origem
	_div_slider.min_value = 1
	_div_slider.max_value = int(x["quantidade"]) - 1
	_div_slider.value = int(x["quantidade"]) / 2
	_rotulo_divisao()
	_divisao.visible = true
	_divisao.reset_size()
	_divisao.position = (raiz.size - _divisao.size) * 0.5


func _rotulo_divisao() -> void:
	var x: Dictionary = _item_de(_div_origem)
	if not x.is_empty():
		_div_rotulo.text = "Dividir %s: separar %d de %d" % [Itens.nome(str(x["id"])), int(_div_slider.value), int(x["quantidade"])]


func _confirmar_divisao() -> void:
	_divisao.visible = false
	var inv: Inventario = _inv_de(_div_origem)
	if inv != null and inv.dividir(int(_div_origem["i"]), int(_div_slider.value)) < 0:
		_avisar("Sem espaço vazio para dividir.")


# =====================================================================
# fabricação (Inventario.analisar_receita / fabricar)
# =====================================================================

func _atualizar_fabricacao(d: PersonagemDados) -> void:
	var busca: String = _busca.text.strip_edges().to_lower()
	for bc in _botoes_cat:
		bc.button_pressed = str(bc.get_meta("categoria")) == _categoria
	var primeiro: String = ""
	for r in Itens.receitas()["receitas"]:
		var id: String = str(r["id"])
		var br: Button = _botoes_receita[id]
		var visivel: bool = (_categoria == "" or str(r.get("categoria", "")) == _categoria) \
			and (busca == "" or Itens.nome(id).to_lower().contains(busca))
		br.visible = visivel
		if visivel and primeiro == "":
			primeiro = id
		var a: Dictionary = d.inventario.analisar_receita(id, d.origem, d.habilidades)
		var pode: bool = bool(a["pode"])
		var ln: Array = _linhas_receita[id]
		(ln[0] as Label).add_theme_color_override("font_color", TemaAfterkin.TEXTO if pode else Color(TemaAfterkin.TEXTO, 0.5))
		(ln[1] as Label).text = "Pode fabricar" if pode else _falta_curta(a, d)
		(ln[1] as Label).add_theme_color_override("font_color", Color(TemaAfterkin.OK, 0.85) if pode else TemaAfterkin.ALERTA.lightened(0.25))
		(ln[2] as IconeInterface).visible = pode
		(ln[3] as TextureRect).modulate = Color.WHITE if pode else Color(1, 1, 1, 0.45)
		br.button_pressed = id == _receita
	if _receita == "" or not (_botoes_receita[_receita] as Button).visible:
		_receita = primeiro
		if _receita != "":
			(_botoes_receita[_receita] as Button).button_pressed = true
	_detalhe_receita(d)


## Resumo curto do que falta (só exibição; a regra é a do analisar_receita).
static func _falta_curta(a: Dictionary, d: PersonagemDados) -> String:
	if str(a["hab"]) != "" and not d.habilidades.has(str(a["hab"])):
		return "Falta habilidade"
	for m in a["materiais"]:
		if int(m["falta"]) > 0:
			return "Faltam materiais"
	return "Indisponível"


func analise() -> Dictionary:
	var d: PersonagemDados = _dados()
	return d.inventario.analisar_receita(_receita, d.origem, d.habilidades, false, qtd_fabricar) if d != null and _receita != "" else {}


func _detalhe_receita(d: PersonagemDados) -> void:
	for c in _rec_materiais.get_children():
		_rec_materiais.remove_child(c)
		c.queue_free()
	if _receita == "":
		_rec_icone.texture = null
		_rec_nome.text = "Nenhuma receita"
		_rec_cat.text = ""
		_rec_produz.text = ""
		_rec_desc.text = ""
		_rec_texto.text = ""
		_rec_estado.text = ""
		_btn_fabricar.disabled = true
		return
	var a: Dictionary = analise()
	var ok: String = "#" + TemaAfterkin.OK.to_html(false)
	var ruim: String = "#" + TemaAfterkin.ALERTA.lightened(0.3).to_html(false)
	var fraco: String = "#" + TemaAfterkin.TEXTO_FRACO.to_html(false)
	var rec: Dictionary = {}
	for r in Itens.receitas()["receitas"]:
		if str(r["id"]) == _receita:
			rec = r
	_rec_icone.texture = Itens.icone(_receita)
	_rec_nome.text = Itens.nome(_receita)
	_rec_cat.text = "%s  ·  %s" % [str(rec.get("categoria", "")), _tipo_item(_receita)]
	_rec_produz.text = "Produz %d × %s" % [int(a["produz"]), Itens.nome(_receita).to_lower()]
	var desc_r: String = str(rec.get("desc", ""))
	_rec_desc.text = (desc_r + " " if desc_r != "" else "") + str(Itens.dados(_receita).get("desc", ""))
	var linhas: Array = []
	if str(a["hab"]) != "":
		var tem: bool = d.habilidades.has(str(a["hab"]))
		var nome_h: String = str((Itens.receitas().get("nomes_habilidades", {}) as Dictionary).get(str(a["hab"]), str(a["hab"])))
		linhas.append("[color=%s]Habilidade[/color]   [color=%s]%s%s[/color]" % [fraco, ok if tem else ruim, nome_h, "" if tem else " (falta)"])
	if _receita == "totem":
		linhas.append("[color=%s]Limite[/color]   um totem por jogador" % fraco)
	var esp: int = int(a["espacos"])
	linhas.append("[color=%s]Espaço[/color]   %s" % [fraco, "1 espaço livre para o resultado" if esp == 1 else "%d espaços livres para o resultado" % esp])
	if not (a["devolve"] as Array).is_empty():
		linhas.append("[color=%s]Devolve[/color]   %s" % [fraco, Itens.texto_lista(a["devolve"])])
	var desc: Array = []
	if Itens.custo_receita(_receita, d.origem) != Itens.custo_receita(_receita, ""):
		desc.append("origem %s" % Origens.nome(d.origem))
	if Time.get_ticks_msec() < Itens.bancada_ate:
		desc.append("bancada da comunidade")
	if not desc.is_empty():
		linhas.append("[color=%s]Descontos[/color]   [color=%s]%s[/color]" % [fraco, ok, ", ".join(desc)])
	_rec_texto.text = "\n".join(linhas)
	var pode: bool = bool(a["pode"])
	_rec_estado.text = "Materiais suficientes." if pode else str(a["motivo"])
	_rec_estado.add_theme_color_override("font_color", TemaAfterkin.OK if pode else TemaAfterkin.ALERTA.lightened(0.3))
	var base: Dictionary = {}
	for c in a["custo_base"]:
		base[str(c[0])] = int(c[1])
	for m in a["materiais"]:
		var falta: int = int(m["falta"])
		var cel := HBoxContainer.new()
		cel.add_theme_constant_override("separation", 10)
		cel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sl: SlotItem = SlotItem.novo(40, {}, null)
		sl.mostrar(str(m["id"]), 0, "falta" if falta > 0 else "")
		cel.add_child(sl)
		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", 0)
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_child(TemaAfterkin.rotulo(Itens.nome(str(m["id"])), TemaAfterkin.FONTE_PEQUENA))
		var b: int = int(base.get(str(m["id"]), int(m["exigido"])))
		if b != int(m["exigido"]):
			tv.add_child(TemaAfterkin.rotulo("sem desconto: %d" % b, 13, TemaAfterkin.TEXTO_FRACO))
		cel.add_child(tv)
		var qt: Label = TemaAfterkin.rotulo("%d / %d" % [int(m["tem"]), int(m["exigido"])], TemaAfterkin.FONTE_PEQUENA,
			TemaAfterkin.ALERTA.lightened(0.3) if falta > 0 else TemaAfterkin.OK)
		qt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cel.add_child(qt)
		_rec_materiais.add_child(cel)
	_btn_fabricar.disabled = not pode


func fabricar() -> void:
	var d: PersonagemDados = _dados()
	if d == null or _receita == "":
		return
	var r: String = d.inventario.fabricar(_receita, d.origem, d.habilidades, false, qtd_fabricar)
	if r != "":                                 # sem confirmação permanente: só o impedimento
		_avisar(r)
	_sujo = true


func selecionar_receita(id: String) -> void:
	_receita = id
	_sujo = true
	_atualizar()
