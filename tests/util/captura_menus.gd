extends SceneTree
## Ferramenta (não é teste): capturas dos menus da M3D-02.5C1 em user://capturas/.
## Uso: <godot> --path . --resolution 1920x1080 --position 0,0 --script tests/util/captura_menus.gd


func _initialize() -> void:
	_rodar.call_deferred()


func _esperar(n: int) -> void:
	for i in n:
		await process_frame


func _salvar(nome: String) -> void:
	await _esperar(6)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://capturas"))
	var img: Image = root.get_texture().get_image()
	var c: String = ProjectSettings.globalize_path("user://capturas/%s.png" % nome)
	img.save_png(c)
	print("captura: ", c, " ", img.get_size())


func _focar(b: Control) -> void:
	b.grab_focus()
	await _esperar(2)


func _rodar() -> void:
	root.size = Vector2i(1920, 1080)
	EscalaInterface.carregar()
	var escala_salva: float = EscalaInterface.valor
	EscalaInterface.valor = 1.0                  # capturas em 100% (sem mexer no arquivo de quem joga)
	var menu: MenuPrincipal = (load("res://ui/telas/menu_principal/menu_principal.tscn") as PackedScene).instantiate()
	root.add_child(menu)
	current_scene = menu
	await _esperar(10)
	menu.definir_animacao(false)              # imagem estável (neblina, fumaça, brasas e brilho parados)
	await _esperar(4)
	await _salvar("c1_menu_principal")
	menu.definir_animacao(true)               # fundo vivo (fogo, fumaça, vento, neblina, papel na rua)
	menu.tempo = 36.0
	menu.musica.volume_db = -80.0
	await _salvar("c1_menu_vivo")
	menu.definir_animacao(false)
	menu.mostrar("historia")
	await _focar((menu.telas["historia"] as MenuOpcoes).botao("Novo jogo"))
	await _salvar("c1_modo_historia")
	menu.voltar()
	menu.mostrar("multiplayer")
	await _focar((menu.telas["multiplayer"] as MenuOpcoes).botao("Selecionar servidor"))
	await _salvar("c1_multiplayer")
	menu.voltar()
	menu.mostrar("config")
	await _salvar("c1_configuracoes")
	menu.voltar()
	menu.mostrar("creditos")
	await _salvar("c1_creditos")
	menu.voltar()
	menu.mostrar("historia")
	await _focar(menu.botao_dev)
	await _salvar("c1_modo_historia_dev")
	menu.abrir_cena_teste()
	while not (current_scene is Node3D):
		await _esperar(1)
	await _esperar(40)
	var cena: Node = current_scene
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	pausa.abrir()
	await _salvar("c1_pausa")
	await _focar(pausa.lista.botao("Convidar amigos"))
	await _salvar("c1_pausa_bloqueada")
	pausa.lista.botao("Configurações").pressed.emit()
	await _salvar("c1_pausa_configuracoes")
	pausa.config.voltar.emit()
	pausa.lista.botao("Voltar ao menu principal").pressed.emit()
	await _salvar("c1_confirmacao")
	pausa.confirmacao.cancelar()
	EscalaInterface.valor = escala_salva
	quit()
