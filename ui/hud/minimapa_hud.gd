class_name MinimapaHud
extends Control
## Minimapa circular com a bússola na moldura (M3D-02.5A). Só estrutura: sem imagem de mapa (o mapa definitivo vem
## depois). Gira com a câmera (vírgula/ponto): a frente da câmera fica para cima, e as letras andam pela moldura.
## Norte do mundo = -Z, leste = +X. Marcadores: o jogador (seta no centro), outros jogadores, fogueiras, camas,
## água e itens no chão, num raio de METROS. Redesenha no máximo REDESENHOS_S vezes por segundo.

const METROS: float = 35.0               ## o raio do mapa mostra 35 m
const FAIXA: float = 20.0                ## largura da moldura da bússola (px)
const REDESENHOS_S: float = 30.0
const RUMOS: Array = [["N", 0.0, true], ["NE", 45.0, false], ["E", 90.0, true], ["SE", 135.0, false],
	["S", 180.0, true], ["SW", 225.0, false], ["W", 270.0, true], ["NW", 315.0, false]]

var giro: float = 0.0                    ## da câmera (rad), atualizado pela HUD
var centro_mundo: Vector3 = Vector3.ZERO
var face: float = 0.0                    ## para onde o jogador olha (rad, padrão do Jogador)
var marcadores: Array = []               ## [[tipo, Vector3]] tipo: fogueira_acesa, fogueira, cama, agua, item, jogador
var _acumulado: float = 1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func atualizar(delta: float) -> void:
	_acumulado += delta
	if _acumulado >= 1.0 / REDESENHOS_S:
		_acumulado = 0.0
		queue_redraw()


func raio() -> float:
	return minf(size.x, size.y) * 0.5


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: float = raio()
	var ri: float = r - FAIXA
	# fundo e anéis finos
	draw_circle(c, r, Color(TemaAfterkin.FUNDO_FORTE, 0.82))
	draw_circle(c, ri, Color(0.11, 0.115, 0.1, 0.78))
	draw_arc(c, ri * 0.5, 0.0, TAU, 48, Color(TemaAfterkin.TRACO, 0.14), 1.0, true)
	draw_line(c + Vector2(-ri, 0), c + Vector2(ri, 0), Color(TemaAfterkin.TRACO, 0.08), 1.0)
	draw_line(c + Vector2(0, -ri), c + Vector2(0, ri), Color(TemaAfterkin.TRACO, 0.08), 1.0)
	draw_arc(c, r - 1.0, 0.0, TAU, 72, TemaAfterkin.TRACO, 1.5, true)
	draw_arc(c, ri, 0.0, TAU, 72, Color(TemaAfterkin.TRACO, 0.7), 1.0, true)
	# marcas da bússola a cada 15° (as de 45° ficam com as letras)
	for k in 24:
		if k % 3 == 0:
			continue
		var dir: Vector2 = EstadoHud.rumo_na_tela(deg_to_rad(15.0 * k), giro)
		draw_line(c + dir * (r - 4.0), c + dir * (r - 8.0), Color(TemaAfterkin.TRACO, 0.6), 1.0, true)
	var fonte: Font = get_theme_default_font()
	for rr in RUMOS:
		var grande: bool = rr[2]
		var tam: int = 14 if grande else 9
		var dir2: Vector2 = EstadoHud.rumo_na_tela(deg_to_rad(float(rr[1])), giro)
		var pos: Vector2 = c + dir2 * (r - FAIXA * 0.5)
		var txt: String = rr[0]
		var w: float = fonte.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
		var cor: Color = TemaAfterkin.DESTAQUE if txt == "N" else (TemaAfterkin.TEXTO if grande else TemaAfterkin.TEXTO_FRACO)
		draw_string_outline(fonte, pos + Vector2(-w * 0.5, tam * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 3, TemaAfterkin.SOMBRA_TEXTO)
		draw_string(fonte, pos + Vector2(-w * 0.5, tam * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)
	# marcadores
	var px: float = (ri - 6.0) / METROS
	for m in marcadores:
		var p3: Vector3 = m[1]
		var rel := Vector2(p3.x - centro_mundo.x, p3.z - centro_mundo.z)
		var t: Vector2 = EstadoHud.para_tela(rel, giro, px)
		if t.length() > ri - 6.0:
			continue
		_marcador(str(m[0]), c + t)
	# o jogador: seta no centro, na direção para onde olha
	var f: Vector2 = EstadoHud.rumo_na_tela(-face, giro)
	var lado := Vector2(-f.y, f.x)
	var seta := PackedVector2Array([c + f * 9.0, c - f * 6.0 + lado * 6.0, c - f * 2.5, c - f * 6.0 - lado * 6.0])
	draw_colored_polygon(seta, TemaAfterkin.DESTAQUE)
	seta.append(seta[0])
	draw_polyline(seta, TemaAfterkin.SOMBRA_TEXTO, 1.0, true)


func _marcador(tipo: String, p: Vector2) -> void:
	match tipo:
		"fogueira_acesa":
			draw_circle(p, 6.0, Color(TemaAfterkin.CALOR, 0.3))
			draw_circle(p, 3.4, TemaAfterkin.CALOR)
		"fogueira":
			draw_arc(p, 3.6, 0.0, TAU, 12, Color(TemaAfterkin.CALOR, 0.8), 1.4, true)
		"cama":
			draw_rect(Rect2(p - Vector2(3.5, 2.0), Vector2(7.0, 4.0)), TemaAfterkin.TEXTO, false, 1.2)
		"agua":
			draw_circle(p, 3.8, TemaAfterkin.AGUA)
		"item":
			draw_circle(p, 2.0, TemaAfterkin.TEXTO_FRACO)
		"jogador":
			draw_circle(p, 3.2, TemaAfterkin.TEXTO)
