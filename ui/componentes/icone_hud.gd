class_name IconeHud
extends Control
## Ícone de traço fino desenhado em código (sem textura): provisório e leve, no estilo do tema. Só redesenha quando
## o tipo ou a cor mudam. Tipos: vida, fome, sede, folego, fadiga, sol, sangue, termometro, doenca, infeccao,
## aquecido, exausto, sobrecarga, rato, cama, sequela, as seis fases do relógio (fase_0 … fase_5) e, na revisão da HUD,
## engrenagem, mochila, ferramentas, mapa, diario, retrato (provisório), menos, fechar e expandir.

var tipo: String = "":
	set(v):
		if v != tipo:
			tipo = v
			queue_redraw()
var cor: Color = TemaAfterkin.TEXTO:
	set(v):
		if v != cor:
			cor = v
			queue_redraw()


var _c: Color = TemaAfterkin.TEXTO        ## cor desta passada (sombra ou a cor do ícone)
var espessura: float = 1.0                 ## multiplica o traço (as barras de status usam ícones mais sólidos)


static func novo(t: String, c: Color, lado: float = 16.0) -> IconeHud:
	var i := IconeHud.new()
	i.tipo = t
	i.cor = c
	i.custom_minimum_size = Vector2(lado, lado)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


func _draw() -> void:
	# sombra de 1 px por baixo: lê bem sobre chão claro e escuro, sem caixa atrás
	_c = TemaAfterkin.SOMBRA_TEXTO
	draw_set_transform(Vector2(1.0, 1.0))
	_figura()
	draw_set_transform(Vector2.ZERO)
	_c = cor
	_figura()


func _figura() -> void:
	var s: float = minf(size.x, size.y)
	var o: Vector2 = (size - Vector2(s, s)) * 0.5
	var w: float = maxf(1.2, s / 11.0) * espessura
	# todas as figuras são feitas numa caixa 0..1 e escaladas para o tamanho do ícone
	var p := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * s
	match tipo:
		"vida":
			_poli([p.call(.4, .12), p.call(.6, .12), p.call(.6, .4), p.call(.88, .4), p.call(.88, .6), p.call(.6, .6),
				p.call(.6, .88), p.call(.4, .88), p.call(.4, .6), p.call(.12, .6), p.call(.12, .4), p.call(.4, .4)], w)
		"fome":
			draw_line(p.call(.32, .1), p.call(.32, .9), _c, w, true)
			for x in [.22, .32, .42]:
				draw_line(p.call(x, .1), p.call(x, .36), _c, w * 0.8, true)
			draw_line(p.call(.22, .36), p.call(.42, .36), _c, w * 0.8, true)
			draw_colored_polygon(PackedVector2Array([p.call(.62, .1), p.call(.76, .2), p.call(.76, .5), p.call(.68, .5)]), _c)
			draw_line(p.call(.7, .5), p.call(.7, .9), _c, w, true)
		"sede", "sangue":
			_gota(p, w, tipo == "sangue")
		"folego":
			_poli([p.call(.58, .06), p.call(.24, .56), p.call(.48, .56), p.call(.4, .94), p.call(.78, .42), p.call(.54, .42)], w, true)
		"fadiga":
			_lua(o, s, w)
		"sol":
			_sol(o + Vector2(s, s) * 0.5, s * 0.2, s * 0.42, w, 8)
		"termometro":
			draw_arc(p.call(.5, .76), s * 0.14, 0.0, TAU, 16, _c, w, true)
			draw_line(p.call(.42, .66), p.call(.42, .14), _c, w, true)
			draw_line(p.call(.58, .66), p.call(.58, .14), _c, w, true)
			draw_arc(p.call(.5, .14), s * 0.08, PI, TAU, 8, _c, w, true)
			draw_circle(p.call(.5, .76), s * 0.08, _c)
			draw_line(p.call(.5, .7), p.call(.5, .34), _c, w * 1.3, true)
		"doenca":
			draw_arc(p.call(.5, .5), s * 0.16, 0.0, TAU, 14, _c, w, true)
			for k in 3:
				var a: float = -PI * 0.5 + TAU * float(k) / 3.0
				draw_arc(o + Vector2(s, s) * 0.5 + Vector2(cos(a), sin(a)) * s * 0.26, s * 0.16, a + PI * 0.6, a + PI * 1.4 + TAU * 0.3, 10, _c, w, true)
		"infeccao":
			_poli([p.call(.2, .2), p.call(.46, .2), p.call(.36, .78)], w, true)
			_poli([p.call(.54, .2), p.call(.8, .2), p.call(.64, .78)], w, true)
		"aquecido":
			_poli([p.call(.5, .06), p.call(.74, .44), p.call(.78, .66), p.call(.64, .88), p.call(.36, .88), p.call(.22, .66),
				p.call(.3, .4), p.call(.4, .56)], w, true)
		"exausto":
			_poli([p.call(.58, .06), p.call(.24, .56), p.call(.48, .56), p.call(.4, .94), p.call(.78, .42), p.call(.54, .42)], w)
			draw_line(p.call(.12, .88), p.call(.88, .12), _c, w, true)
		"sobrecarga":
			_poli([p.call(.3, .34), p.call(.7, .34), p.call(.86, .88), p.call(.14, .88)], w, true)
			draw_arc(p.call(.5, .24), s * 0.1, 0.0, TAU, 12, _c, w, true)
		"rato":
			draw_arc(p.call(.46, .6), s * 0.24, PI, TAU, 14, _c, w, true)
			draw_line(p.call(.22, .6), p.call(.7, .6), _c, w, true)
			draw_circle(p.call(.66, .4), s * 0.08, _c)
			draw_arc(p.call(.12, .7), s * 0.1, -PI * 0.5, PI * 0.5, 8, _c, w, true)
		"cama":
			draw_line(p.call(.1, .3), p.call(.1, .82), _c, w, true)
			draw_line(p.call(.1, .62), p.call(.9, .62), _c, w, true)
			draw_line(p.call(.9, .62), p.call(.9, .82), _c, w, true)
			draw_rect(Rect2(p.call(.16, .44), Vector2(s * 0.2, s * 0.14)), _c, true)
		"sequela":
			_poli([p.call(.5, .88), p.call(.12, .46), p.call(.24, .2), p.call(.5, .32), p.call(.76, .2), p.call(.88, .46)], w)
			draw_line(p.call(.5, .32), p.call(.42, .54), _c, w, true)
			draw_line(p.call(.42, .54), p.call(.56, .66), _c, w, true)
		"engrenagem":                               # barra de acesso rápido (revisão da HUD, 08/12/2026)
			var cg: Vector2 = p.call(.5, .5)
			draw_arc(cg, s * 0.27, 0.0, TAU, 20, _c, w, true)
			draw_arc(cg, s * 0.1, 0.0, TAU, 12, _c, w, true)
			for k in 8:
				var ag: float = TAU * float(k) / 8.0
				var dg := Vector2(cos(ag), sin(ag))
				var tg := Vector2(-dg.y, dg.x) * s * 0.06
				draw_colored_polygon(PackedVector2Array([cg + dg * s * 0.25 + tg, cg + dg * s * 0.42 + tg * 0.7,
					cg + dg * s * 0.42 - tg * 0.7, cg + dg * s * 0.25 - tg]), _c)
		"mochila":
			_poli([p.call(.24, .3), p.call(.76, .3), p.call(.82, .9), p.call(.18, .9)], w)
			draw_arc(p.call(.5, .3), s * 0.14, PI, TAU, 10, _c, w, true)
			_poli([p.call(.32, .56), p.call(.68, .56), p.call(.68, .76), p.call(.32, .76)], w)
			draw_line(p.call(.32, .64), p.call(.68, .64), _c, w * 0.8, true)
		"ferramentas":                              # martelo e chave cruzados
			draw_line(p.call(.2, .86), p.call(.68, .32), _c, w * 1.3, true)
			_poli([p.call(.52, .18), p.call(.76, .1), p.call(.9, .26), p.call(.7, .44)], w, true)
			draw_line(p.call(.8, .86), p.call(.34, .36), _c, w * 1.3, true)
			draw_arc(p.call(.28, .28), s * 0.13, PI * 0.15, PI * 1.6, 12, _c, w * 1.2, true)
		"mapa":
			_poli([p.call(.1, .22), p.call(.36, .12), p.call(.64, .22), p.call(.9, .12), p.call(.9, .8), p.call(.64, .9),
				p.call(.36, .8), p.call(.1, .9)], w)
			draw_line(p.call(.36, .12), p.call(.36, .8), _c, w * 0.8, true)
			draw_line(p.call(.64, .22), p.call(.64, .9), _c, w * 0.8, true)
		"diario":
			_poli([p.call(.5, .22), p.call(.86, .14), p.call(.86, .8), p.call(.5, .88)], w)
			_poli([p.call(.5, .22), p.call(.14, .14), p.call(.14, .8), p.call(.5, .88)], w)
			for yy in [.36, .5, .64]:
				draw_line(p.call(.22, yy - .04), p.call(.42, yy), _c, w * 0.6, true)
		"retrato":                                  # PROVISÓRIO: busto genérico até existir o retrato real do personagem
			draw_circle(p.call(.5, .36), s * 0.17, _c)
			var ombro := PackedVector2Array()
			for k in 17:
				var ar: float = PI + PI * float(k) / 16.0
				ombro.append(p.call(.5, 1.0) + Vector2(cos(ar) * s * 0.36, sin(ar) * s * 0.4))
			draw_colored_polygon(ombro, _c)
		"menos":
			draw_line(p.call(.24, .5), p.call(.76, .5), _c, w * 1.2, true)
		"mais":                                     # painel recolhido: "+" abre de novo
			draw_line(p.call(.24, .5), p.call(.76, .5), _c, w * 1.2, true)
			draw_line(p.call(.5, .24), p.call(.5, .76), _c, w * 1.2, true)
		"fechar":
			draw_line(p.call(.26, .26), p.call(.74, .74), _c, w * 1.2, true)
			draw_line(p.call(.74, .26), p.call(.26, .74), _c, w * 1.2, true)
		"expandir":                                 # barra minimizada: três traços (abre de novo)
			for yy in [.3, .5, .7]:
				draw_line(p.call(.24, yy), p.call(.76, yy), _c, w * 1.1, true)
		"fase_0":                                   # madrugada: lua e estrela
			_lua(o, s * 0.8, w)
			_estrela(p.call(.82, .2), s * 0.07)
			_estrela(p.call(.7, .52), s * 0.05)
		"fase_1":                                   # amanhecer: meio sol no horizonte, seta para cima
			_meio_sol(p, s, w)
			draw_line(p.call(.5, .32), p.call(.5, .06), _c, w, true)
			draw_line(p.call(.4, .16), p.call(.5, .06), _c, w, true)
			draw_line(p.call(.6, .16), p.call(.5, .06), _c, w, true)
		"fase_2":                                   # manhã: sol pequeno
			_sol(o + Vector2(s, s) * 0.5, s * 0.16, s * 0.34, w, 8)
		"fase_3":                                   # tarde: sol cheio
			draw_circle(o + Vector2(s, s) * 0.5, s * 0.2, _c)
			_sol(o + Vector2(s, s) * 0.5, s * 0.28, s * 0.46, w, 12)
		"fase_4":                                   # tardezinha: meio sol no horizonte, seta para baixo
			_meio_sol(p, s, w)
			draw_line(p.call(.5, .06), p.call(.5, .32), _c, w, true)
			draw_line(p.call(.4, .22), p.call(.5, .32), _c, w, true)
			draw_line(p.call(.6, .22), p.call(.5, .32), _c, w, true)
		"fase_5":                                   # noite: lua
			_lua(o, s, w)


func _poli(pts: Array, w: float, cheio: bool = false) -> void:
	var v := PackedVector2Array(pts)
	if cheio:
		draw_colored_polygon(v, Color(_c, 0.85))
	v.append(pts[0])
	draw_polyline(v, _c, w, true)


func _gota(p: Callable, w: float, cheia: bool) -> void:
	var pts: Array = [p.call(.5, .08)]
	for k in 13:
		var a: float = -PI * 0.15 + PI * 1.3 * float(k) / 12.0
		pts.append(p.call(.5 + 0.28 * cos(a), .62 + 0.28 * sin(a)))
	_poli(pts, w, cheia)


func _lua(o: Vector2, s: float, w: float) -> void:
	var c: Vector2 = o + Vector2(s, s) * 0.5
	draw_arc(c, s * 0.36, PI * 0.35, PI * 1.65, 18, _c, w, true)
	draw_arc(c + Vector2(s * 0.16, -s * 0.06), s * 0.28, PI * 0.42, PI * 1.58, 16, _c, w, true)


func _sol(c: Vector2, r0: float, r1: float, w: float, raios: int) -> void:
	draw_arc(c, r0, 0.0, TAU, 16, _c, w, true)
	for k in raios:
		var a: float = TAU * float(k) / float(raios)
		var d := Vector2(cos(a), sin(a))
		draw_line(c + d * (r0 + w * 1.5), c + d * r1, _c, w, true)


func _meio_sol(p: Callable, s: float, w: float) -> void:
	draw_line(p.call(.08, .78), p.call(.92, .78), _c, w, true)
	draw_arc(p.call(.5, .78), s * 0.26, PI, TAU, 14, _c, w, true)


func _estrela(c: Vector2, r: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 2), c + Vector2(r * 0.6, 0), c + Vector2(0, r * 2), c + Vector2(-r * 0.6, 0)]), _c)
