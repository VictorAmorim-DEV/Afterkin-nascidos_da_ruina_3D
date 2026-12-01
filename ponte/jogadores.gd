class_name Jogadores
extends RefCounted
## Lista dos corpos de jogador na cena (regra do co-op: nada de "o jogador").
## Os corpos se registram ao entrar na árvore e saem ao sair. Use no lugar de get_first_node_in_group("player").

static var _lista: Array[Node3D] = []
static var _dados: Dictionary = {}          ## corpo -> PersonagemDados (o estado lógico de cada jogador)


static func registrar(corpo: Node3D) -> void:
	if not _lista.has(corpo):
		_lista.append(corpo)


static func remover(corpo: Node3D) -> void:
	_lista.erase(corpo)
	_dados.erase(corpo)


## O componente do corpo registra aqui os dados do personagem (VitaisJogador).
static func definir_dados(corpo: Node3D, d: PersonagemDados) -> void:
	_dados[corpo] = d


## Estado lógico do personagem de um corpo (null se não tiver). A UI lê por aqui, sem tocar no corpo.
static func dados_de(corpo: Node3D) -> PersonagemDados:
	return _dados.get(corpo, null) as PersonagemDados


## Todos os jogadores válidos.
static func todos() -> Array[Node3D]:
	_limpar_invalidos()
	return _lista.duplicate()


static func quantidade() -> int:
	_limpar_invalidos()
	return _lista.size()


## O jogador deste computador (o primeiro marcado como local). Sem rede ainda, é o primeiro da lista.
static func local() -> Node3D:
	_limpar_invalidos()
	for c in _lista:
		if bool(c.get("eh_local")):
			return c
	return null


## O jogador mais perto de um ponto do chão (metros). null se não houver nenhum.
static func mais_perto(p: Vector2) -> Node3D:
	_limpar_invalidos()
	var melhor: Node3D = null
	var melhor_d: float = INF
	for c in _lista:
		var d: float = Plano.de(c).distance_squared_to(p)
		if d < melhor_d:
			melhor_d = d
			melhor = c
	return melhor


static func zerar() -> void:
	_lista.clear()
	_dados.clear()


static func _limpar_invalidos() -> void:
	for i in range(_lista.size() - 1, -1, -1):
		if not is_instance_valid(_lista[i]):
			_lista.remove_at(i)
	for c in _dados.keys():
		if not is_instance_valid(c):
			_dados.erase(c)
