class_name DiagnosticoPersonagem
extends CanvasLayer
## Painel PROVISÓRIO de diagnóstico do M3D-02.2/02.4 (Ctrl+F8, só DEV): relógio do mundo e estado do personagem local, com botões
## para o playtest (tempo, necessidades, doenças, infecção, sangue, espécie, sol e habilidades).
## Não é o HUD (M3D-02.5) nem o modo dev.
## Só lê o core pela ponte (Relogio.do_mundo, Jogadores.dados_de) e chama funções do core.

const INTERVALO: float = 0.2

@export var visivel_ao_iniciar: bool = false

var _rotulo: Label
var _acumulado: float = 0.0
var _eventos: Array[String] = []           ## últimos eventos do relógio (hora, fase, dia)
var _relogio_ligado: Relogio = null


func _ready() -> void:
	layer = 95
	Controles.iniciar()
	var fundo := PanelContainer.new()
	fundo.anchor_left = 1.0
	fundo.anchor_right = 1.0
	fundo.offset_left = -470
	fundo.offset_right = -8
	fundo.offset_top = 8
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0, 0, 0, 0.65)
	estilo.set_content_margin_all(8)
	fundo.add_theme_stylebox_override("panel", estilo)
	add_child(fundo)
	var caixa := VBoxContainer.new()
	fundo.add_child(caixa)
	_rotulo = Label.new()
	_rotulo.add_theme_font_size_override("font_size", 14)
	caixa.add_child(_rotulo)
	_linha(caixa, [["Pausar", _pausar], ["×1", _escala.bind(1.0)], ["×10", _escala.bind(10.0)], ["×60", _escala.bind(60.0)]])
	_linha(caixa, [["+1 h", _avancar.bind(1.0)], ["+6 h", _avancar.bind(6.0)], ["+24 h", _avancar.bind(24.0)]])
	_linha(caixa, [["Fome −25", _mexer.bind("fome")], ["Sede −25", _mexer.bind("sede")], ["Descanso −25", _mexer.bind("descanso")]])
	_linha(caixa, [["Dano 20", _dano], ["Renascer", _renascer], ["Meio-dia", _hora.bind(12.0)], ["Noite", _hora.bind(22.0)]])
	_linha(caixa, [["Lepto", _doenca.bind("Leptospirose")], ["Febre", _doenca.bind("Febre da carniça")], ["Disent.", _doenca.bind("Disenteria")], ["Incubar", _incubar]])
	_linha(caixa, [["Mordida vamp.", _mordida], ["+12 h infecção", _avancar_infeccao], ["Curar", _curar]])
	_linha(caixa, [["Sangue bicho", _sangue.bind("bicho")], ["Sangue corpo", _sangue.bind("corpo")], ["Espécie ⟳", _especie]])
	_linha(caixa, [["Diagnóstico", _hab.bind("diagnostico")], ["Ferimentos", _hab.bind("tratar_ferimentos")], ["Cirurgia", _hab.bind("cirurgia")]])
	_linha(caixa, EscalaInterface.OPCOES.map(func(e: float) -> Array: return ["UI %d%%" % roundi(e * 100.0), EscalaInterface.definir.bind(e)]))
	visible = visivel_ao_iniciar


func _linha(pai: Node, botoes: Array) -> void:
	var h := HBoxContainer.new()
	pai.add_child(h)
	for b in botoes:
		var bt := Button.new()
		bt.text = str(b[0])
		bt.focus_mode = Control.FOCUS_NONE        # Espaço continua sendo pulo, não "clicar no botão"
		bt.pressed.connect(b[1] as Callable)
		h.add_child(bt)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("diagnostico") and Dev.ativo():
		visible = not visible
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	var r: Relogio = Relogio.do_mundo
	if r != _relogio_ligado:
		_relogio_ligado = r
		if r != null:
			r.hora_mudou.connect(func(h: int, d: int) -> void: _evento("hora %02d (dia %d)" % [h, d]))
			r.fase_mudou.connect(func(f: int, _d: int) -> void: _evento("fase: " + Relogio.NOMES_FASE[f]))
			r.dia_mudou.connect(func(d: int) -> void: _evento("DIA %d" % d))
	if not visible:
		return
	_acumulado += delta
	if _acumulado >= INTERVALO:
		_acumulado = 0.0
		_rotulo.text = texto()


func _evento(t: String) -> void:
	_eventos.push_front(t)
	if _eventos.size() > 3:
		_eventos.resize(3)


func _dados() -> PersonagemDados:
	var j: Node3D = Jogadores.local()
	return Jogadores.dados_de(j) if j != null else null


func texto() -> String:
	var r: Relogio = Relogio.do_mundo
	var s: String = "DIAGNÓSTICO (DEV) — F8\n"
	if r != null:
		s += "%s%s\nvelocidade ×%s · calor %.2f · %s\n" % [r.texto_relogio(), "  [PAUSADO]" if r.pausado else "",
			str(r.escala), r.calor(), "noite" if r.eh_noite() else "dia"]
		s += "eventos: %s\n" % (", ".join(_eventos) if not _eventos.is_empty() else "—")
	else:
		s += "sem relógio do mundo nesta cena\n"
	var d: PersonagemDados = _dados()
	if d == null:
		return s + "sem personagem"
	s += "\n%s · %s · %s\n" % [d.nome_raca(), Origens.nome(d.origem), "masculino" if d.genero == "m" else "feminino"]
	s += "Vida %.1f / %.0f%s\n" % [d.vida, d.vida_max, "  MORTO (%s)" % d.causa_morte() if d.morto else ""]
	s += "Fôlego %.1f (%+.2f/s, teto %d%%)%s\n" % [d.stamina, d.variacao_folego_s, roundi(d.teto_folego() * 100.0),
		"  EXAUSTO (volta a correr com %d)" % roundi(d.limite_exaustao) if d.exausto else ""]
	var j: Jogador = Jogadores.local() as Jogador       # diagnóstico provisório: lê o estado do corpo
	if j != null:
		var extra: String = " · rápido (gasto %d%%)" % roundi(d.fator_esforco(j.agachado, j.deitado) * 100.0) if j.deslocando_rapido() else ""
		s += "Movimento: %s · %.2f m/s (máx. %.2f)%s\n" % [Jogador.NOMES_ESTADO[j.estado_movimento], j.vel_plano.length(), j.velocidade_atual(), extra]
	s += "Fome %.1f · Sede %.1f\n" % [d.fome, d.sede]
	s += "Descanso %.1f (%s)\n" % [d.descanso, d.nome_cansaco()]
	s += "Saúde: %s\n" % Doencas.texto(d)
	if not d.doenca.is_empty():
		s += "  [teste] %s · estágio %d · %.1f h restantes%s\n" % [str(d.doenca["tipo"]), int(d.doenca.get("estagio", 0.0)),
			float(d.doenca["horas"]), " · soro segura %.1f h" % float(d.doenca["pausa_h"]) if d.doenca.has("pausa_h") else ""]
	if d.incubacao_h >= 0.0:
		s += "  [teste] disenteria incubando: %.1f h\n" % d.incubacao_h
	s += "Sintomas ×: fôlego %.2f · veloc. %.2f · fome %.2f · sede %.2f · vida −%.2f/s\n" % [d.sintoma(0), d.sintoma(1), d.sintoma(2), d.sintoma(4), d.sintoma(3)]
	s += "Sol: %s · exposição %.0f s%s\n" % ["queima ×%.1f" % Infeccao.sol(d) if Infeccao.sol(d) > 0.0 else "não afeta",
		d.sol, " · AO SOL" if d.ao_sol else (" · coberto" if not d.noite else " · noite")]
	if d.sangue_t > 0.0 or d.sequela_h > 0.0:
		s += "Sangue %.1f h (força +%d%%, veloc. +%d%%) · sequela %.1f h\n" % [d.sangue_t, roundi(d.sangue_forca * 100.0), roundi(d.sangue_vel * 100.0), d.sequela_h]
	s += "Temperatura: ambiente %.1f °C · fogueira alvo +%.2f · atual +%.2f · sentida %.1f °C\n" % [d.temperatura_ambiente,
		d.calor_alvo, d.calor_atual, d.temperatura_sentida]
	s += "Cama: %s · habilidades: %s\n" % ["descansando" if d.descansando else "—", ", ".join(d.habilidades) if not d.habilidades.is_empty() else "nenhuma"]
	s += "Velocidade ×%.2f" % d.fator_velocidade()
	return s


func _pausar() -> void:
	if Relogio.do_mundo != null:
		Relogio.do_mundo.pausado = not Relogio.do_mundo.pausado


func _escala(e: float) -> void:
	if Relogio.do_mundo != null:
		Relogio.do_mundo.escala = e


func _avancar(h: float) -> void:
	if Relogio.do_mundo != null:
		Relogio.do_mundo.avancar_horas(h)


func _mexer(campo: String) -> void:
	var d: PersonagemDados = _dados()
	if d != null:
		d.set(campo, maxf(0.0, float(d.get(campo)) - 25.0))


func _dano() -> void:
	var d: PersonagemDados = _dados()
	if d != null:
		d.receber_dano(20.0)


## Hora certa sem fazer o tempo passar (para testar o sol).
func _hora(h: float) -> void:
	if Relogio.do_mundo != null:
		Relogio.do_mundo.definir(Relogio.do_mundo.dia, h * 60.0)


func _doenca(tipo: String) -> void:
	var d: PersonagemDados = _dados()
	if d != null:
		d.doenca = Doencas.nova(tipo)
		d.avisar("[teste] %s." % tipo)


func _incubar() -> void:
	var d: PersonagemDados = _dados()
	if d != null and d.doenca.is_empty():
		d.incubacao_h = RegrasSobrevivencia.num("bebida", "incubacao_min_h")
		d.avisar("[teste] disenteria incubando (2 h).")


func _mordida() -> void:
	var d: PersonagemDados = _dados()
	if d != null:
		d.avisar(Infeccao.morder(d))


func _avancar_infeccao() -> void:
	var d: PersonagemDados = _dados()
	if d != null and Infeccao.ativa(d):
		d.passar_horas(12.0, false)              # só o personagem, sem mexer no relógio do mundo


func _curar() -> void:
	var d: PersonagemDados = _dados()
	if d != null:
		d.doenca = {}
		d.incubacao_h = -1.0
		d.sol = 0.0


func _sangue(fonte: String) -> void:
	var d: PersonagemDados = _dados()
	if d != null:
		var msg: String = Sangue.beber(d, fonte)
		d.avisar(msg if msg != "" else "Você não tem por que beber sangue.")


func _especie() -> void:
	var d: PersonagemDados = _dados()
	if d == null:
		return
	var ordem: Array = PersonagemDados.NOMES_RACA.keys()
	d.definir_raca(str(ordem[(ordem.find(d.raca) + 1) % ordem.size()]), false)
	d.avisar("[teste] espécie: %s." % d.nome_raca())


func _hab(h: String) -> void:
	var d: PersonagemDados = _dados()
	if d == null:
		return
	if d.habilidades.has(h):
		d.habilidades.erase(h)
	else:
		d.habilidades.append(h)


func _renascer() -> void:
	var d: PersonagemDados = _dados()
	if d != null and d.morto:
		d.renascer()
