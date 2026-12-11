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
	lep.condicoes.assign([Doencas.nova("Leptospirose")])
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
	# arquivo antigo (F3 = painel DEV) recebe as teclas novas uma vez e passa à versão 2 (C4: o exemplo era o monitor,
	# que saiu dos controles; o painel e os gráficos seguem a mesma migração)
	var cfg := ConfigFile.new()
	cfg.set_value("controles", "painel_dev", {"tecla": KEY_F3})
	cfg.set_value("controles", "move_up", {"tecla": KEY_UP})
	cfg.save(Controles.arquivo)
	Controles._carregado = false
	Controles.iniciar()
	var mon: InputEventKey = Controles.evento("painel_dev") as InputEventKey
	var cima: InputEventKey = Controles.evento("move_up") as InputEventKey
	checa(mon != null and mon.physical_keycode == KEY_F5 and mon.ctrl_pressed and cima.physical_keycode == KEY_UP,
		"arquivo antigo: painel DEV vai para Ctrl+F5, as outras trocas do jogador ficam")
	cfg.set_value("meta", "versao_teclas", 2)
	cfg.set_value("controles", "graficos", {"tecla": KEY_F6})
	cfg.set_value("controles", "atalho_1", {"tecla": KEY_Z})
	cfg.save(Controles.arquivo)
	Controles._carregado = false
	Controles.iniciar()
	var dg: InputEventKey = Controles.evento("graficos") as InputEventKey
	checa(dg.physical_keycode == KEY_F6 and dg.ctrl_pressed and (Controles.evento("atalho_1") as InputEventKey).physical_keycode == KEY_Z,
		"arquivo da versão 2: F6 (rodar cena do editor) vira Ctrl+F6; o atalho trocado pelo jogador fica")
	var lido := ConfigFile.new()
	lido.load(Controles.arquivo)
	checa(int(lido.get_value("meta", "versao_teclas", 0)) == Controles.VERSAO_TECLAS, "o arquivo passou para a versão nova das teclas")
	Controles.restaurar()
	# DEV: só com build de depuração (forçado aqui)
	var m := MonitorDesempenho.new()
	root.add_child(m)
	var antes: bool = m.visible
	Dev.forcar = 0
	m.alternar()
	checa(m.visible == antes, "versão comercial: o monitor não abre (nem chamado direto)")
	Dev.forcar = 1
	m.alternar()
	checa(m.visible != antes, "DEV: o monitor abre (pelo painel DEV, desde a C4)")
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
	var bh: Control = hud.raiz.get_node("Habilidades")
	var ba: Control = hud.raiz.get_node("Atalhos")
	checa(hud.habilidades.all(func(x: SlotHud) -> bool: return bh.is_ancestor_of(x)) and hud.atalhos.all(func(x: SlotHud) -> bool: return ba.is_ancestor_of(x)),
		"habilidades F1–F4 num bloco próprio, separado da barra de itens")
	var r0: Rect2 = hud.habilidades[0].get_global_rect()
	var r3: Rect2 = hud.habilidades[3].get_global_rect()
	checa(r3.position.x > r0.position.x and r3.position.y > r0.position.y and is_equal_approx(hud.habilidades[1].get_global_rect().position.y, r0.position.y),
		"habilidades em 2×2 (F1 F2 em cima, F3 F4 embaixo)")
	var vp: Rect2 = hud.get_viewport().get_visible_rect()
	checa(bh.get_global_rect().end.x > vp.size.x * 0.85 and bh.get_global_rect().end.y > vp.size.y * 0.85, "bloco das habilidades no canto inferior direito")
	checa(hud.habilidades.all(func(x: SlotHud) -> bool: return x.estado == SlotHud.Estado.BLOQUEADA), "sem sistema de habilidades ainda: todas bloqueadas (estado real)")
	var sh: SlotHud = SlotHud.novo(60.0)
	sh.definir_estado(SlotHud.Estado.RECARGA, 0.4, 3.2)
	var ok_rec: bool = is_equal_approx(sh.recarga, 0.4) and sh._tempo.text == "4"
	sh.definir_estado(SlotHud.Estado.DISPONIVEL)
	checa(ok_rec and sh.recarga == 0.0 and sh._tempo.text == "", "estados visuais da habilidade: recarga com fração e segundos; volta a disponível limpa")
	sh.free()
	d.fome = 12.0
	hud.atualizar_agora(d)
	var linha: HBoxContainer = hud.raiz.get_node("Personagem/Barras").get_child(1)
	checa((linha.get_child(0) as BarraHud).alerta and linha.get_child(1) is IconeHud and linha.find_children("*", "Label", true, false).is_empty(),
		"fome 12: barra crítica; ícone na frente da barra e sem número (rev. 2)")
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
	await _orientacao_minimapa(hud, rig)
	await _painel_missoes(hud)
	await fisica(12)
	checa(hud.minimapa.marcadores.any(func(m: Array) -> bool: return str(m[0]).begins_with("fogueira")), "marcadores: fogueiras do mapa")
	# margens, sobreposição e cortes: 3 resoluções × 5 escalas da interface
	var dica: InteracaoTeste = cena.get_node("InteracaoTeste")
	dica.aviso("Aviso de teste um.")
	dica.aviso("Aviso de teste dois, mais comprido, para ocupar a largura.")
	d.condicoes.assign([Doencas.nova("Leptospirose")])          # pior caso: várias condições e equipamento com nome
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
	checa(perto(tela.end.x - mm.end.x, 32.0, 0.5) and perto(mm.position.y, 32.0, 0.5), "100%: minimapa no canto superior direito, a 32 px da direita e de cima")
	var baixo: float = 0.0
	for n in ["Relogio", "Habilidades", "Atalhos"]:
		baixo = maxf(baixo, (hud.raiz.get_node(n) as Control).get_global_rect().end.y)
	checa(tela.end.y - baixo >= TemaAfterkin.MARGEM_INFERIOR - 0.5, "100%: relógio, habilidades e atalhos a 32 px ou mais da borda de baixo")
	EscalaInterface.valor = 1.5
	await frames(3)
	checa(perto(hud.minimapa.get_global_rect().position.y, 48.0, 0.5), "150%: a margem cresce junto (48 px)")
	EscalaInterface.valor = 1.0
	await _revisao_hud(cena, hud, d)
	cena.queue_free()
	await frames(2)
	await _preferencia_ao_iniciar()


## "" se está tudo certo; senão, o que falhou. A área segura é a tela menos a margem (32 px × escala, menos 1 de folga).
func _sem_sobrepor(hud: HudJogo, dica: InteracaoTeste) -> String:
	var tela: Rect2 = hud.get_viewport().get_visible_rect()
	var seg: Rect2 = tela.grow(-TemaAfterkin.MARGEM * hud.escala + 1.0)
	seg.size.y -= (TemaAfterkin.MARGEM_INFERIOR - TemaAfterkin.MARGEM) * hud.escala
	var nomes: Array = ["Objetivo", "Condicoes", "Minimapa", "Relogio", "Personagem", "Equipamento", "Habilidades", "Atalhos", "BarraRapida"]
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
			if nomes[i] == "Minimapa" and nomes[k] == "Relogio":
				continue                       # a placa do relógio encosta de propósito na borda do mapa (um conjunto só)
			if blocos[i].intersects(blocos[k]):
				return "%s × %s" % [nomes[i], nomes[k]]
	return ""


# --- revisão completa da HUD (08/12/2026) ---

var _ultimo_mouse: Vector2 = Vector2.ZERO


func _revisao_hud(cena: Node, hud: HudJogo, d: PersonagemDados) -> void:
	EscalaInterface.valor = 1.0
	await frames(3)
	var tela_v: Rect2 = hud.get_viewport().get_visible_rect()
	var pers: Rect2 = (hud.raiz.get_node("Personagem") as Control).get_global_rect()
	var ret: Rect2 = hud.retrato.get_global_rect()
	var bar: Rect2 = (hud.raiz.get_node("Personagem/Barras") as Control).get_global_rect()
	checa(perto(pers.position.x, 32.0, 0.5) and perto(pers.position.y, 32.0, 0.5) and ret.position.x < bar.position.x and perto(ret.size.x, ret.size.y, 0.1),
		"retrato circular no canto superior esquerdo, barras à direita dele")
	checa(hud.raiz.get_node("Personagem/Barras").get_child_count() == 6 and (hud.raiz.get_node("Personagem/Barras/Experiencia") as Control).size.y > 0.0 \
		and hud.retrato.nivel == ("—" if Dev.ativo() else "") and not hud._xp.has_meta("fracao"), "cinco barras + espaço reservado de XP; nível e XP vazios (sem dado real até o M3D-03)")
	# acabamento final: paleta viva, sol do vampiro igual, fonte própria da HUD, nível integrado ao retrato
	var cores: Array = EstadoHud.barras(d).map(func(x: Dictionary) -> String: return (x["cor"] as Color).to_html(false))
	checa(cores == ["d23a33", "e0873a", "38a4d8", "e3c63f", "a187d9"] and TemaAfterkin.SOL.to_html(false) == "c9a046",
		"paleta das barras: vida, fome, sede, fôlego, fadiga mais vivas; sol do vampiro preservado %s" % str(cores))
	var bases: Array = ["Regular", "Medium", "SemiBold"].map(func(p: String) -> Font: return (TemaAfterkin.fonte_hud_peso(p) as FontVariation).base_font)
	var locais: bool = bases.all(func(f: Font) -> bool: return f is FontFile and (f as FontFile).resource_path.begins_with("res://assets/fontes/barlow_semi_condensed/"))
	checa(locais and (bases[0] as FontFile).get_font_name() == "Barlow Semi Condensed" and FileAccess.file_exists("res://assets/fontes/barlow_semi_condensed/OFL.txt"),
		"Barlow Semi Condensed carregada de arquivos locais (Regular, Medium, SemiBold) com a licença OFL ao lado")
	var acentos: String = "ÁÀÂÃÉÊÍÓÔÕÚÜÇáàâãéêíóôõúüç°ºª—"
	var falta: String = ""
	for ch in acentos:
		for f in bases:
			if not (f as Font).has_char(ch.unicode_at(0)):
				falta += ch
	checa(falta == "", "todos os acentos e símbolos do português na fonte da HUD (faltando: '%s')" % falta)
	checa(hud.raiz.theme.default_font == TemaAfterkin.fonte_hud() and hud._hora.get_theme_font("font") == TemaAfterkin.fonte_hud(true)
		and hud._temp.get_theme_font("font") == TemaAfterkin.fonte_hud_media() and hud._obj_titulo.get_theme_font("font") == TemaAfterkin.fonte_hud(true),
		"tipografia da HUD: Regular no texto, Medium na temperatura/condições/equipamento, SemiBold na hora/dia/título/munição")
	var nv0: String = hud.retrato.nivel
	hud.definir_progressao(12, 0.4)
	var nv12: bool = hud.retrato.nivel == "12"
	hud.retrato.nivel = nv0
	hud._xp.remove_meta("fracao")
	checa(nv12, "o nível entra no retrato quando houver dado (M3D-03)")
	var mm: Rect2 = hud.minimapa.get_global_rect()
	var rel: Rect2 = (hud.raiz.get_node("Relogio") as Control).get_global_rect()
	var obj: Rect2 = (hud.raiz.get_node("Objetivo") as Control).get_global_rect()
	checa(mm.position.x > tela_v.size.x * 0.8 and rel.position.y > mm.position.y + mm.size.y * 0.8 and absf(rel.get_center().x - mm.get_center().x) < 20.0,
		"dia, hora e temperatura numa placa logo abaixo do minimapa")
	var hora_rel: Array = (hud.raiz.get_node("Relogio") as Control).find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	var temp_r: Rect2 = hud._temp.get_global_rect()
	checa(not hora_rel.any(func(t: String) -> bool: return t.begins_with("Dia")) and temp_r.position.y > hud._hora.get_global_rect().end.y,
		"cápsula só com a fase e a hora; temperatura logo abaixo; o dia não fica fixo")
	# "Dia N" no alto: aparece, fica e some (~15 s); volta quando o dia vira
	var av: Label = hud._aviso_dia
	var ar: Rect2 = av.get_global_rect()
	var t_total: float = HudJogo.AVISO_DIA_ENTRA + HudJogo.AVISO_DIA_FICA + HudJogo.AVISO_DIA_SAI
	var ok_pos: bool = absf(ar.get_center().x - tela_v.size.x * 0.5) < 2.0 and ar.position.y < tela_v.size.y * 0.15
	Relogio.do_mundo.dia += 1
	hud.atualizar_agora(d)
	var texto_novo: bool = av.text.contains("DIA %d" % Relogio.do_mundo.dia)
	hud._tween_dia.custom_step(HudJogo.AVISO_DIA_ENTRA + 1.0)
	var visivel: float = av.modulate.a
	hud._tween_dia.custom_step(HudJogo.AVISO_DIA_FICA + HudJogo.AVISO_DIA_SAI)
	checa(ok_pos and texto_novo and visivel > 0.99 and av.modulate.a < 0.01 and t_total >= 14.0 and t_total <= 16.0,
		"\"Dia N\" no alto e no centro: entra, fica e some em %.1f s; aparece de novo quando o dia vira" % t_total)
	var itens: Array = hud._obj_itens.get_children().filter(func(h: Control) -> bool: return h.visible).map(func(h: Control) -> String: return (h.get_child(1) as Label).text)
	checa(obj.position.y >= rel.end.y and perto(obj.end.x, tela_v.end.x - 32.0, 0.5) and hud._obj_titulo.text == "Área de teste"
		and itens == ["Experimente a água", "Experimente a fogueira", "Experimente a cama"] and obj.size.x < 300.0,
		"objetivo de teste abaixo do relógio, compacto, com um item por linha %s" % str(itens))
	# condições: perto das barras, com o mesmo texto de EstadoHud (as regras de conhecimento ficam lá)
	d.condicoes.assign([Doencas.nova("Leptospirose")])
	hud.atualizar_agora(d)
	await frames(2)
	var cond: Rect2 = (hud.raiz.get_node("Condicoes") as Control).get_global_rect()
	var textos: Array = []
	for ln in hud._linhas_cond:
		if (ln["caixa"] as Control).visible:
			textos.append((ln["texto"] as Label).text)
	var esperado: Array = EstadoHud.condicoes(d).map(func(x: Dictionary) -> String: return str(x["texto"]))
	checa(cond.position.x >= pers.end.x and cond.position.y < pers.end.y and textos == esperado and textos.has("Leptospirose") \
		and not textos.any(func(t: String) -> bool: return t.contains("h")), "condições ao lado das barras, só o que o personagem sabe %s" % str(textos))
	d.condicoes.clear()
	# barra de acesso rápido: ordem, teclas, estados
	var br: BarraRapidaHud = hud.barra_rapida
	var ids: Array = br.botoes.keys()
	checa(ids == ["configuracoes", "inventario", "fabricacao", "mapa", "diario"], "barra rápida na ordem: engrenagem, mochila, ferramentas, mapa, diário")
	var teclas: Array = ids.map(func(i: String) -> String: return (br.botoes[i] as BotaoRapido).tecla)
	checa(teclas == [Controles.nome("menu"), "I", "B", "M", "J"], "teclas mostradas: as configuradas %s" % str(teclas))
	checa(not (br.botoes["mapa"] as BotaoRapido).disponivel and (br.botoes["diario"] as BotaoRapido).disponivel \
		and (br.botoes["inventario"] as BotaoRapido).disponivel and (br.botoes["mapa"] as BotaoRapido).tooltip_text.contains("M3D-05"),
		"mapa (M3D-05) indisponível, com o motivo na dica; diário disponível desde a C3")
	var brr: Rect2 = br.get_global_rect()
	checa(perto(brr.position.x, 32.0, 0.5) and perto(tela_v.end.y - brr.end.y, 32.0, 0.5), "barra rápida no canto inferior esquerdo")
	# cliques de verdade (mouse)
	var tela: TelaInventario = cena.get_node("TelaInventario")
	var pausa: MenuPausa = cena.get_node("MenuPausa")
	await _clicar(br.botoes["inventario"])
	var c1: bool = tela.visible and tela.aba == 0
	hud.atualizar_agora(d)
	var sel: bool = (br.botoes["inventario"] as BotaoRapido).selecionado
	tela.fechar()
	await frames(2)
	await _clicar(br.botoes["fabricacao"])
	var c2: bool = tela.visible and tela.aba == 1
	tela.fechar()
	await frames(2)
	await _clicar(br.botoes["mapa"])
	var c3: bool = not tela.visible and not pausa.aberto
	var diario: TelaDiario = cena.get_node("TelaDiario")
	await _clicar(br.botoes["diario"])
	var c4: bool = diario.visible and not tela.visible
	diario.fechar()
	await frames(2)
	checa(c1 and c2 and c3 and c4 and sel, "clique: mochila abre o inventário (destacada), ferramentas a fabricação, diário o diário; mapa não abre nada %s" % str([c1, c2, c3, c4, sel]))
	await _clicar(hud.obj_btn_minimizar)
	var rec: bool = hud.missoes_recolhidas
	await _clicar(hud.obj_btn_minimizar)
	checa(rec and not hud.missoes_recolhidas, "clique real no \"-\" do painel de missões recolhe e abre")
	await _clicar(br.botoes["configuracoes"])
	var g1: bool = pausa.aberto and pausa.config.visible and root.get_tree().paused
	await _tecla(KEY_ESCAPE)
	var g2: bool = pausa.aberto and pausa.lista.visible and pausa.raiz.visible and not pausa.config.visible
	await _tecla(KEY_ESCAPE)
	checa(g1 and g2 and not pausa.aberto and not paused, "engrenagem abre as configurações (mundo pausado); ESC volta à lista e depois ao jogo")
	# o ESC sozinho continua abrindo a pausa (não vai direto às configurações)
	await _tecla(KEY_ESCAPE)
	checa(pausa.aberto and pausa.lista.visible and not pausa.config.visible, "ESC com o jogo livre abre a pausa na lista, como antes")
	await _tecla(KEY_ESCAPE)
	# minimizar e expandir
	await _clicar(br.btn_minimizar)
	var mini: Rect2 = br.get_global_rect()
	var m1: bool = br.estado == BarraRapidaHud.Estado.MINIMIZADA and not br._coluna.visible and mini.size.x <= BarraRapidaHud.LADO_MINI * hud.escala + 0.5 \
		and perto(tela_v.end.y - mini.end.y, 32.0, 0.5)
	await _clicar(br.btn_expandir)
	checa(m1 and br.estado == BarraRapidaHud.Estado.EXPANDIDA and br._coluna.visible, "minimizar recolhe num botão pequeno no canto; clicar expande de novo")
	# fechar, teclas continuam, restaurar pelas configurações (sem mudar a preferência)
	await _clicar(br.btn_fechar)
	var f1: bool = not br.visible
	await _tecla(KEY_I)
	var f2: bool = tela.visible
	await _tecla(KEY_I)
	await _tecla(KEY_ESCAPE)
	pausa._mostrar_config()
	await frames(2)
	var botao: Button = pausa.config.mostrar_barra
	var f3: bool = botao.visible
	await _clicar(botao)
	var f4: bool = br.visible and br.estado == BarraRapidaHud.Estado.EXPANDIDA
	await _tecla(KEY_ESCAPE)
	await _tecla(KEY_ESCAPE)
	checa(f1 and f2 and f3 and f4 and PreferenciasJogo.barra_ao_iniciar and not pausa.aberto,
		"fechar esconde a barra, I continua abrindo o inventário, e as configurações a mostram de novo %s" % str([f1, f2, f3, f4]))
	# remapeamento: a HUD mostra a tecla nova
	var k := InputEventKey.new()
	k.physical_keycode = KEY_K
	Controles.trocar("inventory", k)
	hud._atualizar_teclas()
	var rk: bool = (br.botoes["inventario"] as BotaoRapido).tecla == "K"
	Controles.restaurar()
	hud._atualizar_teclas()
	checa(rk and (br.botoes["inventario"] as BotaoRapido).tecla == "I", "remapeado para K, a barra mostra K; restaurado, volta ao I")
	# item na mão: destaque dourado no atalho
	var inv: Inventario = d.inventario
	var i_p: int = inv.slots.find(inv.slots.filter(func(x: Variant) -> bool: return x != null and str(x["id"]) == "pistola")[0])
	d.atalhos.vincular(2, inv, i_p)
	if inv.equipado != i_p:
		inv.alternar_equipado(i_p)
	hud.atualizar_agora(d)
	var ouro: bool = hud.atalhos[2].selecionado and not hud.atalhos[0].selecionado
	inv.alternar_equipado(i_p)
	hud.atualizar_agora(d)
	checa(ouro and not hud.atalhos[2].selecionado, "o atalho do item na mão fica dourado; mãos livres, nenhum")


## A preferência "mostrar ao iniciar": desligada, a partida começa com a barra fechada; fica no arquivo.
func _preferencia_ao_iniciar() -> void:
	PreferenciasJogo.definir_barra_ao_iniciar(false)
	var cfg := ConfigFile.new()
	cfg.load(Controles.arquivo)
	var salvo: bool = bool(cfg.get_value("jogo", "barra_rapida_ao_iniciar", true))
	PreferenciasJogo._lido = false
	PreferenciasJogo.barra_ao_iniciar = true
	var cena: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await frames(3)
	var hud: HudJogo = cena.get_node("HudJogo")
	var fechada: bool = not hud.barra_rapida.visible and not PreferenciasJogo.barra_ao_iniciar
	var p := PainelConfiguracoes.new()
	cena.add_child(p)
	p.abrir("jogo")
	await frames(1)
	var marcado: bool = p.barra_ao_iniciar.selecionado == 0
	p.barra_ao_iniciar.botoes[0].pressed.emit()                 # o jogador liga de novo pela opção (Sim)
	checa(not salvo and fechada and not marcado and PreferenciasJogo.barra_ao_iniciar, "preferência desligada: salva no arquivo, a partida começa sem a barra; a opção liga de novo")
	p.queue_free()
	cena.queue_free()
	await frames(3)
	var cena2: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena2)
	await frames(3)
	var hud2: HudJogo = cena2.get_node("HudJogo")
	checa(hud2.barra_rapida.visible and hud2.barra_rapida.estado == BarraRapidaHud.Estado.EXPANDIDA, "preferência ligada (padrão): nova partida começa com a barra expandida")
	cena2.queue_free()
	await frames(3)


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


func _clicar(c: Control) -> void:
	var p: Vector2 = c.get_global_transform_with_canvas() * (c.size * 0.5)
	_evento_mouse(p, null)
	await frames(2)
	_evento_mouse(p, true)
	await frames(1)
	_evento_mouse(p, false)
	await frames(3)


func _tecla(k: int) -> void:
	for pr in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = pr
		Input.parse_input_event(ev)
		await frames(2)


## Orientação do minimapa (08/12/2026): Norte fixo é o padrão; acompanhar câmera é a segunda opção (preferência salva).
## Painel de missões (08/12/2026): afastado do relógio, "-" recolhe (só o título) e "x" fecha; volta por "Ativar
## painel de missões" (configurações hoje; diário de missões J na C3). Fechado continua fechado ao trocar o objetivo.
func _painel_missoes(hud: HudJogo) -> void:
	var obj: Control = hud.raiz.get_node("Objetivo")
	var rel: Rect2 = (hud.raiz.get_node("Relogio") as Control).get_global_rect()
	var alt0: float = obj.size.y
	var dir0: float = obj.get_global_rect().end.x
	checa(obj.get_global_rect().position.y - rel.end.y >= 55.0, "painel de missões bem afastado da temperatura (%.0f px)" % (obj.get_global_rect().position.y - rel.end.y))
	hud.obj_btn_minimizar.pressed.emit()   # clique real do mesmo BotaoRapido já testado na barra rápida
	await frames(2)
	checa(hud.missoes_recolhidas and not hud._obj_itens.visible and obj.visible and obj.size.y < alt0 - 20.0 and hud._obj_titulo.text != ""
		and perto(obj.get_global_rect().end.x, dir0, 0.5) and obj.size.x < 200.0,
		"\"-\" recolhe o painel: fica só o título, encolhendo para a direita (borda direita fixa)")
	hud.obj_btn_minimizar.pressed.emit()   # clique real do mesmo BotaoRapido já testado na barra rápida
	await frames(2)
	checa(not hud.missoes_recolhidas and hud._obj_itens.visible and perto(obj.size.y, alt0, 1.0), "o mesmo botão abre de novo")
	hud.obj_btn_fechar.pressed.emit()
	await frames(2)
	hud.definir_objetivo("Outro lugar", "Um objetivo")
	checa(not obj.visible and hud.missoes_fechadas, "\"x\" fecha o painel, e ele continua fechado ao trocar o objetivo")
	var painel := PainelConfiguracoes.new()
	hud.add_child(painel)
	painel.abrir("jogo")
	await frames(2)
	checa(painel.mostrar_missoes.is_visible_in_tree(), "configurações: \"Ativar painel de missões\" aparece durante a partida")
	painel.mostrar_missoes.pressed.emit()
	await frames(2)
	checa(obj.visible and not hud.missoes_fechadas and hud._obj_itens.visible, "\"Ativar painel de missões\" mostra as missões ativas de novo")
	painel.queue_free()
	hud.definir_objetivo("Área de teste", "Experimente a água\nExperimente a fogueira\nExperimente a cama")
	await frames(2)


func _orientacao_minimapa(hud: HudJogo, rig: Node) -> void:
	var mm: MinimapaHud = hud.minimapa
	checa(PreferenciasJogo.minimapa_norte_fixo and mm.norte_fixo, "Norte fixo é o padrão do minimapa")
	var esperado: Dictionary = {0.0: Vector2(0, -1), 45.0: Vector2(0.7071, -0.7071), 90.0: Vector2(1, 0), 135.0: Vector2(0.7071, 0.7071),
		180.0: Vector2(0, 1), 225.0: Vector2(-0.7071, 0.7071), 270.0: Vector2(-1, 0), 315.0: Vector2(-0.7071, -0.7071)}
	var giro0: float = float(rig.get("giro"))
	var ok_rumos: bool = true
	var ok_marc: bool = true
	var ok_seta: bool = true
	var giros: Array = []
	for k in 4:                                         # câmera em +0°, 90°, 180° e 270°
		rig.set("giro_alvo", wrapf(giro0 + PI * 0.5 * k, -PI, PI))
		rig.call("encaixar")
		await frames(2)
		giros.append(snappedf(rad_to_deg(mm.giro), 1.0))
		for graus in esperado:
			ok_rumos = ok_rumos and mm.rumo_tela(deg_to_rad(float(graus))).distance_to(esperado[graus]) < 0.01
		var c: Vector3 = mm.centro_mundo
		var norte: Vector2 = mm.ponto_tela(c + Vector3(0, 0, -10))     # Norte = -Z
		var leste: Vector2 = mm.ponto_tela(c + Vector3(10, 0, 0))      # Leste = +X
		ok_marc = ok_marc and norte.normalized().distance_to(Vector2(0, -1)) < 0.01 and leste.normalized().distance_to(Vector2(1, 0)) < 0.01 			and mm.ponto_tela(c).length() < 0.01
		# a seta aponta para onde o personagem olha: um ponto 5 m à frente do visual cai na direção da seta
		var vis: Basis = Basis(Vector3.UP, mm.face)
		var frente: Vector3 = -vis.z
		ok_seta = ok_seta and mm.ponto_tela(c + frente * 5.0).normalized().distance_to(mm.direcao_seta()) < 0.01
	checa(ok_rumos, "Norte fixo: N às 12 h, S embaixo, L à direita, O à esquerda e intermediárias certas com a câmera em %s" % str(giros))
	checa(ok_marc, "Norte fixo: marcadores na posição geográfica (norte em cima, leste à direita) e jogador no centro, em 4 giros")
	checa(ok_seta, "a seta aponta para a frente real do personagem, em 4 giros")
	# acompanhar câmera: o comportamento rotativo anterior (frente da câmera para cima)
	PreferenciasJogo.definir_minimapa_norte_fixo(false)
	await frames(2)
	var g: float = mm.giro
	var frente_cam := Vector3(-sin(g), 0, -cos(g))
	checa(not mm.norte_fixo and mm.ponto_tela(mm.centro_mundo + frente_cam * 10.0).normalized().distance_to(Vector2(0, -1)) < 0.01
		and mm.rumo_tela(0.0).distance_to(EstadoHud.rumo_na_tela(0.0, g)) < 0.001, "acompanhar câmera: a frente da câmera fica em cima e o N gira junto")
	var cfg := ConfigFile.new()
	cfg.load(Controles.arquivo)
	PreferenciasJogo._lido = false
	PreferenciasJogo.minimapa_norte_fixo = true
	PreferenciasJogo.carregar()
	checa(cfg.get_value("jogo", "minimapa_norte_fixo", true) == false and not PreferenciasJogo.minimapa_norte_fixo, "a orientação escolhida fica salva e volta ao reabrir")
	PreferenciasJogo.definir_minimapa_norte_fixo(true)
	await frames(2)
	checa(mm.norte_fixo and mm.rumo_tela(0.0).distance_to(Vector2(0, -1)) < 0.001, "voltar para Norte fixo")
	rig.set("giro_alvo", giro0)
	rig.call("encaixar")
	await frames(2)
