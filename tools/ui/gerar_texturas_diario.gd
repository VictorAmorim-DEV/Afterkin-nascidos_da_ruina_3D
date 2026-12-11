extends SceneTree
## Gera as texturas do Diário do Sobrevivente (M3D-02.5C3, refinamento artístico de 11/12/2026) a partir de ruído
## procedural da própria Godot (FastNoiseLite), sem nenhuma imagem de terceiros: couro envelhecido, papel, papel
## rasgado (cartões e etiqueta), molduras de metal gasto, placas de botão, medalhões, rebite, fita adesiva, faixa
## pintada e bússola decorativa. Resultado determinístico (sementes fixas).
## Uso: <godot> --headless --path . --script tools/ui/gerar_texturas_diario.gd
## Depois: <godot> --headless --path . --import (gera os .import). Licença: própria (assets/LICENCAS.md).

const SAIDA: String = "res://assets/ui/diario/"

var _papel_base: Image


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	_salvar(_couro(512, Color("140f0b"), Color("4a3828"), 11), "couro_fundo")
	_papel_base = _papel(512, 21)
	_salvar(_papel_base, "papel")
	_salvar(_papel_rasgado(512, 512, 14, 24, 31, 22.0), "cartao_papel")
	_salvar(_papel_rasgado(256, 72, 8, 14, 37, 9.0), "etiqueta_papel")
	_salvar(_moldura(192, 22, 41, true), "moldura_janela")
	_salvar(_moldura(128, 12, 43, false), "moldura_painel")
	_salvar(_placa(192, 64, "couro", 51, false), "placa_couro")
	_salvar(_placa(192, 64, "ouro", 52, false), "placa_ouro")
	_salvar(_placa(192, 64, "ferrugem", 53, true), "placa_ferrugem")
	_salvar(_placa(192, 64, "oliva", 54, false), "placa_oliva")
	_salvar(_placa(96, 64, "campo", 55, false), "campo")
	_salvar(_medalhao(160, 61), "medalhao")
	_salvar(_disco_centro(256, 62), "disco_centro")
	_salvar(_rebite(24), "rebite")
	_salvar(_fita(128, 40, 71), "fita")
	_salvar(_faixa(256, 48, 81), "faixa_vermelha")
	_salvar(_bussola(200, 91), "bussola")
	print("texturas do diário geradas em ", SAIDA)
	quit()


func _salvar(img: Image, nome: String) -> void:
	img.save_png(ProjectSettings.globalize_path(SAIDA + nome + ".png"))


# ---------------------------------------------------------------- ruído

func _ruido(semente: int, freq: float, oitavas: int = 4, tipo: int = FastNoiseLite.TYPE_SIMPLEX_SMOOTH,
		fractal: int = FastNoiseLite.FRACTAL_FBM) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = semente
	n.noise_type = tipo
	n.frequency = freq
	n.fractal_type = fractal
	n.fractal_octaves = oitavas
	if tipo == FastNoiseLite.TYPE_CELLULAR:
		n.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN
		n.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
	return n


## Mapa 0..1 que se repete sem emenda (fundos ladrilhados).
func _mapa_ciclico(n: FastNoiseLite, w: int, h: int) -> PackedFloat32Array:
	var img: Image = n.get_seamless_image(w, h, false, false, 0.15, true)
	return _valores(img, w, h)


## Mapa 0..1 comum (texturas que não se repetem).
func _mapa(n: FastNoiseLite, w: int, h: int) -> PackedFloat32Array:
	var img: Image = n.get_image(w, h, false, false, true)
	return _valores(img, w, h)


func _valores(img: Image, w: int, h: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(w * h)
	for y in h:
		for x in w:
			out[y * w + x] = img.get_pixel(x, y).r
	return out


func _suave(a: float, b: float, x: float) -> float:
	var t: float = clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


## Distância com sinal até a borda de um retângulo (positiva dentro), com cantos arredondados.
func _dist_ret(x: float, y: float, r: Rect2, raio: float) -> float:
	var c: Vector2 = r.get_center()
	var meio: Vector2 = r.size * 0.5 - Vector2(raio, raio)
	var q := Vector2(absf(x - c.x), absf(y - c.y)) - meio
	var fora: float = Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - raio
	return -fora


func _sobre(fundo: Color, topo: Color) -> Color:
	var a: float = topo.a + fundo.a * (1.0 - topo.a)
	if a <= 0.0001:
		return Color(0, 0, 0, 0)
	var c: Color = (Color(topo.r, topo.g, topo.b) * topo.a + Color(fundo.r, fundo.g, fundo.b) * fundo.a * (1.0 - topo.a)) / a
	return Color(c.r, c.g, c.b, a)


# ---------------------------------------------------------------- couro e papel (ladrilháveis)

## Couro envelhecido: grão em relevo (celular), manchas largas, vincos finos e desgaste mais claro.
func _couro(tam: int, escuro: Color, claro: Color, semente: int) -> Image:
	var grao: PackedFloat32Array = _mapa_ciclico(_ruido(semente, 0.09, 1, FastNoiseLite.TYPE_CELLULAR, FastNoiseLite.FRACTAL_NONE), tam, tam)
	var manchas: PackedFloat32Array = _mapa_ciclico(_ruido(semente + 1, 0.006, 5), tam, tam)
	var vincos: PackedFloat32Array = _mapa_ciclico(_ruido(semente + 2, 0.007, 3, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, FastNoiseLite.FRACTAL_RIDGED), tam, tam)
	var fino: PackedFloat32Array = _mapa_ciclico(_ruido(semente + 3, 0.4, 2), tam, tam)
	var img := Image.create_empty(tam, tam, false, Image.FORMAT_RGBA8)
	for y in tam:
		for x in tam:
			var i: int = y * tam + x
			var j: int = ((y + 1) % tam) * tam + (x + 1) % tam
			var luz: float = (grao[j] - grao[i]) * 1.6          # relevo do grão (luz de cima à esquerda)
			var t: float = clampf(0.2 + manchas[i] * 0.6 + luz * 0.22 + (fino[i] - 0.5) * 0.1, 0.0, 1.0)
			var c: Color = escuro.lerp(claro, t)
			var v: float = pow(vincos[i], 9.0)
			var vl: float = pow(vincos[j], 9.0)
			c = c.darkened(v * 0.55).lightened(maxf(vl - v, 0.0) * 0.25)
			var gasto: float = _suave(0.68, 0.9, manchas[i])     # couro gasto: mais claro e menos saturado
			c = c.lerp(Color(c.v * 1.25, c.v * 1.15, c.v * 1.05), gasto * 0.35)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0))
	return img


## Papel envelhecido: manchas de umidade, pontos de oxidação e fibras.
func _papel(tam: int, semente: int) -> Image:
	var manchas: PackedFloat32Array = _mapa_ciclico(_ruido(semente, 0.006, 5), tam, tam)
	var nuvem: PackedFloat32Array = _mapa_ciclico(_ruido(semente + 1, 0.02, 3), tam, tam)
	var pontos: PackedFloat32Array = _mapa_ciclico(_ruido(semente + 2, 0.035, 1, FastNoiseLite.TYPE_CELLULAR, FastNoiseLite.FRACTAL_NONE), tam, tam)
	var fibra: PackedFloat32Array = _mapa_ciclico(_ruido(semente + 3, 0.7, 1), tam, tam)
	var base := Color("dcc9a0")
	var escuro := Color("a98d5e")
	var img := Image.create_empty(tam, tam, false, Image.FORMAT_RGBA8)
	for y in tam:
		for x in tam:
			var i: int = y * tam + x
			var c: Color = base.lerp(escuro, _suave(0.5, 0.95, manchas[i]) * 0.4 + (nuvem[i] - 0.5) * 0.18)
			c = c.darkened((fibra[i] - 0.5) * 0.07)
			if pontos[i] < 0.05:
				c = c.lerp(Color("7a5532"), (0.05 - pontos[i]) * 5.0 * _suave(0.55, 0.8, manchas[i]))
			img.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0))
	return img


# ---------------------------------------------------------------- papel rasgado (9-patch)

## Papel com bordas rasgadas e queimadas e a sombra curta embaixo à direita. `ins` = respiro da borda de cima/esquerda,
## `ins2` = da borda de baixo/direita (onde fica a sombra); `queima` = largura do escurecimento da borda.
func _papel_rasgado(w: int, h: int, ins: int, ins2: int, semente: int, queima: float) -> Image:
	var rasgo: FastNoiseLite = _ruido(semente, 0.05, 3)
	var fino: FastNoiseLite = _ruido(semente + 1, 0.35, 1)
	var manchas: FastNoiseLite = _ruido(semente + 2, 0.012, 3)
	var folha := Rect2(ins, ins, w - ins - ins2, h - ins - ins2)
	var sombra := Rect2(folha.position + Vector2(2, 4), folha.size)
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var e: float = rasgo.get_noise_2d(x, y) * 3.2 + fino.get_noise_2d(x, y) * 1.1
			var d: float = _dist_ret(x, y, folha, 3.0) - 1.5 - e
			var ds: float = _dist_ret(x, y, sombra, 6.0)
			var sa: float = 0.5 * _suave(-7.0, 2.0, ds)
			var fundo := Color(0, 0, 0, sa)
			var ap: float = clampf(d + 0.5, 0.0, 1.0)
			if ap <= 0.0:
				img.set_pixel(x, y, fundo)
				continue
			var c: Color = _papel_base.get_pixel(x % _papel_base.get_width(), y % _papel_base.get_height())
			var k: float = clampf(d / queima, 0.0, 1.0)
			c = c.darkened((1.0 - sqrt(k)) * 0.38).lerp(Color("4e3420"), pow(1.0 - k, 3.0) * 0.6)
			var m: float = manchas.get_noise_2d(x, y)                 # manchas mais fortes perto dos cantos
			var canto: float = 1.0 - _suave(0.0, 0.35, minf(minf(x, w - x) / float(w), minf(y, h - y) / float(h)) * 2.0)
			c = c.lerp(Color("8a6a40"), maxf(m, 0.0) * canto * 0.2)
			img.set_pixel(x, y, _sobre(fundo, Color(c.r, c.g, c.b, ap)))
	return img


# ---------------------------------------------------------------- metal

## Moldura de metal escuro gasto: faixa com chanfro (luz em cima e à esquerda), riscos, pontos de ferrugem, rebites
## nos cantos (opcional) e a sombra interna do que fica dentro. O centro é transparente.
func _moldura(tam: int, faixa: int, semente: int, rebites: bool) -> Image:
	var riscos: FastNoiseLite = _ruido(semente, 0.25, 2, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, FastNoiseLite.FRACTAL_RIDGED)
	var ferrugem: FastNoiseLite = _ruido(semente + 1, 0.06, 3)
	var img := Image.create_empty(tam, tam, false, Image.FORMAT_RGBA8)
	var fora := Rect2(0, 0, tam, tam)
	var dentro := Rect2(faixa, faixa, tam - faixa * 2, tam - faixa * 2)
	var metal := Color("3a3631")
	for y in tam:
		for x in tam:
			var df: float = _dist_ret(x + 0.5, y + 0.5, fora, 4.0)
			var dd: float = -_dist_ret(x + 0.5, y + 0.5, dentro, 2.0)    # positiva na faixa
			if df <= 0.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			if dd <= 0.0:                                          # dentro: só a sombra interna
				var si: float = 0.55 * pow(1.0 - _suave(0.0, 12.0, -dd), 2.0)
				img.set_pixel(x, y, Color(0, 0, 0, si))
				continue
			var largura: float = float(faixa)
			var u: float = clampf(dd / largura, 0.0, 1.0)          # 0 = borda de dentro, 1 = borda de fora
			# chanfro: os lados de cima/esquerda recebem luz, os de baixo/direita ficam na sombra
			var menor: float = minf(minf(x, tam - x), minf(y, tam - y))
			var lado_luz: float = 1.0 if (float(x) == menor or float(y) == menor) else -1.0
			var perfil: float = sin(u * PI) * 0.22 * lado_luz
			var c: Color = metal.lightened(clampf(perfil, 0.0, 1.0)).darkened(clampf(-perfil, 0.0, 1.0))
			c = c.lightened(pow(riscos.get_noise_2d(x * 1.0, y * 0.25) * 0.5 + 0.5, 6.0) * 0.14)
			var fr: float = _suave(0.25, 0.6, ferrugem.get_noise_2d(x, y))
			c = c.lerp(Color("5a3018"), fr * 0.4)
			if u < 0.12 or u > 0.9:                                # filetes escuros nas duas beiradas
				c = c.darkened(0.45)
			elif u > 0.12 and u < 0.2:
				c = c.lightened(0.12)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, clampf(df, 0.0, 1.0)))
	if rebites:
		var r: int = 6
		var p: float = float(faixa) * 0.5
		for q in [Vector2(p, p), Vector2(tam - p, p), Vector2(p, tam - p), Vector2(tam - p, tam - p)]:
			_carimbar_rebite(img, q, float(r))
	return img


func _carimbar_rebite(img: Image, centro: Vector2, raio: float) -> void:
	for y in range(int(centro.y - raio - 2), int(centro.y + raio + 3)):
		for x in range(int(centro.x - raio - 2), int(centro.x + raio + 3)):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			var c: Color = _cor_rebite(Vector2(x + 0.5, y + 0.5) - centro, raio)
			if c.a > 0.0:
				img.set_pixel(x, y, _sobre(img.get_pixel(x, y), c))


## Cabeça de rebite: sombra, cúpula de metal com luz de cima à esquerda e um brilho pequeno.
func _cor_rebite(v: Vector2, raio: float) -> Color:
	var d: float = v.length()
	var sombra: float = (Vector2(v.x - 1.0, v.y - 1.5)).length()
	if d > raio + 1.0:
		var sa: float = 0.5 * (1.0 - _suave(raio * 0.6, raio + 1.8, sombra))
		return Color(0, 0, 0, sa)
	var n := Vector3(v.x / raio, v.y / raio, 0.0)
	n.z = sqrt(maxf(0.0, 1.0 - n.x * n.x - n.y * n.y))
	var luz: float = clampf(n.dot(Vector3(-0.5, -0.6, 0.62).normalized()), 0.0, 1.0)
	var c: Color = Color("2a2622").lerp(Color("9a9284"), luz)
	c = c.lerp(Color("e8e0cc"), pow(luz, 18.0) * 0.8)
	return Color(c.r, c.g, c.b, clampf(raio + 0.5 - d, 0.0, 1.0))


func _rebite(tam: int) -> Image:
	var img := Image.create_empty(tam, tam, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_carimbar_rebite(img, Vector2(tam, tam) * 0.5 - Vector2(0.5, 1.0), tam * 0.3)
	return img


## Placa de botão/aba: aro de metal com chanfro e o miolo do material (couro, latão, couro vermelho, oliva, campo
## rebaixado). Rebites nas pontas quando pedido (placa de pontos).
func _placa(w: int, h: int, tipo: String, semente: int, rebites: bool) -> Image:
	var grao: FastNoiseLite = _ruido(semente, 0.12, 1, FastNoiseLite.TYPE_CELLULAR, FastNoiseLite.FRACTAL_NONE)
	var manchas: FastNoiseLite = _ruido(semente + 1, 0.03, 3)
	var riscos: FastNoiseLite = _ruido(semente + 2, 0.3, 2, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, FastNoiseLite.FRACTAL_RIDGED)
	var cores: Dictionary = {
		"couro": [Color("2e241c"), Color("17110d"), Color("4a443c")],
		"ouro": [Color("a07a34"), Color("5a3f17"), Color("c9a24e")],
		"ferrugem": [Color("6e2418"), Color("3a110a"), Color("4a443c")],
		"oliva": [Color("5e5a28"), Color("2c2a12"), Color("a08a44")],
		"campo": [Color("120e0b"), Color("1e1813"), Color("3a3631")]}
	var cor: Array = cores[tipo]
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var fora := Rect2(0, 0, w, h)
	var aro: float = 3.0
	for y in h:
		for x in w:
			var px: float = x + 0.5
			var py: float = y + 0.5
			var d: float = _dist_ret(px, py, fora, 4.0)
			if d <= 0.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var c: Color
			if d < aro:                                            # aro de metal
				var luz: float = 0.25 if py < h * 0.5 else -0.25
				c = (cor[2] as Color).lightened(maxf(luz, 0.0)).darkened(maxf(-luz, 0.0))
				if d < 1.0:
					c = c.darkened(0.6)
				c = c.lightened(pow(riscos.get_noise_2d(x, y * 0.3) * 0.5 + 0.5, 5.0) * 0.3)
			else:
				var t: float = py / float(h)
				c = (cor[0] as Color).lerp(cor[1], t)               # luz de cima
				var g: float = grao.get_noise_2d(x, y) * 0.5 + 0.5
				c = c.darkened((g - 0.5) * 0.1)
				c = c.lerp(c.darkened(0.35), _suave(0.2, 0.7, manchas.get_noise_2d(x, y)) * 0.6)
				c = c.lightened(pow(riscos.get_noise_2d(x * 0.5, y * 0.5) * 0.5 + 0.5, 7.0) * 0.12)
				if tipo == "campo":                                # rebaixado: sombra interna em cima
					c = c.darkened((1.0 - _suave(aro, aro + 8.0, py)) * 0.5)
				elif d < aro + 1.5:                               # filete claro logo dentro do aro
					c = c.lightened(0.16 if py < h * 0.5 else 0.0).darkened(0.0 if py < h * 0.5 else 0.25)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, clampf(d, 0.0, 1.0)))
	if rebites:
		for q in [Vector2(9, h * 0.5), Vector2(w - 9, h * 0.5)]:
			_carimbar_rebite(img, q, 3.5)
	return img


# ---------------------------------------------------------------- medalhões

## Medalhão do atributo: aro de ferro com chanfro e riscos, miolo de couro escuro abaulado.
func _medalhao(tam: int, semente: int) -> Image:
	var grao: FastNoiseLite = _ruido(semente, 0.14, 1, FastNoiseLite.TYPE_CELLULAR, FastNoiseLite.FRACTAL_NONE)
	var riscos: FastNoiseLite = _ruido(semente + 1, 0.2, 2, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, FastNoiseLite.FRACTAL_RIDGED)
	var manchas: FastNoiseLite = _ruido(semente + 2, 0.04, 3)
	var img := Image.create_empty(tam, tam, false, Image.FORMAT_RGBA8)
	var c0 := Vector2(tam, tam) * 0.5
	var r_fora: float = tam * 0.5 - 3.0
	var r_aro: float = r_fora - tam * 0.085
	for y in tam:
		for x in tam:
			var v := Vector2(x + 0.5, y + 0.5) - c0
			var d: float = v.length()
			var vs: Vector2 = v - Vector2(0, 3)
			var fundo := Color(0, 0, 0, 0.55 * (1.0 - _suave(r_fora - 4.0, r_fora + 3.0, vs.length())))
			if d > r_fora + 0.5:
				img.set_pixel(x, y, fundo)
				continue
			var c: Color
			var ang_luz: float = (-v.normalized()).dot(Vector2(-0.6, -0.8).normalized() * -1.0)
			if d > r_aro:                                          # aro de ferro
				var u: float = (d - r_aro) / (r_fora - r_aro)
				var bisel: float = sin(u * PI)
				c = Color("4a453e").lightened(clampf(ang_luz * 0.3 * bisel, 0.0, 1.0)).darkened(clampf(-ang_luz * 0.35 * bisel, 0.0, 1.0))
				c = c.lightened(pow(riscos.get_noise_2d(x, y) * 0.5 + 0.5, 5.0) * 0.35)
				c = c.lerp(Color("5a3018"), _suave(0.3, 0.7, manchas.get_noise_2d(x, y)) * 0.4)
				if u < 0.12 or u > 0.88:
					c = c.darkened(0.5)
			else:                                                  # couro abaulado
				var k: float = d / r_aro
				c = Color("3a2c21").lerp(Color("160f0b"), k * k)
				var luz: float = clampf((Vector2(-0.35, -0.45) * r_aro - v).length() / (r_aro * 1.6), 0.0, 1.0)
				c = c.lightened((1.0 - luz) * 0.12)
				c = c.darkened((grao.get_noise_2d(x, y) * 0.5 + 0.5 - 0.5) * 0.2)
				if r_aro - d < 3.0:                                 # sombra do aro sobre o couro
					c = c.darkened(0.45 * (1.0 - (r_aro - d) / 3.0))
			img.set_pixel(x, y, _sobre(fundo, Color(c.r, c.g, c.b, clampf(r_fora + 0.5 - d, 0.0, 1.0))))
	return img


## Disco central do diagrama: aro de latão gasto e o miolo de papel sépia com as linhas de proporção do corpo.
func _disco_centro(tam: int, semente: int) -> Image:
	var riscos: FastNoiseLite = _ruido(semente, 0.2, 2, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, FastNoiseLite.FRACTAL_RIDGED)
	var manchas: FastNoiseLite = _ruido(semente + 1, 0.02, 4)
	var img := Image.create_empty(tam, tam, false, Image.FORMAT_RGBA8)
	var c0 := Vector2(tam, tam) * 0.5
	var r_fora: float = tam * 0.5 - 4.0
	var r_aro: float = r_fora - tam * 0.06
	var lin := Color("4e3420")
	for y in tam:
		for x in tam:
			var v := Vector2(x + 0.5, y + 0.5) - c0
			var d: float = v.length()
			var fundo := Color(0, 0, 0, 0.55 * (1.0 - _suave(r_fora - 4.0, r_fora + 4.0, (v - Vector2(0, 3)).length())))
			if d > r_fora + 0.5:
				img.set_pixel(x, y, fundo)
				continue
			var c: Color
			if d > r_aro:
				var u: float = (d - r_aro) / (r_fora - r_aro)
				var luz: float = v.normalized().dot(Vector2(0.6, 0.8))
				c = Color("6a5430").lightened(clampf(-luz * 0.3, 0.0, 1.0)).darkened(clampf(luz * 0.3, 0.0, 1.0))
				c = c.lightened(pow(riscos.get_noise_2d(x, y) * 0.5 + 0.5, 5.0) * 0.3)
				if u < 0.15 or u > 0.85:
					c = c.darkened(0.5)
			else:
				var k: float = d / r_aro
				c = Color("b99c6c").lerp(Color("5e4428"), pow(k, 2.2))
				c = c.lerp(Color("6e5030"), _suave(0.1, 0.6, manchas.get_noise_2d(x, y)) * 0.18)
				var linha: float = 0.0                              # círculo, quadrado e raios (proporções)
				linha = maxf(linha, 1.0 - absf(d - r_aro * 0.78) / 0.9)
				var ax: float = absf(v.x)
				var ay: float = absf(v.y)
				var lado: float = r_aro * 0.62
				if ay < lado + 0.5 and ax < lado + 0.5:
					linha = maxf(linha, 1.0 - minf(absf(ax - lado), absf(ay - lado)) / 0.9)
				for a in 8:
					var dir := Vector2.from_angle(a * PI / 4.0)
					var dl: float = absf(v.x * dir.y - v.y * dir.x)
					if v.dot(dir) > 0.0:
						linha = maxf(linha, (1.0 - dl / 0.7) * 0.5)
				c = c.lerp(lin, clampf(linha, 0.0, 1.0) * 0.4)
				if r_aro - d < 4.0:
					c = c.darkened(0.4 * (1.0 - (r_aro - d) / 4.0))
			img.set_pixel(x, y, _sobre(fundo, Color(c.r, c.g, c.b, clampf(r_fora + 0.5 - d, 0.0, 1.0))))
	return img


# ---------------------------------------------------------------- pequenos detalhes

## Pedaço de fita adesiva envelhecida: translúcida, pontas rasgadas em zigue-zague.
func _fita(w: int, h: int, semente: int) -> Image:
	var fino: FastNoiseLite = _ruido(semente, 0.3, 2)
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var dente: float = absf(fmod(float(y), 6.0) - 3.0) * 1.4 + fino.get_noise_2d(0, y) * 2.0
			var ex: float = minf(float(x) - 4.0 - dente, float(w - x) - 4.0 - (3.0 - absf(fmod(float(y) + 2.0, 5.0) - 2.5)) * 1.3)
			var ey: float = minf(float(y) - 3.0, float(h - y) - 3.0)
			var d: float = minf(ex, ey)
			if d <= 0.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var c: Color = Color("e6d4a8").darkened((fino.get_noise_2d(x, y) * 0.5 + 0.5) * 0.12)
			var a: float = 0.86 + (fino.get_noise_2d(x * 2.0, y) * 0.06)
			if ey < 2.0:
				c = c.darkened(0.15)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, a * clampf(d, 0.0, 1.0)))
	return img


## Faixa de tinta vermelha pintada a pincel (cabeçalho dos cartões), com as bordas irregulares.
func _faixa(w: int, h: int, semente: int) -> Image:
	var borda: FastNoiseLite = _ruido(semente, 0.06, 3)
	var pincel: FastNoiseLite = _ruido(semente + 1, 0.08, 3)
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var e: float = borda.get_noise_2d(x, y) * 3.0
			var d: float = minf(minf(float(y) - 4.0 + e, float(h - y) - 5.0 + e), minf(float(x) - 3.0 + e * 2.0, float(w - x) - 3.0 + e * 2.0))
			if d <= 0.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var c: Color = Color("7a2016").lerp(Color("4a120c"), pincel.get_noise_2d(x * 0.3, y * 2.0) * 0.5 + 0.5)
			var falha: float = _suave(0.45, 0.7, pincel.get_noise_2d(x * 0.15, y * 3.0))
			var a: float = clampf(d / 2.0, 0.0, 1.0) * (1.0 - falha * 0.35)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, a * 0.96))
	return img


## Bússola decorativa (sem letras): caixa de latão gasto, vidro, rosa dos ventos e marcas a cada 10°.
func _bussola(tam: int, semente: int) -> Image:
	var riscos: FastNoiseLite = _ruido(semente, 0.2, 2, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, FastNoiseLite.FRACTAL_RIDGED)
	var manchas: FastNoiseLite = _ruido(semente + 1, 0.03, 3)
	var img := Image.create_empty(tam, tam, false, Image.FORMAT_RGBA8)
	var c0 := Vector2(tam, tam) * 0.5
	var r_fora: float = tam * 0.5 - 6.0
	var r_caixa: float = r_fora * 0.86
	var r_face: float = r_fora * 0.8
	for y in tam:
		for x in tam:
			var v := Vector2(x + 0.5, y + 0.5) - c0
			var d: float = v.length()
			var fundo := Color(0, 0, 0, 0.6 * (1.0 - _suave(r_fora - 6.0, r_fora + 5.0, (v - Vector2(2, 5)).length())))
			if d > r_fora + 0.5:
				img.set_pixel(x, y, fundo)
				continue
			var c: Color
			var luz: float = v.normalized().dot(Vector2(0.6, 0.8))
			if d > r_caixa:                                        # caixa de latão
				var u: float = (d - r_caixa) / (r_fora - r_caixa)
				c = Color("8a6a34").lightened(clampf(-luz * 0.35 * sin(u * PI), 0.0, 1.0)).darkened(clampf(luz * 0.4 * sin(u * PI), 0.0, 1.0))
				c = c.lightened(pow(riscos.get_noise_2d(x, y) * 0.5 + 0.5, 5.0) * 0.3)
				c = c.lerp(Color("3a2c18"), _suave(0.3, 0.7, manchas.get_noise_2d(x, y)) * 0.5)
				if u < 0.1 or u > 0.9:
					c = c.darkened(0.5)
			elif d > r_face:                                       # bisel escuro
				c = Color("2a2016")
			else:                                                  # mostrador
				c = Color("cdb894").lerp(Color("8a7450"), pow(d / r_face, 2.0))
				c = c.lerp(Color("6e5434"), _suave(0.2, 0.7, manchas.get_noise_2d(x * 1.5, y * 1.5)) * 0.3)
				var ang: float = fposmod(rad_to_deg(atan2(v.y, v.x)) + 90.0, 360.0)   # 0 = norte
				var marca: float = absf(fmod(ang + 5.0, 10.0) - 5.0)
				if d > r_face * 0.86 and d < r_face * 0.97 and marca * d * 0.0175 < 0.7:
					c = c.lerp(Color("2a1e14"), 0.8)
				var f: float = absf(fmod(ang, 90.0) - 45.0) / 45.0        # pontas principais
				var f2: float = absf(fmod(ang + 45.0, 90.0) - 45.0) / 45.0
				var r_estrela: float = r_face * (0.1 + 0.68 * pow(f, 4.0))
				var r_estrela2: float = r_face * (0.08 + 0.42 * pow(f2, 4.0))
				var metade: bool = fmod(ang, 90.0) < 45.0
				if d < r_estrela2 and d >= r_estrela:
					c = Color("4a3a26") if metade else Color("8a7454")
				if d < r_estrela:
					var norte: bool = ang < 45.0 or ang > 315.0
					if norte:
						c = Color("8a2a1c") if metade else Color("b04030")
					else:
						c = Color("2a2018") if metade else Color("a08a64")
				if d < r_face * 0.06:
					c = Color("6a5430")
				var brilho: float = 1.0 - _suave(0.0, r_face * 0.9, (v - Vector2(-0.35, -0.4) * r_face).length())
				c = c.lightened(brilho * 0.18)                     # reflexo do vidro
			img.set_pixel(x, y, _sobre(fundo, Color(c.r, c.g, c.b, clampf(r_fora + 0.5 - d, 0.0, 1.0))))
	return img
