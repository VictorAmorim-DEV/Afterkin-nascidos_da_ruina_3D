extends "res://tests/util/teste_base.gd"
## Jogador na cena de teste em blocos cinza: gravidade, andar, correr, agachar, colisão, rampas
## e movimento relativo à câmera (inclusive depois de girar). Usa as ações do InputMap, como um jogador.

var j: Jogador
var cam: CameraRig


func rodar() -> void:
	Controles.arquivo = "user://teste_jogador.cfg"     # não lê as teclas de quem roda o teste
	var cena: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	j = cena.get_node("Jogador")
	cam = cena.get_node("CameraRig")
	# Aqui se testa só o corpo: os vitais (fôlego, M3D-02.2) ficam desligados. A ligação está no _teste_personagem.
	(j.get_node("Vitais") as Node).process_mode = Node.PROCESS_MODE_DISABLED
	await fisica(2)
	checa(Jogadores.local() == j, "o jogador da cena é o local")

	# --- gravidade ---
	var y0: float = j.global_position.y
	await fisica(90)
	checa(y0 > 1.5 and j.is_on_floor() and perto(j.global_position.y, 0.0, 0.05), "cai de %.1f m e para no chão (y = %.3f)" % [y0, j.global_position.y])

	# --- câmera: valores iniciais ---
	var frente_cam: Vector3 = -cam.camera.global_basis.z
	checa(perto(rad_to_deg(asin(-frente_cam.y)), 55.0, 0.5), "câmera inclinada a 55°")
	checa(perto(cam.camera.fov, 32.0, 0.01) and cam.camera.projection == Camera3D.PROJECTION_PERSPECTIVE, "perspectiva com FOV 32°")
	checa(perto(rad_to_deg(cam.giro), 45.0, 0.01), "giro inicial de 45°")

	# --- andar relativo à câmera (giro 45°: "cima" vai para -x, -z) ---
	_posicionar(Vector3(0, 0, 4))
	var r: Dictionary = await _segurar(["move_up"], 1.5)
	checa(_alinhado(r["desloc"], _frente_da_camera()), "W anda para onde a câmera olha (giro 45°)")
	checa(perto(r["vel"], j.vel_andar, 0.05), "velocidade de andar %.2f m/s" % r["vel"])
	_soltar_tudo()
	await fisica(30)
	checa(j.vel_plano.length() < 0.01, "desacelera até parar ao soltar")

	# --- aceleração: não chega à velocidade máxima no primeiro frame ---
	_posicionar(Vector3(0, 0, 4))
	Input.action_press("move_right")
	await fisica(3)
	var v_inicio: float = j.vel_plano.length()
	checa(v_inicio > 0.0 and v_inicio < j.vel_andar * 0.6, "acelera aos poucos (%.2f m/s após 3 frames)" % v_inicio)
	_soltar_tudo()

	# --- correr ---
	_posicionar(Vector3(0, 0, 4))
	r = await _segurar(["move_down", "run"], 1.5)
	checa(perto(r["vel"], j.vel_correr, 0.05) and j.correndo and j.estado_movimento == Jogador.EstadoMov.CORRENDO, "correndo a %.2f m/s (estado: correndo)" % r["vel"])
	checa(_alinhado(r["desloc"], -_frente_da_camera()), "S anda para trás da câmera")
	_soltar_tudo()

	# --- diagonal não fica mais rápida ---
	_posicionar(Vector3(0, 0, 4))
	r = await _segurar(["move_up", "move_right"], 1.5)
	checa(perto(r["vel"], j.vel_andar, 0.05), "diagonal na mesma velocidade (%.2f m/s)" % r["vel"])
	_soltar_tudo()

	# --- girar a câmera e o movimento continua relativo a ela ---
	checa(cam.girar(1), "câmera gira um passo")
	cam.encaixar()
	checa(perto(rad_to_deg(cam.giro), 135.0, 0.01), "giro passou para 135°")
	_posicionar(Vector3(0, 0, 4))
	r = await _segurar(["move_up"], 1.0)
	checa(_alinhado(r["desloc"], _frente_da_camera()), "depois de girar, W ainda anda para onde a câmera olha")
	_posicionar(Vector3(0, 0, 4))
	r = await _segurar(["move_left"], 1.0)
	checa(_alinhado(r["desloc"], -Plano.achatar(cam.camera.global_basis.x).normalized()), "A anda para a esquerda da tela")
	_soltar_tudo()
	cam.girar(-1)
	cam.encaixar()

	# --- agachar (a tecla alterna) ---
	_posicionar(Vector3(0, 0, 4))
	await fisica(2)
	_apertar_uma_vez("crouch")
	await fisica(2)
	checa(j.agachado and perto(j.altura_atual(), 1.2, 0.01), "Ctrl agacha (altura 1,2 m)")
	r = await _segurar(["move_up"], 1.5)
	checa(perto(r["vel"], j.vel_agachado, 0.05) and j.estado_movimento == Jogador.EstadoMov.AGACHADO_ANDANDO, "agachado anda a %.2f m/s" % r["vel"])
	r = await _segurar(["move_up", "run"], 1.5)
	checa(perto(r["vel"], j.vel_agachado_rapido, 0.05) and j.rapido and not j.correndo, "agachado + Shift: rápido a %.2f m/s" % r["vel"])
	checa(j.agachado and perto(j.altura_atual(), 1.2, 0.01) and j.estado_movimento == Jogador.EstadoMov.AGACHADO_RAPIDO, "o Shift não levanta (altura 1,2 m, estado agachado rápido)")
	_soltar_tudo()
	await fisica(40)
	checa(j.estado_movimento == Jogador.EstadoMov.AGACHADO_PARADO, "parado agachado")
	_apertar_uma_vez("crouch")
	await fisica(2)
	checa(not j.agachado and perto(j.altura_atual(), 1.8, 0.01), "Ctrl de novo levanta (1,8 m)")

	# --- túnel baixo: em pé não entra, agachado passa e não levanta embaixo do teto ---
	_girar_para(0.0)
	_posicionar(Vector3(18, 0, 12))
	r = await _segurar(["move_up"], 3.0)
	checa(j.global_position.z > 10.8, "em pé bate no teto do túnel (z = %.2f)" % j.global_position.z)
	_soltar_tudo()
	j.definir_agachado(true)
	r = await _segurar(["move_up", "run"], 2.0)
	checa(j.global_position.z < 9.0 and j.agachado and perto(j.altura_atual(), 1.2, 0.01), "agachado rápido entra no túnel sem levantar (z = %.2f)" % j.global_position.z)
	_soltar_tudo()
	await fisica(5)
	checa(not j.cabe_em_pe() and not j.definir_agachado(false) and j.agachado, "embaixo do teto não levanta")
	_posicionar(Vector3(0, 0, 4))
	await fisica(2)
	checa(j.cabe_em_pe() and j.definir_agachado(false), "fora do túnel levanta")

	# --- colisão com muro ---
	_posicionar(Vector3(0, 0, -9))
	r = await _segurar(["move_up", "run"], 2.5)
	checa(j.global_position.z > -11.5 and j.global_position.z < -11.3, "para no muro, sem atravessar (z = %.2f)" % j.global_position.z)
	_soltar_tudo()

	# --- rampa de 20° sobe; de 55° não ---
	_posicionar(Vector3(-24, 0, -6))
	r = await _segurar(["move_up", "run"], 2.8)     # a 4,5 m/s: tempo para subir sem passar da plataforma
	checa(j.global_position.y > 2.5, "sobe a rampa de 20° até a plataforma (y = %.2f, ymax %.2f, z %.2f)" % [j.global_position.y, r["ymax"], j.global_position.z])
	_soltar_tudo()
	_posicionar(Vector3(26, 0, -2.5))
	r = await _segurar(["move_up", "run"], 3.0)
	checa(j.global_position.y < 0.8, "não sobe a rampa de 55° (y = %.2f)" % j.global_position.y)
	_soltar_tudo()

	# (a partir daqui a câmera está com giro 0: "cima" = -Z)
	# --- pulo ---
	_posicionar(Vector3(0, 0, 4))
	await fisica(5)
	_apertar_uma_vez("jump")
	r = await _segurar([], 1.2)
	checa(perto(r["ymax"], j.altura_pulo, 0.06) and j.is_on_floor() and perto(j.global_position.y, 0.0, 0.05), "Espaço pula %.2f m e volta ao chão" % r["ymax"])
	j.definir_agachado(true)
	checa(j.pedir_pulo() and j.postura == Jogador.Postura.EM_PE and j.velocity.y <= 0.0, "pular agachado primeiro levanta (como no 2D)")

	# --- degraus ---
	_posicionar(Vector3(0, 0, 25.5))
	var d0: int = j.degraus_subidos
	r = await _segurar(["move_up"], 2.0)
	checa(perto(r["ymax"], 0.15, 0.03) and j.degraus_subidos > d0 and j.global_position.z < 23.0, "passa o meio-fio de 0,15 m (subiu %.2f m, z = %.2f, degraus %d)" % [r["ymax"], j.global_position.z, j.degraus_subidos - d0])
	_posicionar(Vector3(8, 0, 21.5))
	r = await _segurar(["move_up"], 2.5)
	checa(perto(j.global_position.y, 0.9, 0.03), "sobe a escada de 5 degraus até o patamar (y = %.2f)" % j.global_position.y)
	_posicionar(Vector3(4, 0, 6))
	r = await _segurar(["move_up", "run"], 2.0)
	checa(r["ymax"] < 0.05 and j.global_position.z > 4.7, "não sobe andando numa caixa de 1 m (z = %.2f)" % j.global_position.z)
	_posicionar(Vector3(-8, 0, 22.5))
	r = await _segurar(["move_up"], 2.0)
	checa(r["ymax"] < 0.05 and j.global_position.z > 21.2, "não sobe andando no degrau de 0,45 m (z = %.2f, ymax = %.3f)" % [j.global_position.z, r["ymax"]])
	_apertar_uma_vez("jump")
	r = await _segurar(["move_up"], 1.5)
	checa(perto(j.global_position.y, 0.45, 0.03), "sobe pulando no degrau de 0,45 m (y = %.2f)" % j.global_position.y)
	_soltar_tudo()

	# --- deitar ---
	_posicionar(Vector3(0, 0, 4))
	await fisica(2)
	_apertar_uma_vez("prone")
	await fisica(2)
	checa(j.deitado and perto(j.altura_atual(), 0.7, 0.01), "Z deita (altura 0,7 m)")
	r = await _segurar(["move_up"], 1.5)
	checa(perto(r["vel"], j.vel_deitado, 0.03) and j.estado_movimento == Jogador.EstadoMov.RASTEJANDO, "rasteja a %.2f m/s" % r["vel"])
	r = await _segurar(["move_up", "run"], 1.5)
	checa(perto(r["vel"], j.vel_deitado_rapido, 0.03) and j.rapido and not j.correndo, "deitado + Shift: rasteja rápido a %.2f m/s" % r["vel"])
	checa(j.deitado and perto(j.altura_atual(), 0.7, 0.01) and j.estado_movimento == Jogador.EstadoMov.RASTEJANDO_RAPIDO, "o Shift não levanta (altura 0,7 m, estado rastejando rápido)")
	_soltar_tudo()
	_apertar_uma_vez("prone")
	await fisica(2)
	checa(j.postura == Jogador.Postura.EM_PE, "Z de novo levanta")
	j.definir_postura(Jogador.Postura.DEITADO)
	checa(j.alternar_agachar() and j.agachado, "deitado + Ctrl fica agachado (como no 2D)")
	j.definir_postura(Jogador.Postura.EM_PE)

	# --- fresta de 0,9 m: agachado não passa, deitado passa e não levanta embaixo ---
	_posicionar(Vector3(-17, 0, 22.8))
	j.definir_agachado(true)
	r = await _segurar(["move_up"], 2.0)
	checa(j.global_position.z > 22.2, "agachado bate na fresta (z = %.2f)" % j.global_position.z)
	_posicionar(Vector3(-17, 0, 22.8))
	j.definir_postura(Jogador.Postura.DEITADO)
	r = await _segurar(["move_up"], 6.0)
	checa(j.global_position.z < 21.0, "deitado entra na fresta (z = %.2f)" % j.global_position.z)
	_soltar_tudo()
	await fisica(5)
	checa(not j.alternar_agachar() and not j.alternar_deitar() and not j.pedir_pulo() and j.deitado, "embaixo da fresta não agacha, não levanta e não pula")
	_posicionar(Vector3(0, 0, 4))
	await fisica(2)
	checa(j.alternar_deitar() and j.postura == Jogador.Postura.EM_PE, "fora da fresta levanta")

	# --- câmera segue ---
	cam.encaixar()
	_posicionar(Vector3(10, 0, 10))
	await frames(120)
	var alvo_cam: Vector3 = j.global_position + Vector3(0, cam.altura_mira, 0)
	checa(cam.global_position.distance_to(alvo_cam) < 0.3, "câmera alcança o jogador (%.2f m)" % cam.global_position.distance_to(alvo_cam))

	DirAccess.remove_absolute(ProjectSettings.globalize_path(Controles.arquivo))


func _posicionar(p: Vector3) -> void:
	j.global_position = p
	j.velocity = Vector3.ZERO
	j.vel_plano = Vector2.ZERO
	j.reset_physics_interpolation()


func _girar_para(graus: float) -> void:
	cam.giro_alvo = deg_to_rad(graus)
	cam.encaixar()


func _frente_da_camera() -> Vector2:
	return Plano.achatar(-cam.camera.global_basis.z).normalized()


## Segura as ações por t segundos. Devolve o deslocamento no chão e a velocidade no fim.
func _segurar(acoes: Array, t: float) -> Dictionary:
	_soltar_tudo()
	for a in acoes:
		Input.action_press(a)
	var ini: Vector2 = Plano.de(j)
	var ymax: float = j.global_position.y
	for i in int(t * 60.0):
		await physics_frame
		ymax = maxf(ymax, j.global_position.y)
	return {"desloc": Plano.de(j) - ini, "vel": j.vel_plano.length(), "ymax": ymax}


func _soltar_tudo() -> void:
	for a in ["move_up", "move_down", "move_left", "move_right", "run"]:
		Input.action_release(a)


## Simula o aperto da tecla da ação (passa pelo _unhandled_input do controlador).
func _apertar_uma_vez(acao: String) -> void:
	var ev := InputEventAction.new()
	ev.action = acao
	ev.pressed = true
	Input.parse_input_event(ev)
	var solta := InputEventAction.new()
	solta.action = acao
	solta.pressed = false
	Input.parse_input_event(solta)


func _alinhado(desloc: Vector2, dir: Vector2) -> bool:
	return desloc.length() > 0.5 and desloc.normalized().dot(dir) > 0.99
