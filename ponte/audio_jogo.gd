class_name AudioJogo
extends RefCounted
## Volumes por categoria (M3D-02.5C2). Cada categoria é um barramento da Godot; quem toca um som escolhe o barramento
## da categoria (a trilha do menu usa "Musica"). Faixa de 0 a 1 (a tela mostra 0–100%); 0 silencia o barramento.
## Ficam na seção "audio" de user://configuracoes.cfg. O "Volume geral" lê a chave antiga "volume" se não houver "geral".
## Categorias futuras ficam listadas com disponivel = false: o barramento só é criado e o controle só aparece quando
## existir som roteado para elas (nada de controle sem efeito).

const CATEGORIAS: Array[Dictionary] = [
	{"id": "geral", "bus": "Master", "rotulo": "Volume geral", "disponivel": true, "padrao": 0.7},
	{"id": "musica", "bus": "Musica", "rotulo": "Música", "disponivel": true, "padrao": 1.0},
	{"id": "ambiente", "bus": "Ambiente", "rotulo": "Ambiente", "disponivel": false, "padrao": 1.0},
	{"id": "efeitos", "bus": "Efeitos", "rotulo": "Efeitos sonoros", "disponivel": false, "padrao": 1.0},
	{"id": "interface", "bus": "Interface", "rotulo": "Interface", "disponivel": false, "padrao": 1.0},
	{"id": "vozes", "bus": "Vozes", "rotulo": "Vozes", "disponivel": false, "padrao": 1.0},
]

static var volumes: Dictionary = {}          ## id -> 0..1


static func disponiveis() -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	for c in CATEGORIAS:
		if bool(c["disponivel"]):
			r.append(c)
	return r


static func _cat(id: String) -> Dictionary:
	for c in CATEGORIAS:
		if str(c["id"]) == id:
			return c
	return {}


static func barramento(id: String) -> String:
	garantir_barramentos()
	return str(_cat(id).get("bus", "Master"))


## Cria os barramentos das categorias disponíveis (enviando para o Master) se ainda não existem.
static func garantir_barramentos() -> void:
	for c in disponiveis():
		var nome: String = c["bus"]
		if AudioServer.get_bus_index(nome) == -1:
			AudioServer.add_bus()
			var i: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, nome)
			AudioServer.set_bus_send(i, "Master")


## Lê do arquivo; valor ausente ou inválido vira o padrão (0..1).
static func carregar(cfg: ConfigFile) -> void:
	for c in CATEGORIAS:
		var id: String = c["id"]
		var padrao: float = c["padrao"]
		var v: Variant = cfg.get_value("audio", id, cfg.get_value("audio", "volume", padrao) if id == "geral" else padrao)
		volumes[id] = clampf(float(v), 0.0, 1.0) if (v is float or v is int) else padrao


static func volume(id: String) -> float:
	if not volumes.has(id):
		return float(_cat(id).get("padrao", 1.0))
	return float(volumes[id])


static func aplicar() -> void:
	garantir_barramentos()
	for c in disponiveis():
		var i: int = AudioServer.get_bus_index(str(c["bus"]))
		var v: float = volume(str(c["id"]))
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
		AudioServer.set_bus_mute(i, v <= 0.001)


## Ação do jogador: vale na hora e fica salvo.
static func definir(id: String, v: float) -> void:
	volumes[id] = clampf(v, 0.0, 1.0)
	aplicar()
	var cfg: ConfigFile = Controles.ler_cfg()
	cfg.set_value("audio", id, volumes[id])
	cfg.save(Controles.arquivo)


static func restaurar() -> void:
	for c in disponiveis():
		definir(str(c["id"]), float(c["padrao"]))
