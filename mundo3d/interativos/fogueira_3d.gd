# Portado de: scripts/world/fogueira.gd (2D v2d-final). Revisão 2 da 02.4: a estrutura fica no mundo quando o fogo
# apaga. Regras do fogo em FogueiraDados/Fogo (core); aqui o corpo 3D provisório e a ligação com o relógio do mundo.
class_name Fogueira3D
extends Interativo
## ESTRUTURA da fogueira: lugar, origem (mapa/partida) e se é da comunidade (sempre acesa, sem gastar, não se
## apaga na mão). O FOGO (aceso, combustível, tarefa) é 'dados'. E: menu com acender (isqueiro/broca), pôr
## combustível, ferver água suja, apagar. Acesa, aquece quem está a até 2,5 m.

@export var comunidade: bool = false
## Combustível com que a fogueira do mapa começa (< 0 = o padrão das regras). Configurável pelo AWE.
@export var combustivel_inicial_h: float = -1.0
@export var comeca_acesa: bool = false

var dados: FogueiraDados = null
var _relogio: Relogio = null
var _corpo_tarefa: Node3D = null
var _luz: OmniLight3D
var _chamas: MeshInstance3D
var _t: float = 0.0


func _ready() -> void:
	super()
	prioridade = PRIORIDADE_SUPORTE
	meia_base = Vector2(0.35, 0.35)
	alcance_m = float(Fogo.r()["raio_m"])
	add_to_group("fogueira")
	if dados == null:
		dados = FogueiraDados.da_comunidade() if comunidade else FogueiraDados.montada()
		if not comunidade:
			if combustivel_inicial_h >= 0.0:
				dados.combustivel_h = combustivel_inicial_h
			dados.acesa = comeca_acesa and dados.combustivel_h > 0.0
	_t = randf() * 10.0
	_montar_visual()


func _exit_tree() -> void:
	_desligar()


func _montar_visual() -> void:
	for i in 9:
		var a: float = TAU * i / 9.0
		var s := SphereMesh.new()
		s.radius = 0.09
		s.height = 0.14
		malha(s, Color(0.36, 0.35, 0.33), Vector3(cos(a) * 0.38, 0.06, sin(a) * 0.38))
	var lenha := BoxMesh.new()
	lenha.size = Vector3(0.55, 0.07, 0.08)
	malha(lenha, Color(0.25, 0.16, 0.09), Vector3(0, 0.05, 0)).rotation.y = 0.5
	var lenha2 := BoxMesh.new()
	lenha2.size = Vector3(0.55, 0.07, 0.08)
	malha(lenha2, Color(0.30, 0.19, 0.10), Vector3(0, 0.08, 0)).rotation.y = -0.6
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.2
	cone.height = 0.6
	_chamas = malha(cone, Color(1.0, 0.55, 0.15), Vector3(0, 0.33, 0), 3.0)
	_luz = OmniLight3D.new()
	_luz.light_color = Color(1.0, 0.7, 0.4)
	_luz.omni_range = 7.0
	_luz.shadow_enabled = false                  # sem sombra: orçamento da GTX 1650
	_luz.position = Vector3(0, 0.6, 0)
	add_child(_luz)


func _process(delta: float) -> void:
	if _relogio != Relogio.do_mundo:
		_desligar()
		_relogio = Relogio.do_mundo
		if _relogio != null:
			_relogio.tempo_passou.connect(_ao_passar_tempo)
	_t += delta
	var k: float = dados.intensidade()
	_chamas.visible = k > 0.0
	_luz.visible = k > 0.0
	_luz.light_energy = (1.15 + 0.22 * sin(_t * 17.0) + 0.1 * sin(_t * 41.0)) * k
	_chamas.scale = Vector3.ONE * maxf(0.05, k * (1.0 + 0.12 * sin(_t * 13.0)))


func _physics_process(delta: float) -> void:
	if dados.tarefa == "" or _corpo_tarefa == null or not is_instance_valid(_corpo_tarefa):
		return
	var corpo: Node3D = _corpo_tarefa
	var d: PersonagemDados = _dados(corpo)
	var perto: bool = Plano.dist_nos(self, corpo) < alcance_m
	var msg: String = dados.passo(delta, perto, func(id: String, q: int, e: Dictionary) -> void: Interacoes.largar_item(corpo, id, q, e))
	if d != null:
		d.avisar(msg)
	if dados.tarefa == "":
		_corpo_tarefa = null


func _ao_passar_tempo(horas: float, _pulado: bool) -> void:
	dados.passar_horas(horas)


func _desligar() -> void:
	if _relogio != null and _relogio.tempo_passou.is_connected(_ao_passar_tempo):
		_relogio.tempo_passou.disconnect(_ao_passar_tempo)
	_relogio = null


## Acesa e 'p' a até 2,5 m: aquece (Interacoes.aquecido).
func aquece(p: Vector3) -> bool:
	return dados.aquece() and Vector2(p.x - global_position.x, p.z - global_position.z).length() <= float(Fogo.r()["raio_aquecer_m"])


func influencia_termica(p: Vector3) -> float:
	return dados.influencia_termica(Vector2(p.x - global_position.x, p.z - global_position.z).length())


## Ruído mínimo de quem está fervendo (2D: 190). Os sentidos dos inimigos usam no M3D-03.
func ruido() -> float:
	return float(Fogo.r()["ruido_fervendo"]) if dados.tarefa == "ferver" else 0.0


func texto(corpo: Node3D) -> String:
	var d: PersonagemDados = _dados(corpo)
	return dados.texto(d) if d != null and not d.morto else ""


func opcoes(corpo: Node3D) -> Array:
	var d: PersonagemDados = _dados(corpo)
	if d == null or dados.tarefa != "":
		return []
	var ops: Array = []
	if dados.acesa and d.inventario.contar("agua_suja") > 0:
		ops.append(opcao("Ferver água suja (%d)" % d.inventario.contar("agua_suja"), func() -> void: _iniciar(corpo, dados.comecar_ferver(d))))
	if not dados.acesa:
		for a in Fogo.acendedores():
			var i: int = Fogo.slot_acendedor(d.inventario, str(a))
			if i >= 0:
				var rec: Dictionary = Fogo.acendedor(str(a))
				ops.append(opcao("Acender com %s (%d %s)" % [Itens.nome(str(a)).to_lower(), Fogo.recurso(d.inventario.slots[i]), str(rec["nome_recurso"])],
					func() -> void: _iniciar(corpo, dados.comecar_acender(d, str(a)))))
	if not dados.infinita:
		for c in Fogo.combustiveis():
			if d.inventario.contar(str(c)) > 0:
				ops.append(opcao("Pôr %s (+%s, tem %d)" % [Itens.nome(str(c)).to_lower(), Fogo.texto_horas(Fogo.horas_combustivel(str(c))), d.inventario.contar(str(c))],
					func() -> void: d.avisar(dados.abastecer(d, FogueiraDados._slot_de(d.inventario, str(c))))))
		if dados.acesa:
			ops.append(opcao("Apagar (guarda o combustível)", func() -> void: d.avisar(dados.apagar())))
	if ops.size() > 1:
		ops.append(opcao("Cancelar", func() -> void: pass))
	elif ops.is_empty() and not dados.infinita:
		ops.append(opcao("Ver", func() -> void: d.avisar(_motivo_vazio(d))))
	return ops


func _iniciar(corpo: Node3D, msg: String) -> void:
	var d: PersonagemDados = _dados(corpo)
	if dados.tarefa != "":
		_corpo_tarefa = corpo
	d.avisar(msg)


func _motivo_vazio(d: PersonagemDados) -> String:
	if dados.acesa:
		return "A fogueira está acesa (%s de combustível)." % Fogo.texto_horas(dados.combustivel_h)
	if dados.combustivel_h <= 0.0:
		return "Sem combustível: ponha folhas, galhos ou lenha antes de acender."
	return dados.motivo_nao_acender(d, "isqueiro")


func para_dict() -> Dictionary:
	return super().merged({"comunidade": comunidade, "fogo": dados.para_dict()})
