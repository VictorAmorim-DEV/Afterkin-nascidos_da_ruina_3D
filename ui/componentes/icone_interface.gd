class_name IconeInterface
extends Control
## Ícones de traço fino das telas (revisão visual da 02.5B), desenhados em código como os da HUD (IconeHud), sem
## textura: PROVISÓRIOS até os ícones definitivos. Encaixes do corpo (cabeca, olhos, rosto, pescoco, tronco,
## roupa_externa, protecao, costas, mao, mao2, maos, cintura, pernas, pes), seções (mochila, bau, chao, peso,
## martelo, atalho), marcas (todas, construcao, cura, cadeado, ok, falta, fechar) e categorias das configurações
## (cfg_jogo, cfg_graficos, cfg_audio, cfg_controles; M3D-02.5C2) e do diário (dia_missoes, dia_personagem,
## dia_habilidades, dia_comunidades, dia_conhecimento; M3D-02.5C3), mais as páginas internas do diário
## (mis_principal, mis_secundaria, seta_baixo, seta_dir, foto, atr_for/des/con/agi/int/per, inf_corpo, inf_pontaria,
## inf_furtividade, inf_sobrevivencia, inf_infeccao; M3D-02.5C3C; redefinir e info no refinamento artístico).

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
var _c: Color = TemaAfterkin.TEXTO
var _w: float = 1.5


static func novo(t: String, c: Color = TemaAfterkin.TEXTO, lado: float = 18.0) -> IconeInterface:
	var i := IconeInterface.new()
	i.tipo = t
	i.cor = c
	i.custom_minimum_size = Vector2(lado, lado)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	_c = cor
	var s: float = minf(size.x, size.y)
	var o: Vector2 = (size - Vector2(s, s)) * 0.5
	_w = maxf(1.2, s / 14.0)
	var p := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * s
	match tipo:
		"cabeca":                                    # capacete
			draw_arc(p.call(.5, .62), s * .32, PI, TAU, 16, _c, _w, true)
			_l(p, .1, .62, .9, .62)
			_l(p, .5, .3, .5, .62)
		"olhos":                                     # óculos de proteção
			draw_arc(p.call(.3, .52), s * .16, 0.0, TAU, 14, _c, _w, true)
			draw_arc(p.call(.7, .52), s * .16, 0.0, TAU, 14, _c, _w, true)
			_l(p, .46, .52, .54, .52)
			_l(p, .08, .46, .14, .5)
			_l(p, .92, .46, .86, .5)
		"rosto":                                     # máscara
			_poli([p.call(.2, .25), p.call(.8, .25), p.call(.82, .55), p.call(.62, .85), p.call(.38, .85), p.call(.18, .55)])
			_l(p, .3, .45, .43, .45)
			_l(p, .57, .45, .7, .45)
		"pescoco":                                   # colar
			draw_arc(p.call(.5, .3), s * .3, PI * 0.1, PI * 0.9, 14, _c, _w, true)
			_poli([p.call(.5, .6), p.call(.6, .72), p.call(.5, .86), p.call(.4, .72)])
		"tronco":                                    # camiseta
			_camisa(p)
		"roupa_externa":                             # jaqueta
			_camisa(p)
			_l(p, .5, .3, .5, .85)
			_l(p, .38, .2, .5, .36)
			_l(p, .62, .2, .5, .36)
		"protecao":                                  # colete / proteção
			_poli([p.call(.5, .12), p.call(.84, .24), p.call(.8, .58), p.call(.5, .88), p.call(.2, .58), p.call(.16, .24)])
			_l(p, .5, .3, .5, .7)
		"costas", "mochila":                         # mochila
			_poli([p.call(.24, .3), p.call(.76, .3), p.call(.8, .88), p.call(.2, .88)])
			draw_arc(p.call(.5, .3), s * .14, PI, TAU, 10, _c, _w, true)
			_l(p, .24, .5, .76, .5)
			_poli([p.call(.38, .62), p.call(.62, .62), p.call(.62, .76), p.call(.38, .76)])
		"mao", "mao2", "martelo":                    # ferramenta na mão (mao2: espelhada)
			var e: float = -1.0 if tipo == "mao2" else 1.0
			var q := func(x: float, y: float) -> Vector2: return p.call(.5 + (x - .5) * e, y)
			draw_line(q.call(.25, .88), q.call(.68, .3), _c, _w, true)
			_poli([q.call(.5, .22), q.call(.78, .1), q.call(.9, .3), q.call(.72, .44)])
		"maos":                                      # luva
			_poli([p.call(.3, .9), p.call(.28, .4), p.call(.36, .18), p.call(.46, .18), p.call(.5, .36), p.call(.56, .16),
				p.call(.66, .18), p.call(.66, .42), p.call(.8, .4), p.call(.72, .62), p.call(.66, .9)])
		"cintura":                                   # cinto
			_l(p, .08, .4, .92, .4)
			_l(p, .08, .62, .92, .62)
			_poli([p.call(.4, .32), p.call(.6, .32), p.call(.6, .7), p.call(.4, .7)])
		"pernas":                                    # calça
			_poli([p.call(.28, .12), p.call(.72, .12), p.call(.78, .9), p.call(.58, .9), p.call(.5, .36), p.call(.42, .9), p.call(.22, .9)])
		"pes":                                       # bota
			_poli([p.call(.3, .12), p.call(.56, .12), p.call(.56, .58), p.call(.86, .7), p.call(.86, .86), p.call(.3, .86)])
		"bau":                                       # baú
			_poli([p.call(.12, .32), p.call(.88, .32), p.call(.88, .84), p.call(.12, .84)])
			_l(p, .12, .48, .88, .48)
			_poli([p.call(.44, .42), p.call(.56, .42), p.call(.56, .58), p.call(.44, .58)])
		"chao":                                      # chão (itens largados)
			_l(p, .08, .8, .92, .8)
			_poli([p.call(.2, .8), p.call(.3, .62), p.call(.44, .66), p.call(.46, .8)])
			_poli([p.call(.56, .8), p.call(.62, .54), p.call(.8, .58), p.call(.82, .8)])
			_l(p, .5, .1, .5, .4)
			_l(p, .4, .3, .5, .4)
			_l(p, .6, .3, .5, .4)
		"peso":                                      # kettlebell
			draw_arc(p.call(.5, .62), s * .27, 0.0, TAU, 18, _c, _w, true)
			draw_arc(p.call(.5, .34), s * .16, PI, TAU, 10, _c, _w, true)
			_l(p, .34, .34, .38, .42)
			_l(p, .66, .34, .62, .42)
		"atalho":                                    # raio / ação rápida
			_poli([p.call(.56, .08), p.call(.26, .56), p.call(.48, .56), p.call(.42, .92), p.call(.74, .42), p.call(.52, .42)])
		"todas":                                     # grade 2×2
			for x in [.18, .56]:
				for y in [.18, .56]:
					_poli([p.call(x, y), p.call(x + .26, y), p.call(x + .26, y + .26), p.call(x, y + .26)])
		"construcao":                                # casa
			_poli([p.call(.14, .5), p.call(.5, .16), p.call(.86, .5), p.call(.78, .5), p.call(.78, .86), p.call(.22, .86), p.call(.22, .5)])
			_poli([p.call(.42, .62), p.call(.58, .62), p.call(.58, .86), p.call(.42, .86)])
		"cura":                                      # cruz
			_poli([p.call(.4, .14), p.call(.6, .14), p.call(.6, .4), p.call(.86, .4), p.call(.86, .6), p.call(.6, .6),
				p.call(.6, .86), p.call(.4, .86), p.call(.4, .6), p.call(.14, .6), p.call(.14, .4), p.call(.4, .4)])
		"cadeado":                                   # slot bloqueado (sem mochila que o libere)
			_poli([p.call(.24, .46), p.call(.76, .46), p.call(.76, .88), p.call(.24, .88)])
			draw_arc(p.call(.5, .46), s * .17, PI, TAU, 10, _c, _w, true)
			_l(p, .33, .46, .33, .36)
			_l(p, .67, .46, .67, .36)
		"organizar":                                 # linhas em ordem (auto-organizar)
			_l(p, .16, .26, .84, .26)
			_l(p, .16, .5, .66, .5)
			_l(p, .16, .74, .48, .74)
		"cfg_jogo":                                  # configurações: três controles deslizantes (preferências)
			for k in 3:
				var y: float = .26 + .24 * k
				var x: float = [.62, .34, .52][k]
				_l(p, .14, y, .86, y)
				draw_circle(p.call(x, y), s * .075, _c)
		"cfg_graficos":                              # configurações: monitor
			_poli([p.call(.12, .2), p.call(.88, .2), p.call(.88, .68), p.call(.12, .68)])
			_l(p, .5, .68, .5, .82)
			_l(p, .32, .84, .68, .84)
		"cfg_audio":                                 # configurações: alto-falante com ondas
			_poli([p.call(.14, .4), p.call(.3, .4), p.call(.5, .22), p.call(.5, .78), p.call(.3, .6), p.call(.14, .6)])
			draw_arc(p.call(.5, .5), s * .2, -PI * 0.28, PI * 0.28, 8, _c, _w, true)
			draw_arc(p.call(.5, .5), s * .34, -PI * 0.3, PI * 0.3, 10, _c, _w, true)
		"cfg_controles":                             # configurações: teclado
			_poli([p.call(.08, .28), p.call(.92, .28), p.call(.92, .74), p.call(.08, .74)])
			for k in 4:
				draw_circle(p.call(.24 + .17 * k, .42), s * .035, _c)
			_l(p, .3, .6, .7, .6)
		"dia_missoes":                               # diário: bandeira fincada (objetivo)
			_l(p, .26, .12, .26, .9)
			_poli([p.call(.26, .16), p.call(.8, .26), p.call(.6, .38), p.call(.8, .5), p.call(.26, .5)])
		"dia_personagem":                            # diário: busto
			draw_arc(p.call(.5, .32), s * .17, 0.0, TAU, 18, _c, _w, true)
			draw_arc(p.call(.5, .92), s * .34, PI, TAU, 16, _c, _w, true)
		"dia_habilidades":                           # diário: estrela de quatro pontas (aprendizado)
			_poli([p.call(.5, .1), p.call(.6, .4), p.call(.9, .5), p.call(.6, .6), p.call(.5, .9), p.call(.4, .6),
				p.call(.1, .5), p.call(.4, .4)])
		"dia_comunidades":                           # diário: duas casas
			_poli([p.call(.08, .86), p.call(.08, .5), p.call(.3, .3), p.call(.52, .5), p.call(.52, .86)])
			_poli([p.call(.52, .86), p.call(.52, .58), p.call(.72, .4), p.call(.92, .58), p.call(.92, .86)])
			_l(p, .24, .86, .24, .66)
		"dia_conhecimento":                          # diário: livro aberto
			_poli([p.call(.5, .26), p.call(.5, .84), p.call(.1, .74), p.call(.1, .16)])
			_poli([p.call(.5, .26), p.call(.9, .16), p.call(.9, .74), p.call(.5, .84)])
			_l(p, .2, .34, .4, .39)
			_l(p, .6, .39, .8, .34)
		"mis_principal":                             # diário: missão principal (losango)
			_poli([p.call(.5, .12), p.call(.86, .5), p.call(.5, .88), p.call(.14, .5)])
			_poli([p.call(.5, .34), p.call(.66, .5), p.call(.5, .66), p.call(.34, .5)])
		"mis_secundaria":                            # diário: missão secundária (relógio)
			draw_arc(p.call(.5, .5), s * .36, 0.0, TAU, 20, _c, _w, true)
			_l(p, .5, .5, .5, .28)
			_l(p, .5, .5, .66, .58)
		"seta_baixo":
			draw_polyline(PackedVector2Array([p.call(.25, .38), p.call(.5, .64), p.call(.75, .38)]), _c, _w, true)
		"seta_dir":
			draw_polyline(PackedVector2Array([p.call(.38, .25), p.call(.64, .5), p.call(.38, .75)]), _c, _w, true)
		"foto":                                      # câmera fotográfica
			_poli([p.call(.1, .3), p.call(.9, .3), p.call(.9, .82), p.call(.1, .82)])
			draw_polyline(PackedVector2Array([p.call(.34, .3), p.call(.42, .18), p.call(.58, .18), p.call(.66, .3)]), _c, _w, true)
			draw_arc(p.call(.5, .56), s * .17, 0.0, TAU, 18, _c, _w, true)
		"atr_for":                                   # atributo Força: halter
			_l(p, .24, .5, .76, .5)
			_poli([p.call(.14, .3), p.call(.26, .3), p.call(.26, .7), p.call(.14, .7)])
			_poli([p.call(.74, .3), p.call(.86, .3), p.call(.86, .7), p.call(.74, .7)])
			_l(p, .06, .4, .06, .6)
			_l(p, .94, .4, .94, .6)
		"atr_des":                                   # atributo Destreza: mão aberta
			_poli([p.call(.3, .5), p.call(.7, .5), p.call(.7, .76), p.call(.58, .9), p.call(.4, .9), p.call(.3, .76)])
			_l(p, .36, .5, .36, .22)
			_l(p, .47, .5, .47, .14)
			_l(p, .58, .5, .58, .18)
			_l(p, .69, .52, .69, .3)
			_l(p, .3, .62, .16, .46)
		"atr_con":                                   # atributo Constituição: coração com pulso
			draw_arc(p.call(.34, .36), s * .16, PI * 0.8, TAU, 14, _c, _w, true)
			draw_arc(p.call(.66, .36), s * .16, PI, TAU + PI * 0.2, 14, _c, _w, true)
			_l(p, .2, .44, .5, .84)
			_l(p, .8, .44, .5, .84)
			draw_polyline(PackedVector2Array([p.call(.24, .54), p.call(.4, .54), p.call(.46, .42), p.call(.54, .64),
				p.call(.6, .54), p.call(.76, .54)]), _c, _w * 0.8, true)
		"atr_agi":                                   # atributo Agilidade: correndo
			draw_arc(p.call(.62, .18), s * .08, 0.0, TAU, 12, _c, _w, true)
			_l(p, .58, .28, .48, .56)
			_l(p, .56, .34, .74, .46)
			_l(p, .56, .34, .38, .42)
			_l(p, .48, .56, .66, .72)
			_l(p, .66, .72, .62, .9)
			_l(p, .48, .56, .34, .72)
			_l(p, .34, .72, .18, .72)
		"atr_int":                                   # atributo Inteligência: cérebro
			draw_arc(p.call(.4, .5), s * .26, PI * 0.5, PI * 1.5, 16, _c, _w, true)
			draw_arc(p.call(.6, .5), s * .26, -PI * 0.5, PI * 0.5, 16, _c, _w, true)
			_l(p, .4, .24, .6, .24)
			_l(p, .4, .76, .6, .76)
			_l(p, .5, .24, .5, .76)
			draw_arc(p.call(.34, .44), s * .08, 0.0, PI, 8, _c, _w * 0.8, true)
			draw_arc(p.call(.66, .56), s * .08, PI, TAU, 8, _c, _w * 0.8, true)
		"atr_per":                                   # atributo Percepção: olho
			draw_arc(p.call(.5, .82), s * .5, PI * 1.22, PI * 1.78, 18, _c, _w, true)
			draw_arc(p.call(.5, .18), s * .5, PI * 0.22, PI * 0.78, 18, _c, _w, true)
			draw_arc(p.call(.5, .5), s * .13, 0.0, TAU, 14, _c, _w, true)
			draw_circle(p.call(.5, .5), s * .05, _c)
		"inf_corpo":                                 # influência: lâminas cruzadas
			_l(p, .18, .18, .82, .82)
			_l(p, .82, .18, .18, .82)
			_l(p, .62, .76, .76, .62)
			_l(p, .24, .62, .38, .76)
		"inf_pontaria":                              # influência: mira
			draw_arc(p.call(.5, .5), s * .3, 0.0, TAU, 20, _c, _w, true)
			_l(p, .5, .08, .5, .32)
			_l(p, .5, .68, .5, .92)
			_l(p, .08, .5, .32, .5)
			_l(p, .68, .5, .92, .5)
			draw_circle(p.call(.5, .5), s * .05, _c)
		"inf_furtividade":                           # influência: capuz
			draw_polyline(PackedVector2Array([p.call(.2, .88), p.call(.24, .46), p.call(.5, .12), p.call(.76, .46),
				p.call(.8, .88)]), _c, _w, true)
			draw_arc(p.call(.5, .6), s * .18, PI, TAU, 12, _c, _w, true)
			_l(p, .32, .6, .32, .88)
			_l(p, .68, .6, .68, .88)
		"inf_sobrevivencia":                         # influência: fogueira
			_poli([p.call(.5, .12), p.call(.66, .38), p.call(.63, .56), p.call(.5, .64), p.call(.37, .56), p.call(.34, .38)])
			_l(p, .2, .86, .8, .7)
			_l(p, .2, .7, .8, .86)
		"inf_infeccao":                              # influência: risco biológico (simplificado)
			draw_arc(p.call(.5, .3), s * .16, 0.0, TAU, 14, _c, _w, true)
			draw_arc(p.call(.31, .64), s * .16, 0.0, TAU, 14, _c, _w, true)
			draw_arc(p.call(.69, .64), s * .16, 0.0, TAU, 14, _c, _w, true)
			draw_circle(p.call(.5, .53), s * .06, _c)
		"redefinir":                                 # seta circular (desfazer)
			draw_arc(p.call(.5, .52), s * .3, PI * 1.25, PI * 2.95, 20, _c, _w, true)
			draw_polyline(PackedVector2Array([p.call(.14, .2), p.call(.24, .38), p.call(.42, .3)]), _c, _w, true)
		"info":                                      # i dentro do círculo
			draw_arc(p.call(.5, .5), s * .4, 0.0, TAU, 24, _c, _w, true)
			_l(p, .5, .44, .5, .74)
			draw_circle(p.call(.5, .29), _w * 0.75, _c)
		"ok":
			draw_polyline(PackedVector2Array([p.call(.18, .52), p.call(.42, .76), p.call(.84, .26)]), _c, _w * 1.3, true)
		"falta", "fechar":
			_l(p, .22, .22, .78, .78)
			_l(p, .78, .22, .22, .78)


func _l(p: Callable, x0: float, y0: float, x1: float, y1: float) -> void:
	draw_line(p.call(x0, y0), p.call(x1, y1), _c, _w, true)


func _poli(pts: Array) -> void:
	var v := PackedVector2Array(pts)
	v.append(pts[0])
	draw_polyline(v, _c, _w, true)


func _camisa(p: Callable) -> void:
	_poli([p.call(.36, .16), p.call(.64, .16), p.call(.9, .32), p.call(.8, .48), p.call(.72, .42), p.call(.72, .86),
		p.call(.28, .86), p.call(.28, .42), p.call(.2, .48), p.call(.1, .32)])
