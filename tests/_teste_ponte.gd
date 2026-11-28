extends "res://tests/util/teste_base.gd"
## Plano (ponte de coordenadas) e Jogadores (lista por jogador).


func rodar() -> void:
	# --- Plano ---
	var no := Node3D.new()
	root.add_child(no)
	no.global_position = Vector3(3.0, 1.5, -7.0)
	checa(Plano.de(no) == Vector2(3.0, -7.0), "Plano.de usa x e z e ignora a altura")
	checa(Plano.para_3d(Vector2(2.0, 5.0), 1.0) == Vector3(2.0, 1.0, 5.0), "Plano.para_3d põe o y do plano em z")
	checa(Plano.para_3d(Vector2(2.0, 5.0)) == Vector3(2.0, 0.0, 5.0), "Plano.para_3d tem altura 0 por padrão")
	checa(perto(Plano.dist(Vector2.ZERO, Vector2(3, 4)), 5.0, 0.0001), "Plano.dist em metros")
	checa(Plano.achatar(Vector3(1, 9, 2)) == Vector2(1, 2), "Plano.achatar descarta Y")
	checa(perto(Plano.metros_do_2d(78.0), 1.576, 0.01), "78 u/s do 2D = 1,58 m/s")
	checa(perto(Plano.metros_do_2d(49.48), 1.0, 0.0001), "49,48 u = 1 m")
	checa(Plano.ponto_do_2d(Vector2(98.96, -49.48)).is_equal_approx(Vector2(2.0, -1.0)), "ponto do 2D vira metros")

	# --- Jogadores ---
	Jogadores.zerar()
	checa(Jogadores.quantidade() == 0 and Jogadores.local() == null, "lista começa vazia")
	var cena: PackedScene = load("res://entidades/jogador/jogador.tscn")
	var a: Jogador = cena.instantiate()
	var b: Jogador = cena.instantiate()
	a.eh_local = false
	b.eh_local = true
	a.position = Vector3(10, 0, 0)
	b.position = Vector3(-2, 0, 0)
	root.add_child(a)
	root.add_child(b)
	Jogadores.registrar(a)
	checa(Jogadores.quantidade() == 2, "corpos se registram ao entrar na árvore, sem duplicar")
	checa(Jogadores.local() == b, "local() devolve o marcado como local")
	checa(Jogadores.mais_perto(Vector2(8, 0)) == a, "mais_perto acha o mais próximo")
	checa(Jogadores.mais_perto(Vector2(-1, 1)) == b, "mais_perto acha o outro")
	a.queue_free()
	await frames(2)
	checa(Jogadores.quantidade() == 1, "corpo que sai da árvore sai da lista")
	Jogadores.remover(b)
	checa(Jogadores.quantidade() == 0, "remover tira da lista")
	b.queue_free()
