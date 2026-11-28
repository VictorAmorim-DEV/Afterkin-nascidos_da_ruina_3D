class_name Jogadores
extends RefCounted
## Lista dos corpos de jogador na cena (regra do co-op: nada de "o jogador").
## Os corpos se registram ao entrar na árvore e saem ao sair. Use no lugar de get_first_node_in_group("player").

static var _lista: Array[Node3D] = []


static func registrar(corpo: Node3D) -> void:
	if not _lista.has(corpo):
		_lista.append(corpo)


static func remover(corpo: Node3D) -> void:
	_lista.erase(corpo)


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


static func _limpar_invalidos() -> void:
	for i in range(_lista.size() - 1, -1, -1):
		if not is_instance_valid(_lista[i]):
			_lista.remove_at(i)
