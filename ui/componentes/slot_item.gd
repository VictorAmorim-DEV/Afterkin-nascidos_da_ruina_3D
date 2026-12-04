class_name SlotItem
extends Control
## Slot interativo das telas (mochila, contêiner, encaixes, chão, atalhos) — M3D-02.5B. Mostra ícone (ou uma sigla
## provisória quando o item não tem ícone), quantidade no canto inferior direito, condição (barra fina, quando o item
## tem) e estado; arrasta e solta; botão direito abre o menu; passar o mouse mostra os detalhes. Não decide nada:
## quem decide é a 'tela' (pode_arrastar, pode_soltar, soltar, menu, focar, acionar, marcar_alvo), que chama o core.
## 'origem' diz o que o slot é: {"tipo": "inv"|"encaixe"|"chao"|"atalho", ...}. O fundo, o traço, as cantoneiras e
## os destaques (selecionado, destino válido/inválido) são desenhados aqui, sem textura.

const ALVO_NENHUM: int = 0
const ALVO_VALIDO: int = 1
const ALVO_INVALIDO: int = 2

var origem: Dictionary = {}
var tela: Object = null
var rotulo_vazio: String = ""              ## nome do encaixe (dica ao passar o mouse); o vazio mostra o glifo
var selecionado: bool = false:
	set(v):
		if v != selecionado:
			selecionado = v
			queue_redraw()
var _icone: TextureRect
var _glifo: IconeInterface
var _sigla: Label
var _qtd: Label
var _tecla: Label
var _estado: String = "-"
var _id: String = ""
var _cond: float = -1.0                    ## 0..1, ou -1 = o item não tem condição
var _hover: bool = false
var _alvo: int = ALVO_NENHUM
var _arrastando: bool = false
var fantasma: bool = false                 ## só destaques, sem fundo nem conteúdo (fica por cima dos atalhos da HUD)


static func novo(lado: float, origem_: Dictionary, tela_: Object, tecla: String = "") -> SlotItem:
	var s := SlotItem.new()
	s.origem = origem_
	s.tela = tela_
	s.custom_minimum_size = Vector2(lado, lado)
	s.mouse_filter = Control.MOUSE_FILTER_STOP if tela_ != null else Control.MOUSE_FILTER_IGNORE
	s._glifo = IconeInterface.novo("", Color(TemaAfterkin.TRACO, 0.5), lado * 0.5)
	s._glifo.size = Vector2(lado, lado) * 0.5
	s._glifo.position = Vector2(lado, lado) * 0.25
	s._glifo.visible = false
	s.add_child(s._glifo)
	s._icone = TextureRect.new()
	s._icone.set_anchors_preset(Control.PRESET_FULL_RECT)
	var m: float = roundf(lado * 0.13)
	s._icone.offset_left = m
	s._icone.offset_top = m
	s._icone.offset_right = -m
	s._icone.offset_bottom = -m
	s._icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s._icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	s._icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(s._icone)
	s._sigla = TemaAfterkin.rotulo("", clampi(roundi(lado * 0.26), 12, 18), TemaAfterkin.TEXTO_FRACO)
	s._sigla.set_anchors_preset(Control.PRESET_FULL_RECT)
	s._sigla.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s._sigla.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	s.add_child(s._sigla)
	s._qtd = TemaAfterkin.rotulo("", clampi(roundi(lado * 0.27), 12, 18), TemaAfterkin.TEXTO)
	s._qtd.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	s._qtd.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	s._qtd.grow_vertical = Control.GROW_DIRECTION_BEGIN
	s._qtd.offset_right = -4
	s._qtd.offset_bottom = 1
	s.add_child(s._qtd)
	s._tecla = TemaAfterkin.rotulo(tecla, clampi(roundi(lado * 0.24), 12, 15), Color(TemaAfterkin.TEXTO, 0.6))
	s._tecla.position = Vector2(4, 0)
	s.add_child(s._tecla)
	if tela_ != null:
		s.mouse_entered.connect(s._ao_entrar)
		s.mouse_exited.connect(s._ao_sair)
	return s


## Slot invisível por cima de outro (os atalhos da HUD): recebe arraste, menu e dica, e desenha só os destaques.
static func novo_fantasma(lado: float, origem_: Dictionary, tela_: Object) -> SlotItem:
	var s: SlotItem = novo(lado, origem_, tela_)
	s.fantasma = true
	for c in [s._icone, s._sigla, s._qtd, s._tecla, s._glifo]:
		(c as Control).visible = false
	return s


## Glifo mostrado quando o slot está vazio (encaixe: "cabeca"...; slot bloqueado: "cadeado", menor).
func definir_glifo(t: String) -> void:
	_glifo.tipo = t
	var f: float = 0.34 if t == "cadeado" else 0.5
	_glifo.size = custom_minimum_size * f
	_glifo.position = custom_minimum_size * (1.0 - f) * 0.5


## Mostra o item: id "" = vazio. estado: "" normal, "equipado" (marca ferrugem), "indisponivel" (apagado),
## "futuro" (encaixe que ainda não existe), "bloqueado", "falta" (material que falta). cond: 0..1 ou -1.
func mostrar(id: String, qtd: int, estado: String = "", cond: float = -1.0) -> void:
	var ic: Texture2D = Itens.icone(id) if id != "" else null
	_icone.texture = ic
	_sigla.text = "" if id == "" or ic != null else Itens.nome(id).left(3).to_upper()
	_glifo.visible = id == "" and _glifo.tipo != "" and not fantasma
	_glifo.cor = Color(TemaAfterkin.TRACO, 0.22 if estado == "futuro" else (0.4 if estado == "bloqueado" else 0.55))
	_qtd.text = (str(qtd) if qtd > 1 or estado == "indisponivel" else "") if id != "" else ""
	_qtd.add_theme_color_override("font_color", TemaAfterkin.ALERTA.lightened(0.3) if estado == "indisponivel" else TemaAfterkin.TEXTO)
	var a: float = 0.35 if estado == "indisponivel" or _arrastando else 1.0
	_icone.modulate = Color(1, 1, 1, a)
	_sigla.modulate = Color(1, 1, 1, a)
	if estado != _estado or id != _id or cond != _cond:
		_estado = estado
		_id = id
		_cond = cond
		queue_redraw()


func sigla() -> String:
	return _sigla.text


func quantidade_texto() -> String:
	return _qtd.text


## Destaque de destino enquanto algo é arrastado por cima (a tela liga e desliga).
func destacar(alvo: int) -> void:
	if alvo != _alvo:
		_alvo = alvo
		queue_redraw()


func _ao_entrar() -> void:
	_hover = true
	queue_redraw()
	tela.call("focar", origem, false, self)


func _ao_sair() -> void:
	_hover = false
	queue_redraw()
	tela.call("desfocar", origem)


func _draw() -> void:
	var L: Vector2 = size
	var r := Rect2(Vector2.ZERO, L)
	if fantasma:
		_draw_destaques(r)
		return
	if _estado == "bloqueado":                     # sem mochila que libere: escuro, traço quase sumido, cadeado
		draw_rect(r, Color(0, 0, 0, 0.42))
		draw_rect(r.grow(-0.5), Color(TemaAfterkin.TRACO, 0.12), false, 1.0)
		return
	var futuro: bool = _estado == "futuro"
	var cheio: bool = _id != ""
	# fundo: vazio mais escuro, ocupado um pouco mais claro, futuro quase transparente
	var fundo: Color = TemaAfterkin.FUNDO_SLOT_CHEIO if cheio else TemaAfterkin.FUNDO_SLOT
	if futuro:
		fundo = Color(TemaAfterkin.FUNDO_SLOT, 0.35)
	draw_rect(r, fundo)
	if not futuro:                               # leve relevo: sombra em cima, luz embaixo (slot "fundo")
		draw_rect(Rect2(1, 1, L.x - 2, 2), Color(0, 0, 0, 0.35))
		draw_line(Vector2(1, L.y - 1.5), Vector2(L.x - 1, L.y - 1.5), Color(1, 1, 1, 0.035), 1.0)
	# traço
	var traco: Color = Color(TemaAfterkin.TRACO, 0.42 if cheio else 0.26)
	if _hover and tela != null:
		traco = Color(TemaAfterkin.TRACO, 0.85)
	if _estado == "falta":
		traco = Color(TemaAfterkin.ALERTA, 0.75)
	if futuro:
		for lado in [[Vector2(0.5, 0.5), Vector2(L.x - 0.5, 0.5)], [Vector2(L.x - 0.5, 0.5), Vector2(L.x - 0.5, L.y - 0.5)],
				[Vector2(L.x - 0.5, L.y - 0.5), Vector2(0.5, L.y - 0.5)], [Vector2(0.5, L.y - 0.5), Vector2(0.5, 0.5)]]:
			draw_dashed_line(lado[0], lado[1], Color(TemaAfterkin.TRACO, 0.28), 1.0, 3.0)
	else:
		draw_rect(r.grow(-0.5), traco, false, 1.0)
		TemaAfterkin.cantos(self, r.grow(-0.5), Color(TemaAfterkin.TRACO, 0.75 if cheio else 0.45), 4.0)
	# equipado / na mão: marca triangular ferrugem no canto
	if _estado == "equipado":
		var t: float = maxf(8.0, L.x * 0.2)
		draw_colored_polygon(PackedVector2Array([Vector2(L.x - t, 1), Vector2(L.x - 1, 1), Vector2(L.x - 1, t)]), Color(TemaAfterkin.DESTAQUE, 0.9))
		draw_rect(r.grow(-0.5), Color(TemaAfterkin.DESTAQUE, 0.55), false, 1.0)
	_draw_destaques(r)


func _draw_destaques(r: Rect2) -> void:
	var L: Vector2 = r.size
	if fantasma and _hover and tela != null:
		draw_rect(r.grow(-0.5), Color(TemaAfterkin.TRACO, 0.85), false, 1.0)
	# selecionado: traço ferrugem duplo
	if selecionado:
		draw_rect(r.grow(-0.5), TemaAfterkin.DESTAQUE, false, 1.0)
		draw_rect(r.grow(-2.5), Color(TemaAfterkin.DESTAQUE, 0.35), false, 1.0)
	# condição: barra fina embaixo à esquerda
	if _id != "" and _cond >= 0.0 and not fantasma:
		var w: float = L.x * 0.5
		var y: float = L.y - 6.0
		draw_rect(Rect2(4, y, w, 3), Color(0, 0, 0, 0.7))
		var c: Color = TemaAfterkin.OK if _cond > 0.5 else (TemaAfterkin.FOLEGO if _cond > 0.2 else TemaAfterkin.ALERTA)
		draw_rect(Rect2(4, y, w * clampf(_cond, 0.0, 1.0), 3), c)
	# destino do arraste: válido (ferrugem) ou inválido (vermelho apagado)
	if _alvo == ALVO_VALIDO:
		draw_rect(r, Color(TemaAfterkin.DESTAQUE, 0.14))
		draw_rect(r.grow(-1.0), Color(TemaAfterkin.DESTAQUE, 0.95), false, 2.0)
	elif _alvo == ALVO_INVALIDO:
		draw_rect(r, Color(TemaAfterkin.ALERTA, 0.10))
		draw_rect(r.grow(-1.0), Color(TemaAfterkin.ALERTA, 0.7), false, 2.0)


# =====================================================================
# arrastar e soltar
# =====================================================================

## Prévia do arraste: o ícone no tamanho que o slot tem na tela, com o cursor no centro dele.
## 'qtd' > 0 (Shift + arrastar): a prévia mostra essa quantidade em vez da pilha inteira.
func criar_previa(qtd: int = 0) -> Control:
	var k: float = get_global_transform_with_canvas().get_scale().x
	var lado: Vector2 = (size - Vector2(_icone.offset_left, _icone.offset_top) * 2.0) * k
	var raiz := Control.new()
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo := ColorRect.new()                   # sombra sob o ícone, para destacar do que está embaixo
	fundo.color = Color(0, 0, 0, 0.35)
	fundo.size = lado * 1.1
	fundo.position = -fundo.size * 0.5
	raiz.add_child(fundo)
	var p := TextureRect.new()
	p.texture = _icone.texture
	p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p.size = lado
	p.position = -lado * 0.5
	p.modulate = Color(1, 1, 1, 0.92)
	raiz.add_child(p)
	if p.texture == null:
		var l: Label = TemaAfterkin.rotulo(_sigla.text if _sigla.text != "" else "?", roundi(16 * k))
		l.size = lado
		l.position = -lado * 0.5
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		raiz.add_child(l)
	var tq: String = str(qtd) if qtd > 0 else _qtd.text
	if tq != "":
		var q: Label = TemaAfterkin.rotulo(tq, roundi(15 * k))
		q.position = lado * 0.5 - Vector2(q.get_minimum_size().x + 2.0, q.get_minimum_size().y - 2.0)
		raiz.add_child(q)
	return raiz


## Marca o slot de origem enquanto o item está sendo arrastado (o item continua aqui até soltar).
func iniciar_arraste() -> void:
	_arrastando = true
	_icone.modulate = Color(1, 1, 1, 0.35)
	_sigla.modulate = Color(1, 1, 1, 0.35)


func _get_drag_data(_pos: Vector2) -> Variant:
	if tela == null or not bool(tela.call("pode_arrastar", origem)):
		return null
	var q: int = int(tela.call("qtd_do_arraste", origem)) if tela.has_method("qtd_do_arraste") else 0   # Shift: 1 unidade
	set_drag_preview(criar_previa(q))
	iniciar_arraste()
	return {"de": origem, "qtd": q}


func _can_drop_data(_pos: Vector2, data: Variant) -> bool:
	if tela == null or not data is Dictionary or not (data as Dictionary).has("de"):
		return false
	var ok: bool = bool(tela.call("pode_soltar", data["de"], origem, int((data as Dictionary).get("qtd", 0))))
	if data["de"] != origem:                       # sobre o próprio slot de origem: sem destaque
		tela.call("marcar_alvo", self, ok)
	return ok


func _drop_data(_pos: Vector2, data: Variant) -> void:
	destacar(ALVO_NENHUM)
	tela.call("soltar", data["de"], origem, int((data as Dictionary).get("qtd", 0)))


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		destacar(ALVO_NENHUM)
		if _arrastando:
			_arrastando = false
			var a: float = 0.35 if _estado == "indisponivel" else 1.0
			_icone.modulate = Color(1, 1, 1, a)
			_sigla.modulate = Color(1, 1, 1, a)


## Dica ao passar o mouse (nome do encaixe), no estilo do tema e na escala da tela.
func _make_custom_tooltip(texto: String) -> Object:
	if texto == "":
		return null
	var k: float = get_global_transform_with_canvas().get_scale().x
	var p := PanelContainer.new()
	var s: StyleBoxFlat = TemaAfterkin.painel(TemaAfterkin.FUNDO_JANELA, Color(TemaAfterkin.TRACO, 0.6), 6.0 * k)
	s.content_margin_left = 10.0 * k
	s.content_margin_right = 10.0 * k
	p.add_theme_stylebox_override("panel", s)
	p.add_child(TemaAfterkin.rotulo(texto, roundi(TemaAfterkin.FONTE_PEQUENA * k)))
	return p


func _gui_input(evento: InputEvent) -> void:
	if tela == null or not evento is InputEventMouseButton or not (evento as InputEventMouseButton).pressed:
		return
	var b := evento as InputEventMouseButton
	if b.button_index == MOUSE_BUTTON_RIGHT:
		tela.call("focar", origem, true)
		tela.call("menu", origem, get_global_mouse_position())
		accept_event()
	elif b.button_index == MOUSE_BUTTON_LEFT and b.double_click:
		tela.call("acionar", origem)
		accept_event()
	elif b.button_index == MOUSE_BUTTON_LEFT:
		tela.call("focar", origem, true)
