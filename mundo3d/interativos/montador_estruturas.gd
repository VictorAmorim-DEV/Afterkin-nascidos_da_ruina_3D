# Portado de: scripts/player/player.gd (acender_fogueira) e scripts/systems/respawn.gd (colocar_cama) do 2D.
class_name MontadorEstruturas
extends Node
## Monta no mundo o que se usa da mochila (fogueira, cama) e larga itens no chão. Um por cena; registra-se em
## Interacoes.montar e Interacoes.largar. Tudo o que cria tem origem "partida".
## As estruturas vão para o pai deste nó. Devolve "" se montou, ou o motivo da recusa (aí o item não é gasto).

func _enter_tree() -> void:
	Interacoes.montar = montar
	Interacoes.largar = largar


func _exit_tree() -> void:
	if Interacoes.montar == Callable(self, "montar"):
		Interacoes.montar = Callable()
	if Interacoes.largar == Callable(self, "largar"):
		Interacoes.largar = Callable()


## Item no chão à frente do corpo, um pouco espalhado (não empilha visualmente).
func largar(corpo: Node3D, id: String, qtd: int, extra: Dictionary = {}) -> void:
	var p: Vector3 = _frente(corpo, RegrasSobrevivencia.num("itens_no_chao", "distancia_largar_m"))
	p += Vector3(randf_range(-0.2, 0.2), 0.0, randf_range(-0.2, 0.2))
	ItemNoChao3D.largar(get_parent(), p, id, qtd, extra, "partida")


func montar(corpo: Node3D, estrutura: String) -> String:
	match estrutura:
		"fogueira":
			var f := Fogueira3D.new()
			f.origem = "partida"
			get_parent().add_child(f)
			f.global_position = _frente(corpo, 0.8)
			return ""
		"cama":
			return _montar_cama(corpo)
	return "Não sei montar isso."


func _montar_cama(corpo: Node3D) -> String:
	if not Interacoes.coberto(corpo):
		return "A cama precisa ficar num lugar coberto: dentro de uma casa ou do seu abrigo."
	var r: Dictionary = RegrasSobrevivencia.secao("cama")
	var minhas: int = 0
	for c in get_tree().get_nodes_in_group("cama"):
		var cama: Cama3D = c as Cama3D
		if cama == null:
			continue
		if cama.dono == corpo:
			minhas += 1
		if Plano.dist_nos(cama, corpo) < float(r["distancia_min_m"]):
			return "Já existe uma cama aqui."
	if minhas >= int(r["max_por_jogador"]):
		return "Você já tem %d camas. Recolha uma (E perto dela) antes de montar outra." % int(r["max_por_jogador"])
	var nova := Cama3D.new()
	nova.dono = corpo
	nova.origem = "partida"
	get_parent().add_child(nova)
	nova.global_position = Vector3(corpo.global_position.x, corpo.global_position.y - _altura_pes(corpo), corpo.global_position.z)
	return ""


## Ponto à frente do corpo, no chão (o Jogador guarda para onde olha em 'face').
func _frente(corpo: Node3D, m: float) -> Vector3:
	var a: float = float(corpo.get("face")) if "face" in corpo else 0.0
	var dir := Vector2(-sin(a), -cos(a))         # inverso de Jogador.angulo_da_direcao
	var p: Vector2 = Plano.de(corpo) + dir * m
	return Vector3(p.x, corpo.global_position.y - _altura_pes(corpo), p.y)


func _altura_pes(_corpo: Node3D) -> float:
	return 0.0                                   # a origem do Jogador já fica nos pés
