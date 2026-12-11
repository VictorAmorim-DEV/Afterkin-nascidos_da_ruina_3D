extends "res://tests/util/teste_base.gd"
## M3D-02.5C4: painel DEV. Abre e fecha pelo Ctrl+F5 (remapeável); ESC fecha o painel antes das outras telas; não
## abre com a pausa; não pausa nem toma as teclas de jogo; rodinha e cliques não chegam ao mundo; as ferramentas
## consolidadas mudam o estado só pelas regras do core; leitura separada das ações; fora da build de depuração
## nada abre nem muda (também chamando os comandos direto); monitor e diagnóstico preservados (Ctrl+F7/Ctrl+F8);
## nada roda por frame com tudo fechado; resoluções e escalas oficiais sem reduzir a escala do jogador.

const CENA: String = "res://mundo3d/lugares/teste_cinza/teste_cinza.tscn"
const ARQ: String = "user://teste_painel_dev.cfg"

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
	var painel: PainelDev = cena.get_node("PainelDev")
	var corpo: Jogador = Jogadores.local() as Jogador
	var d: PersonagemDados = Jogadores.dados_de(corpo)
	checa(painel != null and not painel.visible and painel.is_in_group("painel_dev") and not painel.is_processing(),
		"o painel DEV existe na partida (build de depuração), começa fechado e sem rodar por frame")
	checa(not cena.has_node("FerramentasDevInventario"), "as ferramentas do inventário foram absorvidas pelo painel (um nó só no Ctrl+F5)")
	await _abrir_fechar(painel, corpo)
	await _esc_e_pausa(painel, cena)
	await _com_diario(painel, cena)
	await _mouse(painel, cena)
	await _ferramentas(painel, d)
	await _sobreposicoes(painel, cena)
	await _sempre_geral(painel)
	await _travas(painel, d)
	await _condicoes(painel, d, cena)
	await _isolamento(painel, d, cena)
	await _resolucoes(painel)
	checa(not paused and is_equal_approx(EscalaInterface.valor, 1.0), "o painel não pausa o jogo nem mexe na escala da interface do jogador")
	cena.queue_free()
	await frames(3)
	Dev.forcar = -1
	Controles.restaurar()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ))


func _abrir_fechar(painel: PainelDev, corpo: Jogador) -> void:
	var postura: int = corpo.postura
	await _ctrl_f(KEY_F5)
	var a: bool = painel.visible and painel.is_processing() and painel.pagina == "geral"
	var postura_ok: bool = corpo.postura == postura
	var foco: bool = true
	for b in painel.janela.find_children("*", "BaseButton", true, false):
		foco = foco and (b as Control).focus_mode == Control.FOCUS_NONE
	await _ctrl_f(KEY_F5)
	checa(a and not painel.visible and not painel.is_processing(), "Ctrl+F5 abre o painel (Visão geral) e fecha de novo; fechado, para de rodar")
	checa(postura_ok and corpo.postura == postura, "o Ctrl da combinação não deixa o personagem agachado (correção do Ctrl combinado)")
	checa(foco, "nenhum botão do painel pega o foco do teclado (Espaço continua sendo pulo)")
	await _tecla(KEY_F5)
	checa(not painel.visible, "F5 sozinho (do editor) não abre o painel")
	Controles.trocar("painel_dev", _ev_ctrl(KEY_F11))
	await _ctrl_f(KEY_F11)
	var remap: bool = painel.visible
	await _ctrl_f(KEY_F11)
	Controles.restaurar()
	checa(remap and not painel.visible, "o atalho do painel é remapeável (Ctrl+F11 depois de trocar)")


func _esc_e_pausa(painel: PainelDev, cena: Node) -> void:
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	painel.abrir()
	await _tecla(KEY_ESCAPE)
	var a: bool = not painel.visible and not pausa.aberto and not paused
	await _tecla(KEY_ESCAPE)
	var b: bool = pausa.aberto and paused
	await _ctrl_f(KEY_F5)
	var c: bool = not painel.visible
	await _tecla(KEY_ESCAPE)
	checa(a and b and c and not pausa.aberto and not paused,
		"ESC fecha o painel primeiro (sem abrir a pausa); o próximo ESC pausa; com a pausa aberta o Ctrl+F5 não abre o painel %s" % str([a, b, c]))


func _com_diario(painel: PainelDev, cena: Node) -> void:
	var diario: TelaDiario = cena.get_node("TelaDiario")
	var inv: TelaInventario = cena.get_node("TelaInventario")
	painel.abrir()
	await _tecla(KEY_J)
	var a: bool = diario.visible and painel.visible
	await _tecla(KEY_ESCAPE)
	var b: bool = diario.visible and not painel.visible
	await _tecla(KEY_ESCAPE)
	checa(a and b and not diario.visible, "o painel não toma as teclas de jogo (J abre o diário); ESC fecha o painel e depois o diário %s" % str([a, b]))
	inv.abrir()
	painel.abrir()
	await frames(2)
	painel.mostrar_pagina("inventario")
	await frames(2)
	var junto: bool = inv.visible and painel.visible
	await _tecla(KEY_ESCAPE)
	var c: bool = inv.visible and not painel.visible
	inv.fechar()
	await frames(2)
	checa(junto and c, "inventário e painel juntos (para conferir o item adicionado); ESC fecha o painel primeiro")


func _mouse(painel: PainelDev, cena: Node) -> void:
	var rig: Node = cena.get_node("CameraRig")
	EscalaInterface.valor = 1.5                        # escala maior: a página Personagem passa da altura e rola
	painel.abrir()
	painel.mostrar_pagina("personagem")
	await frames(4)
	var zoom: float = float(rig.get("distancia_alvo"))
	var centro: Vector2 = _centro(painel.rolagem)
	for i in 6:
		await _rodinha(centro, MOUSE_BUTTON_WHEEL_DOWN)
	var rolou: bool = painel.rolagem.scroll_vertical > 0
	var botao: Button = painel.paginas["personagem"].find_children("*", "Button", true, false)[0]
	await _rodinha(_centro(botao), MOUSE_BUTTON_WHEEL_DOWN)
	await _rodinha(_centro(painel.janela.find_child("Aviso", true, false) as Control), MOUSE_BUTTON_WHEEL_UP)
	checa(is_equal_approx(float(rig.get("distancia_alvo")), zoom), "a rodinha em cima do painel (página, botão, rodapé) nunca vira zoom da câmera")
	checa(rolou, "a página mais alta que o painel rola com a rodinha")
	await _rodinha(Vector2(200, 400), MOUSE_BUTTON_WHEEL_UP)        # fora do painel: o jogo continua normal
	checa(not is_equal_approx(float(rig.get("distancia_alvo")), zoom), "fora do painel a rodinha continua sendo o zoom (o painel não é modal)")
	painel.fechar()
	EscalaInterface.valor = 1.0
	await frames(2)


func _ferramentas(painel: PainelDev, d: PersonagemDados) -> void:
	painel.abrir()
	painel.mostrar_pagina("personagem")
	await frames(3)
	d.fome = 80.0
	var b_fome: Button = _botao(painel, "personagem", "Fome −25")
	painel.rolagem.ensure_control_visible(b_fome)
	await frames(2)
	await _clicar(b_fome)
	checa(perto(d.fome, 55.0, 0.5) and painel.aviso.text.contains("−25"), "Fome −25 (clique de verdade) passa pelo AcoesDev e o rodapé mostra o resultado (%.1f)" % d.fome)
	var leitura: Label = painel.leituras["personagem"][0]
	painel._atualizar_leitura()
	checa(leitura.text.contains("Fome") and leitura.text.contains("Vida"), "a leitura do personagem usa o mesmo texto do diagnóstico")
	var vida: float = d.vida
	painel._com_dados(AcoesDev.dano, [])
	checa(d.vida < vida and not d.morto, "Dano 20 usa receber_dano do core")
	painel._com_dados(AcoesDev.definir_especie, ["rat"])
	var rato: bool = d.raca == "rat"
	painel._com_dados(AcoesDev.definir_especie, ["inexistente"])
	var recusa: bool = d.raca == "rat" and painel.aviso.text.begins_with("Sem efeito")
	painel._com_dados(AcoesDev.definir_especie, ["human"])
	checa(rato and recusa and d.raca == "human", "espécie pela lista; uma espécie inválida é recusada com aviso, sem mexer no personagem")
	var cx: Button = painel.caixas_hab["cirurgia"]
	cx.button_pressed = true
	var tem: bool = d.habilidades.has("cirurgia")
	cx.button_pressed = false
	checa(tem and not d.habilidades.has("cirurgia"), "simular habilidade liga e desliga pela caixa")
	# inventário
	painel.mostrar_pagina("inventario")
	await frames(2)
	for i in painel.itens.item_count:
		if str(painel.itens.get_item_metadata(i)) == "bandagem":
			painel.itens.select(i)
	painel.quantidade.value = 2
	var antes: int = d.inventario.contar("bandagem")
	painel.adicionar_item()
	checa(d.inventario.contar("bandagem") == antes + 2, "adicionar item entra na mochila pelas regras do inventário")
	var peso_txt: String = str(painel.leituras["inventario"][0].text)
	d.vida = 30.0
	painel.gerar_kit()
	var armado: bool = painel._kit_armado and is_equal_approx(d.vida, 30.0)
	painel.gerar_kit()
	checa(armado and not painel._kit_armado and d.vida > 30.0 and peso_txt.contains("Peso"),
		"Novo personagem (kit) pede o segundo clique antes de reiniciar o personagem")
	painel.bancada.button_pressed = true
	var na: bool = AcoesDev.na_bancada()
	painel.bancada.button_pressed = false
	checa(na and not AcoesDev.na_bancada(), "simular bancada liga e desliga")
	# mundo
	painel.mostrar_pagina("mundo")
	await frames(2)
	var r: Relogio = Relogio.do_mundo
	var h0: float = float(r.dia) * 1440.0 + r.minutos
	painel._feito(AcoesDev.avancar_horas.bind(1.0))
	var h1: float = float(r.dia) * 1440.0 + r.minutos
	painel._feito(AcoesDev.pausar_relogio)
	var pausado: bool = r.pausado
	painel._feito(AcoesDev.pausar_relogio)
	checa(perto(h1 - h0, 60.0, 0.5) and pausado and not r.pausado and not paused,
		"Mundo: +1 h avança o relógio; pausar o relógio não pausa o jogo (%.1f min)" % (h1 - h0))
	painel._atualizar_leitura()
	checa(str(painel.leituras["mundo"][0].text).contains("velocidade"), "a leitura do mundo mostra o relógio")
	# separação leitura × ações e páginas
	var ok_sep: bool = true
	for k in painel.paginas:
		var t: String = _texto_de(painel.paginas[k])
		ok_sep = ok_sep and t.contains("LEITURA ·") and t.contains("AÇÕES ·")
	checa(ok_sep and painel.paginas.size() == 5, "cinco páginas, cada uma com LEITURA e AÇÕES separadas")
	painel.mostrar_pagina("desempenho")
	painel._atualizar_leitura()
	var td: String = str(painel.leituras["desempenho"][0].text) + str(painel.leituras["desempenho_video"][0].text)
	checa(td.contains("FPS:") and td.contains("Draw calls") and td.contains("Perfil gráfico") and td.contains("escala da interface 100%"),
		"Desempenho: métricas do monitor, perfil gráfico e escala só como leitura")
	painel.mostrar_pagina("geral")
	painel._atualizar_leitura()
	var tg: String = str(painel.leituras["geral_teclas"][0].text)
	checa(tg.contains("Ctrl+F5") and not tg.contains("Ctrl+F7") and tg.contains("Ctrl+F6 (só no laboratório de benchmark)")
		and tg.contains("Ctrl+F8, só no menu principal") and tg.contains("02.5E"),
		"Visão geral lista os atalhos DEV atuais (painel, gráficos só no laboratório, áudio só no menu) e salvar/carregar sem efeito")
	painel.fechar()
	await frames(2)


func _sobreposicoes(painel: PainelDev, cena: Node) -> void:
	var mon: MonitorDesempenho = cena.get_node("MonitorDesempenho")
	var dg: DiagnosticoPersonagem = cena.get_node("DiagnosticoPersonagem")
	checa(not mon.is_processing() and not dg.is_processing(), "monitor e diagnóstico fechados não rodam por frame")
	await _ctrl_f(KEY_F7)
	await _ctrl_f(KEY_F8)
	checa(not mon.visible and not dg.visible and not InputMap.has_action("monitor_desempenho") and not InputMap.has_action("diagnostico"),
		"C4: Ctrl+F7 e Ctrl+F8 não abrem mais nada na partida (as ações saíram dos controles)")
	var lista := ListaControles.new(true)
	var tem: bool = false
	for g in ListaControles.GRUPOS + [ListaControles.GRUPO_DEV]:
		for acao in g[1]:
			tem = tem or str(acao) in ["monitor_desempenho", "diagnostico"]
	lista.free()
	checa(not tem, "monitor e diagnóstico fora da lista de controles (nem no grupo DEV)")
	await _ctrl_f(KEY_F5)
	var bm: Button = painel.janela.find_child("Sobreposicao_monitor_desempenho", true, false)
	var bd: Button = painel.janela.find_child("Sobreposicao_diagnostico_dev", true, false)
	await _clicar(bm)
	await _clicar(bd)
	var abertos: bool = mon.visible and dg.visible and bm.button_pressed and bd.button_pressed
	await _ctrl_f(KEY_F5)
	await frames(20)
	checa(abertos and not painel.visible and mon.visible and dg.visible and mon.is_processing() and dg.is_processing()
		and mon.texto().contains("FPS:") and dg.texto().contains("Vida"),
		"os botões do painel ligam monitor e diagnóstico, que continuam na tela (e atualizando) com o painel fechado")
	painel.abrir()
	await frames(2)
	var aceso: bool = bm.button_pressed and bd.button_pressed
	await _clicar(bm)
	await _clicar(bd)
	checa(aceso and not mon.visible and not dg.visible and not bm.button_pressed, "reaberto, o painel mostra o estado real e desliga as duas")
	painel.fechar()
	var f8 := _ev_ctrl(KEY_F8)
	var so_f8 := InputEventKey.new()
	so_f8.physical_keycode = KEY_F8
	so_f8.pressed = true
	checa(MenuPrincipal.eh_diag_audio(f8) and not MenuPrincipal.eh_diag_audio(so_f8), "diagnóstico de áudio do menu principal continua no Ctrl+F8 (fixo, só no menu)")


func _sempre_geral(painel: PainelDev) -> void:
	await _ctrl_f(KEY_F5)
	await _clicar(painel.botoes_pagina["mundo"])
	var manual: bool = painel.pagina == "mundo" and (painel.paginas["mundo"] as Control).visible
	await _ctrl_f(KEY_F5)
	await _ctrl_f(KEY_F5)
	checa(manual and painel.visible and painel.pagina == "geral" and (painel.paginas["geral"] as Control).visible
		and painel.botoes_pagina["geral"].button_pressed, "Ctrl+F5 sempre abre na Visão geral; com ele aberto, as abas navegam à mão")
	painel.fechar()
	await frames(2)


func _travas(painel: PainelDev, d: PersonagemDados) -> void:
	checa(AcoesDev.travas_ligadas(d) == "" and not d.dev_invencivel and not d.dev_necessidades_congeladas and not d.dev_folego_infinito,
		"as três travas de teste começam desligadas")
	painel.abrir()
	painel.mostrar_pagina("personagem")
	await frames(2)
	for t in ["invencivel", "necessidades", "folego"]:
		(painel.botoes_trava[t] as Button).button_pressed = true
	var ligadas: bool = d.dev_invencivel and d.dev_necessidades_congeladas and d.dev_folego_infinito
	painel.fechar()
	await frames(3)
	checa(ligadas and painel.selo.visible and painel.selo_texto.text.contains("INVENCÍVEL") and painel.selo_texto.text.contains("FÔLEGO"),
		"ligadas pelos botões, aparecem num selo no alto da tela mesmo com o painel fechado")
	var vida: float = d.vida
	d.receber_dano(500.0)
	d.matar()
	d.fome = 0.0
	d.atualizar(5.0, false, 0.0, false, false, 0.0)       # fome zerada tiraria vida
	checa(not d.morto and d.vida >= vida - 0.01, "invencível: dano, morte por regra e fome zerada não tiram vida")
	d.fome = 60.0
	d.sede = 60.0
	d.descanso = 60.0
	d.passar_horas(6.0, true)
	checa(d.fome >= 60.0 and d.sede >= 60.0 and d.descanso >= 60.0, "necessidades congeladas: 6 h passam sem baixar fome, sede e descanso")
	var f: float = d.stamina
	d.atualizar(3.0, true, 4.5, false, false, 0.0)
	d.gastar_pulo()
	checa(d.stamina >= f - 0.01 and not d.exausto, "fôlego infinito: correr e pular não gastam")
	var dic: Dictionary = d.para_dict()
	var fora: bool = true
	for k in dic:
		fora = fora and not str(k).begins_with("dev")
	checa(fora, "as travas ficam fora do salvamento do personagem (para_dict)")
	Dev.forcar = 0
	var r: String = AcoesDev.definir_trava(d, "invencivel", false)
	Dev.forcar = -1
	checa(r == "" and d.dev_invencivel, "versão comercial: a trava não muda (comando recusado)")
	painel.abrir()
	painel.mostrar_pagina("personagem")
	for t in ["invencivel", "necessidades", "folego"]:
		(painel.botoes_trava[t] as Button).button_pressed = false
	painel.fechar()
	await frames(2)
	d.fome = 100.0
	d.sede = 100.0
	checa(AcoesDev.travas_ligadas(d) == "" and not painel.selo.visible, "desligadas, o selo some e as regras voltam ao normal")
	var v2: float = d.vida
	d.receber_dano(5.0)
	checa(d.vida < v2, "sem a trava, o dano volta a valer")


func _condicoes(painel: PainelDev, d: PersonagemDados, cena: Node) -> void:
	painel.abrir()
	painel.mostrar_pagina("personagem")
	await frames(2)
	Condicoes.limpar(d)
	AcoesDev.cancelar_incubacao(d)
	d.habilidades.erase("diagnostico")
	painel._com_dados(AcoesDev.doenca, ["Disenteria"])
	painel._com_dados(AcoesDev.mordida, [])
	painel._com_dados(AcoesDev.doenca, ["Leptospirose"])
	var tres: bool = Condicoes.tem(d, "Disenteria") and Infeccao.ativa(d) and Condicoes.tem(d, "Leptospirose") and d.condicoes.size() == 3
	checa(tres and painel.aviso.text.contains("3 ativas"), "painel DEV: disenteria, infecção e leptospirose ficam juntas (nenhuma substitui a outra)")
	var horas: float = float(Condicoes.de(d, "Disenteria")["horas"])
	painel._com_dados(AcoesDev.doenca, ["Disenteria"])
	checa(painel.aviso.text.contains("não duplica") and d.condicoes.size() == 3 and is_equal_approx(float(Condicoes.de(d, "Disenteria")["horas"]), horas),
		"reaplicar pelo painel não duplica nem reinicia o prazo, e diz por quê")
	painel._sincronizar()
	await frames(2)
	var linhas: Array = painel.lista_condicoes.get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Cond_"))
	var t_lepto: String = (painel.lista_condicoes.get_node("Cond_Leptospirose/Texto") as Label).text
	checa(linhas.size() == 3 and t_lepto.contains("estágio") and t_lepto.contains(" h"), "a lista de ativas mostra as três, com estágio e horas (ferramenta DEV)")
	await _clicar(painel.lista_condicoes.get_node("Cond_Leptospirose/Remover") as Control)
	await frames(2)
	checa(not Condicoes.tem(d, "Leptospirose") and Condicoes.tem(d, "Disenteria") and Infeccao.ativa(d)
		and painel.lista_condicoes.get_node_or_null("Cond_Leptospirose") == null,
		"\"Remover\" (clique) tira só aquela condição; as outras continuam")
	# HUD, Diário e diagnóstico mostram as condições juntas, respeitando o Diagnóstico
	d.sequela_h = 3.0
	var ids: Array = EstadoHud.condicoes(d).map(func(c: Dictionary) -> String: return str(c["id"]))
	var textos: String = " | ".join(EstadoHud.condicoes(d).map(func(c: Dictionary) -> String: return str(c["texto"])))
	checa(ids.has("doenca:Disenteria") and ids.has("infeccao") and ids.has("sequela") and not textos.contains("estágio") and not textos.contains("h ·"),
		"HUD: disenteria, infecção e sequela ao mesmo tempo; sem Diagnóstico, só nomes e fase (%s)" % textos)
	var diario: TelaDiario = cena.get_node("TelaDiario")
	diario.abrir("personagem")
	await frames(3)
	var no_diario: String = _texto_de(diario.paginas["personagem"])
	checa(no_diario.contains("Disenteria") and no_diario.contains("Infecção") and no_diario.contains("Sequela") and not no_diario.contains("estágio"),
		"Diário (Status) mostra as mesmas condições, respeitando o Diagnóstico")
	diario.fechar()
	d.habilidades.append("diagnostico")
	var com_diag: String = " | ".join(EstadoHud.condicoes(d).map(func(c: Dictionary) -> String: return str(c["texto"])))
	d.habilidades.erase("diagnostico")
	var diag_dev: String = DiagnosticoPersonagem.texto_personagem(d)
	checa(com_diag.count("estágio") == 2 and diag_dev.contains("[teste] Disenteria") and diag_dev.contains("[teste] Infecção vampírica"),
		"com Diagnóstico, estágio e horas de cada uma; o diagnóstico DEV lista as duas")
	# incubação: comando próprio, independente
	var inc: String = AcoesDev.incubar(d)
	Condicoes.remover(d, "Disenteria")
	var inc2: String = AcoesDev.incubar(d)
	var inc3: String = AcoesDev.incubar(d)
	checa(inc.begins_with(AcoesDev.RECUSA) and inc2 == "Disenteria incubando." and inc3.contains("não duplica") and Infeccao.ativa(d),
		"incubar: recusa com disenteria ativa, funciona ao lado da infecção, não duplica")
	painel._com_dados(AcoesDev.remover_todas, [])
	checa(d.condicoes.is_empty() and d.incubacao_h >= 0.0 and d.sequela_h > 0.0 and painel.aviso.text.begins_with("DEV:"),
		"\"Remover todas (ferramenta DEV)\" tira as condições e mais nada (incubação e sequela ficam)")
	AcoesDev.cancelar_incubacao(d)
	checa(d.incubacao_h < 0.0, "a incubação sai pelo seu próprio comando")
	d.sequela_h = 0.0
	painel.fechar()
	await frames(2)


func _isolamento(painel: PainelDev, d: PersonagemDados, cena: Node) -> void:
	Dev.forcar = 0
	var fome: float = d.fome
	var raca: String = d.raca
	var hora: float = float(Relogio.do_mundo.dia) * 1440.0 + Relogio.do_mundo.minutos
	var bandagens: int = d.inventario.contar("bandagem")
	Condicoes.aplicar(d, "Febre da carniça")
	var res: Array[String] = [AcoesDev.reduzir(d, "fome"), AcoesDev.dano(d), AcoesDev.avancar_horas(5.0), AcoesDev.definir_especie(d, "rat"),
		AcoesDev.remover_condicao(d, "Febre da carniça"), AcoesDev.remover_todas(d), AcoesDev.mordida(d), AcoesDev.avancar_corpo(d),
		AcoesDev.adicionar_item(d, "bandagem", 3), AcoesDev.definir_habilidade(d, "cirurgia", true), AcoesDev.doenca(d, "Disenteria"),
		AcoesDev.gerar_kit(d, ""), AcoesDev.simular_bancada(true), AcoesDev.pausar_relogio(), AcoesDev.capturar(root)]
	var vazios: bool = res.all(func(x: String) -> bool: return x == "")
	checa(vazios and is_equal_approx(d.fome, fome) and d.raca == raca and is_equal_approx(float(Relogio.do_mundo.dia) * 1440.0 + Relogio.do_mundo.minutos, hora)
		and d.inventario.contar("bandagem") == bandagens and not d.habilidades.has("cirurgia") and d.condicoes.size() == 1 and Condicoes.tem(d, "Febre da carniça")
		and not AcoesDev.na_bancada() and not Relogio.do_mundo.pausado,
		"versão comercial: todos os comandos DEV recusam mesmo chamados direto, sem mudar nada")
	painel.abrir()
	painel._unhandled_input(_ev_ctrl(KEY_F5))
	checa(not painel.visible, "versão comercial: o painel não abre (nem por abrir(), nem pelo atalho)")
	var novos: Array[Node] = [PainelDev.new(), MonitorDesempenho.new(), DiagnosticoPersonagem.new()]
	for n in novos:
		cena.add_child(n)
	await frames(2)
	var removidos: bool = true
	for n in novos:
		removidos = removidos and not is_instance_valid(n)
	checa(removidos, "versão comercial: painel, monitor e diagnóstico se removem ao entrar na partida")
	Dev.forcar = -1
	Condicoes.limpar(d)


func _resolucoes(painel: PainelDev) -> void:
	painel.abrir()
	for res in [Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(2560, 1440)]:
		root.size = res
		var falhas: Array[String] = []
		for e in EscalaInterface.OPCOES:
			EscalaInterface.valor = e
			for p in PainelDev.PAGINAS:
				painel.mostrar_pagina(str(p[0]))
				await frames(3)
				var tela: Rect2 = painel.raiz.get_viewport().get_visible_rect()
				var jan: Rect2 = _real(painel.janela)
				var erro: String = ""
				if not is_equal_approx(painel.raiz.scale.x, e):
					erro += "escala %.2f; " % painel.raiz.scale.x
				if not tela.grow(-8.0).encloses(jan):
					erro += "janela fora %s; " % str(jan)
				var pg: Control = painel.paginas[p[0]]
				if pg.size.x > painel.rolagem.size.x + 0.5:
					erro += "página mais larga; "
				if pg.size.y > painel.rolagem.size.y + 0.5 and not painel.rolagem.get_v_scroll_bar().visible:
					erro += "sem rolagem; "
				for c in [painel.janela.find_child("Fechar", true, false), painel.botoes_pagina["desempenho"], painel.aviso]:
					if not jan.grow(0.5).encloses(_real(c as Control)):
						erro += "%s cortado; " % (c as Control).name
				if painel.rolagem.size.y < 120.0:
					erro += "área baixa (%.0f); " % painel.rolagem.size.y
				if erro != "":
					falhas.append("%d%% %s: %s" % [roundi(e * 100.0), p[0], erro])
		checa(falhas.is_empty(), "painel %dx%d, escalas 80–150%%: escala do jogador, janela inteira, rolagem quando precisa %s" % [res.x, res.y, str(falhas)])
	EscalaInterface.valor = 1.0
	root.size = Vector2i(1920, 1080)
	painel.fechar()
	await frames(3)


# ---------------------------------------------------------------- utilidades

func _botao(painel: PainelDev, pg: String, texto: String) -> Button:
	for b in painel.paginas[pg].find_children("*", "Button", true, false):
		if (b as Button).text == texto:
			return b
	return null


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


func _rodinha(pos: Vector2, botao: MouseButton) -> void:
	_evento_mouse(pos, null)
	await frames(1)
	_evento_mouse(pos, true, botao)
	_evento_mouse(pos, false, botao)
	await frames(2)


func _ev_ctrl(k: int) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.physical_keycode = k
	ev.ctrl_pressed = true
	ev.pressed = true
	return ev


## Ctrl apertado (agacha), F com Ctrl, solta tudo: como a mão faz.
func _ctrl_f(k: int) -> void:
	var c := InputEventKey.new()
	c.keycode = KEY_CTRL
	c.physical_keycode = KEY_CTRL
	c.pressed = true
	Input.parse_input_event(c)
	await frames(2)
	for pr in [true, false]:
		var ev: InputEventKey = _ev_ctrl(k)
		ev.pressed = pr
		Input.parse_input_event(ev)
		await frames(2)
	var s := InputEventKey.new()
	s.keycode = KEY_CTRL
	s.physical_keycode = KEY_CTRL
	s.pressed = false
	Input.parse_input_event(s)
	await frames(2)


func _tecla(k: int) -> void:
	for pr in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = pr
		Input.parse_input_event(ev)
		await frames(2)
