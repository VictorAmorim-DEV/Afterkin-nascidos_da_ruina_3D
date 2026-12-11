extends "res://tests/util/teste_base.gd"
## M3D-02.5B: atalhos 1–8 (vínculos com itens reais, sem cópia) e a tela visual do inventário e da fabricação na
## cena: arrastar e soltar (mover, trocar, empilhar, transferir, equipar, vestir, largar, pegar do chão), dividir,
## usar, menus só com ações possíveis, fabricação, nada some nem duplica, e a janela cabendo sem cobrir os atalhos.


func _novo() -> PersonagemDados:
	var d := PersonagemDados.new()
	d.sorteador = func() -> float: return 0.999
	return d


func _slot(inv: Inventario, id: String) -> int:
	for i in inv.tamanho:
		if inv.slots[i] != null and str(inv.slots[i]["id"]) == id:
			return i
	return -1


func _somas(invs: Array) -> Dictionary:
	var t: Dictionary = {}
	for inv in invs:
		for x in (inv as Inventario).slots:
			if x != null:
				t[str(x["id"])] = int(t.get(str(x["id"]), 0)) + int(x["quantidade"])
	return t


func _tecla(k: int) -> void:
	for p in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = p
		Input.parse_input_event(ev)
		await frames(2)


func rodar() -> void:
	Controles.arquivo = "user://teste_inv_visual.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Controles.arquivo))
	_atalhos()
	await _cena()


func _atalhos() -> void:
	checa(Atalhos.aceita("machado") and Atalhos.aceita("bandagem") and Atalhos.aceita("capuz") and not Atalhos.aceita("madeira"),
		"aceita ferramenta, consumível e vestível; recusa material")
	var dados_pedra: Dictionary = Itens.dados("pedra")
	dados_pedra["arremessavel"] = true
	checa(not Atalhos.aceita("pedra"), "arremessável não entra nos atalhos")
	dados_pedra.erase("arremessavel")
	var d := _novo()
	var inv: Inventario = d.inventario
	inv.adicionar_parcial("machado", 1)
	inv.adicionar_parcial("bandagem", 3)
	inv.adicionar_parcial("madeira", 2)
	var im: int = _slot(inv, "machado")
	var ib: int = _slot(inv, "bandagem")
	checa(d.atalhos.vincular(0, inv, im) == "" and d.atalhos.vincular(1, inv, ib) == "", "vincula machado (1) e bandagem (2)")
	checa(d.atalhos.vincular(2, inv, _slot(inv, "madeira")) != "", "madeira recusada")
	checa(str(d.atalhos.vinculos[0]["uid"]) == str(inv.slots[im]["uid"]) and str(d.atalhos.vinculos[1]["uid"]) == "",
		"individual pelo uid, empilhável pelo id (sem cópia do item)")
	inv.mover(im, 14)
	checa(int(d.atalhos.estado(0, inv)["slot"]) == 14, "item movido na mochila: o atalho acompanha")
	inv.adicionar_parcial("bandagem", 2)
	checa(int(d.atalhos.estado(1, inv)["qtd"]) == 5, "quantidade atualiza sozinha (soma das pilhas)")
	d.atalhos.vincular(5, inv, 14)
	checa(d.atalhos.vinculos[0].is_empty() and str(d.atalhos.vinculos[5]["id"]) == "machado", "um vínculo por item: o atalho antigo solta")
	d.atalhos.trocar(5, 0)
	checa(str(d.atalhos.vinculos[0]["id"]) == "machado" and d.atalhos.vinculos[5].is_empty(), "reordenar (trocar 6 ↔ 1)")
	var salvo: Array = d.atalhos.para_dict()
	var d2 := _novo()
	d2.atalhos.de_dict(salvo)
	checa(d2.atalhos.para_dict() == salvo and JSON.parse_string(JSON.stringify(salvo)) != null, "serializa em JSON e volta igual")
	checa(d.para_dict().has("atalhos"), "atalhos vão no para_dict do personagem")
	inv.remover("bandagem", 5)
	var eb: Dictionary = d.atalhos.estado(1, inv)
	checa(not bool(eb["disponivel"]) and int(eb["qtd"]) == 0 and not d.atalhos.vinculos[1].is_empty(), "empilhável acabou: indisponível, vínculo fica")
	inv.retirar(_slot(inv, "machado"))
	checa(d.atalhos.vinculos[0].is_empty(), "individual saiu da mochila: o vínculo é desfeito")
	d.atalhos.remover(1)
	checa(d.atalhos.vinculos[1].is_empty(), "remover vínculo")


func _cena() -> void:
	var cena: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await fisica(20)
	var tela: TelaInventario = cena.get_node("TelaInventario")
	var hud: HudJogo = cena.get_node("HudJogo")
	var j: Jogador = cena.get_node("Jogador")
	var d: PersonagemDados = Jogadores.dados_de(j)
	var inv: Inventario = d.inventario
	var bau: Conteiner3D = cena.get_node("Sobrevivencia/BauTeste")
	checa(tela != null and not cena.has_node("TelaInventarioTeste"), "a tela visual substitui a provisória")
	checa(not cena.get_node("PainelDev").visible and tela.find_children("*", "SpinBox", true, false).is_empty(),
		"ferramentas artificiais fora do inventário normal (no painel DEV, Ctrl+F5, desde a C4)")
	for i in inv.tamanho:
		inv.slots[i] = null
	inv.equipado = -1
	inv.adicionar_parcial("madeira", 6)
	inv.adicionar_parcial("pedra", 5)
	inv.adicionar_parcial("machado", 1)
	inv.adicionar_parcial("bandagem", 2)
	inv.adicionar_parcial("capuz", 1)
	j.global_position = Vector3(-1.5, 0.1, 8.4)           # ao alcance do baú e do armário
	await fisica(3)
	tela.abrir(bau)
	await frames(3)
	checa(tela.visible and tela.conteiner == bau, "abre com o contêiner")
	var antes: Dictionary = _somas([inv, bau.inventario])
	var M := func(i: int) -> Dictionary: return {"tipo": "inv", "dono": "mochila", "i": i}
	var C := func(i: int) -> Dictionary: return {"tipo": "inv", "dono": "conteiner", "i": i}
	var im: int = _slot(inv, "madeira")
	# mover, trocar, empilhar
	tela.soltar(M.call(im), M.call(12))
	checa(inv.slots[im] == null and str(inv.slots[12]["id"]) == "madeira", "arrastar para vazio: move")
	var ip: int = _slot(inv, "pedra")
	tela.soltar(M.call(12), M.call(ip))
	checa(str(inv.slots[ip]["id"]) == "madeira" and str(inv.slots[12]["id"]) == "pedra", "arrastar sobre outro item: troca")
	inv.dividir(ip, 2)
	var outra: int = -1
	for i in inv.tamanho:
		if i != ip and inv.slots[i] != null and str(inv.slots[i]["id"]) == "madeira":
			outra = i
	tela.soltar(M.call(outra), M.call(ip))
	checa(inv.slots[outra] == null and int(inv.slots[ip]["quantidade"]) == 6, "arrastar sobre o mesmo item: empilha")
	# transferir para o contêiner e de volta
	tela.soltar(M.call(12), C.call(9))
	var ic: int = _slot(bau.inventario, "pedra")
	checa(_slot(inv, "pedra") < 0 and ic >= 0, "mochila → contêiner")
	tela.soltar(C.call(ic), M.call(12))
	checa(int(inv.slots[12]["quantidade"]) == 5, "contêiner → mochila")
	# dividir pelo menu
	var ops: Array = tela.acoes(M.call(ip))
	var nomes: Array = ops.map(func(o: Array) -> String: return str(o[0]))
	checa(nomes.has("Dividir…") and not nomes.has("Usar") and not nomes.any(func(t: String) -> bool: return t.begins_with("Pôr no atalho")),
		"menu da madeira: dividir sim; usar e atalho não (%s)" % ", ".join(nomes))
	var opb: Array = tela.acoes(M.call(_slot(inv, "bandagem"))).map(func(o: Array) -> String: return str(o[0]))
	checa(opb.any(func(t: String) -> bool: return t.begins_with("Usar")) and not opb.has("Equipar na mão"), "menu da bandagem: usar, sem equipar")
	checa(_somas([inv, bau.inventario]) == antes, "nada sumiu nem duplicou (mover, trocar, empilhar, transferir)")
	# equipar e vestir arrastando
	var ix: int = _slot(inv, "machado")
	checa(not tela.pode_soltar(M.call(ix), {"tipo": "encaixe", "enc": "cabeca"}) and not tela.pode_soltar(M.call(ix), {"tipo": "encaixe", "enc": "tronco"}),
		"machado não vai na cabeça nem num encaixe futuro")
	tela.soltar(M.call(ix), {"tipo": "encaixe", "enc": "mao"})
	checa(inv.equipado == ix, "arrastar para a mão: equipa")
	tela.soltar({"tipo": "encaixe", "enc": "mao"}, M.call(ix))
	checa(inv.equipado == -1, "arrastar da mão para a mochila: desequipa")
	tela.soltar(M.call(_slot(inv, "capuz")), {"tipo": "encaixe", "enc": "cabeca"})
	checa(not inv.acessorios["cabeca"].is_empty() and _slot(inv, "capuz") < 0, "arrastar o capuz para a cabeça: veste")
	tela.soltar({"tipo": "encaixe", "enc": "cabeca"}, M.call(0))
	checa(inv.acessorios["cabeca"].is_empty() and _slot(inv, "capuz") >= 0, "arrastar da cabeça para a mochila: tira")
	# atalhos pela tela
	tela.soltar(M.call(_slot(inv, "machado")), {"tipo": "atalho", "n": 2})
	checa(str(d.atalhos.vinculos[2].get("id", "")) == "machado", "arrastar da mochila para o atalho 3: vincula")
	checa(not tela.pode_soltar(M.call(ip), {"tipo": "atalho", "n": 0}), "madeira não pode ir para atalho")
	tela.soltar({"tipo": "atalho", "n": 2}, {"tipo": "atalho", "n": 0})
	checa(str(d.atalhos.vinculos[0].get("id", "")) == "machado" and d.atalhos.vinculos[2].is_empty(), "reordenar atalhos arrastando")
	tela.soltar(M.call(_slot(inv, "bandagem")), {"tipo": "atalho", "n": 1})
	hud.atualizar_agora(d)
	checa(hud.atalhos[0]._icone.texture == Itens.icone("machado") and hud.atalhos[1]._qtd.text == "2", "HUD: atalhos mostram ícone e quantidade")
	tela.fechar()
	Interacoes.usar_atalho(j, 0)
	checa(inv.id_equipado() == "machado", "tecla 1: equipa o machado")
	Interacoes.usar_atalho(j, 0)
	checa(inv.id_equipado() == "", "tecla 1 de novo: desequipa")
	d.vida = d.vida_max * 0.5
	var vida0: float = d.vida
	Interacoes.usar_atalho(j, 1)
	checa(inv.contar("bandagem") == 1, "tecla 2: usa uma bandagem (vida %.0f → %.0f)" % [vida0, d.vida])
	var escolhida: Array = []
	Interacoes.abrir_menu.call([Interativo.opcao("A", func() -> void: escolhida.append(1)), Interativo.opcao("B", func() -> void: escolhida.append(2))])
	await frames(2)
	await _tecla(KEY_2)
	checa(inv.contar("bandagem") == 1 and escolhida == [2], "com um menu aberto, a tecla 2 escolhe a opção e não aciona o atalho")
	tela.abrir()
	await _tecla(KEY_2)
	checa(inv.contar("bandagem") == 1, "com o inventário aberto, a tecla 2 não usa o item")
	tela.fechar()
	await _tecla(KEY_2)
	checa(inv.contar("bandagem") == 0, "tecla 2 de verdade (controlador): usa a última bandagem")
	hud.atualizar_agora(d)
	checa(hud.atalhos[1]._icone.modulate.a < 0.5 and not d.atalhos.vinculos[1].is_empty(), "HUD: atalho sem o item fica apagado, vínculo fica")
	# chão: largar e pegar
	tela.abrir()
	await frames(2)
	var antes_chao: int = inv.contar("madeira")
	tela.soltar(M.call(_slot(inv, "madeira")), {"tipo": "chao_area"})
	await fisica(3)
	tela._atualizar()
	checa(inv.contar("madeira") == 0 and tela._chao_nos.any(func(n: Node) -> bool: return str(n.call("id")) == "madeira"),
		"soltar no painel do chão: larga, e o item aparece em \"Chão\"")
	var k: int = tela._chao_nos.find(tela._chao_nos.filter(func(n: Node) -> bool: return str(n.call("id")) == "madeira")[0])
	tela.soltar({"tipo": "chao", "k": k}, M.call(inv.slots.find(null)))
	await frames(2)
	checa(inv.contar("madeira") == antes_chao, "arrastar do chão para a mochila: pega tudo")
	# fabricação
	tela._trocar_aba(1)
	tela.selecionar_receita("machado")
	await frames(2)
	checa(not tela._btn_fabricar.disabled and tela._rec_materiais.get_child_count() == 2, "machado: materiais listados e Fabricar habilitado")
	var mad0: int = inv.contar("madeira")
	tela.fabricar()
	checa(inv.contar("machado") == 2 and inv.contar("madeira") == mad0 - 4, "Fabricar usa Inventario.fabricar (4 madeiras → machado)")
	tela.selecionar_receita("soro")
	await frames(2)
	checa(tela._btn_fabricar.disabled and tela._rec_texto.text.contains("falta"), "soro sem a habilidade: requisito em falta, botão desabilitado")
	d.habilidades.append("preparar_remedios")
	tela.selecionar_receita("soro")
	checa(not str(tela.analise()["motivo"]).contains("sabe"), "com a habilidade do personagem (não de caixa de teste) o requisito some")
	Itens.bancada_ate = Time.get_ticks_msec() + 60000
	tela.selecionar_receita("cama")
	checa(tela._rec_texto.text.contains("bancada"), "desconto da bancada aparece")
	Itens.bancada_ate = 0
	tela._busca.text = "pica"
	tela._sujo = true
	tela._atualizar()
	var vis: Array = tela._botoes_receita.keys().filter(func(id: String) -> bool: return (tela._botoes_receita[id] as Button).visible)
	checa(vis == ["picareta"], "busca por nome (%s)" % str(vis))
	tela._busca.text = ""
	tela._trocar_aba(0)
	# revisão visual: prévia do arraste centrada no cursor, destino válido/inválido, mouse + 1–8 vincula
	tela.abrir()
	await process_frame
	inv.adicionar_parcial("pedra", 2)
	var sp: SlotItem = tela._slots_mochila[_slot(inv, "pedra")]
	var prev: Control = sp.criar_previa()
	var tr: TextureRect = prev.get_child(1)
	checa(tr.position.is_equal_approx(-tr.size * 0.5) and tr.size.x > sp.size.x * 0.5 and tr.size.x <= sp.size.x * tela.escala_efetiva,
		"prévia do arraste: ícone centrado no cursor e no tamanho do slot (%s)" % str(tr.size))
	prev.free()
	var vazio_m: SlotItem = tela._slots_mochila[inv.slots.find(null)]
	tela.marcar_alvo(vazio_m, true)
	var ok_v: bool = vazio_m._alvo == SlotItem.ALVO_VALIDO
	tela.marcar_alvo(tela._slots_encaixe["cabeca"], false)
	checa(ok_v and vazio_m._alvo == SlotItem.ALVO_NENHUM and tela._slots_encaixe["cabeca"]._alvo == SlotItem.ALVO_INVALIDO
		and not tela.pode_soltar({"tipo": "inv", "dono": "mochila", "i": _slot(inv, "pedra")}, {"tipo": "encaixe", "enc": "cabeca"}),
		"destino do arraste: válido e inválido destacados, um por vez")
	tela._slots_encaixe["cabeca"].destacar(SlotItem.ALVO_NENHUM)
	tela._alvo = null
	checa(tela._slots_encaixe["tronco"].tooltip_text.contains("em breve") and tela._slots_encaixe["tronco"]._glifo.tipo == "tronco"
		and tela._slots_encaixe["cabeca"].tooltip_text == "Cabeça", "encaixes: glifo próprio, nome ao passar o mouse, futuros marcados")
	d.atalhos.remover(7)
	inv.adicionar_parcial("agua_limpa", 1)
	tela.focar({"tipo": "inv", "dono": "mochila", "i": _slot(inv, "agua_limpa")})
	var ev := InputEventAction.new()
	ev.action = "atalho_8"
	ev.pressed = true
	tela._unhandled_input(ev)
	checa(str(d.atalhos.vinculos[7].get("id", "")) == "agua_limpa", "mouse sobre o item + tecla 8 vincula ao atalho 8")
	tela.desfocar({"tipo": "inv", "dono": "mochila", "i": _slot(inv, "agua_limpa")})
	await _revisao2(cena, tela, hud, j, d)
	await _revisao3(cena, tela, hud, j, d)
	await _revisao4(cena, tela, hud, j, d)
	await _revisao5(cena, tela, j, d)
	# janela: cabe e não cobre os atalhos, em 3 resoluções × 5 escalas
	for res in [Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(2560, 1440)]:
		root.size = res
		var falhas: Array = []
		var menor: float = 9.0
		for e in EscalaInterface.OPCOES:
			EscalaInterface.valor = e
			await frames(3)
			var r: Rect2 = tela.retangulo()
			var vp: Rect2 = tela.get_viewport().get_visible_rect()
			var atal: Rect2 = (hud.raiz.get_node("Atalhos") as Control).get_global_rect()
			menor = minf(menor, tela.escala_efetiva)
			if not vp.grow(-TemaAfterkin.MARGEM * e * 0.99 + 1.0).encloses(r):
				falhas.append("%d%%: fora da tela %s" % [roundi(e * 100), str(r)])
			elif r.intersects(atal):
				falhas.append("%d%%: cobre os atalhos" % roundi(e * 100))
		checa(falhas.is_empty() and menor * TemaAfterkin.FONTE_PEQUENA >= 11.0,
			"%dx%d, escalas 80–150%%: janela dentro da margem, sem cobrir os atalhos, menor fonte %.1f px %s" % [res.x, res.y, menor * TemaAfterkin.FONTE_PEQUENA, str(falhas)])
	EscalaInterface.valor = 1.0
	root.size = Vector2i(1920, 1080)
	await frames(2)
	checa(perto(tela.escala_efetiva, 1.0, 0.001), "1920×1080 a 100%: sem redução")
	cena.queue_free()
	await frames(2)


## Revisão 2 da 02.5B: dica flutuante, atalhos direto na HUD, armazenamento externo (chão + contêineres), rodinha
## sem zoom e mochilas (15 / 20 / 27 / 40 espaços, cadeados, conteúdo que vai junto).
func _revisao2(cena: Node, tela: TelaInventario, hud: HudJogo, j: Jogador, d: PersonagemDados) -> void:
	var inv: Inventario = d.inventario
	var M := func(i: int) -> Dictionary: return {"tipo": "inv", "dono": "mochila", "i": i}
	tela.abrir()
	await frames(3)
	# dica: 1 s parado; some ao sair e ao clicar; não volta sem sair e entrar; não aparece com o menu
	var ip: int = _slot(inv, "pedra")
	var o: Dictionary = M.call(ip)
	var sl: SlotItem = tela._slots_mochila[ip]
	tela.focar(o, false, sl)
	tela._process(0.3)
	var cedo: bool = tela.dica_visivel()
	tela._process(0.6)
	checa(not cedo and tela.dica_visivel(), "dica: só depois do tempo parado sobre o item")
	var rd: Rect2 = tela._dica.get_global_rect()
	checa(not rd.intersects(sl.get_global_rect()) and tela.get_viewport().get_visible_rect().encloses(rd),
		"dica ao lado do item, sem cobri-lo, dentro da tela")
	checa(tela._dica_nome.text == Itens.nome("pedra") and tela._dica_vals[0].text == str(inv.slots[ip]["quantidade"]),
		"dica: nome e quantidade do item")
	tela.focar(o, true, sl)
	tela._process(1.5)
	checa(not tela.dica_visivel(), "clicou: a dica some e não volta enquanto o mouse fica")
	tela.desfocar(o)
	tela.focar(o, false, sl)
	tela._process(1.1)
	checa(tela.dica_visivel(), "saiu e voltou: a dica aparece de novo depois de 1 s")
	tela.desfocar(o)
	checa(not tela.dica_visivel(), "saiu do item: a dica some na hora")
	tela.focar(o, false, sl)
	tela.menu(o, Vector2(400, 300))
	tela._process(1.5)
	checa(not tela.dica_visivel(), "com o menu de ações aberto, sem dica")
	tela._menu.hide()
	tela.desfocar(o)
	tela.focar({"tipo": "chao", "k": 0}, false, tela._slots_chao[0])
	tela._process(1.1)
	var chao_ok: bool = tela._chao_nos.is_empty() != tela.dica_visivel()
	tela.desfocar({"tipo": "chao", "k": 0})
	tela.focar({"tipo": "encaixe", "enc": "mao"}, false, tela._slots_encaixe["mao"])
	tela._process(1.1)
	checa(chao_ok and not tela.dica_visivel(), "dica também no chão; encaixe vazio não tem dica")
	tela.desfocar({"tipo": "encaixe", "enc": "mao"})
	# atalhos: os slots da própria HUD recebem o arraste (sem mudar a HUD)
	await frames(2)
	var ra: Rect2 = hud.atalhos[4].get_global_rect()
	checa(tela._camada_atalhos.visible and tela._slots_atalho[4].get_global_rect().is_equal_approx(ra) and hud.atalhos[4].get_global_rect() == ra,
		"atalhos: alvos invisíveis exatamente sobre os da HUD, que não muda")
	inv.adicionar_parcial("bandagem", 2)
	d.atalhos.remover(4)
	var dado: Dictionary = {"de": M.call(_slot(inv, "bandagem"))}
	checa(tela._slots_atalho[4]._can_drop_data(Vector2.ZERO, dado), "arrastar da mochila sobre o atalho 5 da HUD: aceito")
	tela._slots_atalho[4]._drop_data(Vector2.ZERO, dado)
	checa(str(d.atalhos.vinculos[4].get("id", "")) == "bandagem", "soltar no atalho 5 da HUD: vincula")
	checa(not tela._slots_atalho[3]._can_drop_data(Vector2.ZERO, {"de": M.call(ip)}), "material recusado no atalho da HUD")
	tela._slots_atalho[3]._drop_data(Vector2.ZERO, {"de": {"tipo": "atalho", "n": 4}})
	checa(str(d.atalhos.vinculos[3].get("id", "")) == "bandagem" and d.atalhos.vinculos[4].is_empty(), "reordenar direto na HUD")
	tela.soltar({"tipo": "atalho", "n": 3}, M.call(0))
	checa(d.atalhos.vinculos[3].is_empty() and inv.contar("bandagem") == 2, "arrastar do atalho para a mochila: só desfaz o vínculo")
	# armazenamento: chão por padrão, um ícone por contêiner ao alcance, escolha individual
	var bau: Conteiner3D = cena.get_node("Sobrevivencia/BauTeste")
	var arm: Conteiner3D = cena.get_node("Sobrevivencia/ArmarioTeste")
	tela.fechar()
	tela.abrir()
	await frames(2)
	checa(tela.conteiner == null and tela._botao_chao.button_pressed and tela._vista_chao.visible, "ao abrir: o chão já vem escolhido")
	checa(tela._armazens.has(bau) and tela._armazens.has(arm) and tela._botoes_armazem.size() == tela._armazens.size(),
		"um ícone por contêiner ao alcance (%d)" % tela._armazens.size())
	var k_arm: int = tela._armazens.find(arm)
	tela._botoes_armazem[k_arm].pressed.emit()
	checa(tela.conteiner == arm and tela._botoes_armazem[k_arm].button_pressed and not tela._botao_chao.button_pressed
		and tela._titulo_armazem.text == "ARMÁRIO" and tela._botoes_armazem[k_arm].tooltip_text == "Armário",
		"escolher o armário: destacado, título e nome ao passar o mouse")
	var antes: Dictionary = _somas([inv, bau.inventario, arm.inventario])
	tela.soltar(M.call(_slot(inv, "bandagem")), {"tipo": "inv", "dono": "conteiner", "i": arm.inventario.slots.find(null)})
	checa(arm.inventario.contar("bandagem") == 2 and _somas([inv, bau.inventario, arm.inventario]) == antes, "guardar no armário escolhido, sem perda")
	tela.selecionar_armazem(bau)
	checa(tela.conteiner == bau and tela._botoes_armazem[tela._armazens.find(bau)].button_pressed, "trocar para o baú")
	j.global_position = Vector3(6.0, 0.1, 0.0)
	await fisica(3)
	tela._atualizar_armazens()
	tela._atualizar()
	checa(tela.conteiner == null and tela._botoes_armazem.is_empty() and tela._botao_chao.button_pressed,
		"andou para longe: os ícones somem e volta ao chão")
	tela.selecionar_armazem(arm)
	checa(tela.conteiner == null, "longe demais: não escolhe")
	j.global_position = Vector3(-1.5, 0.1, 8.4)
	await fisica(3)
	tela._atualizar_armazens()
	checa(tela._armazens.has(arm), "voltou: os contêineres reaparecem")
	# rodinha: nunca dá zoom com a tela aberta (lista, vazio, fim da rolagem); volta ao fechar
	var cam: CameraRig = cena.get_node("CameraRig")
	var z0: float = cam.distancia_alvo
	for pos in [tela.retangulo().get_center(), Vector2(5, 5), hud.atalhos[0].get_global_rect().get_center()]:
		for b in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			for p in [true, false]:
				var ev := InputEventMouseButton.new()
				ev.button_index = b
				ev.pressed = p
				ev.position = pos
				ev.global_position = pos
				Input.parse_input_event(ev)
		await frames(2)
	var z_aberto: float = cam.distancia_alvo
	tela.fechar()
	await frames(1)
	var ev2 := InputEventMouseButton.new()
	ev2.button_index = MOUSE_BUTTON_WHEEL_UP
	ev2.pressed = true
	Input.parse_input_event(ev2)
	await frames(2)
	_soltar_rodinha(MOUSE_BUTTON_WHEEL_UP)
	checa(perto(z_aberto, z0, 0.001) and not perto(cam.distancia_alvo, z0, 0.001),
		"rodinha: sem zoom com o inventário aberto (%.2f → %.2f); fechado, zoom normal (%.2f)" % [z0, z_aberto, cam.distancia_alvo])
	# mochilas: 15 do corpo, cadeados, liberar e trancar ao vestir e tirar
	tela.abrir()
	await frames(2)
	for i in inv.tamanho:
		inv.slots[i] = null
	inv.equipado = -1
	inv.adicionar_parcial("pedra", 3)
	tela._atualizar()
	checa(inv.tamanho == 15 and tela._slots_mochila[15]._estado == "bloqueado" and tela._slots_mochila[39]._glifo.tipo == "cadeado"
		and tela._slots_mochila[14]._estado != "bloqueado", "sem mochila: 15 espaços, os outros com cadeado")
	checa(not tela.pode_soltar(M.call(_slot(inv, "pedra")), M.call(15)), "slot com cadeado não recebe item")
	checa(tela._peso.text.contains("/ 30 kg"), "sem mochila: 30 kg (%s)" % tela._peso.text)
	inv.adicionar_parcial("mochila_2", 1)
	tela.soltar(M.call(_slot(inv, "mochila_2")), {"tipo": "encaixe", "enc": "costas"})
	tela._atualizar()
	checa(inv.tamanho == 27 and tela._slots_mochila[26]._estado != "bloqueado" and tela._slots_mochila[27]._estado == "bloqueado"
		and tela._peso.text.contains("/ 70 kg") and tela._ocupados.text.ends_with("/ 27"), "vestiu a mochila 2: 27 espaços, 70 kg, cadeados a partir do 28º")
	tela.soltar(M.call(_slot(inv, "pedra")), M.call(20))
	checa(str(inv.slots[20]["id"]) == "pedra", "item no espaço da mochila")
	tela.soltar({"tipo": "encaixe", "enc": "costas"}, {"tipo": "chao_area"})
	await fisica(3)
	tela._atualizar_armazens()
	tela._atualizar()
	var no_m: Node = null
	for n in tela._armazens:
		if not n is Conteiner3D:
			no_m = n
	checa(inv.tamanho == 15 and inv.contar("pedra") == 0 and no_m != null, "largou a mochila cheia: some do corpo e vira armazenamento no chão")
	tela.selecionar_armazem(no_m)
	checa(tela.conteiner == no_m and tela._slots_conteiner[20 - 15]._id == "pedra", "abrir a mochila no chão mostra o que tem dentro")
	tela.soltar({"tipo": "inv", "dono": "conteiner", "i": 5}, M.call(0))
	checa(inv.contar("pedra") == 3, "tirar da mochila no chão para o corpo")
	tela.selecionar_armazem(null)


## Revisão 3 da 02.5B: dica em 0,75 s, I/Tab, posição exata, auto-organizar, grade contínua, vestir mochila de fora.
func _revisao3(cena: Node, tela: TelaInventario, hud: HudJogo, j: Jogador, d: PersonagemDados) -> void:
	var inv: Inventario = d.inventario
	var M := func(i: int) -> Dictionary: return {"tipo": "inv", "dono": "mochila", "i": i}
	var C := func(i: int) -> Dictionary: return {"tipo": "inv", "dono": "conteiner", "i": i}
	var bau: Conteiner3D = cena.get_node("Sobrevivencia/BauTeste")
	tela.abrir()
	await frames(2)
	inv.slots[3] = Itens.instancia("pedra", 2)
	var o: Dictionary = M.call(3)
	tela.focar(o, false, tela._slots_mochila[3])
	tela._process(0.4)
	var cedo: bool = tela.dica_visivel()
	tela._process(0.15)
	checa(not cedo and tela.dica_visivel(), "dica depois de 0,5 s (revisão 5)")
	tela.desfocar(o)
	# I (inventário) e B (fabricação), desde 09/12/2026; Tab fica livre
	tela.fechar()
	await frames(2)
	await _tecla(KEY_B)
	var t1: bool = tela.visible and tela.aba == 1
	await _tecla(KEY_I)
	var t2: bool = tela.visible and tela.aba == 0
	await _tecla(KEY_I)
	var t3: bool = not tela.visible
	await _tecla(KEY_I)
	var t4: bool = tela.visible and tela.aba == 0
	await _tecla(KEY_B)
	var t5: bool = tela.visible and tela.aba == 1
	await _tecla(KEY_B)
	checa(t1 and t2 and t3 and t4 and t5 and not tela.visible, "B abre a fabricação, I o inventário, troca de aba e a tecla da aba atual fecha (%s)" % str([t1, t2, t3, t4, t5]))
	await _tecla(KEY_B)
	tela._busca.grab_focus()
	await _tecla(KEY_I)
	await _tecla(KEY_B)
	checa(tela.visible and tela.aba == 1, "digitando na pesquisa: B e I não trocam nem fecham")
	tela._busca.release_focus()
	var cam: CameraRig = cena.get_node("CameraRig")
	var z0: float = cam.distancia_alvo
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_WHEEL_DOWN
	ev.pressed = true
	Input.parse_input_event(ev)
	await frames(2)
	_soltar_rodinha(MOUSE_BUTTON_WHEEL_DOWN)
	checa(perto(cam.distancia_alvo, z0, 0.001), "rodinha sem zoom com a fabricação aberta")
	await _tecla(KEY_I)
	# posição exata
	for i in inv.tamanho:
		inv.slots[i] = null
	inv.equipado = -1
	ItemNoChao3D.largar(cena, j.global_position + Vector3(0.3, 0, 0.3), "galho", 2)
	await fisica(3)
	tela._atualizar()
	var k: int = -1
	for n in tela._chao_nos.size():
		if str(tela._chao_nos[n].call("id")) == "galho":
			k = n
	tela.soltar({"tipo": "chao", "k": k}, M.call(9))
	checa(str(inv.slots[9]["id"]) == "galho" and inv.slots[0] == null, "do chão para um slot vazio: fica nesse slot")
	tela.selecionar_armazem(bau)
	var ip: int = bau.inventario.slots.find(null)
	bau.inventario.slots[ip] = Itens.instancia("pano", 2)
	tela.soltar(C.call(ip), M.call(11))
	checa(str(inv.slots[11]["id"]) == "pano", "do contêiner para um slot vazio: fica nesse slot")
	var livre: int = bau.inventario.slots.find(null)
	tela.soltar(M.call(9), C.call(livre))
	checa(str(bau.inventario.slots[livre]["id"]) == "galho", "da mochila para um slot vazio do contêiner: fica nesse slot")
	tela.soltar(M.call(11), C.call(livre))
	checa(str(bau.inventario.slots[livre]["id"]) == "pano" and str(inv.slots[11]["id"]) == "galho", "sobre outro item de outro inventário: troca")
	inv.adicionar_parcial("capuz", 1)
	inv.vestir(_slot(inv, "capuz"), d.raca, d.forma)
	tela.soltar({"tipo": "encaixe", "enc": "cabeca"}, M.call(13))
	checa(str(inv.slots[13]["id"]) == "capuz", "do encaixe para um slot: fica nesse slot")
	# auto-organizar
	d.atalhos.vincular(6, inv, 13)
	var soma0: Dictionary = _somas([inv])
	tela._btn_organizar.pressed.emit()
	var buracos: bool = false
	for i in range(1, Inventario.SLOTS_BASE):
		buracos = buracos or (inv.slots[i] != null and inv.slots[i - 1] == null)
	checa(not buracos and _somas([inv]) == soma0 and str(inv.slots[int(d.atalhos.estado(6, inv)["slot"])]["id"]) == "capuz"
		and tela._btn_organizar.tooltip_text == "Auto-organizar", "botão Auto-organizar: sem buracos, nada some, atalho acompanha")
	# revisão 4: separação discreta entre os 15 do corpo e os da mochila
	checa(tela._slots_mochila[14].get_parent() != tela._slots_mochila[15].get_parent() and tela._slots_mochila.size() == Inventario.SLOTS_MAX
		and tela._slots_mochila[0].size.x >= 55.0, "corpo e mochila em grades separadas, 40 slots, slots maiores")
	# vestir mochila direto do chão, com os 15 do corpo cheios
	for i in inv.tamanho:
		inv.slots[i] = Itens.instancia("pedra", 1)
	inv.equipado = -1
	var c: Array = []
	c.resize(12)
	c[0] = Itens.instancia("pano", 3)
	var mochila_chao: ItemNoChao3D = ItemNoChao3D.largar(cena, j.global_position + Vector3(-0.3, 0, 0.3), "mochila_2", 1, {"conteudo": c})
	await fisica(3)
	tela._atualizar()
	k = tela._chao_nos.find(mochila_chao)
	checa(tela.pode_soltar({"tipo": "chao", "k": k}, {"tipo": "encaixe", "enc": "costas"})
		and not tela.pode_soltar({"tipo": "chao", "k": k}, {"tipo": "encaixe", "enc": "cabeca"}), "mochila do chão: aceita nas costas, não na cabeça")
	tela.soltar({"tipo": "chao", "k": k}, {"tipo": "encaixe", "enc": "costas"})
	await frames(2)
	checa(inv.tamanho == 27 and str(inv.slots[15]["id"]) == "pano" and int(inv.slots[15]["quantidade"]) == 3 and inv.contar("pedra") == 15
		and not is_instance_valid(mochila_chao), "vestir do chão com o corpo cheio: veste com o conteúdo, sai do chão")
	var m1: ItemNoChao3D = ItemNoChao3D.largar(cena, j.global_position + Vector3(0.3, 0, -0.3), "mochila_1", 1)
	await fisica(3)
	tela._atualizar()
	tela.soltar({"tipo": "chao", "k": tela._chao_nos.find(m1)}, {"tipo": "encaixe", "enc": "costas"})
	await fisica(3)
	tela._atualizar_armazens()
	var velha: Node = null
	for n in tela._armazens:
		if n.has_method("inventario_mochila") and str(n.call("id")) == "mochila_2" and (n.call("inventario_mochila") as Inventario).contar("pano") > 0:
			velha = n
	checa(inv.tamanho == 20 and velha != null and (velha.call("inventario_mochila") as Inventario).contar("pano") == 3 and inv.contar("pano") == 0,
		"trocar pela do chão: a antiga fica no chão com o conteúdo")
	# do contêiner
	var ib: int = bau.inventario.slots.find(null)
	bau.inventario.slots[ib] = Itens.instancia("mochila_3", 1)
	tela.selecionar_armazem(bau)
	tela.soltar(C.call(ib), {"tipo": "encaixe", "enc": "costas"})
	checa(inv.tamanho == 40 and str(bau.inventario.slots[ib]["id"]) == "mochila_1", "vestir do contêiner: a antiga (vazia) volta para o lugar dela no baú")
	inv.slots[30] = Itens.instancia("galho", 1)
	tela.soltar(C.call(ib), {"tipo": "encaixe", "enc": "costas"})
	checa(inv.tamanho == 40 and str(bau.inventario.slots[ib]["id"]) == "mochila_1" and inv.contar("galho") == 1,
		"antiga com conteúdo, corpo cheio, vinda do baú: cancela sem mexer em nada")
	inv.slots[30] = null
	tela.selecionar_armazem(null)
	tela._atualizar()


## Revisão 4 da 02.5B: separação "Mochila: nome", desequipar direto para contêiner e chão, ícones de armazenamento
## como destino, soltar fora da janela, Shift + arrastar (1 unidade) e fabricar em quantidade.
func _revisao4(cena: Node, tela: TelaInventario, hud: HudJogo, j: Jogador, d: PersonagemDados) -> void:
	var inv: Inventario = d.inventario
	var M := func(i: int) -> Dictionary: return {"tipo": "inv", "dono": "mochila", "i": i}
	var C := func(i: int) -> Dictionary: return {"tipo": "inv", "dono": "conteiner", "i": i}
	var bau: Conteiner3D = cena.get_node("Sobrevivencia/BauTeste")
	var arm: Conteiner3D = cena.get_node("Sobrevivencia/ArmarioTeste")
	if not tela.visible:
		tela.abrir()
	tela._trocar_aba(0)
	await frames(2)
	for i in inv.tamanho:
		inv.slots[i] = null
	inv.equipado = -1
	tela._atualizar()
	checa(tela._sep_mochila.text == "Mochila: %s" % Itens.nome(str(inv.acessorios["costas"]["id"])) and tela._sep_mochila.get_theme_font_size("font_size") <= 13,
		"separação mostra só \"Mochila: nome\", em texto pequeno")
	bau.inventario.slots.fill(null)
	arm.inventario.slots.fill(null)
	tela._atualizar_armazens()
	var total0: Dictionary = {}
	# desequipar direto para o contêiner
	inv.adicionar_parcial("capuz", 1)
	inv.vestir(_slot(inv, "capuz"), d.raca, d.forma)
	tela.selecionar_armazem(bau)
	checa(tela.pode_soltar({"tipo": "encaixe", "enc": "cabeca"}, C.call(5)), "encaixe → slot do baú: destino válido")
	tela.soltar({"tipo": "encaixe", "enc": "cabeca"}, C.call(5))
	checa(str(bau.inventario.slots[5]["id"]) == "capuz" and (inv.acessorios["cabeca"] as Dictionary).is_empty() and inv.contar("capuz") == 0,
		"desequipar direto para o slot escolhido do baú, sem passar pela mochila")
	inv.slots[16] = Itens.instancia("pano", 2)
	var tam: int = inv.tamanho
	checa(not tela.pode_soltar({"tipo": "encaixe", "enc": "costas"}, C.call(6)), "mochila com conteúdo → baú: destino inválido")
	tela.soltar({"tipo": "encaixe", "enc": "costas"}, C.call(6))
	checa(inv.tamanho == tam and inv.contar("pano") == 2 and bau.inventario.slots[6] == null, "mochila com conteúdo: cancela sem mexer no equipamento")
	inv.slots[16] = null
	var mid: String = str(inv.acessorios["costas"]["id"])
	tela.soltar({"tipo": "encaixe", "enc": "costas"}, C.call(6))
	tela._atualizar()
	checa(inv.tamanho == 15 and str(bau.inventario.slots[6]["id"]) == mid and tela._sep_mochila.text == "Sem mochila equipada"
		and inv.capacidade_kg() == Inventario.CAPACIDADE_BASE_KG, "mochila vazia → baú; capacidade e separação atualizam na hora")
	inv.adicionar_parcial("machado", 1)
	inv.alternar_equipado(_slot(inv, "machado"))
	var uid: Variant = inv.slots[inv.equipado].get("uid")
	tela.soltar({"tipo": "encaixe", "enc": "mao"}, C.call(7))
	checa(inv.equipado == -1 and inv.contar("machado") == 0 and bau.inventario.slots[7] != null and bau.inventario.slots[7].get("uid") == uid,
		"ferramenta da mão direto para o baú, mesma identidade")
	# desequipar para o chão e para fora da janela
	tela.selecionar_armazem(null)
	inv.vestir_de_fora(bau.inventario.slots[6], d.raca, d.forma, true)
	bau.inventario.slots[6] = null
	inv.adicionar_parcial("capuz", 1)
	bau.inventario.slots[5] = null
	inv.vestir(_slot(inv, "capuz"), d.raca, d.forma)
	var n_chao: int = get_nodes_in_group_count("item_no_chao")
	tela.soltar({"tipo": "encaixe", "enc": "cabeca"}, {"tipo": "fora"})
	await fisica(2)
	checa((inv.acessorios["cabeca"] as Dictionary).is_empty() and inv.contar("capuz") == 0 and get_nodes_in_group_count("item_no_chao") == n_chao + 1,
		"encaixe solto fora da janela: largado no chão")
	inv.slots[2] = Itens.instancia("machado", 1, {"uid": "teste_uid_fora", "durabilidade": 0.5})
	tela.soltar(M.call(2), {"tipo": "fora"})
	await fisica(2)
	var largado: Node = null
	for n in tela.get_tree().get_nodes_in_group("item_no_chao"):
		if str((n.get("item") as Dictionary).get("uid", "")) == "teste_uid_fora":
			largado = n
	checa(inv.slots[2] == null and largado != null and is_equal_approx(float(largado.get("item")["durabilidade"]), 0.5),
		"item solto fora da janela: largado com identidade e condição")
	checa(not tela.pode_soltar({"tipo": "atalho", "n": 0}, {"tipo": "fora"}) and tela.has_node("Raiz") and _area_fora(tela) != null,
		"atalho solto fora não larga nada; o véu recebe o soltar")
	inv.slots[3] = Itens.instancia("bandagem", 2)
	d.atalhos.vincular(4, inv, 3)
	checa(tela.pode_soltar(M.call(3), {"tipo": "atalho", "n": 4}), "sobre o atalho da HUD continua vinculando")
	# ícones de armazenamento
	tela._atualizar_armazens()
	inv.slots[4] = Itens.instancia("pedra", 5)
	var sb: Dictionary = _somas([inv, bau.inventario, arm.inventario])
	checa(tela.pode_soltar(M.call(4), {"tipo": "armazem", "no": bau}), "ícone do baú: destino válido")
	tela.soltar(M.call(4), {"tipo": "armazem", "no": bau})
	checa(inv.slots[4] == null and bau.inventario.contar("pedra") == 5 and tela.conteiner == null, "soltar no ícone do baú: transfere sem escolher o baú antes")
	tela.selecionar_armazem(bau)
	tela.soltar(C.call(_slot(bau.inventario, "pedra")), {"tipo": "armazem", "no": arm})
	checa(bau.inventario.contar("pedra") == 0 and arm.inventario.contar("pedra") == 5 and _somas([inv, bau.inventario, arm.inventario]) == sb,
		"do baú para o ícone do armário: entre contêineres, nada some")
	checa(not tela.pode_soltar(C.call(0), {"tipo": "armazem", "no": bau}), "para o próprio contêiner: inválido")
	tela.selecionar_armazem(null)
	for i in arm.inventario.tamanho:
		if arm.inventario.slots[i] == null:
			arm.inventario.slots[i] = Itens.instancia("galho", 1)
	inv.slots[4] = Itens.instancia("pano", 3)
	checa(not tela.pode_soltar(M.call(4), {"tipo": "armazem", "no": arm}), "contêiner sem espaço: inválido")
	tela.soltar(M.call(4), {"tipo": "armazem", "no": arm})
	checa(int(inv.slots[4]["quantidade"]) == 3, "sem espaço para a quantidade: nada sai")
	arm.inventario.slots.fill(null)
	var n2: int = get_nodes_in_group_count("item_no_chao")
	tela.soltar(M.call(4), {"tipo": "chao_area"})
	await fisica(2)
	checa(inv.slots[4] == null and get_nodes_in_group_count("item_no_chao") == n2 + 1, "soltar no ícone do chão: larga")
	var bot: Button = tela._botoes_armazem[tela._armazens.find(bau)]
	var area: AreaSoltar = null
	for ch in bot.get_children():
		if ch is AreaSoltar:
			area = ch
	checa(area != null and area.mouse_filter == Control.MOUSE_FILTER_PASS, "o ícone recebe o arraste sem bloquear o clique")
	# Shift + arrastar: uma unidade
	inv.slots[5] = Itens.instancia("pedra", 6)
	inv.slots[6] = Itens.instancia("galho", 1)
	checa(tela.qtd_do_arraste(M.call(5), 1) == 1 and tela.qtd_do_arraste(M.call(5), 0) == 0 and tela.qtd_do_arraste(M.call(6), 1) == 0,
		"Shift no início do arraste: 1 unidade (pilha de 1: normal)")
	var prev: Control = tela._slots_mochila[5].criar_previa(1)
	var txt: Array = []
	for ch in prev.get_children():
		if ch is Label:
			txt.append((ch as Label).text)
	prev.free()
	checa(txt.has("1"), "a prévia mostra a quantidade arrastada")
	tela.soltar(M.call(5), M.call(8), 1)
	checa(int(inv.slots[5]["quantidade"]) == 5 and int(inv.slots[8]["quantidade"]) == 1, "Shift: uma unidade para o slot vazio; o resto fica")
	tela.soltar(M.call(5), M.call(8), 1)
	checa(int(inv.slots[5]["quantidade"]) == 4 and int(inv.slots[8]["quantidade"]) == 2, "Shift: empilha na pilha compatível")
	checa(not tela.pode_soltar(M.call(5), M.call(6), 1), "Shift sobre item diferente: inválido")
	tela.soltar(M.call(5), M.call(6), 1)
	checa(int(inv.slots[5]["quantidade"]) == 4 and str(inv.slots[6]["id"]) == "galho", "destino inválido: nenhuma unidade sai")
	tela.selecionar_armazem(bau)
	tela.soltar(M.call(5), C.call(0), 1)
	checa(int(inv.slots[5]["quantidade"]) == 3 and int(bau.inventario.slots[0]["quantidade"]) == 1, "Shift para o contêiner")
	tela.selecionar_armazem(null)
	tela.soltar(M.call(5), {"tipo": "armazem", "no": arm}, 1)
	checa(int(inv.slots[5]["quantidade"]) == 2 and arm.inventario.contar("pedra") == 1, "Shift para o ícone de armazenamento")
	var n3: int = get_nodes_in_group_count("item_no_chao")
	tela.soltar(M.call(5), {"tipo": "fora"}, 1)
	await fisica(2)
	checa(int(inv.slots[5]["quantidade"]) == 1 and get_nodes_in_group_count("item_no_chao") == n3 + 1, "Shift para fora: larga 1")
	var pilha: ItemNoChao3D = ItemNoChao3D.largar(cena, j.global_position + Vector3(0.2, 0, 0.2), "sucata", 4)
	await fisica(2)
	tela._atualizar()
	var kc: int = tela._chao_nos.find(pilha)
	checa(tela.qtd_do_arraste({"tipo": "chao", "k": kc}, 1) == 1, "Shift também no chão")
	tela.soltar({"tipo": "chao", "k": kc}, M.call(9), 1)
	checa(pilha.quantidade() == 3 and int(inv.slots[9]["quantidade"]) == 1 and str(inv.slots[9]["id"]) == "sucata", "Shift do chão: pega 1, o resto fica")
	tela.soltar({"tipo": "chao", "k": kc}, M.call(9), 0)
	checa(not is_instance_valid(pilha) or pilha.quantidade() == 0, "do chão sem Shift: pega a pilha inteira")
	tela.soltar(M.call(3), {"tipo": "atalho", "n": 5}, 1)
	checa(int(inv.slots[3]["quantidade"]) == 2 and str(d.atalhos.vinculos[5].get("id", "")) == "bandagem", "Shift sobre o atalho: só vincula, nada sai")
	# fabricar em quantidade
	tela._trocar_aba(1)
	tela.selecionar_receita("machado")
	await frames(1)
	tela.definir_qtd_fabricar(0)
	var q0: int = tela.qtd_fabricar
	tela.definir_qtd_fabricar(150)
	checa(q0 == 1 and tela.qtd_fabricar == 99 and tela._qtd_fab.text == "99", "quantidade presa entre 1 e 99")
	tela._qtd_fab.text = ""
	tela._ao_digitar_qtd("")
	var vazio_ok: bool = tela._qtd_fab.text == ""
	tela._confirmar_qtd()
	checa(vazio_ok and tela.qtd_fabricar == 1 and tela._qtd_fab.text == "1", "campo vazio enquanto edita; ao confirmar volta para 1")
	tela._qtd_fab.text = "a5x"
	tela._ao_digitar_qtd("a5x")
	checa(tela._qtd_fab.text == "5" and tela.qtd_fabricar == 5, "só aceita números")
	tela._qtd_fab.text = "250"
	tela._ao_digitar_qtd("250")
	checa(tela.qtd_fabricar == 99 and tela._qtd_fab.text == "99", "digitar acima de 99 ajusta para 99")
	tela.definir_qtd_fabricar(1)
	tela._qtd_fab.get_parent().get_child(2).pressed.emit()
	tela._qtd_fab.get_parent().get_child(2).pressed.emit()
	tela._qtd_fab.get_parent().get_child(0).pressed.emit()
	checa(tela.qtd_fabricar == 2, "botões − e + mudam de um em um")
	for i in inv.tamanho:
		inv.slots[i] = null
	inv.adicionar_parcial("madeira", 9)
	inv.adicionar_parcial("pedra", 7)
	tela._atualizar()
	var a: Dictionary = tela.analise()
	checa(int(a["materiais"][0]["exigido"]) == 8 and str(a["produz"]) == "2" and tela._rec_produz.text.contains("2") and not tela._btn_fabricar.disabled,
		"materiais, produção e botão atualizam com a quantidade")
	tela.definir_qtd_fabricar(3)
	tela._atualizar()
	var s0: Dictionary = _somas([inv])
	checa(tela._btn_fabricar.disabled, "faltando material para 3: botão desligado")
	tela.fabricar()
	checa(_somas([inv]) == s0, "fabricar sem material para a quantidade toda: nada gasta")
	tela.definir_qtd_fabricar(2)
	tela._atualizar()
	tela.fabricar()
	checa(inv.contar("machado") == 2 and inv.contar("madeira") == 1 and inv.contar("pedra") == 1, "fabrica 2 de uma vez")
	tela.selecionar_receita("totem")
	tela._atualizar()
	checa(tela._btn_fabricar.disabled and not bool(tela.analise()["pode"]), "totem em quantidade: recusado (um por jogador)")
	tela.definir_qtd_fabricar(1)
	tela._qtd_fab.grab_focus()
	await frames(1)
	await _tecla(KEY_B)
	checa(tela.visible and tela.aba == 1, "digitando a quantidade, I (a tecla da aba atual) não aciona nada")
	tela._qtd_fab.release_focus()
	tela._trocar_aba(0)
	tela._atualizar()


func get_nodes_in_group_count(g: String) -> int:
	return root.get_tree().get_nodes_in_group(g).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion()).size()


func _area_fora(tela: TelaInventario) -> AreaSoltar:
	for ch in tela.raiz.get_child(0).get_children():
		if ch is AreaSoltar and str((ch as AreaSoltar).origem.get("tipo", "")) == "fora":
			return ch
	return null


# ---------------------------------------------------------------------
# revisão 5: arraste REAL (eventos de mouse no viewport, como no jogo), não só a função interna
# ---------------------------------------------------------------------

func _centro(c: Control) -> Vector2:
	return c.get_global_transform_with_canvas() * (c.size * 0.5)


var _ultimo_mouse: Vector2 = Vector2.ZERO


func _evento_mouse(pos: Vector2, pressionado: Variant, mascara: int) -> void:
	var ev: InputEvent
	if pressionado == null:
		var mm := InputEventMouseMotion.new()
		mm.button_mask = mascara
		mm.relative = pos - _ultimo_mouse            # o Godot soma o 'relative' para começar o arraste
		ev = mm
	else:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		mb.pressed = bool(pressionado)
		mb.button_mask = mascara
		ev = mb
	(ev as InputEventMouse).position = pos
	(ev as InputEventMouse).global_position = pos
	_ultimo_mouse = pos
	Input.parse_input_event(ev)


## Arrasta de 'de' até 'para' com o mouse; devolve o destaque que o destino mostrou antes de soltar (0/1/2).
func _arrastar_real(de: Control, para: Control, shift: bool = false) -> int:
	if shift:
		var k := InputEventKey.new()
		k.keycode = KEY_SHIFT
		k.physical_keycode = KEY_SHIFT
		k.pressed = true
		Input.parse_input_event(k)
		await frames(1)
	var a: Vector2 = _centro(de)
	var b: Vector2 = _centro(para)
	_evento_mouse(a, null, 0)
	await frames(1)
	_evento_mouse(a, true, MOUSE_BUTTON_MASK_LEFT)
	await frames(1)
	for t in [0.05, 0.1, 0.3, 0.6, 0.9, 1.0]:
		_evento_mouse(a.lerp(b, t) + Vector2(0, 1) * (1.0 - t), null, MOUSE_BUTTON_MASK_LEFT)
		await frames(1)
	var alvo: Control = para
	for ch in para.get_children():
		if ch is AreaSoltar:
			alvo = ch
	var destaque: int = int(alvo.get("_alvo")) if alvo.get("_alvo") != null else -1
	_evento_mouse(b, false, 0)
	await frames(2)
	if shift:
		var k2 := InputEventKey.new()
		k2.keycode = KEY_SHIFT
		k2.physical_keycode = KEY_SHIFT
		k2.pressed = false
		Input.parse_input_event(k2)
		await frames(1)
	return destaque


func _revisao5(cena: Node, tela: TelaInventario, j: Jogador, d: PersonagemDados) -> void:
	var inv: Inventario = d.inventario
	var bau: Conteiner3D = cena.get_node("Sobrevivencia/BauTeste")
	var arm: Conteiner3D = cena.get_node("Sobrevivencia/ArmarioTeste")
	root.size = Vector2i(1920, 1080)
	j.global_position = Vector3(-1.5, 0.1, 8.4)
	await fisica(3)
	if not tela.visible:
		tela.abrir()
	tela._trocar_aba(0)
	for i in inv.tamanho:
		inv.slots[i] = null
	bau.inventario.slots.fill(null)
	arm.inventario.slots.fill(null)
	tela.selecionar_armazem(null)
	tela._atualizar_armazens()
	await frames(3)
	var ib: Button = tela._botoes_armazem[tela._armazens.find(bau)]
	var ia: Button = tela._botoes_armazem[tela._armazens.find(arm)]
	var area: AreaSoltar = null
	for ch in ib.get_children():
		if ch is AreaSoltar:
			area = ch
	checa(area != null and area.size.x >= ib.size.x - 0.5 and area.size.y >= ib.size.y - 0.5,
		"causa corrigida: a área de soltar cobre o ícone inteiro (era 0×0) %s" % str(area.size if area != null else Vector2.ZERO))
	inv.slots[0] = Itens.instancia("pedra", 5)
	tela._atualizar()
	var dq: int = await _arrastar_real(tela._slots_mochila[0], ib)
	checa(dq == 1 and inv.slots[0] == null and bau.inventario.contar("pedra") == 5 and tela.conteiner == null,
		"arraste real mochila → ícone do baú (chão escolhido): destaca e transfere")
	tela.selecionar_armazem(arm)
	arm.inventario.slots[2] = Itens.instancia("pano", 3)
	tela._atualizar()
	await frames(1)
	await _arrastar_real(tela._slots_conteiner[2], ib)
	checa(arm.inventario.slots[2] == null and bau.inventario.contar("pano") == 3 and tela.conteiner == arm,
		"arraste real armário escolhido → ícone do baú: transfere entre contêineres")
	inv.adicionar_parcial("capuz", 1)
	inv.vestir(_slot(inv, "capuz"), d.raca, d.forma)
	tela._atualizar()
	await frames(1)
	await _arrastar_real(tela._slots_encaixe["cabeca"], ib)
	checa((inv.acessorios["cabeca"] as Dictionary).is_empty() and bau.inventario.contar("capuz") == 1, "arraste real encaixe → ícone do baú")
	inv.slots[1] = Itens.instancia("galho", 6)
	tela._atualizar()
	await frames(1)
	await _arrastar_real(tela._slots_mochila[1], ia, true)
	checa(int(inv.slots[1]["quantidade"]) == 5 and arm.inventario.contar("galho") == 1, "arraste real com Shift → ícone do armário: só 1 unidade")
	for i in bau.inventario.tamanho:
		if bau.inventario.slots[i] == null:
			bau.inventario.slots[i] = Itens.instancia("sucata", 1)
	inv.slots[3] = Itens.instancia("lenha", 2)
	tela._atualizar()
	await frames(1)
	var dr: int = await _arrastar_real(tela._slots_mochila[3], ib)
	checa(dr == 2 and int(inv.slots[3]["quantidade"]) == 2, "baú cheio: ícone destacado como inválido e o item fica")
	var n0: int = get_nodes_in_group_count("item_no_chao")
	await _arrastar_real(tela._slots_mochila[3], tela._botao_chao)
	await fisica(2)
	checa(inv.slots[3] == null and get_nodes_in_group_count("item_no_chao") == n0 + 1, "arraste real → ícone do chão: larga")
	tela.selecionar_armazem(null)
	_evento_mouse(_centro(ia), true, MOUSE_BUTTON_MASK_LEFT)
	await frames(1)
	_evento_mouse(_centro(ia), false, 0)
	await frames(2)
	checa(tela.conteiner == arm, "clique real no ícone continua escolhendo o contêiner")
	inv.slots[4] = Itens.instancia("pedra", 2)
	tela._atualizar()
	await frames(1)
	var fora: Control = _area_fora(tela)
	var n1: int = get_nodes_in_group_count("item_no_chao")
	var rj: Rect2 = tela.retangulo()
	var ponto := Control.new()                     # um ponto da área de jogo, fora da janela
	tela.add_child(ponto)
	ponto.position = Vector2(rj.position.x * 0.5, rj.position.y + 40.0)
	ponto.size = Vector2(2, 2)
	ponto.mouse_filter = Control.MOUSE_FILTER_IGNORE   # só marca o lugar; quem recebe é o véu
	await _arrastar_real(tela._slots_mochila[4], ponto)
	ponto.free()
	await fisica(2)
	checa(fora != null and inv.slots[4] == null and get_nodes_in_group_count("item_no_chao") == n1 + 1, "arraste real para fora da janela: larga no chão")
	# sem rodapé: aviso temporário
	checa(tela.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text == "ações" or l.text == "fabricação").is_empty(),
		"rodapé de teclas removido")
	tela._avisar("Não cabe.")
	var vis: bool = tela._aviso_painel.visible and tela.retangulo().encloses(tela._aviso_painel.get_global_rect())
	tela._process(4.0)
	checa(vis and not tela._aviso_painel.visible, "aviso de erro aparece dentro da janela e some sozinho")
	tela.selecionar_receita("machado")
	inv.adicionar_parcial("madeira", 4)
	inv.adicionar_parcial("pedra", 3)
	tela.definir_qtd_fabricar(1)
	tela._trocar_aba(1)
	tela._atualizar()
	tela.fabricar()
	checa(inv.contar("machado") >= 1 and not tela._aviso_painel.visible, "fabricar com sucesso não deixa mensagem")
	tela._trocar_aba(0)
	tela.selecionar_armazem(null)



## A rodinha real sempre manda "solto" depois; sem isso o viewport fica com o foco do mouse preso.
func _soltar_rodinha(b: int) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = b
	ev.pressed = false
	Input.parse_input_event(ev)
