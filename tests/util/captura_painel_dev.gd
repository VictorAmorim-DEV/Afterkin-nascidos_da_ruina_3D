extends SceneTree
## Ferramenta (não é teste): capturas do painel DEV (M3D-02.5C4) em user://capturas/.
## Usa um arquivo de configurações próprio (padrões), sem tocar no de quem joga. Mostra só o estado real da área de
## teste. Uso: <godot> --path . --resolution 1920x1080 --position 0,0 --script tests/util/captura_painel_dev.gd


func _initialize() -> void:
	_rodar.call_deferred()


func _esperar(n: int) -> void:
	for i in n:
		await process_frame


func _salvar(nome: String) -> void:
	await _esperar(10)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://capturas"))
	var img: Image = root.get_texture().get_image()
	var c: String = ProjectSettings.globalize_path("user://capturas/%s.png" % nome)
	img.save_png(c)
	print("captura: ", c, " ", img.get_size())


func _rodar() -> void:
	Controles.arquivo = "user://captura_painel_dev.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Controles.arquivo))
	root.size = Vector2i(1920, 1080)
	EscalaInterface.valor = 1.0
	EscalaInterface._lido = true
	var cena: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	current_scene = cena
	await _esperar(30)
	var painel: PainelDev = cena.get_node("PainelDev")
	painel.abrir()
	for p in PainelDev.PAGINAS:
		painel.mostrar_pagina(str(p[0]))
		await _salvar("c4_%s" % str(p[0]))
	for r in [[Vector2i(1366, 768), 1.5, "1366_150"], [Vector2i(2560, 1440), 0.8, "2560_80"]]:
		root.size = r[0]
		EscalaInterface.valor = r[1]
		painel.mostrar_pagina("personagem")
		await _salvar("c4_%s_personagem" % r[2])
	root.size = Vector2i(1920, 1080)
	EscalaInterface.valor = 1.0
	var d: PersonagemDados = AcoesDev.dados_local()
	painel.abrir()
	painel.mostrar_pagina("personagem")
	for t in ["Disenteria", "Leptospirose"]:
		AcoesDev.doenca(d, t)
	AcoesDev.mordida(d)
	painel._sincronizar()
	painel.rolagem.ensure_control_visible(painel.lista_condicoes)
	await _salvar("c4_condicoes")
	AcoesDev.remover_todas(d)
	painel.abrir()
	painel.mostrar_pagina("personagem")
	for t in ["invencivel", "folego"]:
		(painel.botoes_trava[t] as Button).button_pressed = true
	await _salvar("c4_travas_painel")
	painel.mostrar_pagina("geral")
	painel._alternar_sobreposicao("monitor_desempenho")
	painel.fechar()
	await _salvar("c4_selo_monitor_painel_fechado")
	for t in ["invencivel", "folego"]:
		AcoesDev.definir_trava(d, t, false)
	painel.fechar()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Controles.arquivo))
	quit()
