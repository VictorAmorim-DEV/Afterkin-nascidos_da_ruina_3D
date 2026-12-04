class_name HudJogo
extends CanvasLayer
## HUD em jogo do Afterkin 3D (M3D-02.5A). Layout aprovado pelo Victor (02/12/2026), na base 1920×1080:
##  - canto superior esquerdo: objetivo atual (título e 2–3 linhas); o topo central fica livre;
##  - canto superior direito: condições do personagem (ícone + nome), conforme o que ele sabe;
##  - esquerda, acima do minimapa: vida, fome, sede (sol no vampiro), fôlego e fadiga, em barras finas;
##  - canto inferior esquerdo: minimapa circular fixo com a bússola na moldura; ao lado, fase, dia, hora e temperatura;
##  - canto inferior direito: arma/ferramenta na mão, munição e o arremessável (espaços preparados);
##  - centro inferior: 8 atalhos (1–8) e, acima, 4 habilidades (F1–F4), ainda vazios. Avisos e dicas ficam acima deles.
## Rev. 2 (playtest de 03/12/2026): tamanhos maiores, margem de segurança de 32 px nos quatro lados, fundo sutil atrás
## dos textos e escala própria. Rev. 3 (03/12/2026): margem inferior de 48 px, bloco do relógio menor, objetivo −10%. Escala própria (EscalaInterface: 80–150%). Na escala, a raiz é encolhida e ampliada (Control.scale), e
## a barra de atalhos se desvia dos blocos dos cantos quando falta largura (_reorganizar).
## Só lê (EstadoHud, Jogadores, Relogio); nada de regra de jogo aqui. Os nós são criados uma vez e atualizados
## INTERVALO vezes por segundo, sem recriar nada.

const INTERVALO: float = 0.1
const INTERVALO_MARCADORES: float = 0.25
# Medidas a 100% (base 1920×1080). Rev. 2: barras +30%, ícones +40%, relógio +25%, atalhos +25%, equipamento +40%.
const LADO_MAPA: float = 220.0
const LADO_ATALHO: float = 68.0
const LADO_HABILIDADE: float = 50.0
const BARRA: Vector2 = Vector2(195.0, 7.0)
const ICONE_BARRA: float = 21.0
const FONTE_VALOR: int = 15
# Rev. 3: o bloco de dia/hora/fase/temperatura ficou com a proporção que tinha em 80% (×0,8), e escala junto com o resto.
const ICONE_FASE: float = 26.0
const FONTE_DIA: int = 13
const FONTE_HORA: int = 22
const ICONE_TERMO: float = 18.0
const FONTE_TEMP: int = 15
const LADO_EQUIP: float = 90.0
const LADO_ARREMESSO: float = 56.0
const FONTE_MUNICAO: int = 28
const FONTE_EQUIP: int = 18
const ICONE_COND: float = 20.0
const FONTE_COND: int = 16
const FONTE_OBJ_TITULO: int = 16              ## rev. 3: −10%
const FONTE_OBJ_TEXTO: int = 14
const LARGURA_OBJ: float = 460.0
const VAO: float = 16.0                        ## folga mínima entre blocos vizinhos
const MAX_CONDICOES: int = 10
## Topo (a partir de baixo, a 100%) da faixa dos atalhos e habilidades: dicas e avisos ficam acima disto.
const TOPO_ATALHOS: float = TemaAfterkin.MARGEM_INFERIOR + LADO_ATALHO + 8.0 + LADO_HABILIDADE

@export var objetivo_titulo: String = ""
@export_multiline var objetivo_texto: String = ""

var raiz: Control
var minimapa: MinimapaHud
var atalhos: Array[SlotHud] = []
var habilidades: Array[SlotHud] = []
var escala: float = -1.0                       ## a escala aplicada agora
var _objetivo: PanelContainer
var _obj_titulo: Label
var _obj_texto: Label
var _relogio: BoxContainer
var _equipamento: BoxContainer
var _atalhos: BoxContainer
var _barras: Dictionary = {}               ## posição -> {icone, barra, valor}
var _linhas_cond: Array = []               ## [{caixa, icone, texto}]
var _fase: IconeHud
var _dia: Label
var _hora: Label
var _temp: Label
var _eq_nome: Label
var _eq_municao: Label
var _eq_slot: SlotHud
var _arremesso: SlotHud
var _arremesso_qtd: Label
var _larg_equip: float = -1.0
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
	raiz = Control.new()
	raiz.name = "Raiz"
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.theme = TemaAfterkin.tema()
	add_child(raiz)
	_montar_objetivo()
	_montar_condicoes()
	_montar_mapa_e_relogio()
	_montar_barras()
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


## Centraliza os atalhos; se encostariam no relógio (esquerda) ou no equipamento (direita), andam para o vão livre.
func _reorganizar() -> void:
	var largura: float = raiz.size.x
	var m: float = TemaAfterkin.MARGEM
	var esq: float = m + LADO_MAPA + 14.0 + _relogio.get_combined_minimum_size().x + VAO
	var dir: float = largura - m - _equipamento.get_combined_minimum_size().x - VAO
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


func _fundo_texto(margem_h: float, margem_v: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = TemaAfterkin.FUNDO_TEXTO
	s.content_margin_left = margem_h
	s.content_margin_right = margem_h
	s.content_margin_top = margem_v
	s.content_margin_bottom = margem_v
	s.set_corner_radius_all(2)
	return s


func _montar_objetivo() -> void:
	var m: float = TemaAfterkin.MARGEM
	_objetivo = PanelContainer.new()
	_objetivo.name = "Objetivo"
	_objetivo.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_objetivo.position = Vector2(m, m)
	_objetivo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_objetivo.add_theme_stylebox_override("panel", _fundo_texto(12.0, 8.0))
	raiz.add_child(_objetivo)
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 3)
	_obj_titulo = TemaAfterkin.rotulo("", FONTE_OBJ_TITULO, TemaAfterkin.TEXTO)
	_obj_texto = TemaAfterkin.rotulo("", FONTE_OBJ_TEXTO, Color(TemaAfterkin.TEXTO, 0.86))
	_obj_texto.custom_minimum_size.x = LARGURA_OBJ
	_obj_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_obj_texto.max_lines_visible = 3
	c.add_child(_obj_titulo)
	c.add_child(_obj_texto)
	_objetivo.add_child(c)


func _montar_condicoes() -> void:
	var m: float = TemaAfterkin.MARGEM
	var c: BoxContainer = _caixa(true, Control.PRESET_TOP_RIGHT, -m, m, Control.GROW_DIRECTION_BEGIN, Control.GROW_DIRECTION_END)
	c.name = "Condicoes"
	c.add_theme_constant_override("separation", 5)
	for i in MAX_CONDICOES:
		var fundo := PanelContainer.new()
		fundo.add_theme_stylebox_override("panel", _fundo_texto(10.0, 3.0))
		fundo.size_flags_horizontal = Control.SIZE_SHRINK_END
		fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		var t: Label = TemaAfterkin.rotulo("", FONTE_COND, TemaAfterkin.TEXTO)
		var ic: IconeHud = IconeHud.novo("", TemaAfterkin.TEXTO, ICONE_COND)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(t)
		h.add_child(ic)
		fundo.add_child(h)
		fundo.visible = false
		c.add_child(fundo)
		_linhas_cond.append({"caixa": fundo, "icone": ic, "texto": t})


func _montar_mapa_e_relogio() -> void:
	var m: float = TemaAfterkin.MARGEM
	minimapa = MinimapaHud.new()
	minimapa.name = "Minimapa"
	minimapa.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	minimapa.offset_left = m
	minimapa.offset_right = m + LADO_MAPA
	var mb: float = TemaAfterkin.MARGEM_INFERIOR
	minimapa.offset_top = -mb - LADO_MAPA
	minimapa.offset_bottom = -mb
	raiz.add_child(minimapa)
	# ao lado do mapa: fase + dia/hora, e a temperatura sentida
	_relogio = _caixa(true, Control.PRESET_BOTTOM_LEFT, m + LADO_MAPA + 14.0, -mb - 4.0, Control.GROW_DIRECTION_END, Control.GROW_DIRECTION_BEGIN)
	_relogio.name = "Relogio"
	_relogio.add_theme_constant_override("separation", 8)
	var h1 := HBoxContainer.new()
	h1.add_theme_constant_override("separation", 8)
	_fase = IconeHud.novo("fase_2", TemaAfterkin.TEXTO, ICONE_FASE)
	_fase.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -4)
	_dia = TemaAfterkin.rotulo("Dia —", FONTE_DIA, Color(TemaAfterkin.TEXTO, 0.8))
	_hora = TemaAfterkin.rotulo("--:--", FONTE_HORA, TemaAfterkin.TEXTO)
	v.add_child(_dia)
	v.add_child(_hora)
	h1.add_child(_fase)
	h1.add_child(v)
	var h2 := HBoxContainer.new()
	h2.add_theme_constant_override("separation", 8)
	var term: IconeHud = IconeHud.novo("termometro", Color(TemaAfterkin.TEXTO, 0.8), ICONE_TERMO)
	term.custom_minimum_size.x = ICONE_FASE
	_temp = TemaAfterkin.rotulo("-- °C", FONTE_TEMP, TemaAfterkin.TEXTO)
	h2.add_child(term)
	h2.add_child(_temp)
	_relogio.add_child(h1)
	_relogio.add_child(h2)


func _montar_barras() -> void:
	var m: float = TemaAfterkin.MARGEM
	var c: BoxContainer = _caixa(true, Control.PRESET_BOTTOM_LEFT, m + 4.0, -TemaAfterkin.MARGEM_INFERIOR - LADO_MAPA - VAO, Control.GROW_DIRECTION_END, Control.GROW_DIRECTION_BEGIN)
	c.name = "Barras"
	c.add_theme_constant_override("separation", 7)
	for i in 5:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var ic: IconeHud = IconeHud.novo("", TemaAfterkin.TEXTO, ICONE_BARRA)
		var b := BarraHud.new()
		b.custom_minimum_size = BARRA
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var val: Label = TemaAfterkin.rotulo("", FONTE_VALOR, Color(TemaAfterkin.TEXTO, 0.85))
		val.custom_minimum_size.x = 34.0
		h.add_child(ic)
		h.add_child(b)
		h.add_child(val)
		c.add_child(h)
		_barras[i] = {"icone": ic, "barra": b, "valor": val}


func _montar_equipamento() -> void:
	var m: float = TemaAfterkin.MARGEM
	_equipamento = _caixa(true, Control.PRESET_BOTTOM_RIGHT, -m, -TemaAfterkin.MARGEM_INFERIOR, Control.GROW_DIRECTION_BEGIN, Control.GROW_DIRECTION_BEGIN)
	_equipamento.name = "Equipamento"
	_equipamento.add_theme_constant_override("separation", 12)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_END
	h.add_theme_constant_override("separation", 12)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	_eq_municao = TemaAfterkin.rotulo("", FONTE_MUNICAO, TemaAfterkin.TEXTO)
	_eq_municao.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_eq_nome = TemaAfterkin.rotulo("Mãos livres", FONTE_EQUIP, Color(TemaAfterkin.TEXTO, 0.85))
	_eq_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(_eq_municao)
	v.add_child(_eq_nome)
	_eq_slot = SlotHud.novo(LADO_EQUIP)
	h.add_child(v)
	h.add_child(_eq_slot)
	var h2 := HBoxContainer.new()
	h2.alignment = BoxContainer.ALIGNMENT_END
	h2.add_theme_constant_override("separation", 12)
	_arremesso_qtd = TemaAfterkin.rotulo("—", FONTE_EQUIP, Color(TemaAfterkin.TEXTO, 0.7))
	_arremesso_qtd.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_arremesso = SlotHud.novo(LADO_ARREMESSO, "G", true)          # arremessáveis: espaço preparado (M3D-03)
	h2.add_child(_arremesso_qtd)
	h2.add_child(_arremesso)
	_equipamento.add_child(h)
	_equipamento.add_child(h2)


func _montar_atalhos() -> void:
	var m: float = TemaAfterkin.MARGEM
	_atalhos = _caixa(true, Control.PRESET_CENTER_BOTTOM, 0.0, -TemaAfterkin.MARGEM_INFERIOR, Control.GROW_DIRECTION_BOTH, Control.GROW_DIRECTION_BEGIN)
	_atalhos.name = "Atalhos"
	_atalhos.add_theme_constant_override("separation", 8)
	var hab := HBoxContainer.new()
	hab.name = "Habilidades"
	hab.alignment = BoxContainer.ALIGNMENT_CENTER
	hab.add_theme_constant_override("separation", 6)
	for i in 4:
		var s: SlotHud = SlotHud.novo(LADO_HABILIDADE, "", true)
		habilidades.append(s)
		hab.add_child(s)
	var bar := HBoxContainer.new()
	bar.name = "Itens"
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 6)
	for i in 8:
		var s2: SlotHud = SlotHud.novo(LADO_ATALHO)
		atalhos.append(s2)
		bar.add_child(s2)
	_atalhos.add_child(hab)
	_atalhos.add_child(bar)
	_atualizar_teclas()


# --- atualização ---

func definir_objetivo(titulo: String, texto: String) -> void:
	_obj_titulo.text = ("◆  " + titulo.to_upper()) if titulo != "" else ""
	_obj_texto.text = texto
	_objetivo.visible = titulo != "" or texto != ""


func _process(delta: float) -> void:
	_aplicar_escala()
	var corpo: Node3D = Jogadores.local()
	var d: PersonagemDados = Jogadores.dados_de(corpo) if corpo != null else null
	if corpo != null:
		minimapa.centro_mundo = corpo.global_position
		if corpo is Jogador:
			minimapa.face = (corpo as Jogador).face
	minimapa.giro = EstadoHud.giro_da_camera(get_viewport().get_camera_3d())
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
	_texto(_dia, str(rl["dia"]))
	_texto(_hora, str(rl["hora"]))
	if d == null:
		return
	_texto(_temp, EstadoHud.temperatura(d))
	var bs: Array[Dictionary] = EstadoHud.barras(d)
	for i in bs.size():
		var x: Dictionary = bs[i]
		var w: Dictionary = _barras[i]
		(w["icone"] as IconeHud).tipo = str(x["icone"])
		(w["icone"] as IconeHud).cor = TemaAfterkin.ALERTA if bool(x["critico"]) else (x["cor"] as Color).lightened(0.3)
		var b: BarraHud = w["barra"]
		b.cor = x["cor"]
		b.definir(float(x["valor"]), bool(x["critico"]))
		_texto(w["valor"], str(x["rotulo"]))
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
	var eq: Dictionary = EstadoHud.equipamento(d)
	_texto(_eq_nome, str(eq["nome"]))
	_texto(_eq_municao, str(eq["municao"]))
	_eq_slot.definir_item(eq["icone"] as Texture2D)
	var larg: float = _equipamento.get_combined_minimum_size().x
	if larg != _larg_equip:                     # nome ou munição mudaram de largura: os atalhos se ajustam
		_larg_equip = larg
		_reorganizar()


func _texto(l: Label, t: String) -> void:
	if l.text != t:
		l.text = t


func _atualizar_teclas() -> void:
	for i in atalhos.size():
		atalhos[i].definir_tecla(Controles.nome("atalho_%d" % (i + 1)))
	for i in habilidades.size():
		habilidades[i].definir_tecla(Controles.nome("habilidade_%d" % (i + 1)))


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
