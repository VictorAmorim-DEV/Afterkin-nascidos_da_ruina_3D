extends "res://tests/util/teste_base.gd"
## M3D-02.5C2: tela de configurações (uma só para o menu principal, a pausa e a engrenagem da HUD). Categorias,
## preferências do JOGO, animações do menu, exibição com confirmação e retorno seguro, limite de FPS, perfis gráficos,
## volumes (geral e música, 0% silencia), remapeamento com conflito, restauração com confirmação, hierarquia do ESC,
## nada vazando para o personagem, o Ctrl das combinações DEV, persistência (fechar e reabrir), valores inválidos,
## resoluções e escalas. Cliques e teclas chegam pelo Input sempre que a interação é de mouse ou teclado.

const MENU: String = "res://ui/telas/menu_principal/menu_principal.tscn"
const CENA: String = "res://mundo3d/lugares/teste_cinza/teste_cinza.tscn"
const ARQ: String = "user://teste_configuracoes.cfg"

var _ultimo_mouse: Vector2 = Vector2.ZERO


func rodar() -> void:
	Controles.arquivo = ARQ
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ))
	_zerar_estaticos()
	Controles.iniciar()
	Controles.restaurar()
	Dev.forcar = 1
	MenuPrincipal.tocar_sem_janela = true
	root.size = Vector2i(1920, 1080)
	var menu: MenuPrincipal = (load(MENU) as PackedScene).instantiate()
	root.add_child(menu)
	current_scene = menu
	await frames(4)
	var cfg: PainelConfiguracoes = await _abrir_pelo_menu(menu)
	await _navegacao(cfg)
	_botao_fechar(cfg)
	await _jogo(cfg, menu)
	await _audio(cfg, menu)
	await _graficos(cfg)
	await _exibicao(cfg, menu)
	await _controles(cfg)
	await _restaurar(cfg)
	await _resolucoes(cfg)
	await _tecla(KEY_ESCAPE)
	checa(menu.tela_atual() == "principal" and not cfg.visible, "ESC fecha as configurações e volta ao menu principal")
	menu.musica.stop()
	menu.queue_free()
	await frames(4)
	await _na_partida()
	await _reabrir()
	_invalidos()
	Controles.restaurar()
	Engine.max_fps = 0
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ))
	Dev.forcar = -1
	MenuPrincipal.tocar_sem_janela = false
	paused = false


func _zerar_estaticos() -> void:
	EscalaInterface._lido = false
	EscalaInterface.valor = 1.0
	PreferenciasJogo._lido = false
	PreferenciasJogo.barra_ao_iniciar = true
	PreferenciasJogo.minimapa_norte_fixo = true
	PreferenciasJogo.animacoes_menu = true
	AudioJogo.volumes = {}
	Exibicao.modo = "janela"
	Exibicao.resolucao = Exibicao.PADRAO_RESOLUCAO
	Exibicao.fps_max = 0
	Exibicao.salvo = false
	Exibicao._anterior = {}
	Graficos.atual = {}


func _abrir_pelo_menu(menu: MenuPrincipal) -> PainelConfiguracoes:
	await _clicar((menu.telas["principal"] as MenuOpcoes).botao("Configurações"))
	var cfg: PainelConfiguracoes = menu.config
	checa(cfg.visible and menu.tela_atual() == "config" and cfg.subtitulo.text == "Menu principal" and not cfg.secao_partida.visible,
		"menu principal abre a tela de configurações (sem a seção da partida)")
	return cfg


## Categorias à esquerda; mouse e teclado trocam a página da direita.
func _navegacao(cfg: PainelConfiguracoes) -> void:
	var nomes: Array[String] = []
	for c in PainelConfiguracoes.CATEGORIAS:
		nomes.append(str(c[0]))
	checa(nomes == ["jogo", "graficos", "audio", "controles"], "quatro categorias: Jogo, Gráficos, Áudio e Controles")
	var ok: bool = true
	for id in nomes:
		await _clicar(cfg.botoes_categoria[id])
		for outro in nomes:
			ok = ok and (cfg.paginas[outro] as Control).visible == (outro == id)
		ok = ok and (cfg.botoes_categoria[id] as Button).button_pressed and cfg.categoria == id
	checa(ok, "clique em cada categoria mostra só a página dela, com o botão marcado")
	var c_esq: Rect2 = (cfg.botoes_categoria["jogo"] as Control).get_global_rect()
	var c_dir: Rect2 = cfg.rolagem.get_global_rect()
	checa(c_esq.end.x <= c_dir.position.x, "categorias à esquerda, conteúdo à direita")
	await _clicar(cfg.botoes_categoria["jogo"])
	await _tecla(KEY_DOWN)
	var foco: Control = cfg.get_viewport().gui_get_focus_owner()
	await _tecla(KEY_ENTER)
	checa(foco == cfg.botoes_categoria["graficos"] and cfg.categoria == "graficos", "teclado: seta para baixo e Enter trocam de categoria")
	await _clicar(cfg.botoes_categoria["jogo"])


func _jogo(cfg: PainelConfiguracoes, menu: MenuPrincipal) -> void:
	checa(cfg.escala_interface.botoes.size() == 5 and cfg.escala_interface.selecionado == 1, "escala: 80, 100, 115, 130 e 150% (100% marcado)")
	checa(cfg.orientacao_minimapa.selecionado == 0 and cfg.barra_ao_iniciar.selecionado == 0 and cfg.animacoes_menu.selecionado == 0,
		"padrões: Norte fixo, barra ao iniciar e animações ativadas")
	await _clicar(cfg.orientacao_minimapa.botoes[1])
	await _clicar(cfg.barra_ao_iniciar.botoes[1])
	var arq := ConfigFile.new()
	arq.load(ARQ)
	checa(not PreferenciasJogo.minimapa_norte_fixo and not PreferenciasJogo.barra_ao_iniciar
		and arq.get_value("jogo", "minimapa_norte_fixo", true) == false and arq.get_value("jogo", "barra_rapida_ao_iniciar", true) == false,
		"orientação e barra ao iniciar: valem e ficam salvas na hora")
	await _clicar(cfg.barra_ao_iniciar.botoes[0])
	# animações do menu
	var tempo0: float = menu.tempo
	await _clicar(cfg.animacoes_menu.botoes[1])
	await frames(5)
	var mat: ShaderMaterial = menu.fundo.material as ShaderMaterial
	checa(not menu.animar and not menu.brasas.emitting and float(mat.get_shader_parameter("animar")) == 0.0 and not PreferenciasJogo.animacoes_menu,
		"animações desativadas: fundo parado, brasas desligadas e brilho do logo parado")
	var t1: float = menu.tempo
	await frames(10)
	checa(is_equal_approx(menu.tempo, t1) and menu.musica.playing and menu.config.visible, "desativadas: o relógio do fundo não anda; a música e o menu continuam")
	await _clicar(cfg.animacoes_menu.botoes[0])
	await frames(5)
	checa(menu.animar and menu.brasas.emitting and menu.tempo > tempo0, "ativadas de novo: tudo volta a se mover")
	var menu2: MenuPrincipal = (load(MENU) as PackedScene).instantiate()
	PreferenciasJogo.definir_animacoes_menu(false)
	root.add_child(menu2)
	await frames(3)
	checa(not menu2.animar and not menu2.brasas.emitting, "um menu aberto depois já nasce com as animações desativadas (preferência salva)")
	menu2.musica.stop()
	menu2.queue_free()
	PreferenciasJogo.definir_animacoes_menu(true)
	await frames(3)


func _audio(cfg: PainelConfiguracoes, menu: MenuPrincipal) -> void:
	await _clicar(cfg.botoes_categoria["audio"])
	checa(cfg.volumes.keys() == ["geral", "musica"], "áudio: só Volume geral e Música (as outras categorias não têm som ainda)")
	checa(menu.musica.bus == "Musica" and AudioServer.get_bus_index("Musica") > 0, "a trilha do menu toca no barramento Música")
	var sl: HSlider = cfg.volumes["musica"]
	var r: Rect2 = sl.get_global_rect()
	await _clique_em(Vector2(r.position.x + 1.0, r.get_center().y))
	var bus: int = AudioServer.get_bus_index("Musica")
	checa(sl.value == 0.0 and AudioServer.is_bus_mute(bus) and (cfg._rotulos_volume["musica"] as Label).text == "Mudo",
		"clique no começo do controle: música 0%%, barramento mudo (%s)" % str(sl.value))
	await _clique_em(Vector2(r.get_center().x, r.get_center().y))
	var v: float = AudioJogo.volume("musica")
	checa(not AudioServer.is_bus_mute(bus) and v > 0.4 and v < 0.6 and perto(AudioServer.get_bus_volume_db(bus), linear_to_db(v), 0.01),
		"clique no meio: ~50%%, o barramento muda na hora (%.0f%%, %.1f dB)" % [v * 100.0, AudioServer.get_bus_volume_db(bus)])
	sl.grab_focus()
	var antes: float = sl.value
	await _tecla(KEY_RIGHT)
	checa(sl.value == antes + 1.0, "teclado: seta para a direita sobe 1%")
	(cfg.volumes["geral"] as HSlider).value = 0.0
	checa(AudioServer.is_bus_mute(0), "volume geral 0%: Master mudo (silencia tudo)")
	(cfg.volumes["geral"] as HSlider).value = 70.0
	checa(not AudioServer.is_bus_mute(0) and perto(AudioServer.get_bus_volume_db(0), linear_to_db(0.7), 0.01), "volume geral de volta a 70%")
	var arq := ConfigFile.new()
	arq.load(ARQ)
	checa(perto(float(arq.get_value("audio", "musica", -1.0)), AudioJogo.volume("musica"), 0.001) and perto(float(arq.get_value("audio", "geral", -1.0)), 0.7, 0.001),
		"volumes salvos no arquivo")
	(cfg.volumes["musica"] as HSlider).value = 40.0


func _graficos(cfg: PainelConfiguracoes) -> void:
	await _clicar(cfg.botoes_categoria["graficos"])
	checa(Graficos.perfis() == ["baixo", "medio", "alto"] and cfg.perfil.botoes.size() == 3, "perfis existentes: Baixo, Médio e Alto (sem inventar Ultra)")
	await _clicar(cfg.perfil.botoes[2])
	var arq := ConfigFile.new()
	arq.load(ARQ)
	checa(Graficos.perfil_atual == "alto" and str(arq.get_value("graficos", "perfil", "")) == "alto" and cfg.perfil.selecionado == 2,
		"perfil Alto: aplicado e salvo")
	var o: OptionButton = cfg.seletores["sombras"]
	o.select(1)
	o.item_selected.emit(1)
	checa(Graficos.perfil_atual == "" and cfg.perfil_nome.text == "Personalizado" and cfg.perfil.selecionado == -1, "mudar uma opção: vira Personalizado")
	await _clicar(cfg.vsync.botoes[1])
	checa(Graficos.atual["vsync"] == false, "V-Sync desligado pela tela")
	await _clicar(cfg.perfil.botoes[1])
	checa(Graficos.perfil_atual == "medio" and Graficos.atual["vsync"] == true and cfg.vsync.selecionado == 0, "perfil Médio de volta (V-Sync do perfil)")
	cfg.limite_fps.select(3)
	cfg.limite_fps.item_selected.emit(3)
	arq.load(ARQ)
	checa(Engine.max_fps == 60 and int(arq.get_value("video", "fps_max", 0)) == 60, "limite de FPS 60: vale na hora e fica salvo")
	cfg.limite_fps.select(0)
	cfg.limite_fps.item_selected.emit(0)
	checa(Engine.max_fps == 0, "sem limite de FPS")


## Modo e resolução: experimentar → confirmar ou voltar sozinho; saída com escolha não aplicada pergunta.
func _exibicao(cfg: PainelConfiguracoes, menu: MenuPrincipal) -> void:
	checa(cfg.aplicar_exibicao.disabled and not cfg.resolucao.disabled, "nada escolhido: Aplicar desligado; resolução liberada no modo Janela")
	await _clicar(cfg.modo_exibicao.botoes[1])
	checa(not cfg.aplicar_exibicao.disabled and cfg.resolucao.disabled and Exibicao.modo == "janela", "Janela sem bordas escolhida: ainda não aplicada, resolução travada")
	await _clicar(cfg.aplicar_exibicao)
	checa(cfg.confirmacao.visible and Exibicao.modo == "sem_bordas" and Exibicao.aguardando_confirmacao(), "Aplicar: experimenta e pergunta se mantém")
	await _tecla(KEY_ESCAPE)
	checa(not cfg.confirmacao.visible and Exibicao.modo == "janela" and cfg.modo_exibicao.selecionado == 0 and cfg.visible,
		"ESC na pergunta: volta ao modo anterior e continua nas configurações")
	await _clicar(cfg.modo_exibicao.botoes[1])
	await _clicar(cfg.aplicar_exibicao)
	await _clicar(cfg.confirmacao.find_child("Confirmar", true, false))
	var arq := ConfigFile.new()
	arq.load(ARQ)
	checa(Exibicao.modo == "sem_bordas" and str(arq.get_value("video", "modo", "")) == "sem_bordas" and not Exibicao.aguardando_confirmacao(),
		"Manter: o modo fica e é salvo")
	await _clicar(cfg.modo_exibicao.botoes[0])
	cfg.resolucao.select(0)
	cfg.resolucao.item_selected.emit(0)
	await _clicar(cfg.aplicar_exibicao)
	var texto: String = (cfg.confirmacao.get("_texto") as Label).text
	cfg._contagem = 0.0
	await frames(4)
	checa(texto.contains("15 s") and not cfg.confirmacao.visible and Exibicao.modo == "sem_bordas", "sem resposta em 15 s: volta sozinho ao anterior")
	await _clicar(cfg.modo_exibicao.botoes[2])
	await _tecla(KEY_ESCAPE)
	checa(cfg.confirmacao.visible and menu.tela_atual() == "config", "ESC com exibição escolhida e não aplicada: pergunta antes de sair")
	await _tecla(KEY_ESCAPE)
	checa(not cfg.confirmacao.visible and cfg.visible and cfg.modo_exibicao.selecionado == 2, "ESC na pergunta: fica, com a escolha")
	await _clicar(cfg.voltar_btn)
	await _clicar(cfg.confirmacao.find_child("Confirmar", true, false))
	checa(menu.tela_atual() == "principal" and Exibicao.modo == "sem_bordas", "Descartar: sai sem aplicar")
	await _clicar((menu.telas["principal"] as MenuOpcoes).botao("Configurações"))
	checa(cfg.modo_exibicao.selecionado == 1 and cfg.aplicar_exibicao.disabled, "ao voltar, a tela mostra o modo em uso")
	Exibicao.experimentar("janela", Exibicao.PADRAO_RESOLUCAO)
	Exibicao.confirmar()
	cfg.abrir("graficos")


func _controles(cfg: PainelConfiguracoes) -> void:
	await _clicar(cfg.botoes_categoria["controles"])
	var lc: ListaControles = cfg.lista_controles
	var esperado: Dictionary = {"move_up": KEY_W, "move_down": KEY_S, "move_left": KEY_A, "move_right": KEY_D, "run": KEY_SHIFT,
		"crouch": KEY_CTRL, "prone": KEY_Z, "jump": KEY_SPACE, "camera_girar_esq": KEY_COMMA, "camera_girar_dir": KEY_PERIOD,
		"interact": KEY_E, "inventory": KEY_I, "fabricacao": KEY_B, "minimapa": KEY_M, "diario": KEY_J, "menu": KEY_ESCAPE,
		"morder": KEY_V, "atalho_1": KEY_1, "atalho_8": KEY_8, "habilidade_1": KEY_F1, "habilidade_4": KEY_F4,
		"diario_personagem": KEY_P, "diario_habilidades": KEY_K, "diario_comunidades": KEY_O, "diario_conhecimento": KEY_L}
	var errados: Array[String] = []
	for a in esperado:
		var ev: InputEvent = Controles.evento(a)
		if not (ev is InputEventKey) or (ev as InputEventKey).physical_keycode != esperado[a]:
			errados.append(a)
	checa(errados.is_empty() and lc.botoes.size() >= 40, "teclas aprovadas conferidas (I inventário, B fabricação, V provisório...) %s" % str(errados))
	var marca_mm: bool = lc.find_child("Linha_minimapa", true, false).find_child("Marca", true, false) != null
	var marca_inv: bool = lc.find_child("Linha_inventory", true, false).find_child("Marca", true, false) != null
	checa(marca_mm and not marca_inv and lc.find_child("Linha_habilidade_1", true, false).find_child("Marca", true, false) != null,
		"ações futuras marcadas como \"em breve\" (mapa, habilidades); as que funcionam, não")
	checa((lc.botoes["menu"] as Button).disabled and lc.find_child("Grupo_Desenvolvimento (DEV)", true, false) != null,
		"ESC do menu fixo; atalhos DEV só aparecem no build de desenvolvimento")
	# H: tecla livre (o K virou o atalho de Habilidades do diário na versão 6 das teclas)
	await _clicar(lc.botoes["jump"])
	await _tecla(KEY_H)
	checa(Controles.nome("jump") == "H" and lc.esperando == "" and (lc.botoes["jump"] as Button).text == "H", "remapear: Pular vai para H pelo teclado real")
	await _clicar(lc.botoes["prone"])
	await _tecla(KEY_H)
	var txt: String = (cfg.confirmacao.get("_texto") as Label).text
	checa(cfg.confirmacao.visible and txt.contains("\"H\"") and txt.contains("Pular") and Controles.nome("prone") == "Z" and Controles.nome("jump") == "H"
		and (cfg.confirmacao.find_child("Confirmar", true, false) as Button).text == "Sim" and (cfg.confirmacao.find_child("Cancelar", true, false) as Button).text == "Não",
		"tecla em uso: pergunta (Sim/Não) dizendo a tecla e a função, sem trocar nada antes")
	await _clicar(cfg.confirmacao.find_child("Cancelar", true, false))
	checa(not cfg.confirmacao.visible and Controles.nome("prone") == "Z" and Controles.nome("jump") == "H" and lc.destacada == "", "Não: fecha sem alterar")
	await _clicar(lc.botoes["prone"])
	await _tecla(KEY_H)
	await _tecla(KEY_ESCAPE)
	checa(not cfg.confirmacao.visible and cfg.visible and Controles.nome("prone") == "Z" and Controles.nome("jump") == "H", "ESC na pergunta: igual ao Não")
	await _clicar(lc.botoes["prone"])
	await _tecla(KEY_H)
	await _clicar(cfg.confirmacao.find_child("Confirmar", true, false))
	checa(Controles.nome("prone") == "H" and Controles.evento("jump") == null and lc.destacada == "jump" and (lc.botoes["jump"] as Button).has_theme_color_override("font_color")
		and cfg.aviso.text.contains("Pular"), "Sim: Deitar pega o H, Pular fica sem tecla e destacado")
	await _clique_em(cfg.aviso.get_global_rect().get_center())
	checa(lc.destacada == "" and not (lc.botoes["jump"] as Button).has_theme_color_override("font_color") and (lc.botoes["jump"] as Button).text == "—",
		"o destaque some no próximo clique (Pular continua sem tecla: \"—\")")
	Controles._carregado = false
	Controles.iniciar()                              # como fechar e reabrir o jogo
	lc.atualizar()
	var com_k: int = 0
	for a in Controles.ACOES:
		if Controles.nome(str(a[0])) == "H":
			com_k += 1
	checa(Controles.evento("jump") == null and (lc.botoes["jump"] as Button).text == "—" and com_k == 1,
		"reaberto: Pular continua vazio (não volta à tecla padrão) e só Deitar usa o H")
	await _clicar(lc.botoes["jump"])
	await _tecla(KEY_ESCAPE)
	checa(Controles.evento("jump") == null and lc.esperando == "" and cfg.visible, "ESC durante a espera só cancela a troca")
	await _clicar(lc.botoes["jump"])
	await _tecla(KEY_SPACE)
	await _clicar(lc.botoes["prone"])
	await _tecla(KEY_Z)
	checa(Controles.nome("jump") == "Espaço" and Controles.nome("prone") == "Z", "teclas devolvidas pela própria tela")
	await _clicar(lc.botoes["jump"])
	await _tecla(KEY_H)


## Restaurar: pede confirmação, vale só para a categoria aberta e não toca outras seções.
func _restaurar(cfg: PainelConfiguracoes) -> void:
	await _clicar(cfg.restaurar_btn)
	checa(cfg.confirmacao.visible, "Restaurar padrões pede confirmação")
	await _clicar(cfg.confirmacao.find_child("Cancelar", true, false))
	checa(Controles.nome("jump") == "H", "Cancelar não restaura nada")
	await _clicar(cfg.botoes_categoria["jogo"])
	await _clicar(cfg.escala_interface.botoes[3])
	await _clicar(cfg.restaurar_btn)
	await _clicar(cfg.confirmacao.find_child("Confirmar", true, false))
	checa(is_equal_approx(EscalaInterface.valor, 1.0) and PreferenciasJogo.minimapa_norte_fixo and Controles.nome("jump") == "H" and perto(AudioJogo.volume("musica"), 0.4, 0.001),
		"restaurar Jogo: escala 100%% e Norte fixo; teclas e volumes ficam como estavam")
	await _clicar(cfg.botoes_categoria["controles"])
	await _clicar(cfg.restaurar_btn)
	await _clicar(cfg.confirmacao.find_child("Confirmar", true, false))
	checa(Controles.nome("jump") == "Espaço" and is_equal_approx(EscalaInterface.valor, 1.0), "restaurar Controles: teclas padrão")


## 3 resoluções x 5 escalas: a escala é a do jogador (sem redução), a janela cabe na tela, nada corta na horizontal
## e o que é mais alto que a janela rola.
func _resolucoes(cfg: PainelConfiguracoes) -> void:
	for res in [Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(2560, 1440)]:
		root.size = res
		var falhas: Array[String] = []
		for e in EscalaInterface.OPCOES:
			EscalaInterface.valor = e
			for c in PainelConfiguracoes.CATEGORIAS:
				cfg.mostrar_categoria(str(c[0]))
				await frames(3)
				var tela: Rect2 = cfg.get_viewport().get_visible_rect()
				var jan: Rect2 = cfg.janela.get_global_rect()
				var erro: String = ""
				if not is_equal_approx(cfg.scale.x, e):
					erro += "escala %.2f; " % cfg.scale.x
				if not tela.grow(-8.0).encloses(_real(cfg.janela)):
					erro += "janela fora %s; " % str(_real(cfg.janela))
				var pag: Control = cfg.paginas[c[0]]
				if pag.size.x > cfg.rolagem.size.x + 0.5:
					erro += "página mais larga que a área; "
				var precisa: bool = pag.size.y > cfg.rolagem.size.y + 0.5
				if precisa and not cfg.rolagem.get_v_scroll_bar().visible:
					erro += "sem rolagem; "
				for b in [cfg.voltar_btn, cfg.restaurar_btn, cfg.botoes_categoria["controles"]]:
					if not jan.grow(0.5).encloses((b as Control).get_global_rect()):
						erro += "%s cortado; " % (b as Control).name
				if erro != "":
					falhas.append("%d%% %s: %s" % [roundi(e * 100.0), c[0], erro])
		checa(falhas.is_empty(), "configurações %dx%d, escalas 80–150%%: escala do jogador, janela inteira, rolagem quando precisa %s" % [res.x, res.y, str(falhas)])
	EscalaInterface.valor = 1.0
	root.size = Vector2i(1920, 1080)
	cfg.mostrar_categoria("jogo")
	await frames(3)


## Na partida: pausa e engrenagem abrem a mesma tela; ESC em camadas; nada chega ao personagem; mundo parado.
func _na_partida() -> void:
	var cena: Node = (load(CENA) as PackedScene).instantiate()
	root.add_child(cena)
	current_scene = cena
	await frames(4)
	await fisica(20)
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	var hud: HudJogo = cena.get_node("HudJogo")
	var j: Jogador = cena.get_node("Jogador")
	var tela: TelaInventario = cena.get_node("TelaInventario")
	await _tecla(KEY_ESCAPE)
	await _clicar(pausa.lista.botao("Configurações"))
	var cfg: PainelConfiguracoes = pausa.config
	checa(cfg.visible and paused and cfg.subtitulo.text == "Partida pausada" and cfg.secao_partida.visible and cfg.mostrar_missoes.is_visible_in_tree(),
		"pausa abre a mesma tela, com a seção da partida (barra e painel de missões)")
	checa(cfg.get_script() == PainelConfiguracoes and cfg.get_parent() == pausa, "a mesma implementação do menu principal (PainelConfiguracoes)")
	# nada vaza para o personagem nem para as telas do jogo
	var pos: Vector3 = j.global_position
	var vel: Vector3 = j.velocity
	var min0: float = Relogio.do_mundo.total_minutos()
	for k in [KEY_SPACE, KEY_I, KEY_B, KEY_E, KEY_CTRL, KEY_Z, KEY_1]:
		await _tecla(k)
	await _segurar(KEY_W, 20)
	checa(j.postura == Jogador.Postura.EM_PE and not tela.visible and j.global_position.distance_to(pos) < 0.01 and is_equal_approx(Relogio.do_mundo.total_minutos(), min0),
		"com as configurações abertas: teclas do jogo não fazem nada e o mundo fica parado")
	await _clicar(cfg.botoes_categoria["controles"])
	await _clicar(cfg.lista_controles.botoes["jump"])
	await _tecla(KEY_H)
	checa(Controles.nome("jump") == "H" and not tela.visible and j.velocity == vel, "trocar tecla na pausa: a tecla nova não aciona nada no jogo")
	Controles.restaurar()
	cfg.lista_controles.atualizar()
	# ESC em camadas: confirmação → configurações → lista → jogo
	await _clicar(cfg.restaurar_btn)
	await _tecla(KEY_ESCAPE)
	var e1: bool = not cfg.confirmacao.visible and cfg.visible
	await _tecla(KEY_ESCAPE)
	var e2: bool = not cfg.visible and pausa.raiz.visible and pausa.lista.visible and paused
	await _tecla(KEY_ESCAPE)
	checa(e1 and e2 and not pausa.aberto and not paused, "ESC: fecha a confirmação, depois as configurações, depois a pausa %s" % str([e1, e2]))
	# engrenagem da HUD
	await _clicar(hud.barra_rapida.botoes["configuracoes"])
	checa(cfg.visible and pausa.aberto and paused and cfg.categoria == "controles", "engrenagem da HUD abre a mesma tela (mundo pausado), na última categoria vista")
	await _clicar(cfg.botoes_categoria["jogo"])
	await _clicar(cfg.orientacao_minimapa.botoes[1])
	await _tecla(KEY_ESCAPE)
	await _tecla(KEY_ESCAPE)
	await frames(3)
	checa(not paused and not hud.minimapa.norte_fixo, "preferência mudada na partida vale na HUD ao voltar")
	PreferenciasJogo.definir_minimapa_norte_fixo(true)
	await _ctrl_combinado(j)
	cena.queue_free()
	await frames(4)


## Pendência do Ctrl: o Ctrl sozinho alterna o agachar (igual); Ctrl+F5 (combinação configurada) não agacha.
func _ctrl_combinado(j: Jogador) -> void:
	await fisica(5)
	j.definir_postura(Jogador.Postura.EM_PE)
	await _evento_tecla(KEY_CTRL, true, false)
	var agachou: bool = j.postura == Jogador.Postura.AGACHADO
	await _evento_tecla(KEY_F5, true, true)
	await _evento_tecla(KEY_F5, false, true)
	await _evento_tecla(KEY_CTRL, false, false)
	checa(agachou and j.postura == Jogador.Postura.EM_PE, "Ctrl+F5: o Ctrl agacha por um instante e a combinação devolve a postura")
	await _evento_tecla(KEY_CTRL, true, false)
	await _evento_tecla(KEY_F5, true, true)              # fecha as ferramentas DEV abertas acima
	await _evento_tecla(KEY_F5, false, true)
	await _evento_tecla(KEY_CTRL, false, false)
	await _evento_tecla(KEY_CTRL, true, false)
	await _evento_tecla(KEY_CTRL, false, false)
	checa(j.postura == Jogador.Postura.AGACHADO, "Ctrl sozinho continua alternando o agachar")
	await _evento_tecla(KEY_CTRL, true, false)
	await _evento_tecla(KEY_W, true, true)
	await _evento_tecla(KEY_W, false, true)
	await _evento_tecla(KEY_CTRL, false, false)
	checa(j.postura == Jogador.Postura.EM_PE, "Ctrl com uma tecla sem combinação (W): o agachar alterna normalmente")


## Fechar e reabrir o jogo: tudo volta do arquivo.
func _reabrir() -> void:
	EscalaInterface.definir(1.15)
	PreferenciasJogo.definir_minimapa_norte_fixo(false)
	PreferenciasJogo.definir_animacoes_menu(false)
	AudioJogo.definir("musica", 0.4)
	Exibicao.definir_fps(60)
	Graficos.aplicar_perfil("alto")
	var k := InputEventKey.new()
	k.physical_keycode = KEY_H
	Controles.trocar("jump", k)
	_zerar_estaticos()
	Controles._carregado = false
	Controles.iniciar()
	EscalaInterface.carregar()
	PreferenciasJogo.carregar()
	Graficos.carregar()
	checa(is_equal_approx(EscalaInterface.valor, 1.15) and not PreferenciasJogo.minimapa_norte_fixo and not PreferenciasJogo.animacoes_menu
		and perto(AudioJogo.volume("musica"), 0.4, 0.001) and Exibicao.fps_max == 60 and Engine.max_fps == 60 and Graficos.perfil_atual == "alto"
		and Controles.nome("jump") == "H", "fechar e reabrir: escala, preferências, volume, FPS, perfil e teclas voltam do arquivo")
	Engine.max_fps = 0


## Arquivo com valores estranhos: cada um vira o padrão; os válidos ficam.
func _invalidos() -> void:
	var c := ConfigFile.new()
	c.load(ARQ)
	c.set_value("interface", "escala", "abc")
	c.set_value("jogo", "animacoes_menu", "talvez")
	c.set_value("video", "modo", "xyz")
	c.set_value("video", "fps_max", 999)
	c.set_value("video", "resolucao", "10x10")
	c.set_value("audio", "musica", "alto")
	c.save(ARQ)
	_zerar_estaticos()
	Controles._carregado = false
	Controles.iniciar()
	EscalaInterface.carregar()
	PreferenciasJogo.carregar()
	checa(is_equal_approx(EscalaInterface.valor, 1.0) and PreferenciasJogo.animacoes_menu and Exibicao.modo == "janela" and Exibicao.fps_max == 0
		and Exibicao.resolucao == Exibicao.PADRAO_RESOLUCAO and perto(AudioJogo.volume("musica"), 1.0, 0.001),
		"valores inválidos viram os padrões (escala 100%, animações, Janela, sem limite, música 100%)")
	checa(not PreferenciasJogo.minimapa_norte_fixo and Controles.nome("jump") == "H", "os valores válidos do mesmo arquivo continuam (minimapa, teclas)")
	var old := ConfigFile.new()
	old.set_value("audio", "volume", 0.3)
	old.set_value("video", "tela_cheia", true)
	old.save(ARQ)
	_zerar_estaticos()
	Controles._carregado = false
	Controles.iniciar()
	checa(perto(AudioJogo.volume("geral"), 0.3, 0.001) and Exibicao.modo == "sem_bordas" and Exibicao.salvo, "arquivo antigo: volume 0,3 vira o Volume geral; tela cheia vira Janela sem bordas")
	Engine.max_fps = 0


# --- entrada real ---

func _evento_tecla(k: int, pr: bool, ctrl: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.physical_keycode = k
	ev.pressed = pr
	ev.ctrl_pressed = ctrl
	Input.parse_input_event(ev)
	await frames(2)


func _tecla(k: int) -> void:
	await _evento_tecla(k, true, false)
	await _evento_tecla(k, false, false)


func _segurar(k: int, n: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.physical_keycode = k
	ev.pressed = true
	Input.parse_input_event(ev)
	await fisica(n)
	var solta: InputEventKey = ev.duplicate() as InputEventKey
	solta.pressed = false
	Input.parse_input_event(solta)
	await frames(2)


func _real(c: Control) -> Rect2:
	var t: Transform2D = c.get_global_transform_with_canvas()
	return Rect2(t.origin, c.size * t.get_scale())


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


func _clique_em(p: Vector2) -> void:
	_evento_mouse(p, null)
	await frames(1)
	_evento_mouse(p, true)
	await frames(1)
	_evento_mouse(p, false)
	await frames(2)


## Clique no centro, em coordenadas de tela (a tela de configurações é ampliada pela escala da interface).
func _clicar(c: Control) -> void:
	await _clique_em(c.get_global_transform_with_canvas() * (c.size * 0.5))


## O X de fechar (como o do Diário): área 40x40, quadrado visível 30x30 no meio, X centrado no quadrado.
func _botao_fechar(cfg: PainelConfiguracoes) -> void:
	var b: Button = cfg.find_child("Fechar", true, false)
	var placa: Control = b.get_node("Placa")
	var x: Control = placa.get_node("X")
	var cb: Vector2 = b.get_global_rect().get_center()
	var cp: Vector2 = placa.get_global_rect().get_center()
	var cx: Vector2 = x.get_global_rect().get_center()
	checa(b.size == Vector2(40, 40) and placa.size == Vector2(30, 30) and cb.distance_to(cp) < 0.6 and cp.distance_to(cx) < 0.6,
		"configurações: X de fechar com quadrado 30x30 no meio da área 40x40 e o X centrado nele (%s %s %s)" % [cb, cp, cx])
