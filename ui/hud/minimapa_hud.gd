class_name MinimapaHud
extends Control
## Minimapa circular com a bússola na moldura (M3D-02.5A). Só estrutura: sem imagem de mapa (o mapa definitivo vem
## depois). Gira com a câmera (vírgula/ponto): a frente da câmera fica para cima, e as letras andam pela moldura.
## Norte do mundo = -Z, leste = +X. Marcadores: o jogador (seta no centro), outros jogadores, fogueiras, camas,
## água e itens no chão, num raio de METROS. Redesenha no máximo REDESENHOS_S vezes por segundo.

const METROS: float = 35.0               ## o raio do mapa mostra 35 m
const FAIXA: float = 16.0                ## largura do aro da bússola (px)
const REDESENHOS_S: float = 30.0
const RUMOS: Array = [["N", 0.0, true], ["NE", 45.0, false], ["E", 90.0, true], ["SE", 135.0, false],
	["S", 180.0, true], ["SW", 225.0, false], ["W", 270.0, true], ["NW", 315.0, false]]

var giro: float = 0.0                    ## da câmera (rad), atualizado pela HUD
## Orientação (08/12/2026): true = Norte fixo no topo (padrão; mapa geográfico, -Z em cima e +X à direita, só a seta
## gira); false = acompanhar câmera (o comportamento rotativo anterior). Preferência em PreferenciasJogo.
var norte_fixo: bool = true:
	set(v):
		if v != norte_fixo:
			norte_fixo = v
			queue_redraw()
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


## Giro usado no desenho: mapa, rumos, marcadores e seta usam a MESMA referência.
func giro_efetivo() -> float:
	return 0.0 if norte_fixo else giro


## Direção na tela de um rumo do mundo (rad; 0 = N, PI/2 = L), na orientação atual.
func rumo_tela(rumo: float) -> Vector2:
	return EstadoHud.rumo_na_tela(rumo, giro_efetivo())


## Deslocamento na tela (px a partir do centro) de um ponto do mundo, na orientação atual.
func ponto_tela(p3: Vector3) -> Vector2:
	var rel := Vector2(p3.x - centro_mundo.x, p3.z - centro_mundo.z)
	return EstadoHud.para_tela(rel, giro_efetivo(), (raio() - FAIXA - 6.0) / METROS)


## Direção da seta do jogador na tela (face é a rotation.y do visual: rumo = -face).
func direcao_seta() -> Vector2:
	return rumo_tela(-face)


func raio() -> float:
	return minf(size.x, size.y) * 0.5


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: float = raio()
	var ri: float = r - FAIXA
	var g: float = giro_efetivo()                 # 0 = Norte fixo no topo; senão acompanha a câmera
	# estilo da referência (08/12/2026): miolo escuro esverdeado, aro grosso de metal gasto com dois pinos nas
	# laterais e o "N" num selo sobre o aro (fixo às 12 h no modo Norte fixo; gira no modo acompanhar câmera)
	draw_circle(c, ri, Color(0.10, 0.115, 0.085, 0.9))
	draw_circle(c, ri * 0.72, Color(0.12, 0.135, 0.1, 0.35))
	draw_arc(c, ri * 0.5, 0.0, TAU, 48, Color(TemaAfterkin.TRACO, 0.12), 1.0, true)
	draw_line(c + Vector2(-ri, 0), c + Vector2(ri, 0), Color(TemaAfterkin.TRACO, 0.07), 1.0)
	draw_line(c + Vector2(0, -ri), c + Vector2(0, ri), Color(TemaAfterkin.TRACO, 0.07), 1.0)
	draw_arc(c, ri + 1.5, 0.0, TAU, 72, Color(0, 0, 0, 0.6), 3.0, true)            # sombra interna do aro
	draw_arc(c, r - FAIXA * 0.5, 0.0, TAU, 96, Color(0.16, 0.15, 0.135, 0.97), FAIXA, true)
	draw_arc(c, r - FAIXA * 0.5, 0.0, TAU, 96, Color(0.05, 0.05, 0.045, 0.5), FAIXA * 0.35, true)
	TemaAfterkin.anel(self, c, r, 3.0)
	draw_arc(c, ri + 0.5, PI * 0.75, PI * 1.75, 48, Color(0, 0, 0, 0.7), 1.2, true)
	draw_arc(c, ri + 0.5, -PI * 0.25, PI * 0.75, 48, Color(TemaAfterkin.METAL_CLARO, 0.5), 1.0, true)
	for lado in [-1.0, 1.0]:                                                           # pinos laterais (fixos)
		var pino: Vector2 = c + Vector2(lado * (r - FAIXA * 0.5), 0.0)
		draw_circle(pino, 3.2, Color(0.08, 0.08, 0.07))
		draw_circle(pino - Vector2(0.8, 0.8), 1.6, Color(TemaAfterkin.METAL_CLARO, 0.7))
	# marcas a cada 15° (as de 45° ficam com as letras)
	for k in 24:
		if k % 3 == 0:
			continue
		var dir: Vector2 = EstadoHud.rumo_na_tela(deg_to_rad(15.0 * k), g)
		draw_line(c + dir * (r - 5.0), c + dir * (r - 8.0), Color(TemaAfterkin.METAL_CLARO, 0.45), 1.0, true)
	var fonte: Font = get_theme_default_font()
	for rr in RUMOS:
		var txt: String = rr[0]
		var dir2: Vector2 = EstadoHud.rumo_na_tela(deg_to_rad(float(rr[1])), g)
		if txt == "N":
			var sp: Vector2 = c + dir2 * (r - FAIXA * 0.5)
			draw_circle(sp, 11.5, Color(0.06, 0.06, 0.055, 0.97))
			draw_arc(sp, 11.0, 0.0, TAU, 24, Color(TemaAfterkin.METAL_CLARO, 0.8), 1.5, true)
			var wn: float = fonte.get_string_size("N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			draw_string(fonte, sp + Vector2(-wn * 0.5, 5.0), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.95, 0.93, 0.88))
			continue
		var grande: bool = rr[2]
		var tam: int = 12 if grande else 9
		var pos: Vector2 = c + dir2 * (r - FAIXA * 0.5)
		var w: float = fonte.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
		var cor: Color = Color(TemaAfterkin.TEXTO, 0.7) if grande else Color(TemaAfterkin.TEXTO, 0.38)
		draw_string_outline(fonte, pos + Vector2(-w * 0.5, tam * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 2, TemaAfterkin.SOMBRA_TEXTO)
		draw_string(fonte, pos + Vector2(-w * 0.5, tam * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)
	# marcadores
	for m in marcadores:
		var t: Vector2 = ponto_tela(m[1])
		if t.length() > ri - 6.0:
			continue
		_marcador(str(m[0]), c + t)
	# o jogador: seta no centro, na direção para onde olha
	var f: Vector2 = direcao_seta()
	var lado := Vector2(-f.y, f.x)
	var seta := PackedVector2Array([c + f * 11.0, c - f * 7.0 + lado * 7.0, c - f * 3.0, c - f * 7.0 - lado * 7.0])
	draw_colored_polygon(seta, Color("e8c43a"))                                    # seta amarela, como a referência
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
