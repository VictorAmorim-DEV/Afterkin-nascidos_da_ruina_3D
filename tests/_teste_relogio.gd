extends "res://tests/util/teste_base.gd"
## M3D-02.2: Relogio (core/mundo): fases e horários do 2D, progressão, virada de dia, avanço controlado,
## eventos de hora/fase/dia e a soma das horas emitidas (uma contagem só).

var horas_emitidas: float = 0.0
var horas_puladas: float = 0.0
var horas_viradas: Array[int] = []
var fases: Array[int] = []
var dias: Array[int] = []


func rodar() -> void:
	var r := Relogio.new()
	checa(r.dia == 1 and perto(r.minutos, 480.0, 0.001) and r.fase() == Relogio.Fase.MANHA, "começa no dia 1, 08:00, MANHÃ (2D)")
	checa(perto(r.minutos_por_segundo, 0.6, 0.0001) and perto(Relogio.MINUTOS_DIA / r.minutos_por_segundo, 2400.0, 0.01), "dia de 40 min reais (0,6 min de jogo/s)")

	# --- as seis fases nos horários do 2D ---
	var esperado: Array = [[0.0, 0], [4.99, 0], [5.0, 1], [6.99, 1], [7.0, 2], [11.99, 2], [12.0, 3], [15.99, 3],
		[16.0, 4], [18.99, 4], [19.0, 5], [23.99, 5]]
	var fases_ok: bool = true
	for e in esperado:
		if Relogio.fase_na_hora(float(e[0])) != int(e[1]):
			fases_ok = false
	checa(fases_ok, "fases: madrugada 0–5, amanhecer 5–7, manhã 7–12, tarde 12–16, tardezinha 16–19, noite 19–24")
	checa(Relogio.NOMES_FASE.size() == 6 and Relogio.NOMES_FASE[2] == "MANHÃ", "seis nomes de fase")
	r.definir(1, 5.0 * 60.0 + 59.0)
	var noite_cedo: bool = r.eh_noite()
	r.definir(1, 6.0 * 60.0)
	checa(noite_cedo and not r.eh_noite(), "noite para a visão: antes das 6h e a partir das 19h (2D)")

	# --- temperatura e calor (curva do 2D) ---
	r.definir(1, 14.0 * 60.0)
	checa(perto(r.temperatura(), 33.0, 0.01) and perto(r.calor(), 1.0, 0.001), "14h: 33 °C, calor máximo")
	r.definir(1, 2.0 * 60.0)
	checa(perto(r.temperatura(), 13.0, 0.01) and r.calor() == 0.0, "2h: 13 °C, sem calor")

	# --- progressão em tempo real ---
	r.definir(1, 480.0)
	r.tempo_passou.connect(_ao_passar)
	r.hora_mudou.connect(func(h: int, _d: int) -> void: horas_viradas.append(h))
	r.fase_mudou.connect(func(f: int, _d: int) -> void: fases.append(f))
	r.dia_mudou.connect(func(d: int) -> void: dias.append(d))
	for i in 600:
		r.avancar_real(0.1)                      # 60 s reais = 36 min de jogo
	checa(perto(r.minutos, 480.0 + 36.0, 0.01), "60 s reais = 36 min de jogo (08:36)")
	checa(perto(horas_emitidas, 0.6, 0.0001) and horas_puladas == 0.0, "horas emitidas = tempo que passou (0,6 h)")
	r.pausado = true
	r.avancar_real(100.0)
	checa(perto(r.minutos, 516.0, 0.01), "pausado: o tempo não anda")
	r.pausado = false
	r.escala = 10.0
	r.avancar_real(10.0)
	checa(perto(r.minutos, 516.0 + 60.0, 0.01), "escala ×10 (playtest): 10 s = 1 h")
	r.escala = 1.0

	# --- virada de dia e eventos ---
	horas_viradas.clear()
	fases.clear()
	dias.clear()
	horas_emitidas = 0.0
	r.definir(1, 23.0 * 60.0 + 50.0)
	r.avancar_real(30.0 / 0.6)                  # 30 min de jogo
	checa(r.dia == 2 and perto(r.minutos, 20.0, 0.01), "23:50 + 30 min = dia 2, 00:20")
	checa(dias == [2] and horas_viradas == [0] and fases == [Relogio.Fase.MADRUGADA], "eventos: dia 2, hora 0, fase madrugada")
	checa(perto(horas_emitidas, 0.5, 0.0001), "a soma das horas bate (0,5 h, dividida na virada)")

	# --- avanço controlado: 24 h, todas as horas, as 6 fases e um dia, uma vez cada ---
	horas_viradas.clear()
	fases.clear()
	dias.clear()
	horas_emitidas = 0.0
	horas_puladas = 0.0
	r.definir(3, 480.0)
	r.avancar_horas(24.0)
	checa(r.dia == 4 and perto(r.minutos, 480.0, 0.001), "avançar 24 h: dia 4, 08:00")
	checa(horas_viradas.size() == 24 and horas_viradas[0] == 9 and horas_viradas[-1] == 8, "24 viradas de hora, de 09 a 08")
	checa(fases == [3, 4, 5, 0, 1, 2], "as seis fases em ordem: tarde, tardezinha, noite, madrugada, amanhecer, manhã")
	checa(dias == [4], "um dia novo")
	checa(perto(horas_puladas, 24.0, 0.0001) and perto(horas_emitidas, 24.0, 0.0001), "24 h emitidas como avanço controlado, sem sobra nem duplicata")
	r.pausado = true
	r.avancar(90.0)
	checa(perto(r.minutos, 570.0, 0.001), "o avanço controlado vale mesmo pausado")
	r.pausado = false

	# --- avanço longo sem deriva ---
	r.definir(1, 0.0)
	for i in 100:
		r.avancar(14.4)                          # 100 × 14,4 min = 1 dia
	checa(r.dia == 2 and perto(r.minutos, 0.0, 0.01), "100 avanços pequenos = exatamente 1 dia")

	# --- texto e serialização ---
	r.definir(5, 19.0 * 60.0 + 5.0)
	checa(r.texto_relogio().begins_with("DIA 5 • 19:05 • NOITE"), "texto do relógio: \"%s\"" % r.texto_relogio())
	var r2 := Relogio.new()
	r2.de_dict(JSON.parse_string(JSON.stringify(r.para_dict())))
	checa(r2.dia == 5 and perto(r2.minutos, r.minutos, 0.001), "para_dict/de_dict (passa pelo JSON)")
	r2.de_dict({"dia": -3, "minutos": 99999.0})
	checa(r2.dia == 1 and r2.minutos < 1440.0, "de_dict limita valores inválidos")

	# --- TempoMundo: um relógio só por mundo ---
	var t1 := TempoMundo.new()
	var t2 := TempoMundo.new()
	root.add_child(t1)
	root.add_child(t2)
	checa(Relogio.do_mundo == t1.relogio and t2.relogio == t1.relogio, "dois TempoMundo usam o mesmo relógio do mundo")
	var antes: float = t1.relogio.total_minutos()
	await frames(10)
	checa(t1.relogio.total_minutos() > antes, "o TempoMundo faz o relógio andar")
	t1.set_process(false)
	t2.set_process(false)
	antes = t1.relogio.total_minutos()
	t2._process(10.0)
	var pelo_segundo: float = t1.relogio.total_minutos() - antes
	t1._process(10.0)
	var pelo_dono: float = t1.relogio.total_minutos() - antes - pelo_segundo
	checa(pelo_segundo == 0.0 and perto(pelo_dono, 6.0, 0.0001), "com dois TempoMundo, só o dono faz o tempo andar (sem contar em dobro)")
	t2.queue_free()
	t1.queue_free()
	await frames(2)
	checa(Relogio.do_mundo == null, "sem TempoMundo, sem relógio do mundo")


func _ao_passar(h: float, pulado: bool) -> void:
	horas_emitidas += h
	if pulado:
		horas_puladas += h
