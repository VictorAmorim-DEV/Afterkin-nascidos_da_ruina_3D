extends "res://tests/util/teste_base.gd"
## M3D-02.5C3: diário do sobrevivente. Abre e fecha pela tecla (J, remapeável) e pelo botão da HUD; categorias;
## hierarquia do ESC; ações de jogo bloqueadas; rolagem sem zoom; integração com o painel de missões (uma fonte só);
## nada fictício nem revelado antes da hora; uma tela por vez com o inventário; resoluções e escalas oficiais.
## Teclas, cliques e rodinha chegam pelo Input.

const CENA: String = "res://mundo3d/lugares/teste_cinza/teste_cinza.tscn"
const ARQ: String = "user://teste_diario.cfg"

var _ultimo_mouse: Vector2 = Vector2.ZERO


func rodar() -> void:
	Controles.arquivo = ARQ
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ))
	Controles.iniciar()
	Controles.restaurar()
	EscalaInterface.valor = 1.0
	EscalaInterface._lido = true
	root.size = Vector2i(1920, 1080)
	var cena: Node = (load(CENA) as PackedScene).instantiate()
	root.add_child(cena)
	current_scene = cena
	await frames(4)
	await fisica(20)
	var diario: TelaDiario = cena.get_node("TelaDiario")
	var hud: HudJogo = cena.get_node("HudJogo")
	var inv: TelaInventario = cena.get_node("TelaInventario")
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	var rig: Node = cena.get_node("CameraRig")
	var corpo: Jogador = Jogadores.local() as Jogador
	var d: PersonagemDados = Jogadores.dados_de(corpo)
	checa(diario != null and not diario.visible and diario.is_in_group("tela_diario"), "o diário existe na partida e começa fechado")
	await _abrir_fechar(diario, hud, d)
	await _remapear(diario, hud)
	await _categorias(diario)
	await _esc(diario, pausa)
	await _bloqueio(diario, corpo, rig)
	await _rolagem(diario, hud, rig)
	await _missoes(diario, hud)
	await _abas_internas(diario, hud)
	await _atalhos(diario, hud, inv, pausa)
	await _sem_ficcao(diario, d)
	await _uma_tela_por_vez(diario, inv)
	await _resolucoes(diario)
	checa(not paused, "o diário não pausa o mundo (contrato das telas da partida)")
	cena.queue_free()
	await frames(3)
	Controles.restaurar()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ))


func _abrir_fechar(diario: TelaDiario, hud: HudJogo, d: PersonagemDados) -> void:
	await _tecla(KEY_J)
	var a1: bool = diario.visible and diario.categoria == "missoes" and (diario.paginas["missoes"] as Control).visible
	hud.atualizar_agora(d)
	var marcado: bool = (hud.barra_rapida.botoes["diario"] as BotaoRapido).selecionado
	await _tecla(KEY_J)
	checa(a1 and marcado and not diario.visible, "J abre o diário em Missões (botão da HUD destacado) e fecha de novo")
	var br: BotaoRapido = hud.barra_rapida.botoes["diario"]
	checa(br.disponivel and br.tecla == "J" and br.motivo == "", "botão do diário habilitado na barra rápida, com a tecla configurada (J)")
	await _clicar(br)
	var a2: bool = diario.visible
	await _clicar(diario.janela.find_child("Fechar", true, false) as Control)
	checa(a2 and not diario.visible, "clique no botão da HUD abre; o X fecha")


func _remapear(diario: TelaDiario, hud: HudJogo) -> void:
	var k := InputEventKey.new()
	k.physical_keycode = KEY_H                         # H: livre (o K é o atalho de Habilidades)
	Controles.trocar("diario", k)
	hud._atualizar_teclas()
	await _tecla(KEY_J)
	var j_nada: bool = not diario.visible
	await _tecla(KEY_H)
	var k_abre: bool = diario.visible
	diario._atualizar()
	var rod: bool = diario.rodape.text.begins_with("H ")
	var tecla_hud: bool = (hud.barra_rapida.botoes["diario"] as BotaoRapido).tecla == "H"
	await _tecla(KEY_H)
	checa(j_nada and k_abre and rod and tecla_hud and not diario.visible,
		"remapeado para H: J não abre, H abre e fecha; rodapé e HUD mostram H %s" % str([j_nada, k_abre, rod, tecla_hud]))
	Controles.restaurar()
	hud._atualizar_teclas()
	checa(Controles.nome("diario") == "J" and Controles.nome("inventory") == "I" and Controles.nome("fabricacao") == "B",
		"padrões preservados: diário J, inventário I, fabricação B")


func _categorias(diario: TelaDiario) -> void:
	diario.abrir()
	await frames(2)
	var falhas: Array[String] = []
	for c in TelaDiario.CATEGORIAS:
		await _clicar(diario.botoes_categoria[c[0]])
		var id: String = c[0]
		var ok: bool = diario.categoria == id and (diario.paginas[id] as Control).visible and diario._titulo_pagina.text == str(c[1])
		for o in TelaDiario.CATEGORIAS:
			if str(o[0]) != id and (diario.paginas[o[0]] as Control).visible:
				ok = false
		var futura: bool = str(c[3]) != ""
		var em_branco: bool = (diario.paginas[id] as Control).find_child("EmBranco", true, false) != null
		var etiqueta: bool = (diario.botoes_categoria[id] as Button).find_child("EmBreve", true, false) != null
		if not ok or em_branco != futura or etiqueta != futura:
			falhas.append(id)
	checa(falhas.is_empty(), "clique em cada categoria mostra só a página dela; as futuras em branco e marcadas \"em breve\" %s" % str(falhas))
	checa(diario.CATEGORIAS.map(func(c: Array) -> String: return str(c[0])) == ["missoes", "personagem", "habilidades", "comunidades", "conhecimento"]
		and str(diario.CATEGORIAS[0][3]) == "" and str(diario.CATEGORIAS[1][3]) == "",
		"funcionais: Missões e Personagem; futuras (M3D-03): Habilidades, Comunidades e Conhecimento")
	diario.fechar()
	diario.abrir()
	checa(diario.categoria == "conhecimento", "reabre na última categoria vista")
	diario.mostrar_categoria("missoes")
	diario.fechar()
	await frames(2)


func _esc(diario: TelaDiario, pausa: MenuPausa) -> void:
	diario.abrir()
	await frames(2)
	await _tecla(KEY_ESCAPE)
	var e1: bool = not diario.visible and not pausa.aberto and not paused
	await _tecla(KEY_ESCAPE)
	var e2: bool = pausa.aberto and paused
	await _tecla(KEY_J)
	var e3: bool = not diario.visible                # com o jogo pausado o J não abre nada
	await _tecla(KEY_ESCAPE)
	checa(e1 and e2 and e3 and not pausa.aberto and not paused,
		"ESC fecha o diário sem abrir a pausa; o ESC seguinte abre a pausa; com a pausa aberta, J não abre o diário %s" % str([e1, e2, e3]))


func _bloqueio(diario: TelaDiario, corpo: Jogador, rig: Node) -> void:
	diario.abrir()
	await frames(2)
	var postura: int = corpo.postura
	await _tecla(KEY_CTRL)
	await _tecla(KEY_Z)
	var giro: float = float(rig.get("giro_alvo"))
	await _tecla(KEY_COMMA)
	checa(corpo.postura == postura and is_equal_approx(float(rig.get("giro_alvo")), giro),
		"com o diário aberto, Ctrl (agachar), Z (deitar) e vírgula (girar a câmera) não chegam ao jogo")
	var nao_bloq: Array[String] = []
	for a in TelaDiario.BLOQUEADAS:
		var ev: InputEvent = Controles.evento(a)
		if ev != null and not TelaDiario.bloqueia(ev):
			nao_bloq.append(a)
	var mov: bool = TelaDiario.bloqueia(Controles.evento("move_up")) or TelaDiario.bloqueia(Controles.evento("run"))
	checa(nao_bloq.is_empty() and not mov,
		"pular, interagir, atacar, atalhos 1–8, habilidades e câmera ficam retidos; andar e correr continuam (como no inventário) %s" % str(nao_bloq))
	diario.fechar()
	await _tecla(KEY_Z)
	var mudou: bool = corpo.postura != postura
	await _tecla(KEY_Z)
	checa(mudou, "fechado o diário, as teclas voltam ao jogo (Z deita)")


func _rolagem(diario: TelaDiario, hud: HudJogo, rig: Node) -> void:
	var linhas: PackedStringArray = []
	for i in 30:
		linhas.append("Tarefa de teste %d" % (i + 1))
	hud.definir_objetivo("Objetivo longo", "\n".join(linhas))
	diario.abrir("missoes")
	await frames(4)
	var zoom: float = float(rig.get("distancia_alvo"))
	var centro: Vector2 = _centro(diario.papel)
	await _rodinha(centro, MOUSE_BUTTON_WHEEL_DOWN)
	var rolou: bool = diario.rolagem.scroll_vertical > 0
	for i in 40:                                       # até o fim da rolagem e além
		await _rodinha(centro, MOUSE_BUTTON_WHEEL_DOWN)
	var no_fim: bool = diario.rolagem.scroll_vertical >= int(diario.rolagem.get_v_scroll_bar().max_value - diario.rolagem.get_v_scroll_bar().page) - 1
	await _rodinha(_centro(diario.botoes_categoria["missoes"]), MOUSE_BUTTON_WHEEL_UP)
	await _rodinha(Vector2(8, 8), MOUSE_BUTTON_WHEEL_UP)  # sobre o véu, fora da janela
	await frames(3)
	checa(rolou and no_fim and is_equal_approx(float(rig.get("distancia_alvo")), zoom),
		"a rodinha rola a página (até o fim) e nunca vira zoom: na folha, no fim da rolagem, nas categorias e no véu %s" % str([rolou, no_fim]))
	diario.fechar()
	hud.definir_objetivo("Área de teste", "Experimente a água\nExperimente a fogueira\nExperimente a cama")
	await frames(2)


func _missoes(diario: TelaDiario, hud: HudJogo) -> void:
	var linhas: PackedStringArray = []
	for i in 7:
		linhas.append("Tarefa %d" % (i + 1))
	hud.definir_objetivo("Sete tarefas", "\n".join(linhas))
	diario.abrir("missoes")
	await frames(2)
	var p: Control = diario.paginas["missoes"]
	var tarefas: Control = p.find_child("Tarefas", true, false)
	var textos: Array = tarefas.get_children().map(func(h: Node) -> String: return ((h as HBoxContainer).get_child(1) as Label).text)
	checa((p.find_child("TituloObjetivo", true, false) as Label).text == "Sete tarefas" and textos == Array(linhas),
		"Missões mostra o objetivo da HUD por inteiro (7 linhas; o painel mostra até %d), sem cópia dos dados" % HudJogo.MAX_ITENS_OBJ)
	checa(p.find_children("*", "IconeInterface", true, false).filter(func(i: Node) -> bool: return (i as IconeInterface).tipo == "ok").is_empty() and _texto_de(p).find("✓") < 0 and _texto_de(p).find("%") < 0,
		"sem progresso fictício: nenhuma tarefa marcada e nenhuma porcentagem")
	checa(diario.ativar_missoes != null and diario.ativar_missoes.disabled, "painel visível: \"Ativar painel de missões\" desligado")
	hud.fechar_missoes()
	diario._atualizar()
	await frames(2)
	var est: String = (p.find_child("EstadoPainel", true, false) as Label).text
	checa(not diario.ativar_missoes.disabled and est.begins_with("Fechado"), "painel fechado na HUD: o diário mostra \"Fechado\" e libera o botão")
	diario.rolagem.ensure_control_visible(diario.ativar_missoes)   # o cartão pode empurrar o botão para baixo
	await frames(2)
	await _clicar(diario.ativar_missoes)
	var obj: Control = hud.raiz.get_node("Objetivo")
	checa(not hud.missoes_fechadas and obj.visible and hud._obj_itens.visible and diario.ativar_missoes.disabled,
		"clique em \"Ativar painel de missões\" volta o painel aberto e completo na HUD")
	hud.recolher_missoes(true)
	diario._atualizar()
	await frames(2)
	diario.rolagem.ensure_control_visible(diario.ativar_missoes)   # o cartão pode empurrar o botão para baixo
	await frames(2)
	await _clicar(diario.ativar_missoes)
	checa(not hud.missoes_recolhidas and hud._obj_itens.visible, "também reabre o painel recolhido")
	hud.definir_objetivo("", "")
	diario._atualizar()
	await frames(2)
	checa(_texto_de(p).contains("Nenhum objetivo") and diario.ativar_missoes.disabled, "sem objetivo: a página diz isso, sem inventar missão")
	hud.definir_objetivo("Área de teste", "Experimente a água\nExperimente a fogueira\nExperimente a cama")
	diario.fechar()
	await frames(2)


func _abas_internas(diario: TelaDiario, hud: HudJogo) -> void:
	diario.abrir("missoes")
	await frames(2)
	var nomes: Callable = func() -> Array: return diario._abas.get_children().map(func(b: Node) -> String: return (b as Button).text)
	var m_abas: Array = nomes.call()
	diario.mostrar_categoria("personagem")
	var p_abas: Array = nomes.call()
	diario.mostrar_categoria("habilidades")
	var h_abas: Array = nomes.call()
	checa(m_abas == ["Principal", "Secundária"] and p_abas == ["Status", "Atributos", "Influências"] and h_abas.is_empty(),
		"abas internas: Missões (Principal | Secundária), Personagem (Status | Atributos | Influências); páginas em branco sem abas")
	diario.mostrar_categoria("missoes")
	diario.mostrar_subaba("principal")
	await frames(2)
	var p: Control = diario.paginas["missoes"]
	var cartao: Control = p.find_child("CartaoMissao", true, false)
	var item: Button = p.find_child("Missao_objetivo_atual", true, false)
	checa(cartao != null and item != null and item.button_pressed and (cartao.find_child("TituloObjetivo", true, false) as Label).text == "Área de teste",
		"Principal: o objetivo atual da HUD aparece na lista, selecionado, e no cartão de missão")
	await _clicar(p.find_child("Grupo_andamento", true, false) as Control)
	var some: bool = p.find_child("Missao_objetivo_atual", true, false) == null
	await _clicar(p.find_child("Grupo_andamento", true, false) as Control)
	checa(some and p.find_child("Missao_objetivo_atual", true, false) != null, "os grupos da lista recolhem e voltam com um clique")
	await _clicar(diario._abas.get_node("Aba_secundaria") as Control)
	var vazio: Label = p.find_child("ListaVazia", true, false)
	checa(diario.subaba["missoes"] == "secundaria" and vazio != null and p.find_child("CartaoMissao", true, false) == null
		and p.find_child("AtivarMissoes", true, false) != null,
		"Secundária: sem missões secundárias de verdade, a lista diz isso (nada inventado) e o painel continua ali")
	diario.mostrar_subaba("principal")
	# Personagem > Atributos: estrutura preparada, sem valores
	diario.mostrar_categoria("personagem")
	diario.mostrar_subaba("atributos")
	await frames(2)
	var pa: Control = diario.paginas["personagem"]
	var siglas: Array = []
	for a in TelaDiario.dados_ui_personagem()["atributos"]:
		siglas.append(str(a["sigla"]))
	var linhas: Array = pa.find_children("Atr_*", "", true, false)
	var valores: Array = pa.find_children("Valor", "Label", true, false).map(func(l: Node) -> String: return (l as Label).text)
	var botoes: Array = pa.find_children("*", "Button", true, false)
	var desligados: bool = not botoes.is_empty() and botoes.all(func(b: Node) -> bool: return (b as Button).disabled)
	var texto: String = _texto_de(pa).replace("M3D-03", "")
	checa(siglas == ["FOR", "DES", "CON", "AGI", "INT", "PER"] and linhas.size() == 6 and pa.find_child("Diagrama", true, false) != null
		and valores.size() == 7 and valores.all(func(v: String) -> bool: return v == "—") and desligados
		and RegEx.create_from_string("\\d").search(texto) == null,
		"Atributos: diagrama e os 6 da proposta A10.5, sem nenhum número; pontos \"—\"; −, +, Redefinir, Cancelar e Confirmar desligados")
	var efeitos: Array = pa.find_children("Efeito", "Label", true, false).map(func(l: Node) -> String: return (l as Label).text)
	checa(pa.find_child("Efeitos", true, false) != null and efeitos.size() == 5 and efeitos.all(func(v: String) -> bool: return v == "—"),
		"Efeitos dos atributos: os 5 indicadores candidatos sem valor (\"—\"), sem porcentagem nem bônus inventado")
	var faltam: Array = []
	for t in ["couro_fundo", "papel", "cartao_papel", "etiqueta_papel", "moldura_janela", "moldura_painel", "placa_couro",
			"placa_ouro", "placa_ferrugem", "placa_oliva", "campo", "medalhao", "disco_centro", "rebite", "fita", "faixa_vermelha", "bussola"]:
		if TexturasDiario.tex(t) == null:
			faltam.append(t)
	checa(faltam.is_empty(), "texturas do diário (geradas pelo projeto) carregam %s" % str(faltam))
	diario.mostrar_subaba("influencias")
	await frames(2)
	var pills: Array = pa.find_children("Sigla*", "Label", true, false).map(func(l: Node) -> String: return (l as Label).text)
	checa(pa.find_children("Inf_*", "", true, false).size() == 7 and pills.size() == 14 and pills.all(func(v: String) -> bool: return v == "—"),
		"Influências: 7 áreas com ícone e nome; as relações (siglas) ficam vazias até o sistema RPG")
	diario.fechar()
	diario.abrir()
	await frames(2)
	checa(diario.categoria == "personagem" and diario.subaba["personagem"] == "influencias"
		and (diario._abas.get_node("Aba_influencias") as Button).button_pressed, "reabre na última aba vista")
	diario.mostrar_subaba("status")
	await frames(2)
	var ps: Control = diario.paginas["personagem"]
	var barras: Control = ps.find_child("Barras", true, false)
	var d: PersonagemDados = diario._dados_personagem()
	var hud_b: Array = EstadoHud.barras(d).map(func(b: Dictionary) -> String: return str(b["rotulo"]))
	var txt: String = _texto_de(barras)
	checa(ps.find_child("Retrato", true, false) != null and hud_b.all(func(r: String) -> bool: return txt.contains(r)),
		"Status: retrato, origem e as mesmas barras da HUD (valores reais)")
	var mapa: MapaCorporal = ps.find_child("MapaCorporal", true, false)
	var ids: Array = MapaCorporal.poligonos().keys()
	var nomes_ok: bool = mapa != null and ids.all(func(i: String) -> bool: return mapa.nomes.has(i))
	var neutro: bool = mapa != null and mapa.estados.is_empty()
	var antes: String = diario.regiao_sel
	if mapa != null:
		await _clicar_em(mapa, Vector2(MapaCorporal.LARGURA * 0.5, 21.0))
	var info: Label = ps.find_child("RegiaoInfo", true, false)
	var sem_saude: bool = not _texto_de(ps).to_lower().contains("saudável")
	checa(ids.size() == 10 and nomes_ok and neutro and diario.regiao_sel == "cabeca" and info.text.begins_with("Cabeça") and sem_saude,
		"mapa corporal: 10 regiões (cabeça, tronco, braços, mãos, pernas, pés) neutras, sem diagnóstico inventado; clique escolhe a região %s" % str([ids.size(), nomes_ok, neutro, diario.regiao_sel, antes]))
	diario.mostrar_categoria("missoes")
	diario.fechar()
	await frames(2)


## Atalhos individuais (J, P, K, O, L): abrem direto na categoria e na aba inicial, navegam com o diário aberto,
## fecham na categoria atual; o botão da HUD abre em Missões > Principal; remapeáveis, sem conflito silencioso.
func _atalhos(diario: TelaDiario, hud: HudJogo, inv: TelaInventario, pausa: MenuPausa) -> void:
	diario.fechar()
	Controles.restaurar()
	hud._atualizar_teclas()
	var teclas: Array = ["diario", "diario_personagem", "diario_habilidades", "diario_comunidades", "diario_conhecimento"].map(
		func(a: String) -> String: return Controles.nome(a))
	var donos: Array = []
	for a in Controles.ACOES:
		if not str(a[0]).begins_with("diario") and Controles.nome(str(a[0])) in ["J", "P", "K", "O", "L"]:
			donos.append(a[0])
	checa(teclas == ["J", "P", "K", "O", "L"] and donos.is_empty(), "padrões J, P, K, O e L, sem conflito com outras ações %s" % str(donos))
	# abre direto na categoria e na aba inicial, ignorando a última página vista
	diario.subaba["personagem"] = "influencias"
	diario.categoria = "conhecimento"
	await _tecla(KEY_P)
	var p1: bool = diario.visible and diario.categoria == "personagem" and diario.subaba["personagem"] == "status" \
		and (diario._abas.get_node("Aba_status") as Button).button_pressed
	await _tecla(KEY_K)
	var k1: bool = diario.visible and diario.categoria == "habilidades"
	await _tecla(KEY_O)
	var o1: bool = diario.visible and diario.categoria == "comunidades"
	await _tecla(KEY_L)
	var l1: bool = diario.visible and diario.categoria == "conhecimento" and (diario.botoes_categoria["conhecimento"] as Button).button_pressed
	checa(p1 and k1 and o1 and l1, "P abre em Personagem > Status (não na última aba); com o diário aberto, K, O e L navegam %s" % str([p1, k1, o1, l1]))
	await _tecla(KEY_L)
	var fecha: bool = not diario.visible
	diario.subaba["missoes"] = "secundaria"
	await _tecla(KEY_J)
	var j1: bool = diario.visible and diario.categoria == "missoes" and diario.subaba["missoes"] == "principal"
	await _tecla(KEY_P)
	var nav: bool = diario.visible and diario.categoria == "personagem"
	await _tecla(KEY_P)
	checa(fecha and j1 and nav and not diario.visible,
		"o atalho da categoria aberta fecha; J abre em Missões > Principal; P navega e P de novo fecha %s" % str([fecha, j1, nav]))
	diario.mostrar_categoria("conhecimento")
	diario.subaba["missoes"] = "secundaria"
	await _clicar(hud.barra_rapida.botoes["diario"])
	var hud_ok: bool = diario.visible and diario.categoria == "missoes" and diario.subaba["missoes"] == "principal"
	await _clicar(diario.botoes_categoria["comunidades"])
	var manual: bool = diario.categoria == "comunidades"
	checa(hud_ok and manual, "o botão da HUD abre em Missões > Principal; a navegação manual continua")
	# teclas nas categorias (as configuradas)
	diario._atualizar()
	var rot: Array = TelaDiario.CATEGORIAS.map(func(c: Array) -> String:
		return ((diario.botoes_categoria[c[0]] as Button).get_node("Tecla") as Label).text)
	checa(rot == ["J", "P", "K", "O", "L"] and (diario.botoes_categoria["personagem"] as Button).tooltip_text.contains("Atalho: P"),
		"cada categoria mostra a sua tecla, discreta, e a dica diz o atalho %s" % str(rot))
	# remapear e conflito
	var h := InputEventKey.new()
	h.physical_keycode = KEY_H
	Controles.trocar("diario_personagem", h)
	diario._atualizar()
	var rot_h: bool = ((diario.botoes_categoria["personagem"] as Button).get_node("Tecla") as Label).text == "H"
	diario.fechar()
	await _tecla(KEY_P)
	var p_nada: bool = not diario.visible
	await _tecla(KEY_H)
	var h_abre: bool = diario.visible and diario.categoria == "personagem"
	diario.fechar()
	checa(rot_h and p_nada and h_abre, "remapeado para H: P não abre mais, H abre Personagem e a categoria mostra H")
	var e := InputEventKey.new()
	e.physical_keycode = KEY_E
	var tirada: String = Controles.trocar("diario_conhecimento", e)
	diario._atualizar()
	var mostra_e: bool = ((diario.botoes_categoria["conhecimento"] as Button).get_node("Tecla") as Label).text == "E"
	checa(tirada == "Interagir / vasculhar / pegar" and Controles.evento("interact") == null and mostra_e,
		"conflito: a tecla de outra ação passa para o atalho e a outra fica sem tecla (a tela de controles pergunta antes, C2)")
	Controles.trocar("diario_habilidades", e)                # agora Conhecimento perdeu o E: some a tecla dele
	diario._atualizar()
	var some: bool = not ((diario.botoes_categoria["conhecimento"] as Button).get_node("Tecla") as Label).visible
	Controles.restaurar()
	hud._atualizar_teclas()
	diario._atualizar()
	checa(some and Controles.nome("interact") == "E" and Controles.nome("diario_conhecimento") == "L",
		"atalho sem tecla: a categoria não mostra tecla; restaurar devolve os padrões")
	# ESC, pausa, digitação e uma tela por vez
	await _tecla(KEY_ESCAPE)
	var pausado: bool = pausa.aberto and paused
	await _tecla(KEY_K)
	var k_pausa: bool = not diario.visible
	await _tecla(KEY_ESCAPE)
	var campo := LineEdit.new()
	hud.raiz.add_child(campo)                          # campo de texto visível com o foco
	campo.grab_focus()
	await _tecla(KEY_O)
	var digitando: bool = not diario.visible
	campo.queue_free()
	await frames(2)
	inv.abrir()
	await frames(2)
	await _tecla(KEY_K)
	var troca: bool = diario.visible and diario.categoria == "habilidades" and not inv.visible
	await _tecla(KEY_ESCAPE)
	checa(pausado and k_pausa and digitando and troca and not diario.visible and not pausa.aberto,
		"com a pausa aberta os atalhos não abrem o diário; digitando num campo, também não; com o inventário aberto, K troca para o diário; ESC fecha %s" % str([pausado, k_pausa, digitando, troca]))
	diario.mostrar_categoria("missoes")
	await frames(2)


func _sem_ficcao(diario: TelaDiario, d: PersonagemDados) -> void:
	d.condicoes.clear()
	d.incubacao_h = 6.0                                # incubando: o personagem ainda não sente nada
	diario.abrir("personagem")
	await frames(2)
	var p: Control = diario.paginas["personagem"]
	var t1: String = _texto_de(p)
	checa(not t1.to_lower().contains("incub") and not t1.to_lower().contains("disenteria") and t1.contains("Nada fora do comum"),
		"doença em incubação não aparece no diário")
	d.incubacao_h = -1.0
	d.condicoes.assign([{"tipo": Infeccao.tipo(), "estagio": 2, "horas": 30.0}])
	diario._atualizar()
	await frames(2)
	var t2: String = _texto_de(p)
	var sem_diag: bool = not t2.contains("estágio") and not t2.contains("30h") and not t2.contains("· ")
	checa(Infeccao.ativa(d) and t2.contains("Infecção") and sem_diag,
		"infecção: só o nome do estágio, sem estágio nem horas sem Diagnóstico (as mesmas regras da HUD)")
	diario._atualizar()                                # o estágio anda com as horas: compara no mesmo instante
	t2 = _texto_de(p)
	var hud_txt: Array = EstadoHud.condicoes(d).map(func(c: Dictionary) -> String: return str(c["texto"]))
	var iguais: bool = hud_txt.all(func(s: String) -> bool: return t2.contains(s))
	checa(iguais, "\"O que está acontecendo comigo?\" = as condições da HUD %s" % str(hud_txt))
	d.condicoes.clear()
	diario._atualizar()
	var rl: Dictionary = EstadoHud.relogio(Relogio.do_mundo)
	checa(_texto_de(p).contains(str(rl["dia"])) and diario.subtitulo.text.contains(str(rl["hora"])), "dia e hora reais do mundo (relógio)")
	var tudo: String = ""
	for c in TelaDiario.CATEGORIAS:
		diario.mostrar_categoria(str(c[0]))
		tudo += _texto_de(diario.paginas[c[0]]) + "\n"
	var proibidas: Array[String] = []
	var re := RegEx.create_from_string("(?i)\\b(nível|xp|pontos|reputação|experiência)\\b")
	for m in re.search_all(tudo):
		proibidas.append(m.get_string())
	checa(proibidas.is_empty(), "nenhuma página inventa nível, XP, pontos, reputação ou experiência %s" % str(proibidas))
	diario.mostrar_categoria("missoes")
	diario.fechar()
	await frames(2)


func _uma_tela_por_vez(diario: TelaDiario, inv: TelaInventario) -> void:
	diario.abrir()
	await frames(2)
	await _tecla(KEY_I)
	var a: bool = inv.visible and inv.aba == 0 and not diario.visible
	await _tecla(KEY_J)
	var b: bool = diario.visible and not inv.visible
	await _tecla(KEY_B)
	var c: bool = inv.visible and inv.aba == 1 and not diario.visible
	inv.fechar()
	await frames(2)
	checa(a and b and c, "uma tela por vez: I/B com o diário aberto trocam para o inventário; J com o inventário aberto troca para o diário %s" % str([a, b, c]))


func _resolucoes(diario: TelaDiario) -> void:
	diario.abrir()
	for res in [Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(2560, 1440)]:
		root.size = res
		var falhas: Array[String] = []
		for e in EscalaInterface.OPCOES:
			EscalaInterface.valor = e
			for c in TelaDiario.CATEGORIAS:
				diario.mostrar_categoria(str(c[0]))
				await frames(3)
				var tela: Rect2 = diario.raiz.get_viewport().get_visible_rect()
				var jan: Rect2 = _real(diario.janela)
				var erro: String = ""
				if not is_equal_approx(diario.raiz.scale.x, e):
					erro += "escala %.2f; " % diario.raiz.scale.x
				if not tela.grow(-8.0).encloses(jan):
					erro += "janela fora %s; " % str(jan)
				var pag: Control = diario.paginas[c[0]]
				if pag.size.x > diario.rolagem.size.x + 0.5:
					erro += "página mais larga que a área; "
				if pag.size.y > diario.rolagem.size.y + 0.5 and not diario.rolagem.get_v_scroll_bar().visible:
					erro += "sem rolagem; "
				for b in [diario.botoes_categoria["conhecimento"], diario.janela.find_child("Fechar", true, false), diario.rodape, diario.papel]:
					if not jan.grow(0.5).encloses(_real(b as Control)):
						erro += "%s cortado; " % (b as Control).name
				for cid in ["habilidades", "comunidades", "conhecimento"]:      # "em breve" não encosta no nome
					var bc: Button = diario.botoes_categoria[cid]
					var eb: Control = bc.get_node("EmBreve")
					var fim: float = 12.0 + bc.get_theme_font("font").get_string_size(bc.text, HORIZONTAL_ALIGNMENT_LEFT, -1, bc.get_theme_font_size("font_size")).x
					if eb.position.x < fim + 4.0 or eb.position.x + eb.size.x > bc.size.x + 0.5:
						erro += "em breve sobre o nome (%s); " % cid
				if diario.rolagem.size.y < 120.0:
					erro += "folha baixa demais (%.0f); " % diario.rolagem.size.y
				if erro != "":
					falhas.append("%d%% %s: %s" % [roundi(e * 100.0), c[0], erro])
		checa(falhas.is_empty(), "diário %dx%d, escalas 80–150%%: escala do jogador, janela inteira, \"em breve\" sem cobrir o nome, rolagem quando precisa %s" % [res.x, res.y, str(falhas)])
	EscalaInterface.valor = 1.0
	root.size = Vector2i(1920, 1080)
	diario.mostrar_categoria("missoes")
	diario.fechar()
	await frames(3)


# ---------------------------------------------------------------- utilidades

func _texto_de(n: Node) -> String:
	var t: String = ""
	for l in n.find_children("*", "Label", true, false):
		t += (l as Label).text + "\n"
	return t


func _real(c: Control) -> Rect2:
	var t: Transform2D = c.get_global_transform_with_canvas()
	return Rect2(t.origin, c.size * t.get_scale())


func _centro(c: Control) -> Vector2:
	return c.get_global_transform_with_canvas() * (c.size * 0.5)


func _evento_mouse(pos: Vector2, pressionado: Variant, botao: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var ev: InputEvent
	if pressionado == null:
		var mm := InputEventMouseMotion.new()
		mm.relative = pos - _ultimo_mouse
		ev = mm
	else:
		var mb := InputEventMouseButton.new()
		mb.button_index = botao
		mb.pressed = bool(pressionado)
		mb.factor = 1.0
		mb.button_mask = MOUSE_BUTTON_MASK_LEFT if bool(pressionado) and botao == MOUSE_BUTTON_LEFT else 0
		ev = mb
	(ev as InputEventMouse).position = pos
	(ev as InputEventMouse).global_position = pos
	_ultimo_mouse = pos
	Input.parse_input_event(ev)


func _clicar(c: Control) -> void:
	var p: Vector2 = _centro(c)
	_evento_mouse(p, null)
	await frames(2)
	_evento_mouse(p, true)
	await frames(1)
	_evento_mouse(p, false)
	await frames(3)


## Clica num ponto do espaço de desenho do mapa corporal (120x246), convertido para a tela.
func _clicar_em(mapa: MapaCorporal, ponto: Vector2) -> void:
	var s: float = minf(mapa.size.x / MapaCorporal.LARGURA, mapa.size.y / MapaCorporal.ALTURA)
	var o: Vector2 = (mapa.size - Vector2(MapaCorporal.LARGURA, MapaCorporal.ALTURA) * s) * 0.5
	var p: Vector2 = mapa.get_global_transform_with_canvas() * (o + ponto * s)
	_evento_mouse(p, null)
	await frames(2)
	_evento_mouse(p, true)
	await frames(1)
	_evento_mouse(p, false)
	await frames(3)


func _rodinha(pos: Vector2, botao: MouseButton) -> void:
	_evento_mouse(pos, null)
	await frames(1)
	_evento_mouse(pos, true, botao)
	_evento_mouse(pos, false, botao)
	await frames(2)


func _tecla(k: int) -> void:
	for pr in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = pr
		Input.parse_input_event(ev)
		await frames(2)
