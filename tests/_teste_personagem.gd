extends "res://tests/util/teste_base.gd"
## M3D-02.2: PersonagemDados (core/personagem) com os valores do 2D: início, limites, fôlego, cansaço, fome e sede
## por hora de jogo, morte e renascer, serialização; e a ligação com o corpo 3D (VitaisJogador + Relogio do mundo).

func rodar() -> void:
	Controles.arquivo = "user://teste_personagem.cfg"
	var d := PersonagemDados.new()

	# --- início ---
	checa(d.raca == "human" and d.forma == "human" and d.genero == "m" and d.origem == "", "começa humano, sem origem")
	checa(d.vida == 100.0 and d.vida_max == 100.0 and d.stamina == 100.0 and d.fome == 100.0 and d.sede == 100.0 and d.descanso == 100.0, "vitais cheios (100)")
	checa(Condicoes.primeira(d).is_empty() and d.incubacao_h < 0.0 and not d.morto and not d.exausto, "saudável, vivo, sem exaustão")
	checa(perto(d.fome_por_hora, 2.78, 0.0001) and perto(d.sede_por_hora, 5.56, 0.0001) and perto(d.cansaco_por_hora, 5.0, 0.0001), "taxas do 2D (fome 2,78/h, sede 5,56/h, cansaço 5/h)")
	d.definir_origem("enfermeiro")
	checa(d.origem == "enfermeiro" and Origens.nome(d.origem) == "Enfermeiro(a)" and Origens.IDS.size() == 4, "origem guardada (Origens do 2D)")

	# --- espécie ---
	d.definir_raca("rat")
	checa(d.forma_rato() and d.vida_max == 60.0 and d.vida == 60.0 and perto(d.fator_velocidade(), 1.25, 0.001), "rato: forma de rato, vida 60, +25% de velocidade")
	d.definir_raca("zombie")
	d.receber_dano(10.0, "rat")
	checa(d.vida == 100.0 and perto(d.fator_velocidade(), 0.85, 0.001), "zumbi: não sente o rato, -15% de velocidade")
	d.definir_raca("vampire")
	d.passar_horas(10.0, false)
	checa(d.sede == 100.0 and d.fome < 100.0, "vampiro: a sede não cai (o sangue vem no M3D-02.4)")
	d.sequela_h = 5.0
	d.definir_raca("human")
	checa(d.vida_max == 90.0, "sequela tira 10 da vida máxima")
	d = PersonagemDados.new()

	# --- fome, sede e cansaço por hora de jogo ---
	d.passar_horas(10.0, false)
	checa(perto(d.fome, 100.0 - 27.8, 0.001) and perto(d.sede, 100.0 - 55.6, 0.001) and perto(d.descanso, 50.0, 0.001), "10 h: fome 72,2, sede 44,4, descanso 50")
	var q := PersonagemDados.new()
	q.passar_horas(1.0, false, 1.0, 1.0)
	checa(perto(q.sede, 100.0 - 5.56 * 1.5 * 1.3, 0.001) and perto(q.descanso, 100.0 - 5.0 * 1.6, 0.001), "correndo no calor máximo: sede x1,5 x1,3, cansaço x1,6")
	var q2 := PersonagemDados.new()
	q2.passar_horas(1.0, false, 0.5, 0.0)
	checa(perto(q2.sede, 100.0 - 5.56 * 1.15, 0.001), "rastejando rápido: metade do extra de sede")
	var p := PersonagemDados.new()
	p.passar_horas(1.0, true, 1.0, 1.0)
	checa(perto(p.sede, 100.0 - 5.56, 0.001) and perto(p.descanso, 95.0, 0.001), "avanço controlado: sem calor nem corrida (2D: passar_tempo)")
	var m := PersonagemDados.new()
	for i in 600:
		m.passar_horas(0.1, false)
	checa(m.fome == 0.0 and m.sede == 0.0 and m.descanso == 0.0, "nada abaixo de 0")
	var cama := PersonagemDados.new()
	cama.descanso = 95.0
	cama.passar_horas(2.0, false, false, 0.0, true)
	checa(cama.descanso == 100.0, "descansar não passa de 100")

	# --- fôlego (balanceamento experimental do 3D) ---
	var f := PersonagemDados.new()
	for i in 290:
		f.atualizar(0.1, true, 4.5, false, false, 0.0)
	checa(f.stamina > 0.0 and not f.exausto, "29 s correndo: ainda tem fôlego (%.1f)" % f.stamina)
	for i in 11:
		f.atualizar(0.1, true, 4.5, false, false, 0.0)
	checa(f.stamina == 0.0 and f.exausto and not f.pode_correr(), "~30 s correndo esgotam o fôlego: exausto, não corre")
	checa(perto(f.fator_velocidade(), 0.85, 0.001), "exausto: -15% de velocidade")
	for i in 35:
		f.atualizar(0.1, false, 0.0, false, false, 0.0)
	checa(f.exausto and perto(f.stamina, 100.0 / 15.0 * 0.8 * 3.5, 0.01), "exausto recupera x0,8 e ainda não corre com %.1f" % f.stamina)
	for i in 5:
		f.atualizar(0.1, false, 0.0, false, false, 0.0)
	checa(not f.exausto and f.pode_correr(), "com 20% de fôlego volta a correr")
	var rp := PersonagemDados.new()
	rp.stamina = 0.0
	for i in 149:
		rp.atualizar(0.1, false, 0.0, false, false, 0.0)
	var quase: float = rp.stamina
	rp.atualizar(0.1, false, 0.0, false, false, 0.0)
	checa(quase < 100.0 and perto(rp.stamina, 100.0, 0.001), "parado: de 0 a 100 em 15 s")
	var ra := PersonagemDados.new()
	ra.stamina = 0.0
	for i in 290:
		ra.atualizar(0.1, false, 1.8, false, false, 0.0)
	quase = ra.stamina
	for i in 10:
		ra.atualizar(0.1, false, 1.8, false, false, 0.0)
	checa(quase < 100.0 and perto(ra.stamina, 100.0, 0.001), "andando: de 0 a 100 em 30 s")
	var ag := PersonagemDados.new()
	ag.atualizar(1.0, true, 1.8, true, false, 0.0)
	var dt := PersonagemDados.new()
	dt.atualizar(1.0, true, 0.75, false, true, 0.0)
	checa(perto(ag.stamina, 100.0 - 2.5, 0.001) and perto(dt.stamina, 100.0 - 100.0 / 60.0, 0.001), "modo rápido agachado gasta 75% e deitado 50%")
	checa(perto(ag.variacao_folego_s, -2.5, 0.001), "variação do fôlego por segundo (diagnóstico)")
	var cq := PersonagemDados.new()
	cq.atualizar(1.0, true, 4.5, false, false, 1.0)
	checa(perto(cq.stamina, 100.0 - 100.0 / 30.0 * 1.3, 0.001), "calor máximo: +30% de gasto (modificador do 2D mantido)")
	f.stamina = 100.0
	f.descanso = 40.0
	checa(f.nome_cansaco() == "Muito cansado" and perto(f.teto_folego(), 0.6, 0.001), "descanso 40: muito cansado, teto 60%")
	for i in 100:
		f.atualizar(0.1, false, 0.0, false, false, 0.0)
	checa(perto(f.stamina, 60.0, 0.01), "o fôlego extra se esvai até o teto")
	f.stamina = 9.0
	checa(not f.pode_pular(), "pular pede 10 de fôlego")
	f.stamina = 50.0
	f.gastar_pulo()
	checa(f.stamina == 40.0, "o pulo gasta 10")

	# --- morte e renascer ---
	var v := PersonagemDados.new()
	var causas: Array[String] = []
	v.morreu.connect(func(c: String) -> void: causas.append(c))
	v.sede = 0.0
	for i in 99:
		v.atualizar(1.0, false, 0.0, false, false, 0.0)
	checa(perto(v.vida, 1.0, 0.001) and not v.morto, "sede em 0 tira 1 de vida por segundo real")
	v.atualizar(1.0, false, 0.0, false, false, 0.0)
	checa(v.morto and causas == ["de sede"], "morre de sede (um aviso só)")
	v.atualizar(1.0, false, 0.0, false, false, 0.0)
	v.passar_horas(5.0, false)
	checa(causas.size() == 1 and v.vida == 0.0 and v.sede == 0.0, "morto, nada mais muda")
	v.renascer()
	checa(not v.morto and v.vida == 100.0 and v.fome == 70.0 and v.sede == 70.0 and v.descanso == 80.0, "renasce: vida cheia, fome e sede 70, descanso 80 (2D)")
	v.receber_dano(250.0, "zombie")
	checa(v.vida == 0.0 and causas[-1] == "atacado por um zumbi", "dano não deixa a vida negativa; causa registrada")

	# --- serialização ---
	var s := PersonagemDados.new()
	s.definir_raca("rat")
	s.definir_origem("mecanico")
	s.genero = "f"
	s.fome = 33.0
	s.condicoes.assign([{"tipo": "Disenteria", "horas": 10.0}])
	s.sangue_t = 2.0
	var s2 := PersonagemDados.new()
	s2.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))
	checa(s2.raca == "rat" and s2.forma_rato() and s2.origem == "mecanico" and s2.genero == "f" and perto(s2.fome, 33.0, 0.001), "para_dict/de_dict pelo JSON: identidade e vitais")
	checa(str(Condicoes.primeira(s2).get("tipo")) == "Disenteria" and perto(s2.sangue_t, 2.0, 0.001) and s2.vida_max == 60.0, "doença, sangue e vida máxima voltam")
	s2.de_dict({"fome": 500.0, "sede": -20.0, "vida": 900.0, "stamina": -5.0})
	checa(s2.fome == 100.0 and s2.sede == 0.0 and s2.vida == s2.vida_max and s2.stamina == 0.0, "de_dict limita valores fora da faixa")

	# --- ligação com o corpo 3D ---
	var cena: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	var j: Jogador = cena.get_node("Jogador")
	await fisica(90)
	var dj: PersonagemDados = Jogadores.dados_de(j)
	checa(dj != null and dj == (j.get_node("Vitais") as VitaisJogador).dados, "o corpo tem os dados, registrados na ponte (Jogadores.dados_de)")
	checa(not ("fome" in j) and not ("vida" in j) and not ("stamina" in j), "o corpo não guarda vitais (estado lógico separado)")
	Input.action_press("run")
	dj.stamina = 50.0
	await fisica(30)
	checa(not j.rapido and dj.stamina > 50.0, "Shift parado não gasta fôlego")
	Input.action_release("run")
	var ctl: Node = j.get_node("ControladorLocal")
	ctl.process_mode = Node.PROCESS_MODE_DISABLED
	j.global_position = Vector3(0, 0.05, -10.5)
	j.reset_physics_interpolation()
	j.intencao_dir = Vector2(0, -1)
	j.intencao_correr = true
	await fisica(60)
	var st_parede: float = dj.stamina
	await fisica(30)
	checa(j.global_position.z > -11.5 and j.rapido and not j.deslocando_rapido() and dj.stamina >= st_parede, "empurrando o muro no modo rápido: não atravessa e não gasta fôlego (z = %.2f)" % j.global_position.z)
	j.intencao_dir = Vector2.ZERO
	j.intencao_correr = false
	ctl.process_mode = Node.PROCESS_MODE_INHERIT
	checa(Relogio.do_mundo != null and Relogio.do_mundo == (cena.get_node("TempoMundo") as TempoMundo).relogio, "a cena tem o relógio do mundo")
	var fome0: float = dj.fome
	Relogio.do_mundo.avancar_horas(2.0)
	checa(perto(dj.fome, fome0 - 2.0 * 2.78, 0.001), "avançar 2 h no relógio desconta a fome uma vez só")
	var r: Relogio = Relogio.do_mundo
	var t0: float = r.total_minutos()
	var fome1: float = dj.fome
	await fisica(60)
	var horas_reais: float = (r.total_minutos() - t0) / 60.0
	checa(horas_reais > 0.0 and perto(fome1 - dj.fome, horas_reais * 2.78, 0.0005), "fome = horas do relógio x 2,78 (sem contagem paralela)")
	var guardado: Dictionary = dj.para_dict()
	j.position = Vector3(0, 0.05, 4)
	Input.action_press("move_right")
	Input.action_press("run")
	await fisica(30)
	checa(j.correndo and dj.stamina < 100.0, "correr com o corpo gasta o fôlego dos dados")
	dj.stamina = 0.0
	dj.exausto = true
	await fisica(5)
	checa(not j.correndo and j.pode_correr == false, "exausto, o corpo não corre")
	checa(perto(j.velocidade_atual(), j.vel_andar * 0.85, 0.001), "exausto, anda 15% mais devagar")
	Input.action_release("move_right")
	Input.action_release("run")
	dj.exausto = false
	dj.stamina = 5.0
	await fisica(2)
	checa(not j.pedir_pulo(), "sem fôlego para o pulo, não pula")
	dj.de_dict(guardado)
	dj.stamina = 100.0
	await fisica(30)
	var antes_pulo: float = dj.stamina
	checa(j.pedir_pulo(), "com fôlego, pula")
	await fisica(1)
	checa(dj.stamina <= antes_pulo - 9.0, "o pulo gastou fôlego dos dados (10, menos a recarga do quadro)")
	await fisica(60)
	dj.receber_dano(1000.0)
	await fisica(2)
	checa((j.get_node("ControladorLocal") as Node).process_mode == Node.PROCESS_MODE_DISABLED, "morto: o controle solta")
	dj.renascer()
	checa((j.get_node("ControladorLocal") as Node).process_mode == Node.PROCESS_MODE_INHERIT, "renasce: o controle volta")
	dj.inventario.adicionar_parcial("pedra", 78)          # 70,2 kg: o dobro da capacidade
	await fisica(3)
	checa(perto(j.fator_velocidade, 0.5, 0.001) and perto(j.velocidade_atual(), j.vel_andar * 0.5, 0.001), "mochila pesada (M3D-02.3): o corpo anda na metade da velocidade")
	dj.inventario.remover("pedra", 78)
	await fisica(3)
	checa(perto(j.fator_velocidade, 1.0, 0.001), "sem o peso, volta ao normal")
	cena.queue_free()
	await frames(2)
	checa(Relogio.do_mundo == null, "a cena saiu e o relógio do mundo junto")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Controles.arquivo))
