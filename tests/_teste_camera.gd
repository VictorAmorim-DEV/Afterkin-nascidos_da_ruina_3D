extends "res://tests/util/teste_base.gd"
## Rig da câmera (zoom com limites, giro em passos, opção desligada, seguir) e o monitor de desempenho.


func rodar() -> void:
	Controles.arquivo = "user://teste_camera.cfg"
	var alvo := Node3D.new()
	root.add_child(alvo)
	var cam: CameraRig = (load("res://mundo3d/camera/camera_rig.tscn") as PackedScene).instantiate()
	cam.alvo = alvo
	cam.distancia_min = 10.0
	cam.distancia_max = 40.0
	root.add_child(cam)
	await frames(2)

	# zoom pelas ações da rodinha
	var antes: float = cam.distancia_alvo
	_acao("camera_zoom_mais")
	checa(cam.distancia_alvo < antes, "rodinha para cima aproxima")
	for i in 60:
		cam.aproximar(1.0)
	checa(perto(cam.distancia_alvo, 10.0, 0.001), "zoom para no limite mínimo")
	for i in 60:
		_acao("camera_zoom_menos")
	checa(perto(cam.distancia_alvo, 40.0, 0.001), "zoom para no limite máximo")
	await frames(90)
	checa(perto(cam.camera.position.z, 40.0, 0.2), "a distância da câmera acompanha o zoom suavemente")

	# giro em passos
	var g0: float = cam.giro_alvo
	_acao("camera_girar_dir")
	checa(perto(angle_difference(g0, cam.giro_alvo), deg_to_rad(90.0), 0.001), "tecla . gira 90°")
	_acao("camera_girar_esq")
	_acao("camera_girar_esq")
	checa(perto(angle_difference(g0, cam.giro_alvo), deg_to_rad(-90.0), 0.001), "tecla , gira -90°")
	for i in 4:
		cam.girar(1)
	checa(perto(angle_difference(g0, cam.giro_alvo), deg_to_rad(-90.0), 0.001), "quatro passos dão a volta inteira")
	cam.giro_ativo = false
	checa(not cam.girar(1), "com o giro desligado, não gira")
	cam.giro_ativo = true
	cam.passo_giro_graus = 45.0
	cam.girar(1)
	checa(perto(angle_difference(g0, cam.giro_alvo), deg_to_rad(-45.0), 0.001), "o passo pode ser 45°")

	# seguir com suavização
	cam.encaixar()
	alvo.global_position = Vector3(20, 0, -15)
	await frames(1)
	var d1: float = cam.global_position.distance_to(alvo.global_position + Vector3(0, cam.altura_mira, 0))
	checa(d1 > 1.0, "não pula direto para o alvo (suave)")
	await frames(120)
	var d2: float = cam.global_position.distance_to(alvo.global_position + Vector3(0, cam.altura_mira, 0))
	checa(d2 < 0.1, "alcança o alvo (%.3f m)" % d2)

	# monitor de desempenho
	var mon := MonitorDesempenho.new()
	root.add_child(mon)
	await frames(2)
	checa(not mon.visible, "monitor começa escondido")
	mon.alternar()                                     # C4: sem atalho próprio, abre pelo painel DEV
	checa(mon.visible, "o monitor aparece")
	await frames(20)
	var t: String = mon.texto()
	for parte in ["FPS:", "Frame:", "Objetos:", "Draw calls:", "RAM:", "VRAM:", "Jogador:"]:
		checa(t.contains(parte), "monitor mostra \"%s\"" % parte)
	mon.alternar()
	checa(not mon.visible, "e some de novo")


func _acao(acao: String) -> void:
	var ev := InputEventAction.new()
	ev.action = acao
	ev.pressed = true
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	var solta := InputEventAction.new()
	solta.action = acao
	solta.pressed = false
	Input.parse_input_event(solta)
	Input.flush_buffered_events()
