class_name HudJogo
extends CanvasLayer
## HUD em jogo do Afterkin 3D (M3D-02.5A; revisão completa em 08/12/2026, alvo AFTERKIN_VISUAL_TARGET_GAMEPLAY_01.png).
## Base 1920×1080 (o projeto estica canvas_items: toda tela 16:9 vira 1920×1080 lógicos; a escala própria encolhe isso):
##  - superior esquerdo: retrato circular (provisório) com o espaço do nível embaixo, e as barras de vida, fome,
##    sede (sol no vampiro), fôlego e fadiga ao lado, com o espaço reservado da futura barra de XP (M3D-03);
##    à direita delas, as condições (ícone + nome, conforme o que o personagem sabe);
##  - superior direito: minimapa circular com a bússola; encostada embaixo, a cápsula da fase e da hora, com a
##    temperatura logo abaixo; e, depois, o objetivo atual. O "Dia N" aparece no alto, no centro, e some (~15 s);
##  - inferior esquerdo: barra de acesso rápido (configurações, inventário, fabricação, mapa, diário);
##  - inferior direito: equipamento na mão, munição e arremessável, e o bloco 2×2 das habilidades F1–F4;
##  - centro inferior: 8 atalhos de itens (1–8) numa placa; o item na mão fica com o destaque dourado.
## Escala própria (EscalaInterface: 80–150%): a raiz é encolhida e ampliada (Control.scale); _reorganizar acomoda o
## que depende de largura (condições, relógio, objetivo e a barra de atalhos). Nunca muda a escala escolhida.
## Só lê (EstadoHud, Jogadores, Relogio); nada de regra de jogo aqui. Os nós são criados uma vez e atualizados
## INTERVALO vezes por segundo, sem recriar nada.

const INTERVALO: float = 0.1
const INTERVALO_MARCADORES: float = 0.25
# Medidas a 100% (base 1920×1080).
const LADO_MAPA: float = 200.0
const LADO_RETRATO: float = 92.0
const LADO_ATALHO: float = 64.0
const LADO_HABILIDADE: float = 58.0
const VAO_SLOT: float = 6.0
const MARGEM_PLACA: float = 6.0                ## respiro entre a placa e os slots
const BARRA: Vector2 = Vector2(226.0, 10.0)
const BARRA_VIDA: Vector2 = Vector2(240.0, 14.0)
const ICONE_BARRA: float = 13.0
const SEP_BARRAS: int = 3
const PAD_PLACA: float = 6.0
const ICONE_FASE: float = 22.0
const FONTE_HORA: int = 20
const FONTE_AVISO_DIA: int = 30
## "Dia N" no alto: aparece devagar, fica e some devagar (Victor, 08/12/2026: cerca de 15 s ao todo).
const AVISO_DIA_ENTRA: float = 2.0
const AVISO_DIA_FICA: float = 11.0
const AVISO_DIA_SAI: float = 2.5
const ICONE_TERMO: float = 16.0
const FONTE_TEMP: int = 15
const LADO_EQUIP: float = 72.0
const LADO_ARREMESSO: float = 46.0
const FONTE_MUNICAO: int = 24
const FONTE_EQUIP: int = 16
const ICONE_COND: float = 18.0
const FONTE_COND: int = 15
const FONTE_OBJ_TITULO: int = 17
const FONTE_OBJ_TEXTO: int = 15
const LARGURA_OBJ: float = 200.0
const MAX_ITENS_OBJ: int = 5
const VAO: float = 16.0                        ## folga mínima entre blocos vizinhos
const MAX_CONDICOES: int = 10
## Topo (a partir de baixo, a 100%) da placa dos atalhos: dicas e avisos ficam acima disto.
const TOPO_ATALHOS: float = TemaAfterkin.MARGEM_INFERIOR + LADO_ATALHO + 2.0 * MARGEM_PLACA

@export var objetivo_titulo: String = ""
@export_multiline var objetivo_texto: String = ""

var raiz: Control
var minimapa: MinimapaHud
var retrato: RetratoHud
var barra_rapida: BarraRapidaHud
var atalhos: Array[SlotHud] = []
var habilidades: Array[SlotHud] = []
var escala: float = -1.0                       ## a escala aplicada agora
var _personagem: Control
var _objetivo: PanelContainer
var _obj_titulo: Label
var _obj_itens: VBoxContainer
var _obj_texto: String = ""               ## texto completo do objetivo (o painel mostra até MAX_ITENS_OBJ linhas)
var obj_btn_minimizar: BotaoRapido
var obj_btn_fechar: BotaoRapido
var missoes_recolhidas: bool = false
var missoes_fechadas: bool = false
var _condicoes: HFlowContainer
var _relogio: PanelContainer
var _equipamento: HBoxContainer
var _atalhos: PanelContainer
var _habilidades: PanelContainer
var _xp: Control
var _barras: Dictionary = {}               ## posição -> {icone, barra, valor}
var _linhas_cond: Array = []               ## [{caixa, icone, texto}]
var _fase: IconeHud
var _aviso_dia: Label
var _dia_anunciado: int = -1
var _tween_dia: Tween
var _hora: Label
var _temp: Label
var _eq_nome: Label
var _eq_municao: Label
var _eq_slot: SlotHud
var _arremesso: SlotHud
var _arremesso_qtd: Label
var _larg_equip: float = -1.0
var _alt_relogio: float = -1.0
var _acc: float = 1.0
var _acc_marc: float = 1.0
var _acc_teclas: float = 1.0


## Altura (px de tela da base 1080) do topo das barras de atalhos, já com a escala: as dicas ficam acima disto.
static func topo_atalhos() -> float:
	return TOPO_ATALHOS * EscalaInterface.valor


func _ready() -> void:
	layer = 50
	add_to_group("hud_jogo")
	Controles.iniciar()
	EscalaInterface.carregar()
	PreferenciasJogo.carregar()
	raiz = Control.new()
	raiz.name = "Raiz"
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.theme = TemaAfterkin.tema_hud()
	add_child(raiz)
	_montar_personagem()
	_montar_condicoes()
	_montar_mapa_e_relogio()
	_montar_objetivo()
	_montar_barra_rapida()
	_montar_habilidades()
	_montar_equipamento()
	_montar_atalhos()
	definir_objetivo(objetivo_titulo, objetivo_texto)
	get_viewport().size_changed.connect(_aplicar_escala.bind(true))
	_aplicar_escala(true)


# --- escala e reorganização ---

## A raiz ocupa a tela dividida pela escala e é ampliada de volta: margens, fontes e blocos crescem juntos.
func _aplicar_escala(forcar: bool = false) -> void:
	var e: float = EscalaInterface.valor
	if e == escala and not forcar:
		return
	escala = e
	raiz.scale = Vector2(e, e)
	raiz.position = Vector2.ZERO
	raiz.size = get_viewport().get_visible_rect().size / e
	_reorganizar()


## O que depende da largura: condições entre as barras e o mapa, relógio centrado sob o mapa, objetivo abaixo dele
## e os atalhos centralizados (andam para o vão livre se encostariam na barra rápida ou no equipamento).
func _reorganizar() -> void:
	var largura: float = raiz.size.x
	var m: float = TemaAfterkin.MARGEM
	var x_cond: float = m + _personagem.custom_minimum_size.x + VAO
	var fim_cond: float = largura - m - LADO_MAPA - VAO
	_condicoes.offset_left = x_cond
	_condicoes.offset_right = maxf(x_cond + 120.0, fim_cond)
	var rel: Vector2 = _relogio.get_combined_minimum_size()
	var centro: float = -m - LADO_MAPA * 0.5
	_relogio.offset_right = minf(-m, centro + rel.x * 0.5)
	_relogio.offset_left = _relogio.offset_right - rel.x
	_relogio.offset_top = m + LADO_MAPA - 16.0
	_relogio.offset_bottom = _relogio.offset_top + rel.y
	_alt_relogio = rel.y
	_objetivo.offset_top = _relogio.offset_bottom + 62.0          # bem afastado da temperatura (Victor, 08/12/2026)
	_objetivo.offset_bottom = _objetivo.offset_top
	var esq: float = m + BarraRapidaHud.LADO + VAO
	var dir: float = largura - m - _habilidades.get_combined_minimum_size().x - VAO - _equipamento.get_combined_minimum_size().x - VAO
	var w: float = _atalhos.get_combined_minimum_size().x
	var x: float = clampf((largura - w) * 0.5, esq, maxf(esq, dir - w))
	_atalhos.offset_left = x - largura * 0.5
	_atalhos.offset_right = _atalhos.offset_left + w


# --- montagem (uma vez) ---

func _caixa(v: bool, preset: int, esq: float, topo: float, cresce_h: int, cresce_v: int) -> BoxContainer:
	var b: BoxContainer = VBoxContainer.new() if v else HBoxContainer.new()
	b.set_anchors_preset(preset)
	b.offset_left = esq
	b.offset_right = esq
	b.offset_top = topo
	b.offset_bottom = topo
	b.grow_horizontal = cresce_h
	b.grow_vertical = cresce_v
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(b)
	return b


## Placa atrás de um grupo: grafite translúcido com moldura de metal gasto (a mesma linguagem dos slots).
func _placa(nome: String, margem: float = MARGEM_PLACA, alfa: float = 0.62) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = nome
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st: StyleBoxFlat = TemaAfterkin.painel(Color(TemaAfterkin.GRAFITE, alfa), Color(0, 0, 0, 0), margem)
	st.set_border_width_all(0)
	p.add_theme_stylebox_override("panel", st)
	p.draw.connect(func() -> void: TemaAfterkin.moldura(p, Rect2(Vector2.ZERO, p.size), Color(TemaAfterkin.METAL_CLARO, 0.75), 9.0))
	raiz.add_child(p)
	return p


func _fundo_texto(margem_h: float, margem_v: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = TemaAfterkin.FUNDO_TEXTO
	s.content_margin_left = margem_h
	s.content_margin_right = margem_h
	s.content_margin_top = margem_v
	s.content_margin_bottom = margem_v
	s.set_corner_radius_all(2)
	return s


## Retrato e status no estilo da referência (rev. 2, 08/12/2026): o retrato com aro de metal fica por cima da ponta
## esquerda de uma placa escura, de onde saem as cinco barras (chanfradas, sem números); o ícone sólido de cada
## necessidade fica na frente (à direita) da barra. Embaixo do retrato, o nível (M3D-03; em DEV, "Nv. —").
func _montar_personagem() -> void:
	var m: float = TemaAfterkin.MARGEM
	_personagem = Control.new()
	_personagem.name = "Personagem"
	_personagem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_personagem.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_personagem.position = Vector2(m, m)
	raiz.add_child(_personagem)
	var c := VBoxContainer.new()
	c.name = "Barras"
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_theme_constant_override("separation", SEP_BARRAS)
	c.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	for i in 5:
		var h := HBoxContainer.new()
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_theme_constant_override("separation", 6)
		var b := BarraHud.new()
		b.custom_minimum_size = BARRA_VIDA if i == 0 else BARRA
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ic: IconeHud = IconeHud.novo("", TemaAfterkin.TEXTO, ICONE_BARRA)
		ic.espessura = 1.7
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
		h.add_child(ic)
		c.add_child(h)
		_barras[i] = {"icone": ic, "barra": b}
	_xp = Control.new()                         # espaço reservado da barra de XP (M3D-03): sem dado, não desenha
	_xp.name = "Experiencia"
	_xp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_xp.custom_minimum_size = Vector2(BARRA.x, 3.0)
	c.add_child(_xp)
	_personagem.add_child(c)
	retrato = RetratoHud.new()                  # depois das barras: o aro fica por cima da ponta da placa
	retrato.name = "Retrato"
	retrato.size = Vector2(LADO_RETRATO, LADO_RETRATO)
	_personagem.add_child(retrato)
	retrato.nivel = "—" if Dev.ativo() else ""     # o nível faz parte do retrato (aba escura sob o aro); M3D-03
	# medidas fixas (sem depender do tema): a placa fica centrada na altura do retrato
	var alt_barras: float = BARRA_VIDA.y + 4.0 * maxf(BARRA.y, ICONE_BARRA) + 5.0 * SEP_BARRAS + 3.0
	var alt_placa: float = alt_barras + PAD_PLACA * 2.0
	var topo: float = maxf(0.0, (LADO_RETRATO - alt_placa) * 0.5)
	c.position = Vector2(LADO_RETRATO + 2.0, topo + PAD_PLACA)
	var fim: float = LADO_RETRATO + 2.0 + BARRA_VIDA.x + 6.0 + ICONE_BARRA + PAD_PLACA + 12.0
	_personagem.custom_minimum_size = Vector2(fim, LADO_RETRATO + 22.0)
	_personagem.size = _personagem.custom_minimum_size
	_personagem.draw.connect(_desenhar_placa_status.bind(Rect2(LADO_RETRATO * 0.5, topo, fim - LADO_RETRATO * 0.5, alt_placa)))


## Placa escura das barras com aro de metal gasto e ponta direita chanfrada (a esquerda some sob o retrato).
func _desenhar_placa_status(r: Rect2) -> void:
	var ch: float = 12.0
	var pts := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), Vector2(r.end.x - ch, r.end.y), Vector2(r.position.x, r.end.y)])
	_personagem.draw_colored_polygon(pts, Color(TemaAfterkin.GRAFITE, 0.8))
	var borda := pts.duplicate()
	borda.append(pts[0])
	_personagem.draw_polyline(borda, Color(0, 0, 0, 0.85), 2.0, true)
	_personagem.draw_line(pts[0] + Vector2(0, 1.5), pts[1] + Vector2(-1, 1.5), Color(TemaAfterkin.METAL_CLARO, 0.45), 1.0, true)
	_personagem.draw_line(pts[1] + Vector2(-1, 1.5), pts[2] + Vector2(-1, -1), Color(TemaAfterkin.METAL_CLARO, 0.25), 1.0, true)


func _montar_condicoes() -> void:
	var m: float = TemaAfterkin.MARGEM
	_condicoes = HFlowContainer.new()
	_condicoes.name = "Condicoes"
	_condicoes.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_condicoes.offset_top = m
	_condicoes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_condicoes.add_theme_constant_override("h_separation", 6)
	_condicoes.add_theme_constant_override("v_separation", 6)
	raiz.add_child(_condicoes)
	for i in MAX_CONDICOES:
		var fundo := PanelContainer.new()
		fundo.add_theme_stylebox_override("panel", _fundo_texto(8.0, 3.0))
		fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		var ic: IconeHud = IconeHud.novo("", TemaAfterkin.TEXTO, ICONE_COND)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var t: Label = TemaAfterkin.rotulo("", FONTE_COND, TemaAfterkin.TEXTO)
		t.add_theme_font_override("font", TemaAfterkin.fonte_hud_media())
		h.add_child(ic)
		h.add_child(t)
		fundo.add_child(h)
		fundo.visible = false
		_condicoes.add_child(fundo)
		_linhas_cond.append({"caixa": fundo, "icone": ic, "texto": t})


func _montar_mapa_e_relogio() -> void:
	var m: float = TemaAfterkin.MARGEM
	minimapa = MinimapaHud.new()
	minimapa.name = "Minimapa"
	minimapa.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	minimapa.offset_left = -m - LADO_MAPA
	minimapa.offset_right = -m
	minimapa.offset_top = m
	minimapa.offset_bottom = m + LADO_MAPA
	raiz.add_child(minimapa)
	# cápsula sob o mapa, encostada no aro (como a referência): ícone da fase e a hora; a temperatura logo abaixo
	_relogio = PanelContainer.new()
	_relogio.name = "Relogio"
	_relogio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_relogio.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_relogio.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	raiz.add_child(_relogio)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 3)
	var capsula := PanelContainer.new()
	capsula.name = "Capsula"
	capsula.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capsula.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.05, 0.05, 0.045, 0.92)
	st.border_color = Color(TemaAfterkin.METAL_CLARO, 0.55)
	st.set_border_width_all(1)
	st.set_corner_radius_all(16)
	st.content_margin_left = 12.0
	st.content_margin_right = 14.0
	st.content_margin_top = 3.0
	st.content_margin_bottom = 3.0
	st.shadow_color = Color(0, 0, 0, 0.45)
	st.shadow_size = 3
	capsula.add_theme_stylebox_override("panel", st)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 8)
	_fase = IconeHud.novo("fase_2", TemaAfterkin.OURO.lightened(0.15), ICONE_FASE)
	_fase.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hora = TemaAfterkin.rotulo("--:--", FONTE_HORA, TemaAfterkin.TEXTO)
	_hora.add_theme_font_override("font", TemaAfterkin.fonte_hud(true))
	h.add_child(_fase)
	h.add_child(_hora)
	capsula.add_child(h)
	var h2 := HBoxContainer.new()
	h2.name = "Temperatura"
	h2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h2.alignment = BoxContainer.ALIGNMENT_CENTER
	h2.add_theme_constant_override("separation", 4)
	var term: IconeHud = IconeHud.novo("termometro", Color(TemaAfterkin.TEXTO, 0.8), ICONE_TERMO)
	term.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_temp = TemaAfterkin.rotulo("-- °C", FONTE_TEMP, Color(TemaAfterkin.TEXTO, 0.9))
	_temp.add_theme_font_override("font", TemaAfterkin.fonte_hud_media())
	h2.add_child(term)
	h2.add_child(_temp)
	col.add_child(capsula)
	col.add_child(h2)
	_relogio.add_child(col)
	# o dia não fica fixo: aparece no alto, no centro, ao entrar na partida e quando o dia vira (_anunciar_dia)
	_aviso_dia = TemaAfterkin.rotulo("", FONTE_AVISO_DIA, Color(TemaAfterkin.TEXTO, 0.95))
	_aviso_dia.name = "AvisoDia"
	_aviso_dia.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_aviso_dia.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_aviso_dia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso_dia.offset_top = m + 24.0
	_aviso_dia.add_theme_constant_override("outline_size", 4)
	_aviso_dia.add_theme_font_override("font", TemaAfterkin.fonte_hud(true))
	_aviso_dia.modulate.a = 0.0
	raiz.add_child(_aviso_dia)


## Objetivo atual sob o relógio, como a referência (rev. 2): fundo escuro discreto, título em dourado e cada linha
## do texto como um item com a caixinha. As caixas só se marcam quando houver o sistema de missões (M3D-07).
func _montar_objetivo() -> void:
	var m: float = TemaAfterkin.MARGEM
	_objetivo = PanelContainer.new()
	_objetivo.name = "Objetivo"
	_objetivo.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_objetivo.offset_left = -m
	_objetivo.offset_right = -m
	_objetivo.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_objetivo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.03, 0.03, 0.028, 0.5)
	st.set_corner_radius_all(3)
	st.content_margin_left = 12.0
	st.content_margin_right = 12.0
	st.content_margin_top = 6.0
	st.content_margin_bottom = 8.0
	_objetivo.add_theme_stylebox_override("panel", st)
	raiz.add_child(_objetivo)
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 4)
	_obj_titulo = TemaAfterkin.rotulo("", FONTE_OBJ_TITULO, Color("f0c53d"))
	_obj_titulo.add_theme_font_override("font", TemaAfterkin.fonte_hud(true))
	_obj_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# "-" recolhe (fica só o título) e "x" fecha; fechado, volta pelo diário de missões (J, na C3) e, até lá, pelas
	# configurações ("Mostrar o painel de missões"). Os mesmos botões da barra de acesso rápido.
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 6)
	topo.add_child(_obj_titulo)
	obj_btn_minimizar = BotaoRapido.novo("minimizar_missoes", "menos", BarraRapidaHud.LADO_CONTROLE, "Recolher o painel de missões")
	obj_btn_fechar = BotaoRapido.novo("fechar_missoes", "fechar", BarraRapidaHud.LADO_CONTROLE, "Fechar o painel de missões (volta pelo diário de missões)")
	for b in [obj_btn_minimizar, obj_btn_fechar]:
		(b as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		topo.add_child(b)
	obj_btn_minimizar.pressed.connect(func() -> void: recolher_missoes(not missoes_recolhidas))
	obj_btn_fechar.pressed.connect(fechar_missoes)
	c.add_child(topo)
	_obj_itens = VBoxContainer.new()
	_obj_itens.add_theme_constant_override("separation", 3)
	for i in MAX_ITENS_OBJ:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		var caixa := Control.new()
		caixa.custom_minimum_size = Vector2(13.0, 13.0)
		caixa.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		caixa.draw.connect(func() -> void:
			caixa.draw_rect(Rect2(Vector2(0.5, 0.5), caixa.size - Vector2(1, 1)), Color(0, 0, 0, 0.45), true)
			caixa.draw_rect(Rect2(Vector2(0.5, 0.5), caixa.size - Vector2(1, 1)), Color(TemaAfterkin.TEXTO, 0.75), false, 1.5))
		var t: Label = TemaAfterkin.rotulo("", FONTE_OBJ_TEXTO, Color(TemaAfterkin.TEXTO, 0.92))
		t.custom_minimum_size.x = LARGURA_OBJ
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.add_child(caixa)
		h.add_child(t)
		h.visible = false
		_obj_itens.add_child(h)
	c.add_child(_obj_itens)
	_objetivo.add_child(c)


func _montar_barra_rapida() -> void:
	var m: float = TemaAfterkin.MARGEM
	barra_rapida = BarraRapidaHud.new()
	barra_rapida.name = "BarraRapida"
	barra_rapida.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	barra_rapida.offset_left = m
	barra_rapida.base_inferior = -TemaAfterkin.MARGEM_INFERIOR
	barra_rapida.grow_vertical = Control.GROW_DIRECTION_BEGIN
	raiz.add_child(barra_rapida)
	barra_rapida.acionado.connect(_acionar)
	if PreferenciasJogo.barra_ao_iniciar:
		barra_rapida.expandir()
	else:
		barra_rapida.fechar()


## Habilidades F1–F4: bloco próprio 2×2 no canto inferior direito (aprovado no playtest de 08/12/2026). Sem sistema
## de habilidades ainda (M3D-03): todas ficam bloqueadas, com o cadeado.
func _montar_habilidades() -> void:
	var m: float = TemaAfterkin.MARGEM
	_habilidades = _placa("Habilidades")
	_habilidades.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_habilidades.offset_left = -m
	_habilidades.offset_right = -m
	_habilidades.offset_top = -TemaAfterkin.MARGEM_INFERIOR
	_habilidades.offset_bottom = -TemaAfterkin.MARGEM_INFERIOR
	_habilidades.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_habilidades.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", int(VAO_SLOT))
	g.add_theme_constant_override("v_separation", int(VAO_SLOT))
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 4:
		var s: SlotHud = SlotHud.novo(LADO_HABILIDADE)
		s.definir_estado(SlotHud.Estado.BLOQUEADA)
		habilidades.append(s)
		g.add_child(s)
	_habilidades.add_child(g)


## Equipamento à esquerda das habilidades, alinhado embaixo: munição e nome, o slot da mão e o arremessável (G).
func _montar_equipamento() -> void:
	var m: float = TemaAfterkin.MARGEM
	var larg_hab: float = 2.0 * LADO_HABILIDADE + VAO_SLOT + 2.0 * MARGEM_PLACA
	_equipamento = _caixa(false, Control.PRESET_BOTTOM_RIGHT, -m - larg_hab - VAO, -TemaAfterkin.MARGEM_INFERIOR, Control.GROW_DIRECTION_BEGIN, Control.GROW_DIRECTION_BEGIN) as HBoxContainer
	_equipamento.name = "Equipamento"
	_equipamento.alignment = BoxContainer.ALIGNMENT_END
	_equipamento.add_theme_constant_override("separation", 10)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_END
	v.size_flags_vertical = Control.SIZE_SHRINK_END
	v.add_theme_constant_override("separation", -2)
	_eq_municao = TemaAfterkin.rotulo("", FONTE_MUNICAO, TemaAfterkin.TEXTO)
	_eq_municao.add_theme_font_override("font", TemaAfterkin.fonte_hud(true))
	_eq_municao.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_eq_nome = TemaAfterkin.rotulo("Mãos livres", FONTE_EQUIP, Color(TemaAfterkin.TEXTO, 0.85))
	_eq_nome.add_theme_font_override("font", TemaAfterkin.fonte_hud_media())
	_eq_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(_eq_municao)
	v.add_child(_eq_nome)
	_eq_slot = SlotHud.novo(LADO_EQUIP)
	_eq_slot.size_flags_vertical = Control.SIZE_SHRINK_END
	var v2 := VBoxContainer.new()
	v2.alignment = BoxContainer.ALIGNMENT_END
	v2.size_flags_vertical = Control.SIZE_SHRINK_END
	v2.add_theme_constant_override("separation", 0)
	_arremesso_qtd = TemaAfterkin.rotulo("—", FONTE_EQUIP - 2, Color(TemaAfterkin.TEXTO, 0.7))
	_arremesso_qtd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_arremesso = SlotHud.novo(LADO_ARREMESSO, "G", true)          # arremessáveis: espaço preparado (M3D-03)
	v2.add_child(_arremesso_qtd)
	v2.add_child(_arremesso)
	_equipamento.add_child(v)
	_equipamento.add_child(_eq_slot)
	_equipamento.add_child(v2)


func _montar_atalhos() -> void:
	_atalhos = _placa("Atalhos")
	_atalhos.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_atalhos.offset_top = -TemaAfterkin.MARGEM_INFERIOR
	_atalhos.offset_bottom = -TemaAfterkin.MARGEM_INFERIOR
	_atalhos.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_atalhos.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var bar := HBoxContainer.new()
	bar.name = "Itens"
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", int(VAO_SLOT))
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 8:
		var s2: SlotHud = SlotHud.novo(LADO_ATALHO)
		atalhos.append(s2)
		bar.add_child(s2)
	_atalhos.add_child(bar)
	_atualizar_teclas()


# --- barra de acesso rápido ---

## Clique num ícone: só o que já existe. Configurações abre direto a tela de configurações do menu de pausa (o ESC
## continua com a hierarquia dele); inventário, fabricação e diário fazem o mesmo que I, B e J.
func _acionar(id: String) -> void:
	match id:
		"configuracoes":
			var pausa: Node = get_tree().get_first_node_in_group("menu_pausa")
			if pausa != null:
				pausa.call("abrir_configuracoes")
		"inventario", "fabricacao":
			var tela: Node = get_tree().get_first_node_in_group("tela_inventario")
			if tela != null:
				tela.call("alternar_aba", 0 if id == "inventario" else 1)
		"diario":
			var diario: Node = get_tree().get_first_node_in_group("tela_diario")
			if diario != null:
				diario.call("alternar")


## Volta a mostrar a barra (expandida) sem reiniciar a partida: as configurações chamam isto.
func restaurar_barra() -> void:
	barra_rapida.expandir()


## Painel de missões: recolher deixa só o título (o "-" vira "abrir"); fechar esconde até "Ativar painel de missões".
func recolher_missoes(v: bool) -> void:
	missoes_recolhidas = v
	_obj_itens.visible = not v
	obj_btn_minimizar._icone.tipo = "mais" if v else "menos"
	obj_btn_minimizar.tooltip_text = "Abrir o painel de missões" if v else "Recolher o painel de missões"
	_encostar_objetivo()
	_encostar_objetivo.call_deferred()            # de novo depois que o tamanho mínimo do conteúdo se atualizar


## Mantém o painel encostado na margem direita (alinhado ao minimapa): ao recolher, ele encolhe para a direita.
func _encostar_objetivo() -> void:
	_objetivo.offset_left = _objetivo.offset_right
	_objetivo.offset_bottom = _objetivo.offset_top


func fechar_missoes() -> void:
	missoes_fechadas = true
	_objetivo.visible = false


## Volta o painel aberto e completo (diário de missões na C3; hoje pelas configurações).
func ativar_painel_missoes() -> void:
	missoes_fechadas = false
	_objetivo.visible = _obj_titulo.text != "" or _obj_itens.get_children().any(func(h: Control) -> bool: return h.visible)
	recolher_missoes(false)


## Objetivo atual, a mesma fonte do painel de missões (o diário lê daqui, sem cópia): {titulo, linhas}.
func objetivo_atual() -> Dictionary:
	var linhas: Array[String] = []
	for l in _obj_texto.strip_edges().split("\n", false):
		if l.strip_edges() != "":
			linhas.append(l.strip_edges())
	return {"titulo": _obj_titulo.text, "linhas": linhas}


## Estado do painel de missões na HUD: "vazio" (sem objetivo), "fechado", "recolhido" ou "visivel".
func estado_painel_missoes() -> String:
	if missoes_fechadas:
		return "fechado"
	if _obj_titulo.text == "" and _obj_texto.strip_edges() == "":
		return "vazio"
	return "recolhido" if missoes_recolhidas else "visivel"


## Nível e XP (M3D-03): a apresentação está pronta; ninguém chama ainda, porque não há dado real.
func definir_progressao(nivel: int, fracao_xp: float) -> void:
	retrato.nivel = str(nivel) if nivel > 0 else ""
	_xp.set_meta("fracao", clampf(fracao_xp, 0.0, 1.0))
	if not _xp.draw.is_connected(_desenhar_xp):
		_xp.draw.connect(_desenhar_xp)
	_xp.queue_redraw()


func _desenhar_xp() -> void:
	var r := Rect2(Vector2(ICONE_BARRA + 8.0, 0.0), Vector2(BARRA.x, _xp.size.y))
	_xp.draw_rect(r, Color(0, 0, 0, 0.6), true)
	_xp.draw_rect(Rect2(r.position, Vector2(r.size.x * float(_xp.get_meta("fracao", 0.0)), r.size.y)), TemaAfterkin.OURO, true)


# --- atualização ---

func definir_objetivo(titulo: String, texto: String) -> void:
	_obj_texto = texto
	_obj_titulo.text = titulo
	var linhas: PackedStringArray = texto.strip_edges().split("\n", false)
	for i in MAX_ITENS_OBJ:
		var h: HBoxContainer = _obj_itens.get_child(i)
		h.visible = i < linhas.size()
		if h.visible:
			(h.get_child(1) as Label).text = linhas[i].strip_edges()
	_objetivo.visible = (titulo != "" or texto != "") and not missoes_fechadas   # fechado pelo jogador continua fechado


func _process(delta: float) -> void:
	_aplicar_escala()
	var corpo: Node3D = Jogadores.local()
	var d: PersonagemDados = Jogadores.dados_de(corpo) if corpo != null else null
	if corpo != null:
		minimapa.centro_mundo = corpo.global_position
		if corpo is Jogador:
			minimapa.face = (corpo as Jogador).face
	minimapa.giro = EstadoHud.giro_da_camera(get_viewport().get_camera_3d())
	minimapa.norte_fixo = PreferenciasJogo.minimapa_norte_fixo
	minimapa.atualizar(delta)
	_acc += delta
	_acc_marc += delta
	_acc_teclas += delta
	if _acc_marc >= INTERVALO_MARCADORES and corpo != null:
		_acc_marc = 0.0
		minimapa.marcadores = _marcadores(corpo)
	if _acc_teclas >= 1.0:
		_acc_teclas = 0.0
		_atualizar_teclas()
	if _acc < INTERVALO:
		return
	_acc = 0.0
	atualizar_agora(d)


## Atualiza tudo já (os testes chamam direto).
func atualizar_agora(d: PersonagemDados) -> void:
	var rl: Dictionary = EstadoHud.relogio(Relogio.do_mundo)
	_fase.tipo = str(rl["icone"])
	if Relogio.do_mundo != null and Relogio.do_mundo.dia != _dia_anunciado:
		_dia_anunciado = Relogio.do_mundo.dia
		_anunciar_dia(str(rl["dia"]))
	_texto(_hora, str(rl["hora"]))
	_marcar_barra_rapida()
	if d == null:
		return
	retrato.especie = d.raca
	_texto(_temp, EstadoHud.temperatura(d))
	var bs: Array[Dictionary] = EstadoHud.barras(d)
	for i in bs.size():
		var x: Dictionary = bs[i]
		var w: Dictionary = _barras[i]
		(w["icone"] as IconeHud).tipo = str(x["icone"])
		(w["icone"] as IconeHud).cor = TemaAfterkin.ALERTA if bool(x["critico"]) else (x["cor"] as Color).lightened(0.35)
		var b: BarraHud = w["barra"]
		b.cor = x["cor"]
		b.definir(float(x["valor"]), bool(x["critico"]))
	var cs: Array[Dictionary] = EstadoHud.condicoes(d)
	for i in MAX_CONDICOES:
		var ln: Dictionary = _linhas_cond[i]
		var tem: bool = i < cs.size()
		(ln["caixa"] as Control).visible = tem
		if tem:
			_texto(ln["texto"], str(cs[i]["texto"]))
			(ln["icone"] as IconeHud).tipo = str(cs[i]["icone"])
			(ln["icone"] as IconeHud).cor = (cs[i]["cor"] as Color).lightened(0.15)
	for n in atalhos.size():                   # 02.5B: atalhos 1–8 apontam para itens reais da mochila
		var st: Dictionary = d.atalhos.estado(n, d.inventario) if n < Atalhos.QUANTIDADE else {}
		atalhos[n].definir_item(Itens.icone(str(st["id"])) if not st.is_empty() else null, int(st.get("qtd", 0)),
			st.is_empty() or bool(st["disponivel"]))
		atalhos[n].definir_selecionado(not st.is_empty() and bool(st["equipado"]))   # o item na mão: destaque dourado
	var eq: Dictionary = EstadoHud.equipamento(d)
	_texto(_eq_nome, str(eq["nome"]))
	_texto(_eq_municao, str(eq["municao"]))
	_eq_slot.definir_item(eq["icone"] as Texture2D)
	var larg: float = _equipamento.get_combined_minimum_size().x
	if larg != _larg_equip or _relogio.get_combined_minimum_size().y != _alt_relogio:   # larguras mudaram: reacomoda
		_larg_equip = larg
		_reorganizar()


## "Dia N" no alto, no centro: entra transparente → visível, fica e sai até sumir. Não bloqueia nada.
func _anunciar_dia(texto: String) -> void:
	_aviso_dia.text = "—  " + texto.to_upper() + "  —"
	if _tween_dia != null:
		_tween_dia.kill()
	_aviso_dia.modulate.a = 0.0
	_tween_dia = create_tween()
	_tween_dia.tween_property(_aviso_dia, "modulate:a", 1.0, AVISO_DIA_ENTRA).set_trans(Tween.TRANS_SINE)
	_tween_dia.tween_interval(AVISO_DIA_FICA)
	_tween_dia.tween_property(_aviso_dia, "modulate:a", 0.0, AVISO_DIA_SAI).set_trans(Tween.TRANS_SINE)


func _marcar_barra_rapida() -> void:
	var tela: Node = get_tree().get_first_node_in_group("tela_inventario")
	var id: String = ""
	if tela != null and (tela as CanvasLayer).visible:
		id = "inventario" if int(tela.get("aba")) == 0 else "fabricacao"
	var diario: Node = get_tree().get_first_node_in_group("tela_diario")
	if diario != null and (diario as CanvasLayer).visible:
		id = "diario"
	barra_rapida.marcar(id)


func _texto(l: Label, t: String) -> void:
	if l.text != t:
		l.text = t


func _atualizar_teclas() -> void:
	for i in atalhos.size():
		atalhos[i].definir_tecla(Controles.nome("atalho_%d" % (i + 1)))
	for i in habilidades.size():
		habilidades[i].definir_tecla(Controles.nome("habilidade_%d" % (i + 1)))
	if barra_rapida != null:
		barra_rapida.atualizar_teclas()


## Marcadores básicos do minimapa (o que existe hoje no mundo). Outros jogadores entram pela lista de Jogadores.
func _marcadores(corpo: Node3D) -> Array:
	var lista: Array = []
	var arv: SceneTree = get_tree()
	for f in arv.get_nodes_in_group("fogueira"):
		if f is Fogueira3D:
			lista.append(["fogueira_acesa" if (f as Fogueira3D).dados.acesa else "fogueira", (f as Node3D).global_position])
	for c in arv.get_nodes_in_group("cama"):
		lista.append(["cama", (c as Node3D).global_position])
	for n in arv.get_nodes_in_group("interativo"):
		if n is PontoAgua:
			lista.append(["agua", (n as Node3D).global_position])
	for it in arv.get_nodes_in_group("item_no_chao"):
		lista.append(["item", (it as Node3D).global_position])
	for j in Jogadores.todos():
		if j != corpo:
			lista.append(["jogador", j.global_position])
	return lista
