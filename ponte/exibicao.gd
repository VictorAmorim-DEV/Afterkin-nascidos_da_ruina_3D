class_name Exibicao
extends RefCounted
## Modo de exibição, resolução da janela e limite de FPS (M3D-02.5C2). Seção "video" de user://configuracoes.cfg.
## - Janela: janela comum no tamanho escolhido. Janela sem bordas: a janela cobre o monitor (WINDOW_MODE_FULLSCREEN da
##   Godot 4). Tela cheia: exclusiva (WINDOW_MODE_EXCLUSIVE_FULLSCREEN). Nos dois modos de tela inteira vale a
##   resolução do monitor; para desenhar o 3D em menos pixels existe a "Escala de renderização" (Graficos).
## - A interface usa o stretch canvas_items do projeto: trocar a resolução não muda o tamanho lógico das telas.
## - Modo e resolução pedem confirmação (experimentar → confirmar ou reverter); sem confirmar, volta ao anterior.
## - Sem nada salvo, a janela fica como a Godot abriu (nada muda sozinho). O V-Sync mora nos perfis de Graficos.
## - Arquivo antigo: "tela_cheia = true" vira "Janela sem bordas" (era o mesmo WINDOW_MODE_FULLSCREEN).

const MODOS: Array[String] = ["janela", "sem_bordas", "tela_cheia"]
const ROTULOS_MODO: Array[String] = ["Janela", "Janela sem bordas", "Tela cheia"]
const RESOLUCOES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080),
	Vector2i(2560, 1440), Vector2i(3840, 2160)]
const FPS: Array[int] = [0, 30, 40, 60, 90, 120, 144]          ## 0 = sem limite
const PADRAO_RESOLUCAO: Vector2i = Vector2i(1920, 1080)

static var modo: String = "janela"
static var resolucao: Vector2i = PADRAO_RESOLUCAO
static var fps_max: int = 0
static var salvo: bool = false                ## há modo salvo (senão a janela não é tocada ao iniciar)
static var _anterior: Dictionary = {}         ## o que volta se a experiência não for confirmada


static func carregar(cfg: ConfigFile) -> void:
	var cheia: bool = cfg.get_value("video", "tela_cheia", false) == true
	var tem_modo: bool = cfg.has_section_key("video", "modo")
	salvo = tem_modo or cheia
	var m: Variant = cfg.get_value("video", "modo") if tem_modo else ("sem_bordas" if cheia else "janela")
	modo = str(m) if MODOS.has(str(m)) else "janela"
	resolucao = _ler_resolucao(cfg.get_value("video", "resolucao", ""))
	var f: Variant = cfg.get_value("video", "fps_max", 0)
	fps_max = int(f) if ((f is int or f is float) and FPS.has(int(f))) else 0


static func _ler_resolucao(v: Variant) -> Vector2i:
	var p: PackedStringArray = str(v).split("x")
	if p.size() == 2 and p[0].is_valid_int() and p[1].is_valid_int():
		var r := Vector2i(int(p[0]), int(p[1]))
		if r.x >= 640 and r.y >= 360 and r.x <= 7680 and r.y <= 4320:
			return r
	return PADRAO_RESOLUCAO


static func texto_resolucao(r: Vector2i) -> String:
	return "%dx%d" % [r.x, r.y]


## As resoluções da lista que cabem no monitor (sem monitor conhecido, todas). A salva entra mesmo se não estiver na lista.
static func resolucoes_disponiveis() -> Array[Vector2i]:
	var tela: Vector2i = Vector2i.ZERO
	if DisplayServer.get_name() != "headless":
		tela = DisplayServer.screen_get_size()
	var r: Array[Vector2i] = []
	for x in RESOLUCOES:
		if tela.x <= 0 or (x.x <= tela.x and x.y <= tela.y):
			r.append(x)
	if not r.has(resolucao):
		r.append(resolucao)
		r.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x * a.y < b.x * b.y)
	return r


## Aplica modo, resolução e limite de FPS. A janela só muda com janela de verdade (não no --headless).
static func aplicar(tocar_janela: bool = true) -> void:
	Engine.max_fps = fps_max
	if not tocar_janela or DisplayServer.get_name() == "headless":
		return
	match modo:
		"tela_cheia":
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		"sem_bordas":
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			var tela: Rect2i = DisplayServer.screen_get_usable_rect()
			var tam: Vector2i = resolucao
			if tela.size.x > 0:
				tam = Vector2i(mini(tam.x, tela.size.x), mini(tam.y, tela.size.y))
			DisplayServer.window_set_size(tam)
			DisplayServer.window_set_position(tela.position + (tela.size - tam) / 2)


## Ao iniciar: só mexe na janela se o jogador já escolheu algo; o limite de FPS vale sempre.
static func aplicar_salvo() -> void:
	aplicar(salvo)


## Experimenta modo e resolução; confirmar() guarda, reverter() volta ao que era.
static func experimentar(m: String, r: Vector2i) -> void:
	if _anterior.is_empty():
		_anterior = {"modo": modo, "resolucao": resolucao}
	modo = m if MODOS.has(m) else "janela"
	resolucao = r
	aplicar()


static func aguardando_confirmacao() -> bool:
	return not _anterior.is_empty()


static func confirmar() -> void:
	_anterior = {}
	salvo = true
	salvar()


static func reverter() -> void:
	if _anterior.is_empty():
		return
	modo = _anterior["modo"]
	resolucao = _anterior["resolucao"]
	_anterior = {}
	aplicar()


## Ação do jogador: vale na hora e fica salvo (não precisa de confirmação: não esconde a tela).
static func definir_fps(v: int) -> void:
	fps_max = v if FPS.has(v) else 0
	Engine.max_fps = fps_max
	salvar()


static func salvar() -> void:
	var cfg: ConfigFile = Controles.ler_cfg()
	if salvo:
		cfg.set_value("video", "modo", modo)
		cfg.set_value("video", "resolucao", texto_resolucao(resolucao))
	cfg.set_value("video", "fps_max", fps_max)
	cfg.save(Controles.arquivo)
