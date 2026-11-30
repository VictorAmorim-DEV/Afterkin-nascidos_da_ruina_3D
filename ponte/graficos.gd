class_name Graficos
extends RefCounted
## Configurações gráficas (M3D-02.1, experimental). Perfis e opções em data/graficos/perfis.json.
## Regra: NADA muda sozinho. O jogador escolhe um perfil ou ajusta cada opção; a escolha é salva como está.
## Se o renderizador atual não suporta uma opção (ex.: TAA no Mobile), ela não é aplicada e efeito_nao_suportado()
## diz o porquê, mas a escolha salva continua a mesma (volta a valer em outro renderizador).

const ARQ_PERFIS: String = "res://data/graficos/perfis.json"
const SECAO: String = "graficos"

## O que cada renderizador NÃO suporta (Godot 4.7).
const SEM_SUPORTE: Dictionary = {
	"forward_plus": [],
	"mobile": ["taa", "oclusao_ambiental"],
	"gl_compatibility": ["taa", "fxaa", "fsr1", "oclusao_ambiental"],
}

static var _dados: Dictionary = {}
## Escolha atual do jogador (chave → valor). Só muda por ação dele (definir/aplicar_perfil/restaurar).
static var atual: Dictionary = {}
static var perfil_atual: String = ""      ## "" = personalizado


static func dados() -> Dictionary:
	if _dados.is_empty():
		var txt: String = FileAccess.get_file_as_string(ARQ_PERFIS)
		var j: Variant = JSON.parse_string(txt)
		_dados = j if j is Dictionary else {}
	return _dados


static func perfis() -> Array[String]:
	var r: Array[String] = []
	for k in (dados()["perfis"] as Dictionary).keys():
		r.append(String(k))
	return r


static func valores_de(perfil: String) -> Dictionary:
	return ((dados()["perfis"] as Dictionary)[perfil] as Dictionary).duplicate()


static func opcoes(chave: String) -> Array:
	return (dados()["opcoes"] as Dictionary)[chave]


## Carrega a escolha salva (ou o perfil padrão na primeira vez). Não aplica.
static func carregar() -> void:
	var cfg: ConfigFile = Controles.ler_cfg()
	var padrao: String = dados()["padrao"]
	perfil_atual = String(cfg.get_value(SECAO, "perfil", padrao))
	atual = valores_de(padrao)
	for chave in atual.keys():
		if cfg.has_section_key(SECAO, chave):
			atual[chave] = cfg.get_value(SECAO, chave)


static func salvar() -> void:
	var cfg: ConfigFile = Controles.ler_cfg()          # mantém controles, vídeo e áudio
	cfg.set_value(SECAO, "perfil", perfil_atual)
	for chave in atual.keys():
		cfg.set_value(SECAO, chave, atual[chave])
	cfg.save(Controles.arquivo)


## Ação do jogador: escolhe um perfil inteiro.
static func aplicar_perfil(perfil: String) -> void:
	atual = valores_de(perfil)
	perfil_atual = perfil
	salvar()


## Ação do jogador: muda uma opção (o perfil vira "personalizado" se diferir).
static func definir(chave: String, valor: Variant) -> void:
	atual[chave] = valor
	perfil_atual = ""
	for p in perfis():
		if valores_de(p) == atual:
			perfil_atual = p
	salvar()


static func metodo_render() -> String:
	return RenderingServer.get_current_rendering_method()


## "" se a opção escolhida vale no renderizador atual; senão, o motivo (para mostrar ao jogador).
static func efeito_nao_suportado(chave: String, metodo: String = "") -> String:
	var m: String = metodo if metodo != "" else metodo_render()
	var sem: Array = SEM_SUPORTE.get(m, [])
	var v: String = str(atual.get(chave, ""))
	if chave == "antialiasing" and sem.has(v):
		return "%s não existe no %s; sem antialiasing" % [v.to_upper(), m]
	if chave == "modo_escala" and sem.has(v):
		return "FSR1 não existe no %s; usa bilinear" % m
	if chave == "oclusao_ambiental" and v != "desligada" and sem.has("oclusao_ambiental"):
		return "SSAO não existe no %s" % m
	return ""


## Aplica a escolha atual na viewport, no ambiente, no sol e na câmera da árvore.
static func aplicar(vp: Viewport) -> void:
	if atual.is_empty():
		carregar()
	var m: String = metodo_render()
	var sem: Array = SEM_SUPORTE.get(m, [])

	# antialiasing
	var aa: String = atual["antialiasing"]
	if sem.has(aa):
		aa = "nenhum"
	vp.msaa_3d = Viewport.MSAA_4X if aa == "msaa4" else (Viewport.MSAA_2X if aa == "msaa2" else Viewport.MSAA_DISABLED)
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if aa == "fxaa" else Viewport.SCREEN_SPACE_AA_DISABLED
	vp.use_taa = aa == "taa"

	# escala de renderização
	var modo: String = atual["modo_escala"]
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if (modo == "fsr1" and not sem.has("fsr1")) else Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = float(atual["escala_render"])

	# sombras
	var s: Dictionary = (dados()["sombras"] as Dictionary)[atual["sombras"]]
	var ativa: bool = s["ativa"]
	if ativa:
		RenderingServer.directional_shadow_atlas_set_size(int(s["atlas"]), true)
		RenderingServer.directional_soft_shadow_filter_set_quality(int(s["filtro"]) as RenderingServer.ShadowQuality)
	for sol in vp.get_tree().root.find_children("*", "DirectionalLight3D", true, false):
		var luz := sol as DirectionalLight3D
		luz.shadow_enabled = ativa
		if ativa:
			var c: int = int(s["cascatas"])
			luz.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if c == 1 else (DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if c == 2 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS)
			luz.directional_shadow_max_distance = float(s["distancia"])

	# ambiente: oclusão, brilho e neblina simples (nunca volumétrica)
	var env: Environment = vp.world_3d.environment if vp.world_3d != null else null
	if env == null:
		for we in vp.get_tree().root.find_children("*", "WorldEnvironment", true, false):
			env = (we as WorldEnvironment).environment
	if env != null:
		var ao: String = atual["oclusao_ambiental"]
		env.ssao_enabled = ao != "desligada" and not sem.has("oclusao_ambiental")
		if env.ssao_enabled:
			RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_VERY_LOW if ao == "baixa" else RenderingServer.ENV_SSAO_QUALITY_LOW, true, 0.5, 2, 50.0, 300.0)
		env.glow_enabled = bool(atual["brilho"])
		env.fog_enabled = bool(atual["neblina"])
		env.fog_density = 0.006
		env.volumetric_fog_enabled = false
		env.sdfgi_enabled = false
		env.ssr_enabled = false
		env.ssil_enabled = false

	# distância de renderização
	var cam: Camera3D = vp.get_camera_3d()
	if cam != null:
		cam.far = float(atual["distancia_render"])

	# V-Sync (só com janela)
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(atual["vsync"]) else DisplayServer.VSYNC_DISABLED)
