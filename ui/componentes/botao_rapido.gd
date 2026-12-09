class_name BotaoRapido
extends Button
## Botão circular da barra de acesso rápido (revisão da HUD, 08/12/2026): aro de metal gasto, ícone de traço e a tecla
## no canto. Estados: normal, passar o mouse (aro e ícone mais claros), pressionado (afunda), selecionado (aro
## dourado: a tela dele está aberta) e indisponível (apagado; a dica diz quando chega). Não pega o foco do teclado.

var id: String = ""
var acao: String = ""                          ## ação do teclado (a tecla mostrada é a configurada agora)
var motivo: String = ""                        ## por que está indisponível
var nome: String = ""
var tecla: String = "":
	set(v):
		if v != tecla:
			tecla = v
			_dica()
			queue_redraw()
var disponivel: bool = true:
	set(v):
		disponivel = v
		_dica()
		queue_redraw()
var selecionado: bool = false:
	set(v):
		if v != selecionado:
			selecionado = v
			queue_redraw()
var _icone: IconeHud
var _sobre: bool = false


static func novo(i: String, icone: String, lado: float, n: String) -> BotaoRapido:
	var b := BotaoRapido.new()
	b.id = i
	b.name = "Botao_" + i
	b.nome = n
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.custom_minimum_size = Vector2(lado, lado)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b._icone = IconeHud.novo(icone, TemaAfterkin.TEXTO, lado * 0.5)
	b._icone.set_anchors_preset(Control.PRESET_CENTER)
	b._icone.offset_left = -lado * 0.25
	b._icone.offset_top = -lado * 0.25
	b._icone.offset_right = lado * 0.25
	b._icone.offset_bottom = lado * 0.25
	b.add_child(b._icone)
	b.mouse_entered.connect(b._passou.bind(true))
	b.mouse_exited.connect(b._passou.bind(false))
	b.button_down.connect(b.queue_redraw)
	b.button_up.connect(b.queue_redraw)
	b._dica()
	return b


func _passou(v: bool) -> void:
	_sobre = v
	queue_redraw()


func _dica() -> void:
	var t: String = nome + (" (" + tecla + ")" if tecla != "" else "")
	tooltip_text = t + ("\n" + motivo if not disponivel and motivo != "" else "")


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.5
	var afunda: bool = is_pressed() or (button_pressed and toggle_mode)
	draw_circle(c, r - 1.0, Color(TemaAfterkin.GRAFITE, 0.95 if afunda else 0.82))
	if afunda:
		draw_circle(c, r - 2.0, Color(0, 0, 0, 0.35))
	if _sobre and disponivel:
		draw_circle(c, r - 2.0, Color(TemaAfterkin.METAL_CLARO, 0.12))
	TemaAfterkin.anel(self, c, r, maxf(2.0, r * 0.12))
	if selecionado:
		draw_arc(c, r - 1.0, 0.0, TAU, 48, TemaAfterkin.OURO, 2.0, true)
	var cor: Color = TemaAfterkin.OURO.lightened(0.2) if selecionado else TemaAfterkin.TEXTO
	if not disponivel:
		cor = Color(TemaAfterkin.TEXTO, 0.32)
	elif _sobre:
		cor = cor.lightened(0.25)
	_icone.cor = cor
	if tecla != "" and size.x >= 30.0:            # tecla discreta no canto de baixo à direita
		var f: Font = get_theme_default_font()
		var tam: int = clampi(roundi(r * 0.5) + 1, 11, 15)          # +1 na aprovação (Barlow é mais estreita)
		var w: float = f.get_string_size(tecla, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
		var p := Vector2(size.x - w + 2.0, size.y + 1.0)
		draw_string_outline(f, p, tecla, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 3, TemaAfterkin.SOMBRA_TEXTO)
		draw_string(f, p, tecla, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(TemaAfterkin.TEXTO, 0.45 if not disponivel else 0.85))
