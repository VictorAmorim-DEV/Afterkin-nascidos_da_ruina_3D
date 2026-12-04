extends SceneTree
## Ferramenta (não é teste): capturas do inventário visual e da fabricação (M3D-02.5B) em user://capturas/.
## Uso: <godot> --path . --resolution 1920x1080 --position 0,0 --script tests/util/captura_inventario.gd


func _initialize() -> void:
	_rodar.call_deferred()


func _esperar(n: int) -> void:
	for i in n:
		await process_frame


## 'mouse': reenvia a posição a cada quadro (o cursor real da janela não pode sobrescrever durante a captura).
func _salvar(nome: String, mouse: Vector2 = Vector2(-1, -1)) -> void:
	for k in 4:
		if mouse.x >= 0.0:
			_mouse(mouse)
		await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://capturas"))
	var img: Image = root.get_texture().get_image()
	var c: String = ProjectSettings.globalize_path("user://capturas/%s.png" % nome)
	img.save_png(c)
	print("captura: ", c, " ", img.get_size())


func _achar(inv: Inventario, id: String) -> int:
	for i in inv.tamanho:
		if inv.slots[i] != null and str(inv.slots[i]["id"]) == id:
			return i
	return -1


## Move o mouse do jogo: leva o cursor para a posição (a tela confere o destino pela posição real do mouse).
func _mouse(p: Vector2) -> void:
	Input.warp_mouse(p)
	var m := InputEventMouseMotion.new()
	m.position = p
	m.global_position = p
	root.push_input(m)


func _rodar() -> void:
	root.size = Vector2i(1920, 1080)
	EscalaInterface.carregar()
	var escala_salva: float = EscalaInterface.valor
	EscalaInterface.valor = 1.0                  # capturas em 100% (sem mexer no arquivo de quem joga)
	var cena: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await _esperar(60)
	var j: Jogador = cena.get_node("Jogador")
	var d: PersonagemDados = Jogadores.dados_de(j)
	var inv: Inventario = d.inventario
	var hud: Node = cena.get_node("HudJogo")
	j.global_position = Vector3(-1.5, 0.1, 7.0)    # ao alcance do baú, do armário e das três mochilas no chão
	inv.slots.fill(null)
	inv.equipado = -1
	for x in [["mochila_1", 1], ["machado", 1], ["madeira", 7], ["pedra", 5], ["bandagem", 3], ["agua_limpa", 2], ["isqueiro", 1],
			["capuz", 1], ["oculos_escuros", 1], ["pano", 4], ["folhas_secas", 6], ["sucata", 3]]:
		inv.adicionar_parcial(str(x[0]), int(x[1]))
	inv.vestir(_achar(inv, "mochila_1"), d.raca, d.forma)
	inv.alternar_equipado(_achar(inv, "machado"))
	inv.vestir(_achar(inv, "capuz"), d.raca, d.forma)
	inv.vestir(_achar(inv, "oculos_escuros"), d.raca, d.forma)
	inv.mover(_achar(inv, "sucata"), 16)
	inv.mover(_achar(inv, "folhas_secas"), 17)
	for par in [[0, "machado"], [1, "bandagem"], [2, "agua_limpa"]]:
		d.atalhos.vincular(int(par[0]), inv, _achar(inv, str(par[1])))
	ItemNoChao3D.largar(cena, j.global_position + Vector3(0.6, 0, 0.3), "galho", 3)
	ItemNoChao3D.largar(cena, j.global_position + Vector3(0.3, 0, 0.6), "lenha", 2)
	d.vida = d.vida_max * 0.7
	cena.get_node("CameraRig").call("encaixar")
	await _esperar(60)
	var tela: TelaInventario = cena.get_node("TelaInventario")
	tela.abrir()
	await _esperar(10)
	_mouse(Vector2(1900, 20))
	await _salvar("inv_1_inventario_chao", Vector2(1900, 20))
	# dica flutuante: mouse parado sobre o isqueiro por mais de 1 s
	var si: SlotItem = tela._slots_mochila[_achar(inv, "isqueiro")]
	_mouse(si.get_global_rect().get_center())
	for k in 80:
		_mouse(si.get_global_rect().get_center())
		await process_frame
	await _salvar("inv_2_dica", si.get_global_rect().get_center())
	_mouse(Vector2(1900, 20))
	await _esperar(3)
	# arraste da bandagem direto para o atalho 4 da HUD
	var de: SlotItem = tela._slots_mochila[_achar(inv, "bandagem")]
	var alvo: Vector2 = (hud.get("atalhos")[3] as Control).get_global_rect().get_center()
	_mouse(de.get_global_rect().get_center())
	await _esperar(2)
	de.force_drag({"de": de.origem}, de.criar_previa())
	de.iniciar_arraste()
	for k in 8:
		_mouse(de.get_global_rect().get_center().lerp(alvo, float(k + 1) / 8.0))
		await _esperar(2)
	await _salvar("inv_3_arrastando_para_hud", alvo)
	root.gui_cancel_drag()
	await _esperar(3)
	# armazenamento: o armário escolhido entre vários (baú, armário, mochilas no chão)
	tela.selecionar_armazem(cena.get_node("Sobrevivencia/ArmarioTeste"))
	var k_arm: int = tela._armazens.find(cena.get_node("Sobrevivencia/ArmarioTeste"))
	await _salvar("inv_4_armario_escolhido", tela._botoes_armazem[k_arm].get_global_rect().get_center())
	# menu do botão direito sobre a bandagem
	_mouse(Vector2(1900, 20))
	var r: Rect2 = de.get_global_rect()
	tela.focar(de.origem, true)
	tela.menu(de.origem, r.get_center() + Vector2(r.size.x * 0.3, 0))
	await _salvar("inv_5_menu")
	tela._menu.hide()
	tela.focar({}, true)
	# mochila 3 vestida: 40 espaços, sem cadeados; o chão de volta
	inv.adicionar_parcial("mochila_3", 1)
	tela.soltar({"tipo": "inv", "dono": "mochila", "i": _achar(inv, "mochila_3")}, {"tipo": "encaixe", "enc": "costas"})
	tela.selecionar_armazem(null)
	await _salvar("inv_6_mochila_40")
	# sem mochila: 15 espaços e cadeados
	inv.tirar("costas")
	await _salvar("inv_7_sem_mochila")
	tela._trocar_aba(1)
	tela.selecionar_receita("machado")
	await _salvar("inv_8_fabricacao_pode")
	tela.selecionar_receita("soro")
	await _salvar("inv_9_fabricacao_falta")
	EscalaInterface.valor = escala_salva
	quit()
