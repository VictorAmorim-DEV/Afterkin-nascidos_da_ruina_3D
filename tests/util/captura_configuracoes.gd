extends SceneTree
## Ferramenta (não é teste): capturas da tela de configurações da M3D-02.5C2 em user://capturas/.
## Usa um arquivo de configurações próprio (padrões), sem tocar no de quem joga.
## Uso: <godot> --path . --resolution 1920x1080 --position 0,0 --script tests/util/captura_configuracoes.gd


func _initialize() -> void:
	_rodar.call_deferred()


func _esperar(n: int) -> void:
	for i in n:
		await process_frame


func _salvar(nome: String) -> void:
	await _esperar(8)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://capturas"))
	var img: Image = root.get_texture().get_image()
	var c: String = ProjectSettings.globalize_path("user://capturas/%s.png" % nome)
	img.save_png(c)
	print("captura: ", c, " ", img.get_size())


func _rodar() -> void:
	Controles.arquivo = "user://captura_configuracoes.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Controles.arquivo))
	root.size = Vector2i(1920, 1080)
	EscalaInterface.valor = 1.0
	EscalaInterface._lido = true
	var menu: MenuPrincipal = (load("res://ui/telas/menu_principal/menu_principal.tscn") as PackedScene).instantiate()
	root.add_child(menu)
	current_scene = menu
	await _esperar(10)
	menu.definir_animacao(false)
	menu.musica.volume_db = -80.0
	menu.mostrar("config")
	var cfg: PainelConfiguracoes = menu.config
	for c in ["jogo", "graficos", "audio", "controles"]:
		cfg.mostrar_categoria(c)
		await _salvar("c2_%s" % c)
	var lc: ListaControles = cfg.lista_controles
	var k := InputEventKey.new()
	k.physical_keycode = KEY_Z
	lc.perguntar.call("Tecla em uso", "A tecla \"Z\" já está em uso para \"Deitar (alterna)\". Deseja substituir o atalho? \"Deitar (alterna)\" ficará sem tecla.", lc.trocar.bind("jump", k))
	await _salvar("c2_controles_conflito")
	(cfg.confirmacao.find_child("Confirmar", true, false) as Button).pressed.emit()
	await _salvar("c2_controles_destaque")
	lc.restaurar()
	cfg.mostrar_categoria("graficos")
	cfg.rolagem.scroll_vertical = 400
	await _salvar("c2_graficos_qualidade")
	cfg.mostrar_categoria("graficos")
	cfg.confirmacao.perguntar("Manter esta exibição?", "Janela sem bordas. Sem confirmação, volta ao anterior em 12 s.", "Manter", Callable())
	await _salvar("c2_confirmacao_exibicao")
	cfg.confirmacao.visible = false
	root.size = Vector2i(1366, 768)
	EscalaInterface.valor = 1.5
	cfg.mostrar_categoria("jogo")
	await _salvar("c2_1366_150_jogo")
	root.size = Vector2i(2560, 1440)
	EscalaInterface.valor = 0.8
	cfg.mostrar_categoria("controles")
	await _salvar("c2_2560_80_controles")
	root.size = Vector2i(1920, 1080)
	EscalaInterface.valor = 1.0
	menu.musica.stop()
	menu.queue_free()
	await _esperar(4)
	var cena: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	current_scene = cena
	await _esperar(30)
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	pausa.abrir_configuracoes()
	pausa.config.mostrar_categoria("jogo")
	await _salvar("c2_pausa_jogo")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Controles.arquivo))
	quit()
