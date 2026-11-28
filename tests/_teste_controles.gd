extends "res://tests/util/teste_base.gd"
## Controles: teclas padrão do 2D, ações da câmera, troca com conflito, salvar e restaurar.
## Usa um arquivo próprio para não mexer nas configurações de quem roda o teste.

const ARQ: String = "user://teste_controles.cfg"


func rodar() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ))
	Controles.arquivo = ARQ
	Controles.iniciar()

	checa(_tecla("move_up") == KEY_W and _tecla("move_left") == KEY_A, "WASD do 2D")
	checa(_tecla("run") == KEY_SHIFT, "correr = Shift (como no 2D)")
	checa(_tecla("crouch") == KEY_CTRL, "agachar = Ctrl (como no 2D)")
	checa(_tecla("menu") == KEY_ESCAPE, "menu = ESC")
	checa(_tecla("transform") == KEY_Q and _tecla("prone") == KEY_Z, "teclas do 2D sem uso ainda ficam preservadas")
	checa(_tecla("monitor_desempenho") == KEY_F3, "monitor = F3")
	checa(_mouse("camera_zoom_mais") == MOUSE_BUTTON_WHEEL_UP, "aproximar = rodinha para cima")
	checa(_tecla("camera_girar_esq") == KEY_COMMA and _tecla("camera_girar_dir") == KEY_PERIOD, "girar câmera = , e .")
	var usadas: Dictionary = {}
	var repetida: bool = false
	for a in Controles.ACOES:
		var d: Dictionary = Controles._para_dict(Controles.evento(a[0]))
		var chave: String = str(d)
		if usadas.has(chave):
			repetida = true
		usadas[chave] = true
	checa(not repetida, "nenhuma tecla padrão repetida")

	# troca para uma tecla de outra ação: a outra perde a tecla
	var nova := InputEventKey.new()
	nova.physical_keycode = KEY_Q
	nova.pressed = true
	var tirada: String = Controles.trocar("run", nova)
	checa(_tecla("run") == KEY_Q, "correr trocado para Q")
	checa(Controles.evento("transform") == null and tirada == "Alternar forma (ratos)", "a ação que usava Q ficou sem tecla e é avisada")
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_Q
	ev.pressed = true
	checa(ev.is_action("run"), "o InputMap ouve a tecla nova")

	# salvo no arquivo
	var cfg := ConfigFile.new()
	checa(cfg.load(ARQ) == OK, "arquivo de controles gravado")
	var salvo: Dictionary = cfg.get_value("controles", "run", {})
	checa(int(salvo.get("tecla", 0)) == KEY_Q, "a troca foi salva")

	# botão do mouse também vale
	var clique := InputEventMouseButton.new()
	clique.button_index = MOUSE_BUTTON_MIDDLE
	clique.pressed = true
	Controles.trocar("crouch", clique)
	checa(_mouse("crouch") == MOUSE_BUTTON_MIDDLE, "agachar no botão do meio")

	Controles.restaurar()
	checa(_tecla("run") == KEY_SHIFT and _tecla("transform") == KEY_Q and _tecla("crouch") == KEY_CTRL, "restaurar volta os padrões")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ))


func _tecla(acao: String) -> int:
	var ev: InputEvent = Controles.evento(acao)
	return int((ev as InputEventKey).physical_keycode) if ev is InputEventKey else -1


func _mouse(acao: String) -> int:
	var ev: InputEvent = Controles.evento(acao)
	return int((ev as InputEventMouseButton).button_index) if ev is InputEventMouseButton else -1
