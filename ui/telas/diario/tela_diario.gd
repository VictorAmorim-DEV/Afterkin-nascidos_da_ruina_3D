class_name TelaDiario
extends CanvasLayer
## Diário do sobrevivente (M3D-02.5C3; abas internas e páginas novas na C3C; botão da barra rápida da HUD).
## Atalhos individuais (11/12/2026), remapeáveis na C2: J Missões > Principal ("diario"), P Personagem > Status,
## K Habilidades, O Comunidades, L Conhecimento. O atalho abre direto na categoria e na aba inicial (não na última
## página vista); com o diário aberto, o atalho de outra categoria navega até ela e o da categoria atual fecha. O botão
## da HUD abre em Missões > Principal.
## Visual (refinamento artístico de 11/12/2026, alvo visual aprovado pelo Victor): capa de couro envelhecido com
## moldura de metal gasto e rebites (`CapaDiario`), título claro e a data numa etiqueta de papel, categorias em placas
## de couro à esquerda (a aberta em latão), bússola e alça de couro decorando a coluna, e a categoria aberta num painel
## rebaixado (`PainelDiario`) com abas em placa. O papel aparece em cartões (`CartaoDiario`), não como fundo de tudo.
## Texturas rasterizadas geradas pelo projeto (`TexturasDiario`, `tools/ui/gerar_texturas_diario.gd`). Sem marca do jogo.
## Só lê o que existe (uma fonte só, nada copiado nem inventado):
##  - Missões: o objetivo atual da HUD (`HudJogo.objetivo_atual()`) e o estado do painel de missões, com
##    "Ativar painel de missões" (`HudJogo.ativar_painel_missoes()`). Sem progresso fictício: as caixas ficam vazias
##    até existir o sistema de missões (M3D-03).
##  - Personagem: Status com as barras e condições da HUD (`EstadoHud`, que já esconde a incubação e só mostra estágio
##    e horas com Diagnóstico), o dia e a hora do mundo e o mapa corporal neutro (sem dano localizado ainda);
##    Atributos e Influências como estrutura preparada, sem valores (tudo "—" até o M3D-03).
##  - Habilidades, Comunidades e Conhecimento: páginas em branco que dizem quando chegam (M3D-03). Nada de nível, XP,
##    reputação ou descobertas antecipadas.
## Contrato das telas da partida (o mesmo do inventário): não pausa o mundo; o andar continua; a rodinha nunca vira
## zoom; ESC e a tecla do diário fecham; as ações de jogo de tecla (pular, interagir, postura, atalhos, câmera...)
## não passam enquanto o diário está aberto. Uma tela por vez: abrir o diário fecha o inventário e vice-versa.

signal abriu
signal fechou

## [id, nome, ícone, nota quando a página ainda está em branco ("" = página funcional)]
const CATEGORIAS: Array = [
	["missoes", "Missões", "dia_missoes", ""],
	["personagem", "Personagem", "dia_personagem", ""],
	["habilidades", "Habilidades", "dia_habilidades",
		"As habilidades que você aprender, e com quem aprendeu, serão anotadas aqui. Chegam com a progressão do M3D-03."],
	["comunidades", "Comunidades", "dia_comunidades",
		"As comunidades que você conhecer, as pessoas e os rumores que ouvir serão anotados aqui. Chegam com o Ato 1 (M3D-03)."],
	["conhecimento", "Conhecimento", "dia_conhecimento",
		"Descobertas, locais e as raças e espécies que você vir ou de que ouvir falar serão anotados aqui. Chegam com o Ato 1 (M3D-03)."]]
## Ações de jogo de tecla que não passam com o diário aberto (o andar e o correr continuam, como no inventário).
const BLOQUEADAS: Array[String] = ["jump", "crouch", "prone", "interact", "attack", "morder", "transform", "flashlight",
	"minimapa", "camera_girar_esq", "camera_girar_dir", "camera_zoom_mais", "camera_zoom_menos",
	"atalho_1", "atalho_2", "atalho_3", "atalho_4", "atalho_5", "atalho_6", "atalho_7", "atalho_8",
	"habilidade_1", "habilidade_2", "habilidade_3", "habilidade_4"]
const TAM_JANELA: Vector2 = Vector2(1180, 800)          ## proporção da referência aprovada (≈ 3:2)
const MARGEM_TELA: float = 20.0
const INTERVALO: float = 0.5                   ## releitura dos dados com o diário aberto (só se algo mudou)
const ESTADOS_PAINEL: Dictionary = {
	"visivel": "Visível na tela.", "recolhido": "Recolhido: só o título aparece.",
	"fechado": "Fechado: não aparece na tela.", "vazio": "Sem objetivo para mostrar."}
## Abas internas: [id, nome]. Personagem > Atributos e Influências são estrutura preparada (M3D-02.5C3C), sem sistema.
const SUBABAS: Dictionary = {
	"missoes": [["principal", "Principal"], ["secundaria", "Secundária"]],
	"personagem": [["status", "Status"], ["atributos", "Atributos"], ["influencias", "Influências"]]}
const NOMES_BARRAS: Dictionary = {"vida": "Vida", "fome": "Fome", "sede": "Sede", "sol": "Sol", "folego": "Fôlego",
	"fadiga": "Fadiga"}
const ARQ_PERSONAGEM: String = "res://data/ui/diario_personagem.json"
## Ação de atalho -> categoria (a ordem é a das categorias).
const ATALHOS: Dictionary = {"diario": "missoes", "diario_personagem": "personagem", "diario_habilidades": "habilidades",
	"diario_comunidades": "comunidades", "diario_conhecimento": "conhecimento"}
const LARGURA_NAV: float = 272.0               ## coluna das categorias (nome, "em breve" e a tecla)
const LARGURA_FORA_DA_FOLHA: float = 386.0     ## moldura, navegação e margens do painel de conteúdo (sem escala)
const LADO_FECHAR: float = 40.0                ## área clicável do X
const PLACA_FECHAR: float = 30.0               ## quadrado visível do X
const LARGURA_DUAS_COLUNAS: float = 600.0      ## abaixo disso (telas estreitas), as colunas das páginas empilham
const INFO_MAPA: String = "Sem registro por região: ferimentos localizados ainda não existem no jogo."

static var _ui_personagem: Dictionary = {}

var categoria: String = "missoes"
var subaba: Dictionary = {"missoes": "principal", "personagem": "status"}   ## lembra a última de cada categoria
var missao_sel: String = ""                   ## missão aberta no cartão
var grupos_fechados: Dictionary = {}           ## grupos recolhidos da lista de missões ("andamento", "concluidas")
var regiao_sel: String = ""                   ## região escolhida no mapa corporal (Status)
var raiz: Control
var janela: CapaDiario
var papel: PainelDiario                       ## painel de conteúdo da categoria aberta
var rolagem: ScrollContainer
var botoes_categoria: Dictionary = {}        ## id -> Button
var paginas: Dictionary = {}                 ## id -> VBoxContainer
var subtitulo: Label
var rodape: Label
var ativar_missoes: Button                   ## "Ativar painel de missões" (página Missões)
var _etiqueta: Control
var _titulo_pagina: Label
var _abas: HBoxContainer
var _largura_alvo: float = TAM_JANELA.x       ## largura pedida para a janela (o tamanho real respeita o mínimo do conteúdo)
var _veu: ColorRect
var _escala: float = -1.0
var _tam: Vector2 = Vector2.ZERO
var _acc: float = 0.0
var _assinatura: String = ""                 ## o que a página mostra agora; reconstrói só se mudar


func _ready() -> void:
	layer = 92                                 # mesma camada do inventário: as duas nunca ficam abertas juntas
	add_to_group("tela_diario")
	Controles.iniciar()
	EscalaInterface.carregar()
	_montar()
	visible = false


func _process(delta: float) -> void:
	if not visible:
		return
	_ajustar()
	_acc += delta
	if _acc >= INTERVALO:
		_acc = 0.0
		_atualizar()


# ---------------------------------------------------------------- abrir, fechar e entrada

## Abre na última categoria vista (ou na pedida) com os dados atuais. Fecha o inventário, se estiver aberto.
func abrir(cat: String = "") -> void:
	var inv: Node = get_tree().get_first_node_in_group("tela_inventario")
	if inv != null and (inv as CanvasLayer).visible:
		inv.call("fechar")
	visible = true
	_ajustar(true)
	mostrar_categoria(cat if cat != "" else categoria)
	abriu.emit()


func fechar() -> void:
	if not visible:
		return
	visible = false
	fechou.emit()


## Botão do diário na HUD: abre em Missões > Principal ou fecha.
func alternar() -> void:
	if visible:
		fechar()
	else:
		atalho("missoes")


## Atalho de uma categoria: abre direto nela e na aba inicial; com o diário aberto, navega até ela; se ela já é a
## aberta, fecha.
func atalho(cat: String) -> void:
	if not paginas.has(cat):
		return
	if visible and categoria == cat:
		fechar()
		return
	if SUBABAS.has(cat):
		subaba[cat] = str(SUBABAS[cat][0][0])
	if visible:
		mostrar_categoria(cat)
	else:
		abrir(cat)


## Ação de atalho do diário que o evento aperta ("" = nenhuma).
static func acao_de_atalho(evento: InputEvent) -> String:
	for a in ATALHOS:
		if InputMap.has_action(a) and evento.is_action_pressed(a):
			return a
	return ""


static func acao_da_categoria(cat: String) -> String:
	for a in ATALHOS:
		if ATALHOS[a] == cat:
			return a
	return ""


## Há um campo de texto com o foco (digitação): os atalhos não valem.
func _digitando() -> bool:
	var f: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	return f is LineEdit or f is TextEdit


func _unhandled_input(evento: InputEvent) -> void:
	var a: String = acao_de_atalho(evento)
	if a != "" and not _digitando():
		atalho(str(ATALHOS[a]))
		get_viewport().set_input_as_handled()
		return
	if not visible:
		return
	if TelaInventario._eh_rodinha(evento):    # a rodinha nunca chega à câmera com o diário aberto
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("menu"):
		fechar()
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("inventory") or evento.is_action_pressed("fabricacao"):
		fechar()                               # não consome: o inventário abre na aba pedida
		return
	if bloqueia(evento):
		get_viewport().set_input_as_handled()


## O evento é de uma ação de jogo que não passa com o diário aberto?
static func bloqueia(evento: InputEvent) -> bool:
	if not (evento is InputEventKey or evento is InputEventMouseButton):
		return false
	for a in BLOQUEADAS:
		if InputMap.has_action(a) and evento.is_action(a, true):
			return true
	return false


func _ao_input_rodinha(evento: InputEvent, quem: Control) -> void:
	if TelaInventario._eh_rodinha(evento):
		quem.accept_event()


# ---------------------------------------------------------------- escala

## Escala da interface do jogador, sem redução: a tela é dividida por ela e a janela cabe no que sobra (rolagem).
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
	var j := Vector2(minf(TAM_JANELA.x, raiz.size.x - MARGEM_TELA * 2.0), minf(TAM_JANELA.y, raiz.size.y - MARGEM_TELA * 2.0))
	janela.custom_minimum_size = Vector2.ZERO
	_largura_alvo = j.x
	janela.size = j
	janela.position = ((raiz.size - j) * 0.5).floor()
	if visible:                                # a largura pode ter mudado o empilhamento das colunas
		_atualizar()


# ---------------------------------------------------------------- categorias, subabas e páginas

func mostrar_categoria(id: String) -> void:
	if not paginas.has(id):
		return
	categoria = id
	for c in CATEGORIAS:
		var cid: String = c[0]
		(paginas[cid] as Control).visible = cid == id
		var b: Button = botoes_categoria[cid]
		b.set_pressed_no_signal(cid == id)
		var selo: Control = b.get_node("Selo")
		selo.set_meta("aceso", cid == id)
		(selo.get_node("Icone") as IconeInterface).cor = TexturasDiario.TEXTO_ACESO if cid == id \
			else Color(TexturasDiario.CLARO, 0.36 if str(c[3]) != "" else 0.82)
		if cid == id:
			_titulo_pagina.text = str(c[1])
	_montar_abas()
	rolagem.scroll_vertical = 0
	_assinatura = ""
	_atualizar()
	if visible:
		(botoes_categoria[id] as Button).grab_focus()


## Subaba da categoria aberta (Missões: principal/secundaria; Personagem: status/atributos/influencias).
func mostrar_subaba(sub: String) -> void:
	if not subaba.has(categoria):
		return
	subaba[categoria] = sub
	for b in _abas.get_children():
		(b as Button).set_pressed_no_signal(b.name == "Aba_" + sub)
	rolagem.scroll_vertical = 0
	_assinatura = ""
	_atualizar()


func selecionar_missao(id: String) -> void:
	missao_sel = id
	_assinatura = ""
	_atualizar()


func alternar_grupo(g: String) -> void:
	grupos_fechados[g] = not bool(grupos_fechados.get(g, false))
	_assinatura = ""
	_atualizar()


## O painel de conteúdo está estreito demais para duas colunas (escala alta em tela pequena): empilha.
func estreito() -> bool:
	return _largura_alvo - LARGURA_FORA_DA_FOLHA < LARGURA_DUAS_COLUNAS


## Relê os dados e reconstrói a página aberta só se o que ela mostra mudou.
func _atualizar() -> void:
	var rl: Dictionary = EstadoHud.relogio(Relogio.do_mundo)
	var hoje: String = "%s · %s · %s" % [rl["dia"], rl["hora"], rl["fase"]] if Relogio.do_mundo != null else ""
	if subtitulo.text != hoje:
		subtitulo.text = hoje
		_etiqueta.visible = hoje != ""
	var dic: String = Controles.nome(acao_da_categoria(categoria))
	var esc: String = Controles.nome("menu")
	_atualizar_teclas()
	rodape.text = ("%s ou %s fecha o diário." % [dic, esc]) if dic != "—" and dic != "" else "%s fecha o diário." % esc
	var dados: Dictionary = _dados_pagina(categoria)
	var ass: String = "%s|%s|%s|%s|%s|%s" % [categoria, str(subaba.get(categoria, "")), missao_sel,
		var_to_str(grupos_fechados), str(estreito()), var_to_str(dados)]
	if ass == _assinatura:
		return
	_assinatura = ass
	var p: VBoxContainer = paginas[categoria]
	for f in p.get_children():
		p.remove_child(f)
		f.queue_free()
	ativar_missoes = null
	match categoria:
		"missoes":
			_pagina_missoes(p, dados)
		"personagem":
			match str(subaba["personagem"]):
				"atributos":
					_pagina_atributos(p)
				"influencias":
					_pagina_influencias(p)
				_:
					_pagina_status(p, dados)
		_:
			_pagina_em_branco(p, categoria)


## Tecla de cada categoria na navegação (a configurada; some se a ação ficou sem tecla) e a dica com o atalho.
func _atualizar_teclas() -> void:
	for c in CATEGORIAS:
		var b: Button = botoes_categoria[c[0]]
		var nome: String = Controles.nome(acao_da_categoria(str(c[0])))
		var sem: bool = nome == "" or nome == "—"
		var l: Label = b.get_node("Tecla")
		if l.text != nome:
			l.text = nome
		l.visible = not sem
		var dica: String = (str(c[3]) + "\n" if str(c[3]) != "" else "") + ("Atalho: %s" % nome if not sem else "Sem atalho (escolha nas configurações).")
		if b.tooltip_text != dica:
			b.tooltip_text = dica


## O que a página mostra, lido dos sistemas (também serve aos testes).
func _dados_pagina(id: String) -> Dictionary:
	match id:
		"missoes":
			var hud: HudJogo = _hud()
			if hud == null:
				return {"titulo": "", "linhas": [], "painel": "", "existe_hud": false}
			var o: Dictionary = hud.objetivo_atual()
			return {"titulo": o["titulo"], "linhas": o["linhas"], "painel": hud.estado_painel_missoes(), "existe_hud": true}
		"personagem":
			if str(subaba["personagem"]) != "status":
				return {}
			var d: PersonagemDados = _dados_personagem()
			if d == null:
				return {"condicoes": [], "temperatura": "", "hoje": "", "barras": [], "origem": ""}
			var cs: Array = []
			for c in EstadoHud.condicoes(d):
				cs.append([str(c["icone"]), str(c["texto"]), (c["cor"] as Color).to_html()])
			var bs: Array = []
			for b in EstadoHud.barras(d):
				bs.append([str(b["id"]), str(b["icone"]), (b["cor"] as Color).to_html(), snappedf(float(b["valor"]), 0.01),
					bool(b["critico"]), str(b["rotulo"])])
			var rl: Dictionary = EstadoHud.relogio(Relogio.do_mundo)
			return {"condicoes": cs, "temperatura": EstadoHud.temperatura(d), "barras": bs,
				"origem": Origens.nome(d.origem) if d.origem != "" else "",
				"hoje": "%s, %s (%s)" % [rl["dia"], rl["hora"], str(rl["fase"]).to_lower()] if Relogio.do_mundo != null else ""}
	return {}


## Missões anotadas, só com o que existe: hoje, o objetivo atual da HUD (principal). Secundárias e concluídas
## chegam com o sistema de missões (M3D-03); até lá as listas ficam vazias, sem missão inventada.
static func missoes_de(dados: Dictionary) -> Array:
	var ms: Array = []
	if str(dados.get("titulo", "")) != "" or not (dados.get("linhas", []) as Array).is_empty():
		ms.append({"id": "objetivo_atual", "tipo": "principal", "titulo": str(dados["titulo"]), "linhas": dados["linhas"],
			"concluida": false})
	return ms


## Atributos, influências, efeitos candidatos e regiões do corpo preparados (data/ui/diario_personagem.json):
## estrutura visual, não sistema ativo.
static func dados_ui_personagem() -> Dictionary:
	if _ui_personagem.is_empty():
		var f: FileAccess = FileAccess.open(ARQ_PERSONAGEM, FileAccess.READ)
		if f != null:
			var v: Variant = JSON.parse_string(f.get_as_text())
			if v is Dictionary:
				_ui_personagem = v
	return _ui_personagem


func _hud() -> HudJogo:
	return get_tree().get_first_node_in_group("hud_jogo") as HudJogo if is_inside_tree() else null


func _dados_personagem() -> PersonagemDados:
	var corpo: Node3D = Jogadores.local()
	return Jogadores.dados_de(corpo) if corpo != null else null


# ---------------------------------------------------------------- Missões

func _pagina_missoes(p: VBoxContainer, dados: Dictionary) -> void:
	var sub: String = str(subaba["missoes"])
	var todas: Array = missoes_de(dados)
	var ativas: Array = todas.filter(func(m: Dictionary) -> bool: return m["tipo"] == sub and not m["concluida"])
	var concluidas: Array = todas.filter(func(m: Dictionary) -> bool: return m["tipo"] == sub and m["concluida"])
	if not ativas.any(func(m: Dictionary) -> bool: return m["id"] == missao_sel):
		missao_sel = str(ativas[0]["id"]) if not ativas.is_empty() else ""
	var corpo: BoxContainer = VBoxContainer.new() if estreito() else HBoxContainer.new()
	corpo.name = "CorpoMissoes"
	corpo.add_theme_constant_override("separation", 16)
	p.add_child(corpo)
	# lista com grupos recolhíveis, num painel rebaixado
	var caixa: PainelDiario = PainelDiario.novo(0.45, true, Vector4(12, 12, 12, 14))
	caixa.custom_minimum_size = Vector2(0 if estreito() else 214, 0)
	caixa.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	corpo.add_child(caixa)
	var lista := VBoxContainer.new()
	lista.name = "ListaMissoes"
	lista.add_theme_constant_override("separation", 2)
	caixa.add_child(lista)
	_grupo(lista, "andamento", "Em andamento", ativas.size())
	if not bool(grupos_fechados.get("andamento", false)):
		if ativas.is_empty():
			var vazio: String = "Nenhum objetivo anotado por enquanto." if sub == "principal" \
				else "Nenhuma missão secundária anotada. Chegam com o Ato 1 (M3D-03)."
			var l: Label = _nota(vazio)
			l.name = "ListaVazia"
			lista.add_child(_recuo(l))
		for m in ativas:
			lista.add_child(_item_missao(m))
	var vao := Control.new()
	vao.custom_minimum_size = Vector2(0, 6)
	lista.add_child(vao)
	_grupo(lista, "concluidas", "Concluídas", concluidas.size())
	if not bool(grupos_fechados.get("concluidas", false)):
		if concluidas.is_empty():
			lista.add_child(_recuo(_nota("Nenhuma concluída ainda.")))
		for m in concluidas:
			lista.add_child(_item_missao(m))
	# cartão da missão selecionada
	for m in ativas:
		if m["id"] == missao_sel:
			var cartao: CartaoDiario = _cartao_missao(m)
			cartao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			corpo.add_child(cartao)
	# painel de missões na tela (o mesmo da C3)
	_secao(p, "Painel de missões na tela")
	var estado: String = str(dados["painel"])
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	var e: Label = TexturasDiario.rotulo(ESTADOS_PAINEL.get(estado, "Fora de uma partida."), 17)
	e.name = "EstadoPainel"
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	e.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(e)
	ativar_missoes = Button.new()
	ativar_missoes.name = "AtivarMissoes"
	ativar_missoes.text = "Ativar painel de missões"
	ativar_missoes.custom_minimum_size = Vector2(250, 42)
	TexturasDiario.estilizar_placa(ativar_missoes, "couro", "couro", 15)
	ativar_missoes.disabled = not (estado in ["fechado", "recolhido"])
	ativar_missoes.tooltip_text = "Volta a mostrar o painel de missões aberto e completo." if not ativar_missoes.disabled \
		else "O painel já está aberto." if estado == "visivel" else "Não há objetivo para mostrar."
	ativar_missoes.pressed.connect(_ativar_painel)
	h.add_child(ativar_missoes)
	p.add_child(h)


## Cabeçalho de grupo recolhível ("Em andamento (1)", "Concluídas (0)").
func _grupo(lista: VBoxContainer, id: String, texto: String, n: int) -> void:
	var fechado: bool = bool(grupos_fechados.get(id, false))
	var b := Button.new()
	b.name = "Grupo_" + id
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(0, 30)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text = "     %s (%d)" % [texto.to_upper(), n]
	b.tooltip_text = "Mostrar" if fechado else "Recolher"
	b.add_theme_font_override("font", PapelDiario.fonte_espacada("SemiBold", 1))
	b.add_theme_font_size_override("font_size", 14)
	for k in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, TexturasDiario.DOURADO)
	b.add_theme_constant_override("outline_size", 0)
	for estado in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		b.add_theme_stylebox_override(estado, _estilo_linha(estado, false))
	var seta: IconeInterface = IconeInterface.novo("seta_dir" if fechado else "seta_baixo", TexturasDiario.DOURADO, 12.0)
	seta.size = seta.custom_minimum_size
	seta.position = Vector2(4, 9)
	b.add_child(seta)
	b.pressed.connect(alternar_grupo.bind(id))
	lista.add_child(b)


func _item_missao(m: Dictionary) -> Button:
	var b := Button.new()
	b.name = "Missao_" + str(m["id"])
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(0, 38)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text = "          " + str(m["titulo"])
	b.tooltip_text = str(m["titulo"])
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.clip_text = true
	b.button_pressed = m["id"] == missao_sel
	b.add_theme_font_override("font", TemaAfterkin.fonte_hud_peso("Medium"))
	b.add_theme_font_size_override("font_size", 16)
	for k in ["font_color", "font_hover_color", "font_focus_color"]:
		b.add_theme_color_override(k, TexturasDiario.CLARO)
	for k in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, TexturasDiario.TEXTO_ACESO)
	b.add_theme_constant_override("outline_size", 0)
	for estado in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		b.add_theme_stylebox_override(estado, _estilo_linha(estado, true))
	var ic: IconeInterface = IconeInterface.novo("mis_principal" if m["tipo"] == "principal" else "mis_secundaria",
		TexturasDiario.DOURADO if m["id"] == missao_sel else TexturasDiario.CLARO_FRACO, 16.0)
	ic.size = ic.custom_minimum_size
	ic.position = Vector2(14, 11)
	b.add_child(ic)
	b.pressed.connect(selecionar_missao.bind(str(m["id"])))
	return b


## Linha de lista sobre o couro: a selecionada com fundo âmbar leve e barra dourada à esquerda.
static func _estilo_linha(estado: String, selecionavel: bool) -> StyleBox:
	if estado == "focus":
		var f := StyleBoxFlat.new()
		f.draw_center = false
		f.border_color = Color(TexturasDiario.OURO_VELHO, 0.55)
		f.set_border_width_all(1)
		return f
	var marcado: bool = selecionavel and estado.contains("pressed")
	var s := StyleBoxFlat.new()
	s.bg_color = Color(TexturasDiario.DOURADO, 0.16) if marcado else (Color(1, 1, 1, 0.05) if estado.contains("hover") else Color(0, 0, 0, 0))
	s.border_color = TexturasDiario.DOURADO
	s.border_width_left = 3 if marcado else 0
	s.content_margin_left = 6
	s.content_margin_right = 6
	return s


func _recuo(c: Control) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 16)
	m.add_theme_constant_override("margin_top", 4)
	m.add_theme_constant_override("margin_bottom", 4)
	m.add_child(c)
	return m


## Cartão da missão: documento antigo preso com fita, com a foto presa por um clipe (vazia, sem foto real ainda), o
## título, a descrição e os objetivos.
func _cartao_missao(m: Dictionary) -> CartaoDiario:
	var c := CartaoDiario.new()
	c.name = "CartaoMissao"
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	c.add_child(v)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 18)
	v.add_child(topo)
	topo.add_child(CartaoDiario.moldura_foto(Vector2(132, 108), "sem foto"))
	var cab := VBoxContainer.new()
	cab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_theme_constant_override("separation", 4)
	topo.add_child(cab)
	var tag: Label = PapelDiario.tinta("MISSÃO PRINCIPAL" if m["tipo"] == "principal" else "MISSÃO SECUNDÁRIA", 13,
		PapelDiario.TINTA_TITULO, "SemiBold")
	tag.add_theme_font_override("font", PapelDiario.fonte_espacada("SemiBold", 2))
	cab.add_child(tag)
	var t: Label = PapelDiario.tinta(str(m["titulo"]), 24, PapelDiario.TINTA, "SemiBold")
	t.name = "TituloObjetivo"
	cab.add_child(t)
	var desc: Label = PapelDiario.tinta("Sem descrição anotada. As missões do Ato 1 trazem a história de cada uma (M3D-03).",
		15, PapelDiario.TINTA_FRACA)
	desc.name = "Descricao"
	cab.add_child(desc)
	_secao_papel(v, "Objetivos")
	var lista := VBoxContainer.new()
	lista.name = "Tarefas"
	lista.add_theme_constant_override("separation", 8)
	for l in m["linhas"]:
		lista.add_child(_tarefa(str(l)))
	v.add_child(lista)
	v.add_child(_nota_papel("As caixas são marcadas quando as missões tiverem progresso de verdade (Ato 1, M3D-03)."))
	return c


func _ativar_painel() -> void:
	var hud: HudJogo = _hud()
	if hud != null:
		hud.ativar_painel_missoes()
	_atualizar()


func _tarefa(texto: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var caixa := Control.new()
	caixa.custom_minimum_size = Vector2(16, 16)
	caixa.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.draw.connect(func() -> void:
		caixa.draw_rect(Rect2(Vector2(0.5, 0.5), caixa.size - Vector2(1, 1)), Color(1, 1, 1, 0.12), true)
		caixa.draw_rect(Rect2(Vector2(0.5, 0.5), caixa.size - Vector2(1, 1)), Color(PapelDiario.TINTA, 0.8), false, 1.5))
	h.add_child(caixa)
	var l: Label = PapelDiario.tinta(texto, 18)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	return h


# ---------------------------------------------------------------- Personagem > Status

func _pagina_status(p: VBoxContainer, dados: Dictionary) -> void:
	var corpo: BoxContainer = VBoxContainer.new() if estreito() else HBoxContainer.new()
	corpo.add_theme_constant_override("separation", 20)
	p.add_child(corpo)
	# retrato: silhueta neutra num quadro de metal (o definitivo depende dos modelos reais do personagem)
	var ret := VBoxContainer.new()
	ret.name = "Retrato"
	ret.add_theme_constant_override("separation", 4)
	corpo.add_child(ret)
	var foto := Control.new()
	foto.custom_minimum_size = Vector2(150, 190)
	foto.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	foto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foto.clip_contents = true
	var quadro: StyleBox = TexturasDiario.caixa("moldura_painel", Vector4(24, 24, 24, 24), Vector4.ZERO)
	foto.draw.connect(func() -> void:
		var r := Rect2(Vector2.ZERO, foto.size)
		TexturasDiario.desenhar_couro(foto, r, Color(1.15, 1.05, 0.95))
		foto.draw_circle(r.get_center() + Vector2(0, -10), 64.0, Color(0.95, 0.78, 0.52, 0.09))
		MapaCorporal.desenhar_silhueta(foto, Rect2(Vector2(-40, 18), Vector2(foto.size.x + 80, foto.size.y * 1.9)),
			Color("0b0806", 0.9))
		foto.draw_style_box(quadro, r))
	ret.add_child(foto)
	var org: String = str(dados.get("origem", ""))
	var n: Label = TexturasDiario.rotulo(org if org != "" else "Sobrevivente", 19, TexturasDiario.CLARO, "SemiBold")
	n.name = "Origem"
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ret.add_child(n)
	if org != "":
		var o: Label = TexturasDiario.rotulo("origem", 13, TexturasDiario.CLARO_FRACO)
		o.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ret.add_child(o)
	# estado geral: as mesmas barras da HUD, nas cores dela
	var dir := VBoxContainer.new()
	dir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dir.add_theme_constant_override("separation", 8)
	corpo.add_child(dir)
	_secao(dir, "Estado geral")
	var bs: Array = dados.get("barras", [])
	var cs: Array = dados["condicoes"]
	var cuidado: bool = not cs.is_empty() or bs.any(func(b: Array) -> bool: return bool(b[4]))
	var resumo: Label = TexturasDiario.rotulo("Preciso de cuidado: veja abaixo." if cuidado else "Bem, por enquanto.", 18,
		TexturasDiario.CLARO, "Medium")
	resumo.name = "Resumo"
	dir.add_child(resumo)
	var grade := GridContainer.new()
	grade.name = "Barras"
	grade.columns = 4
	grade.add_theme_constant_override("h_separation", 10)
	grade.add_theme_constant_override("v_separation", 7)
	dir.add_child(grade)
	for b in bs:
		var ic: IconeHud = IconeHud.novo(str(b[1]), Color(str(b[2])), 18.0)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		grade.add_child(ic)
		var nome: Label = TexturasDiario.rotulo(str(NOMES_BARRAS.get(str(b[0]), str(b[0]))), 16)
		nome.autowrap_mode = TextServer.AUTOWRAP_OFF
		nome.custom_minimum_size = Vector2(58, 0)
		grade.add_child(nome)
		grade.add_child(_barra(float(b[3]), Color(str(b[2])), bool(b[4])))
		var val: Label = TexturasDiario.rotulo(str(b[5]), 16, TexturasDiario.CLARO, "Medium")
		val.autowrap_mode = TextServer.AUTOWRAP_OFF
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val.custom_minimum_size = Vector2(34, 0)
		grade.add_child(val)
	_secao(dir, "Hoje")
	var hoje: String = str(dados["hoje"])
	var t: Label = TexturasDiario.rotulo(hoje if hoje != "" else "Sem relógio do mundo.", 17)
	t.name = "Hoje"
	dir.add_child(t)
	if str(dados["temperatura"]) != "":
		dir.add_child(TexturasDiario.rotulo("Sinto %s." % str(dados["temperatura"]), 17))
	corpo.add_child(_mapa_corpo())
	# condições num cartão de papel, em toda a largura
	var cartao: CartaoDiario = CartaoDiario.com_faixa("")
	cartao.name = "CartaoCondicoes"
	p.add_child(cartao)
	var mv: VBoxContainer = cartao.get_node("Miolo")
	_secao_papel(mv, "O que está acontecendo comigo?")
	var lista := VBoxContainer.new()
	lista.name = "Condicoes"
	lista.add_theme_constant_override("separation", 8)
	if cs.is_empty():
		lista.add_child(PapelDiario.tinta("Nada fora do comum, que eu perceba.", 18, PapelDiario.TINTA_FRACA))
	for c in cs:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var ic2: IconeHud = IconeHud.novo(str(c[0]), Color(str(c[2])).darkened(0.35), 20.0)
		ic2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic2)
		var l: Label = PapelDiario.tinta(str(c[1]), 18)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		lista.add_child(h)
	mv.add_child(lista)
	_secao(p, "Registros")
	for r in ["Inimigos derrotados", "Tempo sobrevivido"]:
		var h2 := HBoxContainer.new()
		var a: Label = TexturasDiario.rotulo(r, 17)
		a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h2.add_child(a)
		var b2: Label = TexturasDiario.rotulo("ainda não registrado", 15, Color(TexturasDiario.CLARO, 0.45))
		b2.autowrap_mode = TextServer.AUTOWRAP_OFF
		h2.add_child(b2)
		p.add_child(h2)
	p.add_child(_nota("Anotados quando existirem o combate e o salvamento da partida."))


## Mapa corporal neutro (só interface; sem dano localizado ainda): a região escolhida aparece embaixo.
func _mapa_corpo() -> VBoxContainer:
	var caixa := VBoxContainer.new()
	caixa.name = "Mapa"
	caixa.custom_minimum_size = Vector2(176, 0)
	caixa.add_theme_constant_override("separation", 6)
	var tit: Label = TexturasDiario.rotulo("MAPA DO CORPO", 14, TexturasDiario.DOURADO, "SemiBold")
	tit.add_theme_font_override("font", PapelDiario.fonte_espacada("SemiBold", 2))
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(tit)
	var mapa := MapaCorporal.new()
	mapa.name = "MapaCorporal"
	mapa.custom_minimum_size = Vector2(132, 262)
	mapa.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for r in dados_ui_personagem().get("regioes", []):
		mapa.nomes[str(r["id"])] = str(r["nome"])
	mapa.regiao_sel = regiao_sel
	caixa.add_child(mapa)
	var info: Label = TexturasDiario.rotulo(mapa.texto_da(regiao_sel) if regiao_sel != "" else "Escolha uma região.", 15,
		TexturasDiario.CLARO, "Medium")
	info.name = "RegiaoInfo"
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(info)
	var nota: Label = _nota(INFO_MAPA)
	nota.add_theme_font_size_override("font_size", 13)
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(nota)
	mapa.regiao_escolhida.connect(func(id: String) -> void:
		regiao_sel = id
		info.text = mapa.texto_da(id))
	return caixa


## Barra sobre o couro, na cor da HUD, com a borda marcada quando está crítica.
func _barra(valor: float, cor: Color, critico: bool) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(110, 10)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var r := Rect2(Vector2.ZERO, c.size)
		c.draw_rect(r, Color(0, 0, 0, 0.55), true)
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(valor, 0.0, 1.0), r.size.y)), Color(cor, 0.9), true)
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(valor, 0.0, 1.0), 2.0)), Color(1, 1, 1, 0.18), true)
		c.draw_rect(r, TemaAfterkin.ALERTA if critico else Color(0.55, 0.5, 0.44, 0.45), false, 1.0))
	return c


# ---------------------------------------------------------------- Personagem > Atributos (estrutura preparada)

## Layout da referência aprovada sem sistema ativo: diagrama circular com a silhueta, efeitos candidatos num cartão,
## lista de atributos (proposta A10.5) com −/+ desligados, pontos disponíveis, prévia de alterações e as ações.
## Nenhum valor: tudo "—" até o M3D-03 definir atributos, pontos, relações e fórmulas.
func _pagina_atributos(p: VBoxContainer) -> void:
	var ui: Dictionary = dados_ui_personagem()
	var corpo: BoxContainer = VBoxContainer.new() if estreito() else HBoxContainer.new()
	corpo.add_theme_constant_override("separation", 16)
	p.add_child(corpo)
	var esq := VBoxContainer.new()
	esq.add_theme_constant_override("separation", 0)
	esq.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if estreito() else Control.SIZE_FILL
	corpo.add_child(esq)
	var diag: Control = _diagrama_atributos(ui.get("atributos", []))
	diag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	esq.add_child(diag)
	esq.add_child(_efeitos(ui.get("efeitos", [])))
	var dir := VBoxContainer.new()
	dir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dir.add_theme_constant_override("separation", 12)
	corpo.add_child(dir)
	# cartão dos atributos com a placa de pontos
	var cartao: CartaoDiario = CartaoDiario.com_faixa("")
	cartao.name = "CartaoAtributos"
	dir.add_child(cartao)
	var mv: VBoxContainer = cartao.get_node("Miolo")
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 10)
	mv.add_child(cab)
	var tit: Label = PapelDiario.tinta("Atributos", 24, PapelDiario.TINTA, "SemiBold")
	tit.add_theme_font_override("font", PapelDiario.fonte_espacada("SemiBold", 1))
	tit.autowrap_mode = TextServer.AUTOWRAP_OFF
	tit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(tit)
	var placa := PanelContainer.new()
	placa.name = "PontosDisponiveis"
	placa.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	placa.tooltip_text = "Os pontos chegam com a progressão (M3D-03)."
	placa.add_theme_stylebox_override("panel", TexturasDiario.placa("ferrugem", Color.WHITE, Vector4(22, 5, 22, 6)))
	var hp := HBoxContainer.new()
	hp.add_theme_constant_override("separation", 8)
	placa.add_child(hp)
	var pl: Label = TexturasDiario.rotulo("Pontos disponíveis:", 15, Color("f0e3c8"), "Medium")
	pl.autowrap_mode = TextServer.AUTOWRAP_OFF
	pl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp.add_child(pl)
	var pv: Label = TexturasDiario.rotulo("—", 20, TexturasDiario.DOURADO, "SemiBold")
	pv.name = "Valor"
	pv.autowrap_mode = TextServer.AUTOWRAP_OFF
	pv.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp.add_child(pv)
	cab.add_child(placa)
	mv.add_child(PapelDiario.traco(Color(PapelDiario.TINTA_TITULO, 0.6), 1.6))
	var lista := VBoxContainer.new()
	lista.name = "ListaAtributos"
	lista.add_theme_constant_override("separation", 0)
	mv.add_child(lista)
	for a in ui.get("atributos", []):
		lista.add_child(_linha_atributo(a))
	dir.add_child(_previa())
	var acoes := HBoxContainer.new()
	acoes.name = "Acoes"
	acoes.add_theme_constant_override("separation", 12)
	dir.add_child(acoes)
	for b in [["Redefinir", "redefinir", "couro", "Desfaz só a distribuição ainda não confirmada. Chega com a progressão (M3D-03)."],
			["Cancelar", "fechar", "couro", "A distribuição de atributos chega com a progressão (M3D-03)."],
			["Confirmar", "ok", "oliva", "A distribuição de atributos chega com a progressão (M3D-03)."]]:
		acoes.add_child(_botao_acao(str(b[0]), str(b[1]), str(b[2]), str(b[3])))


## Diagrama circular: a silhueta no disco central e os seis atributos em medalhões de ferro e couro, ligados por um
## anel de metal com rebites.
func _diagrama_atributos(atrs: Array) -> Control:
	var d := Control.new()
	d.name = "Diagrama"
	d.custom_minimum_size = Vector2(310, 310)
	d.mouse_filter = Control.MOUSE_FILTER_PASS
	var c := Vector2(155, 155)
	var n: int = atrs.size()
	var raio_anel: float = 108.0
	var raio_med: float = 47.0
	var centros: Array[Vector2] = []
	for i in n:
		var ang: float = -PI * 0.5 + TAU * float(i) / float(maxi(n, 1))
		centros.append(c + Vector2.from_angle(ang) * raio_anel)
	for i in n:
		var a: Dictionary = atrs[i]
		var area := Control.new()                       # dica com o resumo ao passar o mouse
		area.position = centros[i] - Vector2(raio_med, raio_med)
		area.size = Vector2(raio_med, raio_med) * 2.0
		area.tooltip_text = "%s (%s): %s" % [a["nome"], a["sigla"], a["resumo"]]
		d.add_child(area)
		var ic: IconeInterface = IconeInterface.novo(str(a["icone"]), Color("e6c98e"), 22.0)
		ic.size = ic.custom_minimum_size
		ic.position = centros[i] + Vector2(-11, -33)
		d.add_child(ic)
		var s: Label = TexturasDiario.rotulo(str(a["sigla"]), 19, Color("f3e6c6"), "SemiBold")
		s.autowrap_mode = TextServer.AUTOWRAP_OFF
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.position = centros[i] + Vector2(-raio_med, -11)
		s.size = Vector2(raio_med * 2.0, 22)
		d.add_child(s)
		var nm: Label = TexturasDiario.rotulo(str(a["nome"]), 12, Color("d8c8a4", 0.92))
		nm.autowrap_mode = TextServer.AUTOWRAP_OFF
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.position = centros[i] + Vector2(-raio_med, 10)
		nm.size = Vector2(raio_med * 2.0, 15)
		d.add_child(nm)
	d.draw.connect(func() -> void:
		d.draw_arc(c, raio_anel, 0.0, TAU, 96, Color(0, 0, 0, 0.5), 14.0, true)
		d.draw_arc(c, raio_anel, 0.0, TAU, 96, Color("3a3631"), 9.0, true)
		d.draw_arc(c, raio_anel - 3.0, 0.0, TAU, 96, Color(1, 0.92, 0.8, 0.16), 1.2, true)
		d.draw_arc(c, raio_anel + 3.5, 0.0, TAU, 96, Color(0, 0, 0, 0.6), 1.2, true)
		for i in n:
			var meio: float = -PI * 0.5 + TAU * (float(i) + 0.5) / float(maxi(n, 1))
			TexturasDiario.desenhar_rebite(d, c + Vector2.from_angle(meio) * raio_anel, 12.0)
		var t: Texture2D = TexturasDiario.tex("disco_centro")
		var r_disco: float = 70.0
		if t != null:
			var lado: float = r_disco * 2.0 * t.get_width() / (t.get_width() - 8.0)
			d.draw_texture_rect(t, Rect2(c - Vector2(lado, lado) * 0.5, Vector2(lado, lado)), false)
		else:
			d.draw_circle(c, r_disco, Color("8a6a44"))
		MapaCorporal.desenhar_silhueta(d, Rect2(c - Vector2(30, 54), Vector2(60, 108)), Color("1a120c", 0.9))
		for q in centros:
			CartaoDiario.desenhar_medalhao(d, q, raio_med))
	return d


## Efeitos dos atributos: indicadores CANDIDATOS de interface, sem valores (nada aprovado de relação ou fórmula).
func _efeitos(efeitos: Array) -> CartaoDiario:
	var c: CartaoDiario = CartaoDiario.com_faixa("EFEITOS DOS ATRIBUTOS")
	c.name = "Efeitos"
	c.custom_minimum_size = Vector2(310, 0)
	var v: VBoxContainer = c.get_node("Miolo")
	for e in efeitos:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.custom_minimum_size = Vector2(0, 25)
		var cor: Color = PapelDiario.TINTA_TITULO
		var ic: Control = IconeHud.novo(str(e["icone"]), cor, 18.0) if str(e.get("fonte", "")) == "hud" \
			else IconeInterface.novo(str(e["icone"]), cor, 18.0)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic)
		var nm: Label = PapelDiario.tinta(str(e["nome"]), 16, PapelDiario.TINTA, "Medium")
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(nm)
		var val: Label = PapelDiario.tinta("—", 16, PapelDiario.TINTA_FRACA, "SemiBold")
		val.name = "Efeito"
		val.autowrap_mode = TextServer.AUTOWRAP_OFF
		val.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		val.tooltip_text = "Sem valor: as relações e fórmulas chegam com o sistema RPG (M3D-03)."
		h.add_child(val)
		v.add_child(h)
		v.add_child(_filete_tinta())
	var nota: Label = _nota_papel("Candidatos: os valores chegam com o sistema RPG (M3D-03).")
	nota.add_theme_font_size_override("font_size", 13)
	v.add_child(nota)
	return c


func _linha_atributo(a: Dictionary) -> Control:
	var linha := VBoxContainer.new()
	linha.name = "Atr_" + str(a["sigla"])
	linha.add_theme_constant_override("separation", 0)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.custom_minimum_size = Vector2(0, 50)
	linha.add_child(h)
	h.add_child(_ladrilho(str(a["icone"]), 40.0))
	var tx := VBoxContainer.new()
	tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tx.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tx.add_theme_constant_override("separation", 0)
	h.add_child(tx)
	tx.add_child(PapelDiario.tinta("%s (%s)" % [a["nome"], a["sigla"]], 17, PapelDiario.TINTA, "SemiBold"))
	tx.add_child(PapelDiario.tinta(str(a["resumo"]), 13, PapelDiario.TINTA_FRACA))
	h.add_child(_botao_ponto("−", "couro"))
	var v := PanelContainer.new()
	v.custom_minimum_size = Vector2(46, 34)
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_theme_stylebox_override("panel", TexturasDiario.placa("campo", Color.WHITE, Vector4(4, 2, 4, 2)))
	var vl: Label = TexturasDiario.rotulo("—", 18, TexturasDiario.CLARO_FRACO, "SemiBold")
	vl.name = "Valor"
	vl.autowrap_mode = TextServer.AUTOWRAP_OFF
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	v.add_child(vl)
	h.add_child(v)
	h.add_child(_botao_ponto("+", "ouro"))
	linha.add_child(_filete_tinta())
	return linha


## Ícone num ladrilho de couro com aro de metal (linhas de atributos e influências).
func _ladrilho(icone: String, lado: float) -> Control:
	var t := Control.new()
	t.custom_minimum_size = Vector2(lado, lado)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBox = TexturasDiario.placa("couro")
	t.draw.connect(func() -> void: t.draw_style_box(sb, Rect2(Vector2.ZERO, t.size)))
	var ic: IconeInterface = IconeInterface.novo(icone, Color("e6c98e"), lado * 0.56)
	ic.size = ic.custom_minimum_size
	ic.position = ((Vector2(lado, lado) - ic.size) * 0.5).floor()
	t.add_child(ic)
	return t


func _botao_ponto(sinal: String, tipo: String) -> Button:
	var b := Button.new()
	b.name = "Menos" if sinal == "−" else "Mais"
	b.text = sinal
	b.custom_minimum_size = Vector2(32, 32)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	TexturasDiario.estilizar_placa(b, tipo, tipo, 18, Vector4(4, 0, 4, 2))
	b.disabled = true
	b.tooltip_text = "Sem pontos para distribuir: chegam com a progressão (M3D-03)."
	return b


## Prévia de alterações: painel escuro com o cabeçalho, as listras de atenção e a explicação.
func _previa() -> PainelDiario:
	var prev: PainelDiario = PainelDiario.novo(0.5, true, Vector4(18, 12, 18, 14))
	prev.name = "Previa"
	var vp := VBoxContainer.new()
	vp.add_theme_constant_override("separation", 8)
	prev.add_child(vp)
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 10)
	vp.add_child(cab)
	var ic: IconeInterface = IconeInterface.novo("info", TexturasDiario.DOURADO, 20.0)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(ic)
	var tp: Label = TexturasDiario.rotulo("Prévia de alterações", 18, TexturasDiario.CLARO, "SemiBold")
	tp.autowrap_mode = TextServer.AUTOWRAP_OFF
	tp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(tp)
	cab.add_child(_listras())
	var nota: Label = _nota("Nada a distribuir por enquanto. Os efeitos de cada escolha aparecem aqui antes de confirmar.")
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vp.add_child(nota)
	return prev


## Listras de atenção (amarelo gasto sobre escuro) no canto do cabeçalho da prévia.
func _listras() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(104, 16)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.clip_contents = true
	c.draw.connect(func() -> void:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.07, 0.06, 0.05), true)
		var x: float = -c.size.y
		while x < c.size.x:
			c.draw_colored_polygon(PackedVector2Array([Vector2(x, c.size.y), Vector2(x + c.size.y, 0),
				Vector2(x + c.size.y + 8.0, 0), Vector2(x + 8.0, c.size.y)]), Color("b08a38", 0.7))
			x += 18.0)
	return c


func _botao_acao(texto: String, icone: String, tipo: String, dica: String) -> Button:
	var b := Button.new()
	b.name = texto
	b.text = "     " + texto
	b.custom_minimum_size = Vector2(120, 44)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	TexturasDiario.estilizar_placa(b, tipo, tipo, 17)
	b.disabled = true
	b.tooltip_text = dica
	var ic: IconeInterface = IconeInterface.novo(icone, Color(TexturasDiario.CLARO, 0.4), 18.0)
	ic.size = ic.custom_minimum_size
	ic.anchor_top = 0.5
	ic.anchor_bottom = 0.5
	ic.anchor_left = 0.5
	ic.anchor_right = 0.5
	var largura: float = PapelDiario.fonte_espacada("SemiBold", 1).get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	ic.offset_left = -largura * 0.5 - 18.0
	ic.offset_right = ic.offset_left + 18.0
	ic.offset_top = -9.0
	ic.offset_bottom = 9.0
	b.add_child(ic)
	return b


# ---------------------------------------------------------------- Personagem > Influências (estrutura preparada)

func _pagina_influencias(p: VBoxContainer) -> void:
	var c: CartaoDiario = CartaoDiario.com_faixa("INFLUÊNCIA EM HABILIDADES E ESPECIALIZAÇÕES", true)
	c.name = "CartaoInfluencias"
	p.add_child(c)
	var v: VBoxContainer = c.get_node("Miolo")
	v.add_child(_nota_papel("Quais atributos pesam em cada área. As áreas são provisórias e as relações serão definidas no sistema RPG (M3D-03)."))
	var lista := VBoxContainer.new()
	lista.name = "ListaInfluencias"
	lista.add_theme_constant_override("separation", 0)
	v.add_child(lista)
	for f in dados_ui_personagem().get("influencias", []):
		var inf: Dictionary = f
		var h := HBoxContainer.new()
		h.name = "Inf_" + str(inf["nome"]).validate_node_name()
		h.custom_minimum_size = Vector2(0, 48)
		h.add_theme_constant_override("separation", 12)
		lista.add_child(h)
		h.add_child(_ladrilho(str(inf["icone"]), 36.0))
		var nm: Label = PapelDiario.tinta(str(inf["nome"]), 18, PapelDiario.TINTA, "SemiBold")
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(nm)
		var seta: IconeInterface = IconeInterface.novo("seta_dir", PapelDiario.TINTA_FRACA, 14.0)
		seta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(seta)
		var siglas: Array = inf.get("atributos", [])
		for k in 2:
			if k == 1:
				var mais: Label = PapelDiario.tinta("+", 16, PapelDiario.TINTA_FRACA)
				mais.autowrap_mode = TextServer.AUTOWRAP_OFF
				mais.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				h.add_child(mais)
			var pl: Label = _pilula(str(siglas[k]) if k < siglas.size() else "—")
			pl.name = "Sigla%d" % (k + 1)
			h.add_child(pl)
		lista.add_child(_filete_tinta())


## Sigla do atributo numa plaquinha rebaixada ("—" enquanto a relação não existe).
func _pilula(texto: String) -> Label:
	var l: Label = TexturasDiario.rotulo(texto, 15, TexturasDiario.DOURADO if texto != "—" else TexturasDiario.CLARO_FRACO, "SemiBold")
	l.name = "Sigla"
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(58, 30)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.add_theme_stylebox_override("normal", TexturasDiario.placa("campo", Color.WHITE, Vector4(6, 2, 6, 2)))
	return l


# ---------------------------------------------------------------- páginas em branco e peças

func _pagina_em_branco(p: VBoxContainer, id: String) -> void:
	var nota: String = ""
	for c in CATEGORIAS:
		if str(c[0]) == id:
			nota = str(c[3])
	var vao := Control.new()
	vao.custom_minimum_size = Vector2(0, 24)
	p.add_child(vao)
	var cartao: CartaoDiario = CartaoDiario.com_faixa("", true)
	cartao.name = "CartaoEmBranco"
	cartao.custom_minimum_size = Vector2(minf(520.0, maxf(260.0, _largura_alvo - LARGURA_FORA_DA_FOLHA - 40.0)), 0)
	cartao.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.add_child(cartao)
	var v: VBoxContainer = cartao.get_node("Miolo")
	var t: Label = PapelDiario.tinta("Páginas ainda em branco.", 21, PapelDiario.TINTA, "SemiBold")
	t.name = "EmBranco"
	v.add_child(t)
	v.add_child(PapelDiario.traco(Color(PapelDiario.TINTA_TITULO, 0.5), 1.4, 200.0))
	v.add_child(_nota_papel(nota))


## Seção sobre o couro: título dourado espaçado e o traço se apagando.
func _secao(p: VBoxContainer, texto: String) -> void:
	if p.get_child_count() > 0:
		var vao := Control.new()
		vao.custom_minimum_size = Vector2(0, 10)
		p.add_child(vao)
	var t: Label = TexturasDiario.rotulo(texto.to_upper(), 15, TexturasDiario.DOURADO, "SemiBold")
	t.name = "Secao_" + texto.validate_node_name()
	t.add_theme_font_override("font", PapelDiario.fonte_espacada("SemiBold", 2))
	p.add_child(t)
	p.add_child(PapelDiario.traco(Color(TexturasDiario.OURO_VELHO, 0.55), 1.2))


## Seção dentro de um cartão de papel: ferrugem escura e o traço de pena.
func _secao_papel(p: VBoxContainer, texto: String) -> void:
	var t: Label = PapelDiario.tinta(texto.to_upper(), 14, PapelDiario.TINTA_TITULO, "SemiBold")
	t.name = "Secao_" + texto.validate_node_name()
	t.add_theme_font_override("font", PapelDiario.fonte_espacada("SemiBold", 2))
	p.add_child(t)
	p.add_child(PapelDiario.traco(Color(PapelDiario.TINTA_TITULO, 0.45), 1.2))


func _nota(texto: String) -> Label:
	return TexturasDiario.rotulo(texto, 15, TexturasDiario.CLARO_FRACO)


func _nota_papel(texto: String) -> Label:
	return PapelDiario.tinta(texto, 15, PapelDiario.TINTA_FRACA)


func _filete_tinta() -> ColorRect:
	var sep := ColorRect.new()
	sep.color = Color(PapelDiario.TINTA, 0.16)
	sep.custom_minimum_size = Vector2(0, 1)
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return sep


## Abas internas da categoria aberta, ao lado do título (Missões e Personagem): placas de couro, a aberta em latão.
func _montar_abas() -> void:
	for b in _abas.get_children():
		_abas.remove_child(b)
		b.queue_free()
	for s in SUBABAS.get(categoria, []):
		var b := Button.new()
		b.name = "Aba_" + str(s[0])
		b.text = str(s[1])
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_ALL
		b.custom_minimum_size = Vector2(144, 40)
		b.button_pressed = str(subaba.get(categoria, "")) == str(s[0])
		TexturasDiario.estilizar_placa(b, "couro", "ouro", 17, Vector4(18, 4, 18, 5))
		b.pressed.connect(mostrar_subaba.bind(str(s[0])))
		_abas.add_child(b)


# ---------------------------------------------------------------- montagem (refinamento artístico)

## Capa de couro com moldura de metal; cabeçalho com o título e a data numa etiqueta de papel; categorias em placas à
## esquerda com a bússola e a alça de couro embaixo; a categoria aberta num painel rebaixado à direita.
func _montar() -> void:
	raiz = Control.new()
	raiz.name = "Raiz"
	raiz.theme = PainelConfiguracoes.tema()
	raiz.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(raiz)
	_veu = ColorRect.new()
	_veu.name = "Veu"
	_veu.color = Color(0.02, 0.02, 0.02, 0.55)
	_veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veu.gui_input.connect(_ao_input_rodinha.bind(_veu))
	raiz.add_child(_veu)
	janela = CapaDiario.new()
	janela.name = "Janela"
	janela.gui_input.connect(_ao_input_rodinha.bind(janela))
	raiz.add_child(janela)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 26)
	m.add_theme_constant_override("margin_right", 24)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 20)
	janela.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	m.add_child(v)
	# cabeçalho: título claro, a data numa etiqueta de papel e o X numa placa
	var cab := HBoxContainer.new()
	cab.name = "Cabecalho"
	cab.add_theme_constant_override("separation", 12)
	v.add_child(cab)
	var tit: Label = TexturasDiario.rotulo("DIÁRIO DO SOBREVIVENTE", 28, Color("e6d6b2"), "SemiBold")
	tit.name = "TituloDiario"
	tit.add_theme_font_override("font", PapelDiario.fonte_espacada("SemiBold", 3))
	tit.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	tit.add_theme_constant_override("shadow_offset_y", 2)
	tit.autowrap_mode = TextServer.AUTOWRAP_OFF
	tit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tit.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(tit)
	_etiqueta = PanelContainer.new()
	_etiqueta.name = "Etiqueta"
	_etiqueta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_etiqueta.add_theme_stylebox_override("panel", TexturasDiario.caixa("etiqueta_papel", Vector4(14, 12, 18, 16), Vector4(22, 11, 28, 17)))
	cab.add_child(_etiqueta)
	subtitulo = PapelDiario.tinta("", 17, PapelDiario.TINTA, "SemiBold")
	subtitulo.name = "Subtitulo"
	subtitulo.autowrap_mode = TextServer.AUTOWRAP_OFF
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_etiqueta.add_child(subtitulo)
	cab.add_child(_botao_fechar())
	v.add_child(_barra_metal())
	# corpo: categorias | conteúdo
	var corpo := HBoxContainer.new()
	corpo.name = "Corpo"
	corpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	corpo.add_theme_constant_override("separation", 14)
	v.add_child(corpo)
	var nav := VBoxContainer.new()
	nav.name = "Navegacao"
	nav.custom_minimum_size = Vector2(LARGURA_NAV, 0)
	nav.add_theme_constant_override("separation", 8)
	corpo.add_child(nav)
	var cats := VBoxContainer.new()
	cats.name = "Categorias"
	cats.add_theme_constant_override("separation", 7)
	nav.add_child(cats)
	for c in CATEGORIAS:
		cats.add_child(_botao_categoria(c))
	nav.add_child(_decoracao())
	rodape = TexturasDiario.rotulo("", 13, Color(TexturasDiario.CLARO, 0.5))
	rodape.name = "Rodape"
	rodape.autowrap_mode = TextServer.AUTOWRAP_OFF
	rodape.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	rodape.clip_text = true
	nav.add_child(rodape)
	papel = PainelDiario.novo(0.62, true, Vector4(20, 14, 16, 16))
	papel.name = "Papel"
	papel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	papel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	corpo.add_child(papel)
	var folha := VBoxContainer.new()
	folha.add_theme_constant_override("separation", 4)
	papel.add_child(folha)
	_titulo_pagina = TexturasDiario.rotulo("", 30, Color("ecdcb8"), "SemiBold")
	_titulo_pagina.name = "TituloPagina"
	_titulo_pagina.add_theme_font_override("font", PapelDiario.fonte_espacada("SemiBold", 1))
	_titulo_pagina.add_theme_constant_override("shadow_offset_y", 2)
	_titulo_pagina.autowrap_mode = TextServer.AUTOWRAP_OFF
	_titulo_pagina.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var topo := HBoxContainer.new()
	topo.name = "Topo"
	topo.add_theme_constant_override("separation", 26)
	folha.add_child(topo)
	topo.add_child(_titulo_pagina)
	_abas = HBoxContainer.new()
	_abas.name = "Abas"
	_abas.add_theme_constant_override("separation", 4)
	_abas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(_abas)
	folha.add_child(PapelDiario.traco(Color(TexturasDiario.OURO_VELHO, 0.7), 2.0))
	var vao := Control.new()
	vao.custom_minimum_size = Vector2(0, 6)
	folha.add_child(vao)
	rolagem = ScrollContainer.new()
	rolagem.name = "Rolagem"
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolagem.follow_focus = true
	folha.add_child(rolagem)
	var folga := MarginContainer.new()             # respiro entre o conteúdo e a barra de rolagem
	folga.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	folga.add_theme_constant_override("margin_right", 14)
	rolagem.add_child(folga)
	var pilha := VBoxContainer.new()
	pilha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	folga.add_child(pilha)
	for c in CATEGORIAS:
		var p := VBoxContainer.new()
		p.name = "Pagina_" + str(c[0])
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.add_theme_constant_override("separation", 8)
		pilha.add_child(p)
		paginas[c[0]] = p


## X de fechar: a área clicável continua confortável (40x40) e o quadrado visível é menor (30x30), com o X centrado
## exatamente nele. Mesma placa de couro e metal; clareia ao passar o mouse e escurece ao apertar.
func _botao_fechar() -> Button:
	var x := Button.new()
	x.name = "Fechar"
	x.tooltip_text = "Fechar o diário"
	x.custom_minimum_size = Vector2(LADO_FECHAR, LADO_FECHAR)
	x.focus_mode = Control.FOCUS_NONE
	x.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for estado in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		x.add_theme_stylebox_override(estado, StyleBoxEmpty.new())
	x.pressed.connect(fechar)
	var placa := Control.new()
	placa.name = "Placa"
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.size = Vector2(PLACA_FECHAR, PLACA_FECHAR)
	placa.position = Vector2.ONE * (LADO_FECHAR - PLACA_FECHAR) * 0.5
	var estilos: Dictionary = {"normal": TexturasDiario.placa("couro"), "hover": TexturasDiario.placa("couro", Color(1.3, 1.24, 1.12)),
		"pressed": TexturasDiario.placa("couro", Color(0.8, 0.78, 0.75))}
	placa.draw.connect(func() -> void:
		var e: String = "pressed" if x.is_pressed() else ("hover" if x.is_hovered() else "normal")
		placa.draw_style_box(estilos[e], Rect2(Vector2.ZERO, placa.size)))
	for s in [x.mouse_entered, x.mouse_exited, x.button_down, x.button_up]:
		(s as Signal).connect(placa.queue_redraw)
	x.add_child(placa)
	var lado_x: float = 14.0
	var xi: IconeInterface = IconeInterface.novo("fechar", TexturasDiario.CLARO, lado_x)
	xi.name = "X"
	xi.size = Vector2(lado_x, lado_x)
	xi.position = Vector2.ONE * (PLACA_FECHAR - lado_x) * 0.5
	placa.add_child(xi)
	return x


## Barra de metal sob o cabeçalho, com um rebite em cada ponta.
func _barra_metal() -> Control:
	var t := Control.new()
	t.custom_minimum_size = Vector2(0, 12)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.draw.connect(func() -> void:
		var w: float = t.size.x
		t.draw_rect(Rect2(0, 3, w, 7), Color(0, 0, 0, 0.55), true)
		t.draw_rect(Rect2(0, 4, w, 4), Color("3a3631"), true)
		t.draw_line(Vector2(0, 4.5), Vector2(w, 4.5), Color(1, 0.92, 0.8, 0.18), 1.0)
		t.draw_line(Vector2(0, 8.5), Vector2(w, 8.5), Color(0, 0, 0, 0.6), 1.0)
		TexturasDiario.desenhar_rebite(t, Vector2(8, 6), 12.0)
		TexturasDiario.desenhar_rebite(t, Vector2(w - 8, 6), 12.0))
	return t


## Decoração da coluna das categorias: uma alça de couro com fivela e a bússola (só se houver espaço).
func _decoracao() -> Control:
	var d := Control.new()
	d.name = "Decoracao"
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.clip_contents = true
	d.resized.connect(d.queue_redraw)
	d.draw.connect(func() -> void:
		if d.size.y < 110.0:
			return
		var lado: float = minf(150.0, minf(d.size.y - 14.0, d.size.x * 0.6))
		var ya: float = d.size.y - lado * 0.62 - 26.0
		TexturasDiario.desenhar_alca(d, Rect2(Vector2(-6, ya), Vector2(d.size.x + 12, 28)), false)
		var fx: float = d.size.x * 0.2                  # fivela de metal: aro, sombra, brilho e a lingueta
		var aro := Rect2(fx, ya - 7, 28, 42)
		d.draw_rect(Rect2(aro.position + Vector2(2, 3), aro.size), Color(0, 0, 0, 0.5), false, 6.0)
		d.draw_rect(aro, Color("4a453e"), false, 6.0)
		d.draw_rect(aro.grow(-1.5), Color("8d8678"), false, 2.5)
		d.draw_line(aro.position + Vector2(-1, -2), Vector2(aro.end.x + 1, aro.position.y - 2), Color(1, 0.95, 0.85, 0.3), 1.0)
		d.draw_line(Vector2(aro.position.x + 2, ya + 14), Vector2(aro.end.x + 14, ya + 14), Color(0, 0, 0, 0.5), 4.0)
		d.draw_line(Vector2(aro.position.x + 2, ya + 13), Vector2(aro.end.x + 14, ya + 13), Color("a8a090"), 2.5)
		TexturasDiario.desenhar_rebite(d, Vector2(aro.end.x + 26, ya + 14), 12.0)
		var t: Texture2D = TexturasDiario.tex("bussola")
		if t != null:
			d.draw_texture_rect(t, Rect2(Vector2(d.size.x - lado - 4.0, d.size.y - lado - 2.0), Vector2(lado, lado)), false))
	return d


## Ícone da categoria (sem aro: a placa já é a moldura). O nó "Selo" guarda se está aceso.
func _selo(icone: String, cor: Color, lado: float) -> Control:
	var s := Control.new()
	s.name = "Selo"
	s.custom_minimum_size = Vector2(lado, lado)
	s.size = Vector2(lado, lado)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.set_meta("aceso", false)
	var ic: IconeInterface = IconeInterface.novo(icone, cor, lado * 0.72)
	ic.name = "Icone"
	ic.size = ic.custom_minimum_size
	ic.position = ((Vector2(lado, lado) - ic.size) * 0.5).floor()
	s.add_child(ic)
	return s


## Categoria da navegação: placa de couro com o ícone e o nome; a aberta em latão. Futura: apagada, com a etiqueta
## "em breve" (o porquê fica na dica).
func _botao_categoria(c: Array) -> Button:
	var b := Button.new()
	b.name = "Cat_" + str(c[0])
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(0, 52)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text = "        " + str(c[1]).to_upper()
	var futura: bool = str(c[3]) != ""
	TexturasDiario.estilizar_placa(b, "couro", "ouro", 16, Vector4(12, 4, 10, 4))
	if futura:
		for k in ["font_color", "font_focus_color"]:
			b.add_theme_color_override(k, Color(TexturasDiario.CLARO, 0.42))
		b.add_theme_color_override("font_hover_color", Color(TexturasDiario.CLARO, 0.62))
		var eb: Label = TexturasDiario.rotulo("em breve", 11, Color(TexturasDiario.CLARO, 0.55), "Medium")
		eb.name = "EmBreve"
		eb.autowrap_mode = TextServer.AUTOWRAP_OFF
		var pilula := StyleBoxFlat.new()
		pilula.bg_color = Color(0, 0, 0, 0.4)
		pilula.border_color = Color(TexturasDiario.OURO_VELHO, 0.3)
		pilula.set_border_width_all(1)
		pilula.set_corner_radius_all(9)
		pilula.content_margin_left = 5
		pilula.content_margin_right = 5
		eb.add_theme_stylebox_override("normal", pilula)
		eb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		eb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		eb.anchor_left = 1.0
		eb.anchor_right = 1.0
		eb.anchor_top = 0.5
		eb.anchor_bottom = 0.5
		eb.offset_left = -90.0
		eb.offset_right = -38.0
		eb.offset_top = -10.0
		eb.offset_bottom = 10.0
		eb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(eb)
	var tecla: Label = TexturasDiario.rotulo("", 12, Color(TexturasDiario.CLARO, 0.7), "SemiBold")
	tecla.name = "Tecla"                               # tecla do atalho (a configurada), discreta à direita
	tecla.autowrap_mode = TextServer.AUTOWRAP_OFF
	tecla.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tecla.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tecla.add_theme_stylebox_override("normal", TexturasDiario.placa("campo", Color.WHITE, Vector4(3, 0, 3, 1)))
	tecla.anchor_left = 1.0
	tecla.anchor_right = 1.0
	tecla.anchor_top = 0.5
	tecla.anchor_bottom = 0.5
	tecla.offset_left = -33.0
	tecla.offset_right = -9.0
	tecla.offset_top = -11.0
	tecla.offset_bottom = 11.0
	tecla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tecla)
	var selo: Control = _selo(str(c[2]), Color(TexturasDiario.CLARO, 0.36 if futura else 0.82), 32.0)
	selo.position = Vector2(12, 10)
	b.add_child(selo)
	b.pressed.connect(mostrar_categoria.bind(str(c[0])))
	botoes_categoria[c[0]] = b
	return b
