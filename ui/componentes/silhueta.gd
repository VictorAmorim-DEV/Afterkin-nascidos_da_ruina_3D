class_name Silhueta
extends Control
## Silhueta PROVISÓRIA do personagem na tela do inventário (M3D-02.5B, revisão visual), em traço fino com
## preenchimento em degradê, sombra no chão e linhas finas ligando cada encaixe à parte do corpo. Será trocada pela
## representação do personagem 3D equipado (M3D-04). Só desenha quando muda de tamanho ou de ligações.

var area: Rect2 = Rect2()                  ## onde fica a figura (vazio = o controle inteiro)
## Ligações [ponto do slot (coords. deste controle), âncora no corpo (unidades de cabeça; x do centro), ativo?].
var ligacoes: Array = []:
	set(v):
		ligacoes = v
		queue_redraw()

## Metade direita do contorno (x ≥ 0), em unidades de cabeça (figura de 8 cabeças), do pescoço ao gancho.
const MEIO: Array = [
	Vector2(0.17, 1.02), Vector2(0.5, 1.2), Vector2(0.92, 1.38), Vector2(1.08, 1.66), Vector2(1.14, 2.35),
	Vector2(1.2, 3.0), Vector2(1.24, 3.6), Vector2(1.2, 3.98), Vector2(1.26, 4.32), Vector2(1.12, 4.62),
	Vector2(0.98, 4.34), Vector2(1.0, 3.98), Vector2(0.97, 3.4), Vector2(0.92, 2.95), Vector2(0.86, 2.15),
	Vector2(0.76, 2.0), Vector2(0.66, 3.15), Vector2(0.74, 3.9), Vector2(0.7, 4.8), Vector2(0.58, 5.75),
	Vector2(0.6, 6.4), Vector2(0.42, 7.35), Vector2(0.52, 7.68), Vector2(0.14, 7.74), Vector2(0.13, 7.35),
	Vector2(0.16, 6.4), Vector2(0.13, 5.75), Vector2(0.09, 4.6), Vector2(0.0, 4.18)]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


## Ponto da figura (unidades de cabeça) em coordenadas deste controle.
func ponto(u: Vector2) -> Vector2:
	var a: Rect2 = area if area.size != Vector2.ZERO else Rect2(Vector2.ZERO, size)
	var k: float = minf(a.size.y / 8.1, a.size.x / 2.7)
	return Vector2(a.get_center().x + u.x * k, a.position.y + (a.size.y - 8.0 * k) * 0.5 + u.y * k)


func _draw() -> void:
	var traco := Color(TemaAfterkin.TRACO, 0.55)
	# sombra no chão
	var pe: Vector2 = ponto(Vector2(0, 7.78))
	var k: float = ponto(Vector2(1, 0)).x - ponto(Vector2.ZERO).x
	draw_set_transform(pe, 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, k * 1.3, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO)
	# ligações dos encaixes (atrás da figura)
	for l in ligacoes:
		var de: Vector2 = l[0]
		var ate: Vector2 = ponto(l[1])
		var c := Color(TemaAfterkin.TRACO, 0.32 if bool(l[2]) else 0.12)
		var dobra := Vector2(de.x + signf(ate.x - de.x) * 12.0, de.y)
		draw_polyline(PackedVector2Array([de, dobra, ate]), c, 1.0, true)
		draw_circle(ate, 2.0, c)
	# corpo: contorno espelhado, preenchido em degradê (claro em cima, escuro embaixo)
	var pts := PackedVector2Array()
	var cores := PackedColorArray()
	var lista: Array = []
	for v in MEIO:
		lista.append(v)
	for i in range(MEIO.size() - 2, -1, -1):
		var v: Vector2 = MEIO[i]
		lista.append(Vector2(-v.x, v.y))
	for v in lista:
		pts.append(ponto(v))
		cores.append(Color(TemaAfterkin.TRACO, lerpf(0.16, 0.04, (v as Vector2).y / 8.0)))
	draw_polygon(pts, cores)
	var linha := PackedVector2Array(pts)
	linha.append(pts[0])
	draw_polyline(linha, traco, 1.4, true)
	# cabeça
	var cab: Vector2 = ponto(Vector2(0, 0.56))
	draw_set_transform(cab, 0.0, Vector2(0.82, 1.0))
	draw_circle(Vector2.ZERO, k * 0.44, Color(TemaAfterkin.TRACO, 0.16))
	draw_arc(Vector2.ZERO, k * 0.44, 0.0, TAU, 32, traco, 1.4 / 0.82, true)
	draw_set_transform(Vector2.ZERO)
	# detalhes discretos: gola, cinto, joelhos
	var fraco := Color(TemaAfterkin.TRACO, 0.22)
	draw_polyline(PackedVector2Array([ponto(Vector2(-0.3, 1.12)), ponto(Vector2(0, 1.42)), ponto(Vector2(0.3, 1.12))]), fraco, 1.0, true)
	draw_line(ponto(Vector2(-0.7, 3.78)), ponto(Vector2(0.7, 3.78)), fraco, 1.0, true)
	draw_line(ponto(Vector2(-0.72, 3.95)), ponto(Vector2(0.72, 3.95)), fraco, 1.0, true)
	for x in [-0.36, 0.36]:
		draw_arc(ponto(Vector2(x, 5.75)), k * 0.12, PI * 0.2, PI * 0.8, 6, fraco, 1.0, true)
