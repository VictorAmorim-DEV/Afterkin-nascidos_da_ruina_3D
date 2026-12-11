extends SceneTree
## Ferramenta (não é teste): capturas do diário do sobrevivente (M3D-02.5C3/C3C) em user://capturas/.
## Usa um arquivo de configurações próprio (padrões), sem tocar no de quem joga. Mostra só o estado real da área de
## teste (objetivo da cena, relógio, condições do personagem).
## Uso: <godot> --path . --resolution 1920x1080 --position 0,0 --script tests/util/captura_diario.gd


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
	Controles.arquivo = "user://captura_diario.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Controles.arquivo))
	root.size = Vector2i(1920, 1080)
	EscalaInterface.valor = 1.0
	EscalaInterface._lido = true
	var cena: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	current_scene = cena
	await _esperar(30)
	var diario: TelaDiario = cena.get_node("TelaDiario")
	var hud: HudJogo = cena.get_node("HudJogo")
	diario.abrir()
	for c in TelaDiario.CATEGORIAS:
		diario.mostrar_categoria(str(c[0]))
		await _salvar("c3_%s" % str(c[0]))
	diario.mostrar_categoria("missoes")
	diario.mostrar_subaba("secundaria")
	await _salvar("c3c_missoes_secundaria")
	diario.mostrar_subaba("principal")
	hud.fechar_missoes()
	diario._atualizar()
	await _salvar("c3_missoes_painel_fechado")
	hud.ativar_painel_missoes()
	diario.mostrar_categoria("personagem")
	for s in ["atributos", "influencias"]:
		diario.mostrar_subaba(s)
		await _salvar("c3c_personagem_%s" % s)
	diario.mostrar_subaba("status")
	for r in [[Vector2i(1366, 768), 1.5, "1366_150"], [Vector2i(1366, 768), 1.0, "1366_100"], [Vector2i(2560, 1440), 0.8, "2560_80"],
			[Vector2i(2560, 1440), 1.5, "2560_150"]]:
		root.size = r[0]
		EscalaInterface.valor = r[1]
		for cs in [["missoes", "principal"], ["personagem", "status"], ["personagem", "atributos"], ["personagem", "influencias"]]:
			diario.mostrar_categoria(cs[0])
			diario.mostrar_subaba(cs[1])
			await _salvar("c3c_%s_%s_%s" % [r[2], cs[0], cs[1]])
	diario.mostrar_subaba("status")
	diario.mostrar_categoria("conhecimento")
	await _salvar("c3_2560_150_conhecimento")
	root.size = Vector2i(1920, 1080)
	EscalaInterface.valor = 1.0
	diario.fechar()
	await _salvar("c3_hud_botao_diario")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Controles.arquivo))
	quit()
