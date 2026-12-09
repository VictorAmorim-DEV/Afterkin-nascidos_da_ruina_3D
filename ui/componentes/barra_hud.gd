class_name BarraHud
extends Control
## Barra fina de status (M3D-02.5A): trilho escuro, preenchimento na cor funcional e traço de 1 px. Só redesenha
## quando o valor visível muda (passos de 0,5%), para não pesar a cada quadro. 'alerta' faz o preenchimento
## ficar na cor de alerta (valor crítico).

var cor: Color = TemaAfterkin.DESTAQUE
var valor: float = 1.0                 ## 0..1
var alerta: bool = false
var _desenhado: float = -1.0
var _alerta_desenhado: bool = false


func definir(v: float, critico: bool = false) -> void:
	valor = clampf(v, 0.0, 1.0)
	alerta = critico
	var passo: float = roundf(valor * 200.0) / 200.0
	if passo != _desenhado or alerta != _alerta_desenhado:
		_desenhado = passo
		_alerta_desenhado = alerta
		queue_redraw()


## Revisão da HUD (08/12/2026, rev. 2): no estilo da referência — trilho fundo, preenchimento com luz em cima e
## sombra embaixo (lê como volume, sem textura), ponta direita chanfrada e aro escuro fino.
func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var ch: float = minf(h * 0.8, 10.0)                    # chanfro da ponta direita
	_poli([Vector2(0, 0), Vector2(w, 0), Vector2(w - ch, h), Vector2(0, h)], Color(0.02, 0.02, 0.02, 0.85))
	draw_line(Vector2(1.5, 2.0), Vector2(w - 2.0, 2.0), Color(0, 0, 0, 0.5), 1.0)   # sombra interna no vazio
	var c: Color = TemaAfterkin.ALERTA if alerta else cor
	var x0: float = 2.0
	var y0: float = 2.0
	var y1: float = h - 2.0
	var largura: float = (w - 4.0) * valor
	if largura > 0.5:
		var xa: float = x0 + largura                          # a ponta do preenchimento também é chanfrada
		var fill := [Vector2(x0, y0), Vector2(xa, y0), Vector2(maxf(x0, xa - ch * (y1 - y0) / h), y1), Vector2(x0, y1)]
		# gradiente vertical discreto: luz em cima, cor plena no meio, sombra embaixo (profundidade sem brilho)
		var cima: Color = c.lightened(0.22)
		var baixo: Color = c.darkened(0.3)
		draw_polygon(PackedVector2Array(fill), PackedColorArray([cima, cima, baixo, baixo]))
		var yl: float = y0 + (y1 - y0) * 0.38
		var reflexo := [Vector2(x0, y0), Vector2(xa, y0), Vector2(maxf(x0, xa - ch * (yl - y0) / h), yl), Vector2(x0, yl)]
		draw_polygon(PackedVector2Array(reflexo), PackedColorArray([Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.0)]))
		draw_line(Vector2(maxf(x0, xa - ch * (y1 - y0) / h) - 0.5, y1), Vector2(xa - 0.5, y0), Color(c.lightened(0.4), 0.8), 1.0, true)   # aresta da ponta
	var borda := PackedVector2Array([Vector2(0.5, 0.5), Vector2(w - 0.5, 0.5), Vector2(w - ch - 0.5, h - 0.5), Vector2(0.5, h - 0.5), Vector2(0.5, 0.5)])
	draw_polyline(borda, Color(0, 0, 0, 0.85), 1.0, true)
	draw_line(Vector2(1.5, 1.0), Vector2(w - 1.5, 1.0), Color(TemaAfterkin.METAL_CLARO, 0.25), 1.0)


func _poli(pts: Array, c: Color) -> void:
	draw_colored_polygon(PackedVector2Array(pts), c)
