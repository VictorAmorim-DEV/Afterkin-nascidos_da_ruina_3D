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
	# C4: monitor (Ctrl+F7) e diagnóstico (Ctrl+F8) saíram dos controles; abrem pelo painel DEV
	checa(_ctrl("painel_dev") == KEY_F5 and _ctrl("graficos") == KEY_F6 and not InputMap.has_action("monitor_desempenho") \
		and not InputMap.has_action("diagnostico"), "DEV com Ctrl (F5–F12 são do editor): Ctrl+F5 painel, Ctrl+F6 gráficos; monitor e diagnóstico sem atalho próprio (C4)")
	checa(Controles.nome("painel_dev") == "Ctrl+F5" and Controles.nome("crouch") == "Ctrl", "nome com o modificador; o Ctrl do agachar continua sozinho")
	var f5 := InputEventKey.new()
	f5.physical_keycode = KEY_F5
	f5.pressed = true
	var cf5: InputEventKey = f5.duplicate()
	cf5.ctrl_pressed = true
	checa(cf5.is_action_pressed("painel_dev") and not f5.is_action_pressed("painel_dev"), "Ctrl+F5 abre o painel; F5 sozinho (rodar do editor) não")
	checa(_tecla("habilidade_1") == KEY_F1 and _tecla("habilidade_4") == KEY_F4 and _tecla("atalho_1") == KEY_1 \
		and _tecla("atalho_8") == KEY_8, "F1–F4 = habilidades; 1–8 = atalhos")
	checa(_ctrl("salvar_rapido") == KEY_F9 and _ctrl("carregar_rapido") == KEY_F10, "salvar Ctrl+F9, carregar Ctrl+F10")
	checa(Controles._para_dict(Controles._de_dict({"tecla": KEY_F8, "ctrl": true})) == {"tecla": KEY_F8, "ctrl": true}, "o modificador vai e volta do arquivo")
	checa(_mouse("camera_zoom_mais") == MOUSE_BUTTON_WHEEL_UP, "aproximar = rodinha para cima")
	checa(_tecla("inventory") == KEY_I and _tecla("fabricacao") == KEY_B and _tecla("minimapa") == KEY_M and _tecla("diario") == KEY_J,
		"padrão (09/12/2026): I inventário, B fabricação, M mapa, J diário")
	var tab_livre: bool = true
	for a2 in Controles.ACOES:
		if _tecla(str(a2[0])) == KEY_TAB:
			tab_livre = false
	checa(tab_livre and _tecla("morder") == KEY_V, "Tab livre; Beber sangue saiu do B (conflito) para o V")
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

	# migração v3 → v4: padrão antigo migra; personalização fica; tecla nova ocupada não é tomada
	_salvar_v3({"inventory": KEY_I, "fabricacao": KEY_TAB, "morder": KEY_B})
	checa(_tecla("inventory") == KEY_I and _tecla("fabricacao") == KEY_B and _tecla("morder") == KEY_V,
		"arquivo v3 no padrão: passa pela v4 e pela v5 e termina em I, B e V")
	checa(_versao_salva() == Controles.VERSAO_TECLAS, "arquivo regravado na versão atual")
	_salvar_v3({"inventory": KEY_K, "fabricacao": KEY_TAB, "morder": KEY_B})
	checa(_tecla("inventory") == KEY_K and _tecla("fabricacao") == KEY_B, "inventário personalizado (K) fica; fabricação chega ao B")
	_salvar_v3({"inventory": KEY_I, "fabricacao": KEY_TAB, "morder": KEY_B, "jump": KEY_B})
	checa(_tecla("jump") == KEY_B and _tecla("inventory") == KEY_I and _tecla("fabricacao") == KEY_TAB and _tecla("morder") == KEY_V,
		"B já usado pelo jogador (pulo): inventário fica no I e fabricação no Tab, sem conflito")
	# migração v4 → v5: inventário e fabricação trocam de tecla; personalização fica
	_salvar_v3({"inventory": KEY_B, "fabricacao": KEY_I, "morder": KEY_V}, 4)
	checa(_tecla("inventory") == KEY_I and _tecla("fabricacao") == KEY_B and _versao_salva() == Controles.VERSAO_TECLAS,
		"arquivo v4 no padrão (B inventário, I fabricação): troca para I inventário e B fabricação")
	_salvar_v3({"inventory": KEY_B, "fabricacao": KEY_K, "morder": KEY_V}, 4)
	checa(_tecla("inventory") == KEY_I and _tecla("fabricacao") == KEY_K, "v4 com fabricação personalizada (K): fica; inventário vai para o I livre")
	_salvar_v3({"inventory": KEY_B, "fabricacao": KEY_K, "morder": KEY_V, "jump": KEY_I}, 4)
	checa(_tecla("inventory") == KEY_B and _tecla("jump") == KEY_I and _tecla("fabricacao") == KEY_K, "I ocupado pelo jogador (pulo): inventário continua no B, sem conflito")
	# versão 6: atalhos individuais do diário chegam sem tomar a tecla do jogador
	Controles.restaurar()
	checa(_tecla("diario") == KEY_J and _tecla("diario_personagem") == KEY_P and _tecla("diario_habilidades") == KEY_K
		and _tecla("diario_comunidades") == KEY_O and _tecla("diario_conhecimento") == KEY_L,
		"padrão v6: J Missões, P Personagem, K Habilidades, O Comunidades, L Conhecimento")
	var cfg6 := ConfigFile.new()
	cfg6.load(ARQ)
	for acao_nova in Controles.NOVAS_V6:
		cfg6.erase_section_key("controles", acao_nova)       # arquivo de antes da v6: as ações novas não existiam
	cfg6.set_value("controles", "jump", {"tecla": KEY_P})
	cfg6.set_value("meta", "versao_teclas", 5)
	cfg6.save(ARQ)
	Controles._carregado = false
	Controles.iniciar()
	checa(_tecla("jump") == KEY_P and Controles.evento("diario_personagem") == null and _tecla("diario_habilidades") == KEY_K
		and _tecla("diario_conhecimento") == KEY_L and _versao_salva() == Controles.VERSAO_TECLAS,
		"arquivo v5 com P no pulo: o pulo continua no P e \"Diário: Personagem\" fica sem tecla (não rouba); as outras chegam")
	Controles._carregado = false
	Controles.iniciar()
	checa(_tecla("jump") == KEY_P and Controles.evento("diario_personagem") == null, "reaberto: a escolha fica (sem tecla, sem voltar ao P)")
	Controles.restaurar()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ))


func _tecla(acao: String) -> int:
	var ev: InputEvent = Controles.evento(acao)
	return int((ev as InputEventKey).physical_keycode) if ev is InputEventKey else -1


func _mouse(acao: String) -> int:
	var ev: InputEvent = Controles.evento(acao)
	return int((ev as InputEventMouseButton).button_index) if ev is InputEventMouseButton else -1


## Tecla de uma ação que precisa do Ctrl (KEY_NONE se não tiver Ctrl).
func _ctrl(acao: String) -> int:
	var ev: InputEventKey = Controles.evento(acao) as InputEventKey
	return ev.physical_keycode if ev != null and ev.ctrl_pressed else KEY_NONE


## Grava um arquivo da versão 3 com estas teclas (o resto no padrão novo) e relê como se o jogo abrisse.
func _salvar_v3(teclas: Dictionary, versao: int = 3) -> void:
	Controles.restaurar()
	var cfg := ConfigFile.new()
	cfg.load(ARQ)
	for acao in teclas:
		cfg.set_value("controles", acao, {"tecla": teclas[acao]})
	cfg.set_value("meta", "versao_teclas", versao)
	cfg.save(ARQ)
	Controles._carregado = false
	Controles.iniciar()


func _versao_salva() -> int:
	var cfg := ConfigFile.new()
	cfg.load(ARQ)
	return int(cfg.get_value("meta", "versao_teclas", 0))
