extends "res://tests/util/teste_base.gd"
## M3D-02.5C1: menu principal (tela inicial), submenus Modo História e Multiplayer com as opções bloqueadas,
## configurações reais, créditos dos dados, acesso DEV à cena de testes, menu de pausa (ESC) que para o mundo de
## verdade, hierarquia do ESC, bloqueio das ações durante a pausa, confirmações de saída, volta ao menu sem
## vazamentos, resoluções e escalas. Tudo pelo fluxo real: teclas e cliques chegam pelo Input, não por chamada direta.

const MENU: String = "res://ui/telas/menu_principal/menu_principal.tscn"

var _ultimo_mouse: Vector2 = Vector2.ZERO
var _saiu: int = 0


func rodar() -> void:
	Controles.arquivo = "user://teste_menus.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Controles.arquivo))
	Dev.forcar = 1
	MenuPrincipal.tocar_sem_janela = true            # o áudio é mudo aqui, mas a trilha tem de tocar
	EscalaInterface.valor = 1.0
	root.size = Vector2i(1920, 1080)
	checa(str(ProjectSettings.get_setting("application/run/main_scene")) == MENU, "o jogo começa pelo menu principal")
	var menu: MenuPrincipal = await _abrir_menu()
	await _principal(menu)
	await _resolucoes_menu(menu)
	var base_nos: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var base_orfaos: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var cena: Node = await _entrar_pelo_dev(menu)
	await _pausa(cena)
	await _hierarquia(cena)
	await _bloqueio(cena)
	await _resolucoes_pausa(cena)
	menu = await _confirmacoes(cena)
	await frames(10)
	var nos1: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var orf1: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	checa(nos1 <= base_nos and orf1 <= base_orfaos,
		"menu → jogo → menu: nenhum nó sobrando (nós %d → %d, órfãos %d → %d)" % [base_nos, nos1, base_orfaos, orf1])
	# segunda volta: o mundo novo nasce limpo (relógio novo, um jogador só) e nada cresce
	cena = await _entrar_pelo_dev(menu)
	checa(Relogio.do_mundo != null and Relogio.do_mundo.dia == 1 and Jogadores.quantidade() == 1,
		"de volta à cena: relógio novo e um jogador só (nada da sessão anterior)")
	await _tecla(KEY_ESCAPE)
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	await _clicar(pausa.lista.botao("Voltar ao menu principal"))
	await _clicar(pausa.confirmacao.find_child("Confirmar", true, false))
	await frames(10)
	menu = current_scene as MenuPrincipal
	var nos2: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	checa(menu != null and absi(nos2 - nos1) <= 2 and int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) <= orf1,
		"segunda volta: mesma contagem de nós (%d → %d), sem órfãos novos" % [nos1, nos2])
	Dev.forcar = 0
	var sem_dev: MenuPrincipal = (load(MENU) as PackedScene).instantiate()
	root.add_child(sem_dev)
	await frames(2)
	checa(sem_dev.botao_dev == null and (sem_dev.telas["historia"] as MenuOpcoes).botao("Novo jogo · DEV") == null and (sem_dev.telas["historia"] as MenuOpcoes).botao("Novo jogo").disabled,
		"build de lançamento: sem o atalho DEV; Novo jogo continua bloqueado")
	var players: Array = [sem_dev.musica, menu.musica]
	for p in players:
		(p as AudioStreamPlayer).stop()                 # solta a reprodução antes de liberar
	await frames(5)
	sem_dev.queue_free()
	menu.queue_free()
	await frames(5)
	checa(players.all(func(p: Variant) -> bool: return not is_instance_valid(p)), "a música do menu sai junto com o menu")
	Dev.forcar = -1
	MenuPrincipal.tocar_sem_janela = false
	paused = false


func _abrir_menu() -> MenuPrincipal:
	var menu: MenuPrincipal = (load(MENU) as PackedScene).instantiate()
	root.add_child(menu)
	current_scene = menu
	await frames(4)
	return menu


func _principal(menu: MenuPrincipal) -> void:
	var textos: Array[String] = []
	for l in menu.find_children("*", "Label", true, false):
		textos.append((l as Label).text)
	checa("AFTERKIN" in textos and "NASCIDOS DA RUÍNA" in textos and "APENAS UMA RAÇA SOBREVIVERÁ" in textos,
		"identidade: AFTERKIN, Nascidos da Ruína e \"Apenas uma raça sobreviverá\"")
	await _vida(menu)
	var versao: Label = menu.find_child("Versao", true, false)
	checa(versao != null and versao.text.contains("desenvolvimento") and versao.text.contains("0.2.5"), "versão de desenvolvimento discreta: " + versao.text)
	var mf: ShaderMaterial = menu.fundo.material
	checa(mf.get_shader_parameter("cidade") != null and mf.get_shader_parameter("criaturas") == null,
		"fundo provisório: só a arte-chave da vila (sem criaturas coladas por cima)")
	var principal: MenuOpcoes = menu.telas["principal"]
	var nomes: Array[String] = []
	for b in principal.get_children():
		nomes.append((b as Button).text)
	checa(nomes == ["Modo História", "Multiplayer", "Configurações", "Créditos", "Sair"], "menu principal: %s" % str(nomes))
	var r: Rect2 = principal.get_global_rect()
	checa(r.position.x < 1920 * 0.3, "opções à esquerda")
	checa(menu.get_viewport().gui_get_focus_owner() == principal.botao("Modo História"), "teclado: começa focado em Modo História")
	# --- Modo História pelo mouse ---
	await _clicar(principal.botao("Modo História"))
	checa(menu.tela_atual() == "historia", "clique em Modo História abre o submenu")
	var hist: MenuOpcoes = menu.telas["historia"]
	var bloq: Array[String] = []
	for b in hist.get_children():
		if (b as Button).disabled:
			bloq.append((b as Button).text)
	checa(bloq == ["Continuar", "Novo jogo", "Carregar jogo", "Entrar com código"] and not hist.botao("Voltar").disabled,
		"Modo História: Continuar, Novo jogo, Carregar e Entrar com código seguem bloqueados; Voltar livre")
	var marcas: Array[String] = []
	for l in hist.find_children("Marca", "Label", true, false):
		marcas.append((l as Label).text)
	checa(marcas.count("INDISPONÍVEL") == 4 and marcas.count("DEV") == 1, "marcas: 4 INDISPONÍVEL e 1 DEV %s" % str(marcas))
	checa(menu.botao_dev != null and menu.botao_dev.get_parent() == hist and not menu.botao_dev.disabled,
		"DEV: \"Novo jogo · DEV\" livre dentro do Modo História")
	await _mover(hist.botao("Novo jogo"))
	checa(menu.nota.text.contains("02.5D"), "passar o mouse numa bloqueada mostra o motivo: " + menu.nota.text)
	await _clicar(hist.botao("Novo jogo"))
	await _clicar(hist.botao("Continuar"))
	checa(menu.tela_atual() == "historia" and current_scene == menu, "clicar numa opção bloqueada não faz nada")
	checa(not FileAccess.file_exists("user://saves") and not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://saves")),
		"nenhum save fictício criado")
	await _tecla(KEY_ESCAPE)
	checa(menu.tela_atual() == "principal", "ESC no submenu volta ao menu principal")
	await _tecla(KEY_ESCAPE)
	checa(menu.tela_atual() == "principal", "ESC no menu principal não faz nada")
	# --- Multiplayer pelo teclado ---
	principal.botao("Modo História").grab_focus()
	await _tecla(KEY_DOWN)
	checa(menu.get_viewport().gui_get_focus_owner() == principal.botao("Multiplayer"), "seta para baixo: foco em Multiplayer")
	await _tecla(KEY_ENTER)
	checa(menu.tela_atual() == "multiplayer", "Enter abre o Multiplayer")
	var multi: MenuOpcoes = menu.telas["multiplayer"]
	var mb: Array[String] = []
	for b in multi.get_children():
		mb.append("%s%s" % [(b as Button).text, "·" if (b as Button).disabled else ""])
	checa(mb == ["Continuar·", "Criar novo personagem·", "Selecionar servidor·", "Voltar"], "Multiplayer: só a estrutura, acesso bloqueado %s" % str(mb))
	checa(multi.find_children("*", "ItemList", true, false).is_empty() and menu.find_children("*Servidor*", "", true, false).is_empty(),
		"sem servidores nem personagens fictícios")
	await _clicar(multi.botao("Voltar"))
	checa(menu.tela_atual() == "principal", "Voltar do Multiplayer")
	# --- Configurações ---
	await _clicar(principal.botao("Configurações"))
	checa(menu.tela_atual() == "config" and menu.config.visible and menu.config.categoria == "jogo",
		"Configurações abre a tela completa (C2), na categoria Jogo")
	checa(not menu._coluna.visible and menu.config.get_index() == menu.get_child_count() - 1 and menu.config.janela.get_global_rect().size.x > 900.0,
		"a tela cobre o menu (coluna escondida, por cima de tudo, janela larga)")
	await _clicar(menu.config.botoes_categoria["controles"])
	checa((menu.config.paginas["controles"] as Control).visible, "Controles: as teclas ficam na própria tela")
	await _clicar(menu.config.lista_controles.botoes["jump"])
	await _tecla(KEY_ESCAPE)
	checa(menu.config.lista_controles.esperando == "" and menu.tela_atual() == "config" and Controles.nome("jump") == "Espaço",
		"ESC cancela a troca de tecla e fica nas Configurações")
	await _clicar(menu.config.botoes_categoria["graficos"])
	checa((menu.config.paginas["graficos"] as Control).visible and menu.config.perfil.selecionado >= 0, "Gráficos: perfis na própria tela")
	await _clicar(menu.config.botoes_categoria["jogo"])
	var b115: Button = menu.config.escala_interface.botoes[2]
	await _clicar(b115)
	await frames(2)
	checa(is_equal_approx(EscalaInterface.valor, 1.15) and is_equal_approx(menu.config.scale.x, 1.15), "escala da interface 115%: vale na tela na hora")
	await _clicar(menu.config.escala_interface.botoes[1])
	await frames(2)
	checa(is_equal_approx(EscalaInterface.valor, 1.0), "volta a 100%")
	await _tecla(KEY_ESCAPE)
	checa(menu.tela_atual() == "principal", "ESC volta das Configurações")
	# --- Créditos ---
	await _clicar(principal.botao("Créditos"))
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MenuPrincipal.CREDITOS))
	var linhas: int = 0
	for s in dados["secoes"]:
		linhas += 1 + (s["linhas"] as Array).size()
	var cred: Control = menu.telas["creditos"]
	checa(menu.tela_atual() == "creditos" and cred.find_children("*", "Label", true, false).size() == linhas,
		"créditos: só o que está em data/ui/creditos.json (%d linhas)" % linhas)
	await _tecla(KEY_ESCAPE)
	checa(menu.tela_atual() == "principal", "ESC volta dos créditos")
	# --- Sair (sem fechar o teste) ---
	menu.sair_do_jogo = func() -> void: _saiu += 1
	await _clicar(principal.botao("Sair"))
	checa(_saiu == 1, "Sair, no menu principal, fecha o jogo sem pergunta (não há partida)")


## Vida do menu: música em laço subindo de volume, shaders animados, brasas, parallax com o mouse.
func _vida(menu: MenuPrincipal) -> void:
	var pl: AudioStreamPlaylist = menu.musica.stream
	var w: AudioStream = pl.get_list_stream(0)
	checa(menu.musica.playing and pl.loop and pl.stream_count == 1 and w.get_length() > 40.0,
		"trilha do menu tocando em laço (%.0f s)" % w.get_length())
	var v0: float = menu.musica.volume_db
	await create_timer(0.5).timeout
	checa(menu.musica.volume_db > v0, "a música entra em fade (%.1f → %.1f dB)" % [v0, menu.musica.volume_db])
	checa(menu.brasas.emitting and menu.brasas.amount <= 60, "brasas leves saindo do fogo (%d partículas na CPU)" % menu.brasas.amount)
	var t0: float = menu.tempo
	await frames(5)
	var mf: ShaderMaterial = menu.fundo.material
	checa(menu.tempo > t0 and is_equal_approx(float(str(mf.get_shader_parameter("tempo"))), menu.tempo),
		"fundo vivo: o relógio do shader anda com o menu (%.2f → %.2f s)" % [t0, menu.tempo])
	var cam_ok: bool = true
	var zmin: float = 9.0
	var zmax: float = 0.0
	for k in 2000:                                 # 2000 amostras ao longo de ~5,5 h: movimento limitado, sem deriva
		var cam: Vector3 = MenuPrincipal.camera_em(k * 9.7)
		cam_ok = cam_ok and absf(cam.x) <= 0.0201 and absf(cam.y) <= 0.0061
		zmin = minf(zmin, cam.z)
		zmax = maxf(zmax, cam.z)
	checa(cam_ok and (1.0 - 1.0 / zmin) * 0.5 >= 0.0201 + 0.006 and zmax <= 1.10 and zmax - zmin > 0.025,
		"câmera lenta em laço estável: deriva ≤ 2%% e aproximação %.3f–%.3f (nunca mostra a borda da arte)" % [zmin, zmax])
	var nivel: Vector2 = _nivel_wav(w.resource_path)
	checa(nivel.x > -22.0 and nivel.y > -32.0,
		"a trilha tem sinal audível: RMS %.1f dBFS, acima de 400 Hz %.1f dBFS (alto-falante de notebook)" % [nivel.x, nivel.y])
	for tela in ["historia", "multiplayer", "config", "creditos"]:
		menu.mostrar(tela)
		await frames(1)
		menu.voltar()
	await frames(2)
	var tocadores: int = root.get_children().filter(func(n: Node) -> bool: return n is AudioStreamPlayer).size()
	checa(tocadores == 1, "navegar pelos submenus não duplica a música (%d player na raiz)" % tocadores)
	checa(menu.animar and (menu.fundo.material as ShaderMaterial).shader != null and menu.logo.material is ShaderMaterial,
		"neblina, fogo e brilho do logo animados por shader (uma passada só no fundo)")
	var px0: Vector2 = (menu.fundo.material as ShaderMaterial).get_shader_parameter("parallax")   # de onde parte (o mouse já andou antes)
	_evento_mouse(Vector2(1800, 200), null)
	await create_timer(0.6).timeout
	# O parallax persegue o alvo (posição do mouse) com suavização exponencial, partindo de onde estava (o mouse já
	# andou nos passos anteriores). A verificação é relativa: andou na direção do alvo, uma fração mínima, sem passar.
	var px: Vector2 = (menu.fundo.material as ShaderMaterial).get_shader_parameter("parallax")
	var tam_m: Vector2 = menu.get_viewport().get_visible_rect().size
	var alvo_px: Vector2 = ((menu.get_viewport().get_mouse_position() / tam_m - Vector2(0.5, 0.5)) * 2.0).clamp(Vector2(-1, -1), Vector2(1, 1))
	var ida: Vector2 = alvo_px - px0
	var andou: Vector2 = px - px0
	checa(alvo_px.x > 0.1 and alvo_px.y < -0.1 and andou.normalized().dot(ida.normalized()) > 0.98 and andou.length() > ida.length() * 0.3 		and andou.length() < ida.length(), "parallax leve segue o mouse, suave, sem passar do alvo (%s → %s, alvo %s)" % [str(px0), str(px), str(alvo_px)])
	_evento_mouse(Vector2(960, 540), null)
	menu.definir_animacao(false)
	await frames(2)
	checa(not menu.brasas.emitting, "desativar a animação também para as brasas")
	var t_parado: float = menu.tempo
	await frames(5)
	checa(is_equal_approx(menu.tempo, t_parado), "com a animação desligada o fundo vivo congela (relógio parado em %.1f s)" % t_parado)
	checa(not menu.animar and is_zero_approx(float(str((menu.fundo.material as ShaderMaterial).get_shader_parameter("animar")))), "a animação pode ser parada (capturas)")
	menu.definir_animacao(true)


## Nível do sinal da faixa, lido do WAV de origem (PCM 16 bits mono; o importado é comprimido): x = RMS geral,
## y = RMS acima de ~400 Hz (passa-alta de 2ª ordem), em dBFS.
func _nivel_wav(caminho: String) -> Vector2:
	var d: PackedByteArray = FileAccess.get_file_as_bytes(caminho)
	var taxa: float = float(d.decode_u32(24))
	var ini: int = 44
	var n: int = (d.size() - ini) / 2
	var rc: float = 1.0 / (TAU * 400.0)
	var al: float = rc / (rc + 1.0 / taxa)
	var s2: float = 0.0
	var h2: float = 0.0
	var x0: float = 0.0
	var y0: float = 0.0
	var y1: float = 0.0
	var z1: float = 0.0
	for i in n:
		var x: float = d.decode_s16(ini + i * 2) / 32768.0
		var y: float = al * (y1 + x - x0)
		var z: float = al * (z1 + y - y0)
		x0 = x
		y0 = y
		y1 = y
		z1 = z
		s2 += x * x
		h2 += z * z
	return Vector2(linear_to_db(sqrt(s2 / n)), linear_to_db(sqrt(h2 / n)))


func _entrar_pelo_dev(menu: MenuPrincipal) -> Node:
	await _clicar((menu.telas["principal"] as MenuOpcoes).botao("Modo História"))
	checa(menu.botao_dev != null and menu.botao_dev.is_visible_in_tree(), "Modo História → \"Novo jogo · DEV\" visível no build de depuração")
	await _mover(menu.botao_dev)
	checa(menu.nota.text.contains("sem criação de personagem nem salvamento"), "a nota deixa claro que é atalho DEV, sem save nem criação")
	var vol: float = menu.musica.volume_db
	var tocador: AudioStreamPlayer = menu.musica
	await _clicar(menu.botao_dev)
	await create_timer(0.2).timeout
	checa(is_instance_valid(tocador) and tocador.volume_db < vol - 1.0, "a música sai em fade ao entrar no jogo (%.1f → %.1f dB)" % [vol, tocador.volume_db if is_instance_valid(tocador) else 0.0])
	for k in 120:                                   # a música some em 0,4 s antes de trocar a cena
		if current_scene != menu:
			break
		await frames(1)
	await frames(6)
	await fisica(20)
	var cena: Node = current_scene
	checa(cena != null and cena.scene_file_path == MenuPrincipal.CENA_TESTE and not is_instance_valid(menu),
		"DEV: abre a cena de testes e libera o menu")
	await frames(3)
	checa(not is_instance_valid(tocador), "a música do menu é liberada ao entrar no jogo")
	return cena


func _foto(cena: Node) -> Dictionary:
	var j: Jogador = cena.get_node("Jogador")
	var d: PersonagemDados = Jogadores.dados_de(j)
	var f: FogueiraDados = (cena.get_node("Sobrevivencia/FogueiraComunidade") as Node).get("dados")
	return {"min": Relogio.do_mundo.total_minutos(), "pos": j.global_position, "vel": j.velocity, "fome": d.fome, "sede": d.sede,
		"folego": d.stamina, "descanso": d.descanso, "incub": d.incubacao_h, "doenca": float(Condicoes.primeira(d).get("horas", -1.0)),
		"sangue": d.sangue_t, "sequela": d.sequela_h, "comb": f.combustivel_h, "calor": d.calor_atual, "temp": d.temperatura_ambiente}


func _pausa(cena: Node) -> void:
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	var nomes: Array[String] = []
	for n in cena.get_children():
		nomes.append(n.name)
	checa(nomes.find("MenuPausa") < nomes.find("TelaInventario") and nomes.find("MenuPausa") < nomes.find("InteracaoTeste"),
		"o menu de pausa recebe o ESC depois do inventário e do menu do E")
	var j: Jogador = cena.get_node("Jogador")
	var d: PersonagemDados = Jogadores.dados_de(j)
	Relogio.do_mundo.escala = 60.0                     # o tempo voa: qualquer passo aparece
	d.fome = 80.0
	d.sede = 70.0
	d.stamina = 40.0
	d.descanso = 60.0
	d.incubacao_h = 5.0
	d.condicoes.assign([{"tipo": "Disenteria", "horas": 10.0, "total": 10.0, "estagio": 1, "origem": "teste"}])
	d.sangue_t = 3.0
	d.sequela_h = 2.0
	var f: FogueiraDados = (cena.get_node("Sobrevivencia/FogueiraComunidade") as Node).get("dados")
	f.infinita = false
	f.acesa = true
	f.combustivel_h = 3.0
	j.global_position += Vector3(0, 3, 0)               # no ar: a gravidade tem de parar também
	await fisica(2)
	Input.action_press("move_up")                       # segurando "andar" durante a pausa
	await _tecla(KEY_ESCAPE)
	checa(pausa.aberto and paused, "ESC no jogo livre abre o menu de pausa e pausa o mundo")
	var antes: Dictionary = _foto(cena)
	await frames(30)
	await fisica(30)
	OS.delay_msec(300)
	await frames(5)
	var depois: Dictionary = _foto(cena)
	var mudou: Array[String] = []
	for k in antes:
		if antes[k] != depois[k]:
			mudou.append(k)
	checa(mudou.is_empty(), "pausado: relógio, posição, gravidade, fome, sede, fôlego, descanso, doença, incubação, efeitos, fogueira e calor parados %s" % str(mudou))
	checa(pausa.raiz.visible and pausa.get_viewport().gui_get_focus_owner() == pausa.lista.botao("Continuar"),
		"a interface da pausa funciona (foco em Continuar)")
	Input.action_release("move_up")
	await _clicar(pausa.lista.botao("Continuar"))
	checa(not pausa.aberto and not paused, "Continuar volta ao jogo")
	await fisica(1)
	await frames(1)
	var ret: Dictionary = _foto(cena)
	var passo_max: float = Relogio.do_mundo.minutos_por_segundo * 60.0 * 0.1   # ≤ 0,1 s de jogo
	checa(float(ret["min"]) - float(antes["min"]) <= passo_max and float(ret["min"]) >= float(antes["min"]),
		"retomada sem salto: o relógio andou %.2f min (máx. %.2f)" % [float(ret["min"]) - float(antes["min"]), passo_max])
	var horas: float = (float(ret["min"]) - float(antes["min"])) / 60.0      # só o que o relógio andou depois de continuar
	var gasto_fome: float = float(antes["fome"]) - float(ret["fome"])
	var gasto_comb: float = float(antes["comb"]) - float(ret["comb"])
	checa(gasto_fome <= d.fome_por_hora * horas * 2.0 + 0.001 and gasto_comb <= horas * 1.5 + 0.0001,
		"retomada sem consumo acumulado: fome −%.3f e combustível −%.4f h para %.3f h de jogo" % [gasto_fome, gasto_comb, horas])
	await fisica(10)
	checa(Relogio.do_mundo.total_minutos() > float(ret["min"]) and j.global_position.y < float(antes["pos"].y),
		"depois da pausa o mundo anda de novo (relógio e gravidade)")
	Relogio.do_mundo.escala = 1.0
	d.condicoes.clear()
	d.incubacao_h = -1.0
	await fisica(40)


func _hierarquia(cena: Node) -> void:
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	var tela: TelaInventario = cena.get_node("TelaInventario")
	await _tecla(KEY_I)
	checa(tela.visible and tela.aba == 0, "I abre o inventário")
	await _tecla(KEY_ESCAPE)
	checa(not tela.visible and not pausa.aberto, "com o inventário aberto, ESC só fecha o inventário")
	await _tecla(KEY_B)
	checa(tela.visible and tela.aba == 1, "B abre a fabricação")
	await _tecla(KEY_ESCAPE)
	checa(not tela.visible and not pausa.aberto, "com a fabricação aberta, ESC só fecha a fabricação")
	var d: PersonagemDados = Jogadores.dados_de(cena.get_node("Jogador"))
	d.inventario.adicionar_parcial("pedra", 2)
	await _tecla(KEY_I)
	var i: int = -1
	for k in d.inventario.tamanho:
		if d.inventario.slots[k] != null:
			i = k
			break
	tela.menu({"tipo": "inv", "dono": "mochila", "i": i}, Vector2(600, 400))
	await frames(2)
	checa(tela._menu.visible, "menu de contexto do item aberto")
	await _tecla(KEY_ESCAPE)
	checa(not tela._menu.visible and not pausa.aberto, "ESC fecha primeiro o menu de contexto")
	if tela.visible:
		await _tecla(KEY_ESCAPE)
	checa(not tela.visible and not pausa.aberto, "…depois o inventário, e ainda sem pausa")
	var it: Node = cena.get_node("InteracaoTeste")
	it.call("abrir_menu", [{"texto": "Teste", "acao": func() -> void: pass}])
	await frames(1)
	await _tecla(KEY_ESCAPE)
	checa(not (it.get("_menu") as Control).visible and not pausa.aberto, "menu do E aberto: ESC fecha o menu, não abre a pausa")
	await _tecla(KEY_ESCAPE)
	checa(pausa.aberto, "jogo livre: ESC abre a pausa")
	await _clicar(pausa.lista.botao("Configurações"))
	checa(pausa.config.visible and not pausa.raiz.visible, "Configurações dentro da pausa (no lugar do painel)")
	await _clicar(pausa.config.botoes_categoria["controles"])
	await _clicar(pausa.config.lista_controles.botoes["crouch"])
	checa(pausa.config.lista_controles.esperando == "crouch" and paused, "Controles: esperando a tecla, jogo ainda pausado")
	await _tecla(KEY_ESCAPE)
	checa(pausa.config.lista_controles.esperando == "" and pausa.config.visible and paused, "ESC cancela a troca e continua nas Configurações (pausado)")
	await _tecla(KEY_ESCAPE)
	checa(pausa.lista.visible and pausa.aberto, "ESC nas Configurações volta à lista da pausa")
	await _tecla(KEY_ESCAPE)
	checa(not pausa.aberto and not paused, "ESC na pausa volta ao jogo")
	var bloq: Array[String] = []
	await _tecla(KEY_ESCAPE)
	for b in pausa.lista.get_children():
		if (b as Button).disabled:
			bloq.append((b as Button).text)
	checa(bloq == ["Salvar jogo", "Carregar jogo", "Convidar amigos"], "pausa: Salvar, Carregar e Convidar bloqueados %s" % str(bloq))
	await _tecla(KEY_ESCAPE)


func _bloqueio(cena: Node) -> void:
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	var tela: TelaInventario = cena.get_node("TelaInventario")
	var j: Jogador = cena.get_node("Jogador")
	await fisica(30)
	await _tecla(KEY_ESCAPE)
	var pos: Vector3 = j.global_position
	var vel: Vector3 = j.velocity
	var postura: int = j.postura
	# Espaço num botão focado da pausa é "aceitar" (padrão de interface); aqui o que se testa é o jogo parado, então
	# sem foco. (Antes o Tab da fabricação tirava o foco de Continuar por acaso; o Tab agora está livre.)
	get_root().gui_release_focus()
	for k in [KEY_I, KEY_B, KEY_E, KEY_SPACE, KEY_1, KEY_Z, KEY_W]:
		await _tecla(k)
	await _clique_em(Vector2(1500, 500))              # "atacar" com o botão esquerdo no meio do mundo
	await fisica(5)
	checa(not tela.visible and not Interacoes.menu_aberto and j.global_position == pos and j.velocity == vel and j.postura == postura and pausa.aberto,
		"pausado: I, B, E, pulo, atalho, deitar, andar e clique não fazem nada")
	await _tecla(KEY_ESCAPE)
	await _tecla(KEY_I)
	checa(tela.visible, "depois da pausa, I volta a abrir o inventário")
	await _tecla(KEY_I)


func _confirmacoes(cena: Node) -> MenuPrincipal:
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	pausa.sair_do_jogo = func() -> void: _saiu += 10
	await _tecla(KEY_ESCAPE)
	await _clicar(pausa.lista.botao("Voltar ao menu principal"))
	var conf: Confirmacao = pausa.confirmacao
	var textos: String = ""
	for l in conf.find_children("*", "Label", true, false):
		textos += (l as Label).text + " "
	checa(conf.visible and textos.contains("será perdido") and not textos.to_lower().contains("salvo com sucesso"),
		"voltar ao menu pede confirmação e avisa que a sessão de teste será perdida (sem falso \"salvo\")")
	checa(pausa.get_viewport().gui_get_focus_owner() == conf.find_child("Cancelar", true, false), "Cancelar começa focado")
	await _tecla(KEY_ESCAPE)
	checa(not conf.visible and pausa.aberto and paused and current_scene == cena, "ESC cancela a confirmação e fica na pausa")
	await _clicar(pausa.lista.botao("Sair do jogo"))
	checa(conf.visible, "sair do jogo pede confirmação")
	await _clicar(conf.find_child("Cancelar", true, false))
	checa(not conf.visible and _saiu == 1, "Cancelar não sai")
	await _clicar(pausa.lista.botao("Sair do jogo"))
	await _clicar(conf.find_child("Confirmar", true, false))
	checa(_saiu == 11, "confirmar sai do jogo")
	await _clicar(pausa.lista.botao("Voltar ao menu principal"))
	await _clicar(conf.find_child("Confirmar", true, false))
	await frames(6)
	var menu: MenuPrincipal = current_scene as MenuPrincipal
	checa(menu != null and not paused and not is_instance_valid(cena) and menu.tela_atual() == "principal",
		"confirmar volta ao menu principal, despausado, e libera a cena")
	checa(Relogio.do_mundo == null and Jogadores.quantidade() == 0, "o mundo saiu inteiro (relógio e jogador desregistrados)")
	return menu


func _resolucoes_menu(menu: MenuPrincipal) -> void:
	for res in [Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(2560, 1440)]:
		root.size = res
		var falhas: Array[String] = []
		for e in EscalaInterface.OPCOES:
			EscalaInterface.valor = e
			for t in ["principal", "historia", "config", "creditos"]:
				menu.mostrar(t)
				await frames(3)
				var erro: String = _fora(menu.config.janela, null, null, null) if t == "config" else \
					_fora(menu.telas[t] as Control, menu.nota, menu.find_child("Versao", true, false), null)
				if erro != "":
					falhas.append("%d%% %s: %s" % [roundi(e * 100.0), t, erro])
				menu.voltar()
		checa(falhas.is_empty(), "menu %dx%d, escalas 80–150%%: tudo dentro da margem, sem sobrepor a versão %s" % [res.x, res.y, str(falhas)])
	EscalaInterface.valor = 1.0
	root.size = Vector2i(1920, 1080)
	await frames(3)


func _resolucoes_pausa(cena: Node) -> void:
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	await _tecla(KEY_ESCAPE)
	for res in [Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(2560, 1440)]:
		root.size = res
		var falhas: Array[String] = []
		for e in EscalaInterface.OPCOES:
			EscalaInterface.valor = e
			await frames(3)
			var erro: String = _fora(pausa.lista, pausa.nota, null, null)
			var painel: Rect2 = (pausa.raiz.find_child("Painel", false, false) as Control).get_global_rect()
			if not _tela(pausa.raiz).grow(0.5).encloses(painel):
				erro += " painel fora da tela"
			if erro != "":
				falhas.append("%d%%: %s" % [roundi(e * 100.0), erro])
		checa(falhas.is_empty(), "pausa %dx%d, escalas 80–150%%: painel e opções dentro da tela %s" % [res.x, res.y, str(falhas)])
	EscalaInterface.valor = 1.0
	root.size = Vector2i(1920, 1080)
	await frames(3)
	await _tecla(KEY_ESCAPE)


func _tela(c: Control) -> Rect2:
	return c.get_viewport().get_visible_rect()


## Confere que 'bloco' e a nota estão dentro da tela com margem e não encostam na versão nem no botão DEV.
func _fora(bloco: Control, nota: Control, versao: Control, dev: Control) -> String:
	var tela: Rect2 = _tela(bloco)
	var m: float = 16.0
	var area: Rect2 = tela.grow(-m)
	var r: Rect2 = _real(bloco)
	var erro: String = ""
	if not area.encloses(r):
		erro += "bloco %s fora de %s; " % [r, area]
	if nota != null and not area.encloses(_real(nota)):
		erro += "nota fora; "
	for outro in [versao, dev]:
		if outro != null and (outro as Control).is_visible_in_tree() and r.intersects(_real(outro)):
			erro += "%s sobreposto; " % (outro as Control).name
	return erro


func _real(c: Control) -> Rect2:
	var t: Transform2D = c.get_global_transform_with_canvas()
	return Rect2(t.origin, c.size * t.get_scale())


# --- entrada real ---

func _tecla(k: int) -> void:
	for p in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = p
		Input.parse_input_event(ev)
		await frames(2)


func _centro(c: Control) -> Vector2:
	return c.get_global_transform_with_canvas() * (c.size * 0.5)


func _evento_mouse(pos: Vector2, pressionado: Variant) -> void:
	var ev: InputEvent
	if pressionado == null:
		var mm := InputEventMouseMotion.new()
		mm.relative = pos - _ultimo_mouse
		ev = mm
	else:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		mb.pressed = bool(pressionado)
		mb.button_mask = MOUSE_BUTTON_MASK_LEFT if bool(pressionado) else 0
		ev = mb
	(ev as InputEventMouse).position = pos
	(ev as InputEventMouse).global_position = pos
	_ultimo_mouse = pos
	Input.parse_input_event(ev)


func _mover(c: Control) -> void:
	_evento_mouse(_centro(c), null)
	await frames(2)


func _clique_em(p: Vector2) -> void:
	_evento_mouse(p, null)
	await frames(1)
	_evento_mouse(p, true)
	await frames(1)
	_evento_mouse(p, false)
	await frames(2)


func _clicar(c: Control) -> void:
	await _clique_em(_centro(c))
