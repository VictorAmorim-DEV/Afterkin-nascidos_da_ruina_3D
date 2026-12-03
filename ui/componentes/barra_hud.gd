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


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(0, 0, 0, 0.55), true)
	var c: Color = TemaAfterkin.ALERTA if alerta else cor
	if valor > 0.0:
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * valor, size.y)), c, true)
	draw_rect(r, TemaAfterkin.TRACO_FRACO, false, 1.0)
