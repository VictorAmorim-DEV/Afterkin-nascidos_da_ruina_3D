extends SceneTree
## Ferramenta (não é teste): abre a cena de teste com janela e salva capturas da HUD em user://capturas/.
## Uso: <godot> --path . --resolution 1920x1080 --script tests/util/captura_hud.gd


func _initialize() -> void:
	_rodar.call_deferred()


func _esperar(n: int) -> void:
	for i in n:
		await process_frame


func _salvar(nome: String) -> void:
	await _esperar(4)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://capturas"))
	var img: Image = root.get_texture().get_image()
	var c: String = ProjectSettings.globalize_path("user://capturas/%s.png" % nome)
	img.save_png(c)
	print("captura: ", c, " ", img.get_size())


func _rodar() -> void:
	root.size = Vector2i(1920, 1080)
	EscalaInterface.carregar()
	var escala_salva: float = EscalaInterface.valor
	EscalaInterface.valor = 1.0                  # capturas sempre em 100% (sem mexer no arquivo de quem joga)
	var cena: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await _esperar(60)
	var j: Jogador = cena.get_node("Jogador")
	var d: PersonagemDados = Jogadores.dados_de(j)
	var rel: Relogio = Relogio.do_mundo
	var rig: Node = cena.get_node("CameraRig")
	# 1) humano de manhã, perto da fogueira da comunidade, com machado na mão
	var fog: Node3D = cena.get_node("Sobrevivencia/FogueiraComunidade")
	j.global_position = fog.global_position + Vector3(1.0, 0.0, 0.6)
	rel.definir(12, 7 * 60.0 + 45.0)
	d.fome = 64.0
	d.sede = 38.0
	d.descanso = 72.0
	d.inventario.adicionar_parcial("machado", 1)
	d.inventario.alternar_equipado(d.inventario.slots.find(d.inventario.slots.filter(func(s: Variant) -> bool: return s != null and str(s["id"]) == "machado")[0]))
	d.doenca = Doencas.nova("Leptospirose")
	(cena.get_node("InteracaoTeste") as InteracaoTeste).aviso("Você sente o corpo quente e pesado.")
	rig.call("encaixar")
	await _esperar(240)
	await _salvar("hud_1_humano_manha")
	# 2) noite, câmera girada (legibilidade no escuro; bússola e minimapa giram)
	rel.definir(12, 22 * 60.0 + 30.0)
	# o ciclo solar é da 02.6: aqui só se apaga a luz da cena para ver a HUD num ambiente escuro
	var luzes: Array = []
	for l in cena.find_children("*", "DirectionalLight3D", true, false):
		luzes.append([l, (l as DirectionalLight3D).light_energy])
		(l as DirectionalLight3D).light_energy = 0.02
	var we: Array = cena.find_children("*", "WorldEnvironment", true, false)
	var env: Environment = (we[0] as WorldEnvironment).environment if not we.is_empty() else null
	var amb: float = env.ambient_light_energy if env != null else 0.0
	var bg: float = env.background_energy_multiplier if env != null else 0.0
	if env != null:
		env.ambient_light_energy = 0.05
		env.background_energy_multiplier = 0.05
	rig.call("girar", 1)
	rig.call("encaixar")
	await _esperar(30)
	await _salvar("hud_2_noite_camera_girada")
	for x in luzes:
		(x[0] as DirectionalLight3D).light_energy = float(x[1])
	if env != null:
		env.ambient_light_energy = amb
		env.background_energy_multiplier = bg
	# 3) vampiro à tarde, ao sol, com sangue e pistola
	d.doenca = {}
	d.definir_raca("vampire")
	d.sol = 40.0
	d.sangue_t = 3.0
	d.sangue_forca = 0.25
	d.inventario.slots.fill(null)
	d.inventario.adicionar_parcial("pistola", 1)
	d.inventario.adicionar_parcial("municao", 24)
	d.inventario.alternar_equipado(0)
	j.global_position = Vector3(6.0, 0.0, -4.0)
	rel.definir(12, 14 * 60.0 + 10.0)
	rig.call("encaixar")
	await _esperar(30)
	await _salvar("hud_3_vampiro_tarde")
	# 4) escala da interface em 150% e em 80%
	for e in [1.5, 0.8]:
		EscalaInterface.valor = e
		await _esperar(10)
		await _salvar("hud_4_escala_%d" % roundi(e * 100.0))
	EscalaInterface.valor = escala_salva
	quit()
