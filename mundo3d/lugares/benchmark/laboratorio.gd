class_name LaboratorioGrafico
extends Node3D
## Laboratório gráfico (M3D-02.1): terreno experimental de 100 × 100 m e carga de blocos, gerados sempre iguais
## (semente fixa), com o jogador, a câmera, os controles e o monitor do M3D-01.
## Benchmark padronizado (data/graficos/benchmark.json): resolução, câmera, percurso e duração fixos.
## Pela linha de comando (sai sozinho no fim):
##   <godot> --path . mundo3d/lugares/benchmark/benchmark.tscn [--rendering-method mobile] -- --benchmark [--perfil=medio] [--duracao=60] [--sair]

signal benchmark_concluido(resultado: Dictionary)

const ARQ_BENCH: String = "res://data/graficos/benchmark.json"
const TAMANHO: float = 100.0
const AMPLITUDE: float = 1.6                ## m de ondulação do terreno
const BLOCOS: int = 260

## Onde os resultados vão (JSON por medição + resumo.csv). Os testes usam outra pasta.
var pasta_saida: String = "user://benchmarks"
var rodando: bool = false
var ultimo_resultado: Dictionary = {}

var _cfg: Dictionary = {}
var _ruido := FastNoiseLite.new()
var _coletor: ColetorDesempenho
var _guia: Node3D
var _tempo: float = 0.0
var _percorrido: float = 0.0
var _segmentos: Array = []                  ## [de: Vector2, ate: Vector2, comprimento, distancia]
var _comprimento_total: float = 0.0
var _salvo: Dictionary = {}                 ## estado do jogador para restaurar no fim
var _status: Label
var _args: Dictionary = {}
var _frames_sem_foco: int = 0

@onready var jogador: Jogador = $Jogador
@onready var camera: CameraRig = $CameraRig


func _ready() -> void:
	Controles.iniciar()
	_cfg = JSON.parse_string(FileAccess.get_file_as_string(ARQ_BENCH))
	_ruido.seed = int(_cfg["semente_cena"])
	_ruido.frequency = 0.035
	_gerar_terreno()
	_gerar_carga()
	jogador.global_position = Vector3(0.0, altura(Vector2.ZERO) + 0.5, 4.0)
	jogador.reset_physics_interpolation()
	camera.encaixar()
	Graficos.carregar()
	Graficos.aplicar(get_viewport())
	_status = Label.new()
	_status.position = Vector2(760, 12)
	_status.add_theme_font_size_override("font_size", 18)
	var camada := CanvasLayer.new()
	camada.layer = 95
	camada.add_child(_status)
	add_child(camada)
	_ler_argumentos()
	if _args.has("benchmark"):
		if _args.has("perfil"):
			Graficos.aplicar_perfil(String(_args["perfil"]))
			Graficos.aplicar(get_viewport())
		rodar_benchmark.call_deferred(float(_args.get("duracao", -1.0)))


## Altura do terreno (m) num ponto do chão. Plano no centro, para o jogador nascer.
func altura(p: Vector2) -> float:
	var h: float = _ruido.get_noise_2d(p.x, p.y) * AMPLITUDE
	var centro: float = clampf((p.length() - 6.0) / 8.0, 0.0, 1.0)
	return h * centro


# --- benchmark ---

## Começa a medição padronizada. duracao < 0 usa a do arquivo.
func rodar_benchmark(duracao: float = -1.0) -> void:
	if rodando:
		return
	rodando = true
	_salvo = {"vsync": DisplayServer.window_get_vsync_mode() if DisplayServer.get_name() != "headless" else -1,
		"alvo": camera.alvo, "giro": camera.giro_alvo, "dist": camera.distancia_alvo,
		"controlador": jogador.get_node("ControladorLocal").process_mode}
	_cfg["_duracao"] = duracao if duracao > 0.0 else float(_cfg["duracao_s"])
	if DisplayServer.get_name() != "headless":
		var r: Array = _cfg["resolucao"]
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
			DisplayServer.window_set_size(Vector2i(int(r[0]), int(r[1])))
		if not bool(_cfg["vsync_durante"]):
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	# o jogador fica parado; a câmera segue um guia pelo percurso
	jogador.get_node("ControladorLocal").process_mode = Node.PROCESS_MODE_DISABLED
	jogador.intencao_dir = Vector2.ZERO
	_montar_percurso()
	_guia = Node3D.new()
	_guia.name = "GuiaBenchmark"
	add_child(_guia)
	var c: Dictionary = _cfg["camera"]
	camera.inclinacao_graus = float(c["inclinacao"])
	camera.camera.fov = float(c["fov"])
	camera.alvo = _guia
	camera.giro_alvo = deg_to_rad(float(c["giro"]))
	_tempo = 0.0
	_percorrido = 0.0
	_posicionar_guia()
	camera.encaixar()
	_coletor = ColetorDesempenho.new()
	_frames_sem_foco = 0
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_move_to_foreground()


func _process(delta: float) -> void:
	if not rodando:
		return
	_tempo += delta
	_percorrido += float(_cfg["velocidade_m_s"]) * delta
	_posicionar_guia()
	var aquec: float = float(_cfg["aquecimento_s"])
	var dur: float = float(_cfg["_duracao"])
	if _tempo > aquec:
		_coletor.amostrar(delta)
		if DisplayServer.get_name() != "headless" and not DisplayServer.window_is_focused():
			_frames_sem_foco += 1
	_status.text = "BENCHMARK %s — %s %.0f / %.0f s" % [Graficos.metodo_render(), "aquecendo" if _tempo <= aquec else "medindo", maxf(0.0, _tempo - aquec), dur]
	if _tempo >= aquec + dur:
		_concluir()


func _concluir() -> void:
	rodando = false
	_status.text = ""
	var vp: Viewport = get_viewport()
	var res: Dictionary = _coletor.resumo()
	res["versao_metodologia"] = int(_cfg["versao"])
	res["data"] = Time.get_datetime_string_from_system()
	res["renderizador"] = Graficos.metodo_render()
	res["driver"] = RenderingServer.get_current_rendering_driver_name()
	res["gpu"] = RenderingServer.get_video_adapter_name()
	res["perfil"] = Graficos.perfil_atual if Graficos.perfil_atual != "" else "personalizado"
	res["configuracao"] = Graficos.atual.duplicate()
	res["resolucao_janela"] = [vp.get_visible_rect().size.x, vp.get_visible_rect().size.y]
	res["escala_3d"] = vp.scaling_3d_scale
	res["vsync_durante"] = bool(_cfg["vsync_durante"])
	# condições que limitam o fps por fora (para invalidar medições com teto)
	var com_janela: bool = DisplayServer.get_name() != "headless"
	res["janela_focada_fim"] = DisplayServer.window_is_focused() if com_janela else false
	res["vsync_efetivo"] = int(DisplayServer.window_get_vsync_mode()) if com_janela else -1
	res["max_fps_engine"] = Engine.max_fps
	res["hz_monitor"] = DisplayServer.screen_get_refresh_rate() if com_janela else -1.0
	res["frames_sem_foco"] = _frames_sem_foco
	ultimo_resultado = res
	_salvar_resultado(res)
	# devolve tudo como o jogador deixou
	camera.alvo = _salvo["alvo"]
	camera.giro_alvo = _salvo["giro"]
	camera.distancia_alvo = _salvo["dist"]
	camera.encaixar()
	jogador.get_node("ControladorLocal").process_mode = _salvo["controlador"]
	if int(_salvo["vsync"]) >= 0:
		DisplayServer.window_set_vsync_mode(int(_salvo["vsync"]) as DisplayServer.VSyncMode)
	_guia.queue_free()
	print("BENCHMARK ", JSON.stringify(res))
	benchmark_concluido.emit(res)
	if _args.has("sair"):
		get_tree().quit()


func _salvar_resultado(res: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(pasta_saida)
	var nome: String = "%s_%s_%s" % [String(res["data"]).replace(":", "-"), res["renderizador"], res["perfil"]]
	var f := FileAccess.open("%s/%s.json" % [pasta_saida, nome], FileAccess.WRITE)
	f.store_string(JSON.stringify(res, "\t"))
	f.close()
	var csv: String = pasta_saida + "/resumo.csv"
	var novo: bool = not FileAccess.file_exists(csv)
	var c := FileAccess.open(csv, FileAccess.READ_WRITE if not novo else FileAccess.WRITE)
	c.seek_end()
	if novo:
		c.store_line("data,renderizador,perfil,fps_medio,fps_1pct_low,fps_minimo,frame_ms_medio,frame_ms_p99,draw_calls_medio,triangulos_medio,ram_max_mb,vram_max_mb,gpu")
	c.store_line("%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s" % [res["data"], res["renderizador"], res["perfil"], res["fps_medio"], res["fps_1pct_low"],
		res["fps_minimo"], res["frame_ms_medio"], res["frame_ms_p99"], res["draw_calls_medio"], res["triangulos_medio"], res["ram_max_mb"], res["vram_max_mb"], res["gpu"]])
	c.close()


func _montar_percurso() -> void:
	_segmentos.clear()
	_comprimento_total = 0.0
	var pts: Array = _cfg["percurso"]
	for i in range(pts.size() - 1):
		var a: Dictionary = pts[i]
		var b: Dictionary = pts[i + 1]
		var pa := Vector2(float(a["p"][0]), float(a["p"][1]))
		var pb := Vector2(float(b["p"][0]), float(b["p"][1]))
		var comp: float = pa.distance_to(pb)
		_segmentos.append([pa, pb, comp, float(a["distancia"]), float(b["distancia"])])
		_comprimento_total += comp


## Posição do guia pela distância percorrida (o percurso se repete se a duração for maior).
func _posicionar_guia() -> void:
	var d: float = fmod(_percorrido, _comprimento_total)
	for s in _segmentos:
		var comp: float = s[2]
		if d <= comp:
			var t: float = d / comp
			var p: Vector2 = (s[0] as Vector2).lerp(s[1], t)
			_guia.global_position = Plano.para_3d(p, altura(p))
			camera.distancia_alvo = lerpf(float(s[3]), float(s[4]), t)
			return
		d -= comp


func _ler_argumentos() -> void:
	for a in OS.get_cmdline_user_args():
		var limpo: String = a.trim_prefix("--")
		var partes: PackedStringArray = limpo.split("=", true, 1)
		_args[partes[0]] = partes[1] if partes.size() > 1 else true


# --- geração determinística da cena ---

func _gerar_terreno() -> void:
	var n: int = int(TAMANHO) + 1
	var meio: float = TAMANHO * 0.5
	var alturas := PackedFloat32Array()
	alturas.resize(n * n)
	for z in n:
		for x in n:
			alturas[z * n + x] = altura(Vector2(x - meio, z - meio))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in n:
		for x in n:
			st.set_uv(Vector2(x, z))
			st.add_vertex(Vector3(x - meio, alturas[z * n + x], z - meio))
	for z in n - 1:
		for x in n - 1:
			var i: int = z * n + x
			st.add_index(i)
			st.add_index(i + 1)
			st.add_index(i + n)
			st.add_index(i + 1)
			st.add_index(i + n + 1)
			st.add_index(i + n)
	st.generate_normals()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/materiais/shaders/grade_prototipo.gdshader")
	st.set_material(mat)
	var corpo := StaticBody3D.new()
	corpo.name = "Terreno"
	add_child(corpo)
	var malha := MeshInstance3D.new()
	malha.name = "Malha"
	malha.mesh = st.commit()
	corpo.add_child(malha)
	var forma := HeightMapShape3D.new()
	forma.map_width = n
	forma.map_depth = n
	forma.map_data = alturas
	var col := CollisionShape3D.new()
	col.name = "Colisao"
	col.shape = forma
	corpo.add_child(col)


## Blocos de vários tamanhos (casas, muros, postes) como carga de draw calls e sombras. Sempre os mesmos.
func _gerar_carga() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(_cfg["semente_cena"])
	var cores: Array[Color] = [Color(0.62, 0.6, 0.57), Color(0.48, 0.46, 0.44), Color(0.55, 0.42, 0.32)]
	var mats: Array[StandardMaterial3D] = []
	for c in cores:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.9
		mats.append(m)
	var pai := Node3D.new()
	pai.name = "Carga"
	add_child(pai)
	var meio: float = TAMANHO * 0.5 - 3.0
	var feitos: int = 0
	while feitos < BLOCOS:
		var p := Vector2(rng.randf_range(-meio, meio), rng.randf_range(-meio, meio))
		if p.length() < 9.0:
			continue
		var tipo: float = rng.randf()
		var tam: Vector3
		if tipo < 0.55:
			tam = Vector3(rng.randf_range(3, 7), rng.randf_range(2.8, 6.0), rng.randf_range(3, 7))     # casa
		elif tipo < 0.85:
			tam = Vector3(rng.randf_range(4, 10), rng.randf_range(1.2, 2.5), 0.3)                       # muro
		else:
			tam = Vector3(0.25, rng.randf_range(5, 8), 0.25)                                            # poste
		var corpo := StaticBody3D.new()
		corpo.position = Plano.para_3d(p, altura(p) + tam.y * 0.5 - 0.1)
		corpo.rotation.y = rng.randf_range(-PI, PI)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = tam
		bm.material = mats[feitos % mats.size()]
		mi.mesh = bm
		corpo.add_child(mi)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = tam
		cs.shape = bs
		corpo.add_child(cs)
		pai.add_child(corpo)
		feitos += 1
