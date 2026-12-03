extends "res://tests/util/teste_base.gd"
## M3D-02.5A: tema, HUD em jogo e controles DEV. O que a HUD mostra (EstadoHud: barras por espécie, condições com as
## regras de conhecimento, relógio, temperatura, equipamento), o minimapa e a bússola girando com a câmera, a HUD
## na cena (sem recriar nós, sem sobreposição em 1366×768, 1920×1080 e 2560×1440) e as teclas F1–F10.


func _novo() -> PersonagemDados:
	var d := PersonagemDados.new()
	d.sorteador = func() -> float: return 0.999
	return d


func _ids(lista: Array[Dictionary]) -> Array:
	return lista.map(func(x: Dictionary) -> String: return str(x["id"]))


func _textos(lista: Array[Dictionary]) -> String:
	return " | ".join(lista.map(func(x: Dictionary) -> String: return str(x["texto"])))


func rodar() -> void:
	Controles.arquivo = "user://teste_hud.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Controles.arquivo))
	_estado()
	_mapa()
	_controles()
	await _cena()


func _estado() -> void:
	var d := _novo()
	checa(_ids(EstadoHud.barras(d)) == ["vida", "fome", "sede", "folego", "fadiga"], "barras na ordem: vida, fome, sede, fôlego, fadiga")
	d.fome = 10.0
	d.vida = 20.0
	var b: Array[Dictionary] = EstadoHud.barras(d)
	checa(perto(float(b[1]["valor"]), 0.1, 0.001) and bool(b[1]["critico"]) and bool(b[0]["critico"]) and not bool(b[2]["critico"]),
		"valores 0..1 e crítico (vida 20, fome 10)")
	var v := _novo()
	v.definir_raca("vampire")
	checa(_ids(EstadoHud.barras(v)) == ["vida", "fome", "sol", "folego", "fadiga"], "vampiro: a sede dá lugar à tolerância ao sol")
	v.sol = 45.0
	var bv: Array[Dictionary] = EstadoHud.barras(v)
	checa(perto(float(bv[2]["valor"]), 0.25, 0.001) and bool(bv[2]["critico"]), "sol 45 de 60 s: sobra 25%, crítico")
	checa(EstadoHud.condicoes(_novo()).is_empty(), "saudável: nenhuma condição")
	# conhecimento: incubação não aparece; infecção sem %, estágio e horas só com Diagnóstico
	var inc := _novo()
	inc.incubacao_h = 5.0
	checa(EstadoHud.condicoes(inc).is_empty(), "doença incubando não aparece")
	var inf := _novo()
	Infeccao.morder(inf)
	var t1: String = _textos(EstadoHud.condicoes(inf))
	checa(t1.begins_with("Infecção — ") and not t1.contains("%") and not t1.contains("estágio") and not t1.contains("h"),
		"infecção: só o nome do estágio, sem porcentagem nem horas (\"%s\")" % t1)
	inf.habilidades.append("diagnostico")
	var t2: String = _textos(EstadoHud.condicoes(inf))
	checa(t2.contains("estágio") and t2.contains("h"), "com Diagnóstico: estágio e horas (\"%s\")" % t2)
	var lep := _novo()
	lep.doenca = Doencas.nova("Leptospirose")
	checa(_textos(EstadoHud.condicoes(lep)) == "Leptospirose", "doença comum: só o nome")
	var c := _novo()
	c.calor_alvo = 5.0
	c.exausto = true
	c.sangue_t = 2.0
	c.sangue_forca = 0.2
	c.fome = 0.0
	var ids: Array = _ids(EstadoHud.condicoes(c))
	checa(ids.has("aquecido") and ids.has("exausto") and ids.has("sangue") and ids.has("faminto"), "condições: aquecido, exausto, sangue, faminto")
	v.ao_sol = true
	v.noite = false
	checa(_ids(EstadoHud.condicoes(v)).has("sol") and _textos(EstadoHud.condicoes(v)).contains("Exposto"), "vampiro ao sol: condição de exposição")
	v.sol = 70.0
	checa(_textos(EstadoHud.condicoes(v)).contains("Queimando"), "passou do limite: queimando")
	var vs := _novo()
	vs.definir_raca("vampire")
	vs.sede = 0.0
	checa(not _ids(EstadoHud.condicoes(vs)).has("desidratado"), "vampiro não fica desidratado")
	# relógio, fases e temperatura
	var r := Relogio.new()
	var vistos: Array = []
	for h in [2.0, 6.0, 8.0, 13.0, 17.0, 21.0]:
		r.definir(12, h * 60.0)
		vistos.append(str(EstadoHud.relogio(r)["icone"]))
	checa(vistos == ["fase_0", "fase_1", "fase_2", "fase_3", "fase_4", "fase_5"], "seis fases, seis ícones")
	r.definir(12, 7 * 60.0 + 45.0)
	var rl: Dictionary = EstadoHud.relogio(r)
	checa(rl["dia"] == "Dia 12" and rl["hora"] == "07:45", "Dia 12 / 07:45")
	var tp := _novo()
	tp.temperatura_ambiente = 20.0
	tp.calor_atual = 4.6
	checa(EstadoHud.temperatura(tp) == "25 °C", "temperatura sentida = ambiente + calor atual da fogueira")
	# equipamento
	var e := _novo()
	checa(EstadoHud.equipamento(e)["nome"] == "Mãos livres", "sem nada na mão: mãos livres")
	e.inventario.adicionar_parcial("pistola", 1)
	e.inventario.adicionar_parcial("municao", 12)
	e.inventario.alternar_equipado(0)
	var eq: Dictionary = EstadoHud.equipamento(e)
	checa(eq["nome"] == "Pistola" and eq["municao"] == "– / 12" and eq["icone"] != null, "pistola: munição da mochila (12) e ícone provisório")


func _mapa() -> void:
	# a frente da câmera vai para cima no minimapa, em qualquer giro
	var ok: bool = true
	for g in [0.0, PI * 0.25, PI * 0.5, -PI * 0.5, PI]:
		var frente := Vector2(-sin(g), -cos(g))            # (x, z) para onde a câmera olha
		var t: Vector2 = EstadoHud.para_tela(frente, g, 1.0)
		var direita := Vector2(cos(g), -sin(g))             # (x, z) do lado direito da câmera (basis.x)
		ok = ok and t.distance_to(Vector2(0, -1)) < 0.001 and EstadoHud.para_tela(direita, g, 1.0).distance_to(Vector2(1, 0)) < 0.001
	checa(ok, "frente da câmera para cima e direita da câmera à direita no minimapa (5 giros)")
	checa(EstadoHud.rumo_na_tela(0.0, 0.0).distance_to(Vector2(0, -1)) < 0.001 \
		and EstadoHud.rumo_na_tela(PI * 0.5, 0.0).distance_to(Vector2(1, 0)) < 0.001, "giro 0: N em cima, E à direita")
	checa(EstadoHud.rumo_na_tela(0.0, PI * 0.5).distance_to(Vector2(0, 1)) > 1.0, "câmera girada 90°: o N sai de cima")
	var n_na_tela: Vector2 = EstadoHud.rumo_na_tela(0.0, PI * 0.5)
	checa(n_na_tela.distance_to(EstadoHud.para_tela(Vector2(0, -1), PI * 0.5, 1.0)) < 0.001, "a letra N fica onde o norte do mundo aparece")


func _controles() -> void:
	# arquivo antigo (F3 = monitor) recebe as teclas novas uma vez e passa à versão 2
	var cfg := ConfigFile.new()
	cfg.set_value("controles", "monitor_desempenho", {"tecla": KEY_F3})
	cfg.set_value("controles", "move_up", {"tecla": KEY_UP})
	cfg.save(Controles.arquivo)
	Controles._carregado = false
	Controles.iniciar()
	var mon: InputEventKey = Controles.evento("monitor_desempenho") as InputEventKey
	var cima: InputEventKey = Controles.evento("move_up") as InputEventKey
	checa(mon != null and mon.physical_keycode == KEY_F7 and mon.ctrl_pressed and cima.physical_keycode == KEY_UP,
		"arquivo antigo: monitor vai para Ctrl+F7, as outras trocas do jogador ficam")
	cfg.set_value("meta", "versao_teclas", 2)
	cfg.set_value("controles", "diagnostico", {"tecla": KEY_F8})
	cfg.set_value("controles", "atalho_1", {"tecla": KEY_Z})
	cfg.save(Controles.arquivo)
	Controles._carregado = false
	Controles.iniciar()
	var dg: InputEventKey = Controles.evento("diagnostico") as InputEventKey
	checa(dg.physical_keycode == KEY_F8 and dg.ctrl_pressed and (Controles.evento("atalho_1") as InputEventKey).physical_keycode == KEY_Z,
		"arquivo da versão 2: F8 (parar do editor) vira Ctrl+F8; o atalho trocado pelo jogador fica")
	var lido := ConfigFile.new()
	lido.load(Controles.arquivo)
	checa(int(lido.get_value("meta", "versao_teclas", 0)) == Controles.VERSAO_TECLAS, "o arquivo passou para a versão nova das teclas")
	Controles.restaurar()
	# DEV: só com build de depuração (forçado aqui)
	var m := MonitorDesempenho.new()
	root.add_child(m)
	var ev := InputEventAction.new()
	ev.action = "monitor_desempenho"
	ev.pressed = true
	var antes: bool = m.visible
	Dev.forcar = 0
	m._unhandled_input(ev)
	checa(m.visible == antes, "versão comercial: Ctrl+F7 não abre o monitor")
	Dev.forcar = 1
	m._unhandled_input(ev)
	checa(m.visible != antes, "DEV: Ctrl+F7 abre o monitor")
	Dev.forcar = -1
	checa(Dev.ativo() == OS.is_debug_build(), "sem forçar, DEV = build de depuração")
	m.queue_free()


func _cena() -> void:
	var cena: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await fisica(30)
	var hud: HudJogo = cena.get_node("HudJogo")
	var j: Jogador = cena.get_node("Jogador")
	var d: PersonagemDados = Jogadores.dados_de(j)
	checa(hud != null and hud.atalhos.size() == 8 and hud.habilidades.size() == 4, "HUD na cena: 8 atalhos e 4 habilidades")
	checa(hud.atalhos[0].tecla() == "1" and hud.atalhos[7].tecla() == "8" and hud.habilidades[0].tecla() == "F1" \
		and hud.habilidades[3].tecla() == "F4", "teclas dos atalhos 1–8 e das habilidades F1–F4")
	d.fome = 12.0
	hud.atualizar_agora(d)
	var linha: HBoxContainer = hud.raiz.get_node("Barras").get_child(1)
	checa((linha.get_child(1) as BarraHud).alerta and (linha.get_child(2) as Label).text == "12", "fome 12: barra crítica e valor na tela")
	var rel: Relogio = Relogio.do_mundo
	var lbl: Array = hud.raiz.get_node("Relogio").find_children("*", "Label", true, false)
	checa(lbl.any(func(l: Label) -> bool: return l.text == "%02d:%02d" % [rel.hora(), int(rel.minutos) % 60]), "a hora da HUD é a do relógio do mundo")
	var n0: int = hud.raiz.find_children("*", "", true, false).size()
	for i in 20:
		hud.atualizar_agora(d)
	await frames(3)
	checa(hud.raiz.find_children("*", "", true, false).size() == n0, "atualizar não cria nós novos")
	# a bússola acompanha a câmera
	var rig: Node = cena.get_node("CameraRig")
	rig.call("girar", 1)
	rig.call("encaixar")
	await frames(2)
	checa(perto(angle_difference(hud.minimapa.giro, float(rig.get("giro"))), 0.0, 0.01), "minimapa usa o giro real da câmera (%.2f)" % hud.minimapa.giro)
	await fisica(12)
	checa(hud.minimapa.marcadores.any(func(m: Array) -> bool: return str(m[0]).begins_with("fogueira")), "marcadores: fogueiras do mapa")
	# margens, sobreposição e cortes: 3 resoluções × 5 escalas da interface
	var dica: InteracaoTeste = cena.get_node("InteracaoTeste")
	dica.aviso("Aviso de teste um.")
	dica.aviso("Aviso de teste dois, mais comprido, para ocupar a largura.")
	d.doenca = Doencas.nova("Leptospirose")          # pior caso: várias condições e equipamento com nome
	d.sangue_t = 2.0
	d.sequela_h = 2.0
	d.inventario.adicionar_parcial("pistola", 1)
	d.inventario.alternar_equipado(d.inventario.slots.find(d.inventario.slots.filter(func(x: Variant) -> bool: return x != null and str(x["id"]) == "pistola")[0]))
	for res in [Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(2560, 1440)]:
		root.size = res
		var falhas: Array = []
		for e in EscalaInterface.OPCOES:
			EscalaInterface.valor = e
			await frames(3)
			hud.atualizar_agora(d)
			await frames(2)
			var erro: String = _sem_sobrepor(hud, dica)
			if erro != "":
				falhas.append("%d%%: %s" % [roundi(e * 100.0), erro])
		checa(falhas.is_empty(), "%dx%d, escalas 80–150%%: dentro da margem de 32 px, sem cortes nem sobreposição %s" % [res.x, res.y, str(falhas)])
	EscalaInterface.valor = 1.0
	root.size = Vector2i(1920, 1080)
	await frames(3)
	var mm: Rect2 = hud.minimapa.get_global_rect()
	var tela: Rect2 = hud.get_viewport().get_visible_rect()
	checa(perto(mm.position.x, 32.0, 0.5) and perto(tela.end.y - mm.end.y, TemaAfterkin.MARGEM_INFERIOR, 0.5), "100%: minimapa a 32 px da esquerda e de baixo")
	var baixo: float = 0.0
	for n in ["Relogio", "Equipamento", "Atalhos"]:
		baixo = maxf(baixo, (hud.raiz.get_node(n) as Control).get_global_rect().end.y)
	checa(tela.end.y - baixo >= TemaAfterkin.MARGEM_INFERIOR - 0.5, "100%: relógio, equipamento e atalhos a 32 px ou mais da borda de baixo")
	EscalaInterface.valor = 1.5
	await frames(3)
	checa(perto(hud.minimapa.get_global_rect().position.x, 48.0, 0.5), "150%: a margem cresce junto (48 px)")
	EscalaInterface.valor = 1.0
	cena.queue_free()
	await frames(2)


## "" se está tudo certo; senão, o que falhou. A área segura é a tela menos a margem (32 px × escala, menos 1 de folga).
func _sem_sobrepor(hud: HudJogo, dica: InteracaoTeste) -> String:
	var tela: Rect2 = hud.get_viewport().get_visible_rect()
	var seg: Rect2 = tela.grow(-TemaAfterkin.MARGEM * hud.escala + 1.0)
	seg.size.y -= (TemaAfterkin.MARGEM_INFERIOR - TemaAfterkin.MARGEM) * hud.escala
	var nomes: Array = ["Objetivo", "Condicoes", "Minimapa", "Relogio", "Barras", "Equipamento", "Atalhos"]
	var blocos: Array[Rect2] = []
	for n in nomes:
		var r: Rect2 = (hud.raiz.get_node(n) as Control).get_global_rect()
		if not seg.encloses(r):
			return "%s fora da área segura %s (%s)" % [n, str(r), str(seg)]
		blocos.append(r)
	var f: Rect2 = dica.faixa()
	blocos.append(Rect2(tela.size.x * 0.3, f.position.y, tela.size.x * 0.4, f.size.y))   # faixa central da dica e dos avisos
	nomes.append("Dica e avisos")
	for i in blocos.size():
		for k in range(i + 1, blocos.size()):
			if blocos[i].intersects(blocos[k]):
				return "%s × %s" % [nomes[i], nomes[k]]
	return ""
