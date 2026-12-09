class_name RetratoHud
extends Control
## Retrato circular do personagem (revisão da HUD, 08/12/2026), no canto superior esquerdo, com aro de metal gasto.
## PROVISÓRIO: um busto genérico na cor da espécie. O retrato real (aparência, gênero, espécie, transformações e
## equipamento visível) chega com os personagens 3D (M3D-04); só este nó muda.

const COR_ESPECIE: Dictionary = {"human": Color("8a8273"), "vampire": Color("7a2a30"), "zombie": Color("6f7a4a"),
	"rat": Color("6d5e4c")}

## Nível (M3D-03): "" esconde a aba; "—" em DEV enquanto não há dado; "12" quando houver.
var nivel: String = "":
	set(v):
		if v != nivel:
			nivel = v
			queue_redraw()
var especie: String = "":
	set(v):
		if v != especie:
			especie = v
			queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.5
	if nivel != "":
		_aba_nivel(c, r)
	draw_circle(c, r - 2.0, TemaAfterkin.GRAFITE)
	var tom: Color = COR_ESPECIE.get(especie, TemaAfterkin.TRACO)
	draw_circle(c + Vector2(0, -r * 0.25), r * 0.62, Color(tom, 0.18))          # luz de fundo
	var s: float = r * 1.5                                                     # busto: cabeça e ombros
	var o: Vector2 = c - Vector2(s, s) * 0.5 + Vector2(0, r * 0.12)
	draw_circle(o + Vector2(0.5, 0.36) * s, s * 0.17, Color(tom, 0.9))
	var ombro := PackedVector2Array()
	for k in 17:
		var a: float = PI + PI * float(k) / 16.0
		var pt: Vector2 = o + Vector2(0.5, 1.0) * s + Vector2(cos(a) * s * 0.36, sin(a) * s * 0.4)
		pt.y = minf(pt.y, c.y + r * 0.86)
		ombro.append(pt)
	draw_colored_polygon(ombro, Color(tom, 0.9))
	TemaAfterkin.anel(self, c, r, maxf(3.0, r * 0.09))
	if nivel != "":
		_texto_nivel(c, r)


## Aba do nível: sai de baixo do aro como uma sombra escura e se desfaz em transparência (uma peça só com o retrato).
func _aba_nivel(c: Vector2, r: float) -> void:
	var y0: float = c.y + r * 0.45
	var y1: float = c.y + r + 24.0
	var escuro := Color(0.035, 0.035, 0.03, 0.92)
	var pts := PackedVector2Array([Vector2(c.x - r * 0.74, y0), Vector2(c.x + r * 0.74, y0), Vector2(c.x + r * 0.62, y1), Vector2(c.x - r * 0.62, y1)])
	draw_polygon(pts, PackedColorArray([escuro, escuro, Color(escuro, 0.0), Color(escuro, 0.0)]))
	var meio := PackedVector2Array([Vector2(c.x - r * 0.7, c.y + r - 2.0), Vector2(c.x + r * 0.7, c.y + r - 2.0), Vector2(c.x + r * 0.64, y1 - 6.0), Vector2(c.x - r * 0.64, y1 - 6.0)])
	draw_polygon(meio, PackedColorArray([Color(escuro, 0.6), Color(escuro, 0.6), Color(escuro, 0.0), Color(escuro, 0.0)]))


## "Nv." menor e o número em destaque, centralizados no retrato, com sombra para ler no claro e no escuro.
func _texto_nivel(c: Vector2, r: float) -> void:
	var f1: Font = TemaAfterkin.fonte_hud(false)
	var f2: Font = TemaAfterkin.fonte_hud(true)
	var t1: int = 14
	var t2: int = 18
	var a: String = "Nv. "
	var w1: float = f1.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, t1).x
	var w2: float = f2.get_string_size(nivel, HORIZONTAL_ALIGNMENT_LEFT, -1, t2).x
	var x: float = c.x - (w1 + w2) * 0.5
	var y: float = c.y + r + 15.0
	for p in [[f1, a, t1, x, Color(TemaAfterkin.TEXTO, 0.85)], [f2, nivel, t2, x + w1, Color("f2ece0")]]:
		var fo: Font = p[0]
		var pos := Vector2(float(p[3]), y)
		fo.draw_string_outline(get_canvas_item(), pos + Vector2(0, 1), str(p[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, int(p[2]), 4, Color(0, 0, 0, 0.55))
		fo.draw_string(get_canvas_item(), pos, str(p[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, int(p[2]), p[4])
