class_name VitaisJogador
extends Node
## Liga o PersonagemDados (core) ao corpo do jogador (o pai). O corpo não sabe de fôlego nem de fome: este nó
## lê o estado do corpo, atualiza os dados e devolve só fatores (pode correr, pode pular, velocidade).
## O tempo de jogo vem do Relogio do mundo (tempo_passou); este nó não conta horas.

var dados: PersonagemDados = PersonagemDados.new()
var _relogio: Relogio = null

@onready var corpo: Jogador = get_parent() as Jogador


func _enter_tree() -> void:
	Jogadores.definir_dados(get_parent() as Node3D, dados)


func _ready() -> void:
	if corpo == null:
		return
	corpo.pulou.connect(dados.gastar_pulo)
	dados.morreu.connect(_ao_morrer)
	dados.renasceu.connect(_ao_renascer)
	dados.inventario.sobrou.connect(_ao_sobrar)      # o que não coube (kit da origem...) vai para o chão


func _exit_tree() -> void:
	_desligar_relogio()


func _physics_process(delta: float) -> void:
	if corpo == null:
		return
	if _relogio != Relogio.do_mundo:
		_desligar_relogio()
		_relogio = Relogio.do_mundo
		if _relogio != null:
			_relogio.tempo_passou.connect(_ao_passar_tempo)
	dados.noite = _relogio.eh_noite() if _relogio != null else false
	dados.ao_sol = _relogio != null and not dados.noite and not Interacoes.coberto(corpo)
	dados.temperatura_ambiente = _relogio.temperatura() if _relogio != null else 23.0
	dados.calor_alvo = Interacoes.influencia_termica(corpo)
	if dados.descansando and corpo.intencao_dir.length() > 0.1:      # 2D: mexer-se levanta da cama
		dados.avisar(Sono.levantar(dados))
		corpo.definir_postura(Jogador.Postura.EM_PE)
	dados.atualizar(delta, corpo.deslocando_rapido(), corpo.vel_plano.length(), corpo.agachado, corpo.deitado, _calor())
	corpo.pode_correr = dados.pode_correr()
	corpo.pode_pular = dados.pode_pular()
	corpo.fator_velocidade = dados.fator_velocidade()


func _ao_sobrar(id: String, qtd: int, extra: Dictionary) -> void:
	Interacoes.largar_item(corpo, id, qtd, extra)


func _calor() -> float:
	return _relogio.calor() if _relogio != null else 0.0


func _ao_passar_tempo(horas: float, pulado: bool) -> void:
	dados.passar_horas(horas, pulado, esforco(), _calor())


## Fração do esforço do modo rápido agora (0 se não está se deslocando rápido).
func esforco() -> float:
	if corpo == null or not corpo.deslocando_rapido():
		return 0.0
	return dados.fator_esforco(corpo.agachado, corpo.deitado)


func _desligar_relogio() -> void:
	if _relogio != null and _relogio.tempo_passou.is_connected(_ao_passar_tempo):
		_relogio.tempo_passou.disconnect(_ao_passar_tempo)
	_relogio = null


## Morto, o corpo para e o controle solta (o fluxo de morte e respawn vem depois).
func _ao_morrer(_causa: String) -> void:
	corpo.intencao_dir = Vector2.ZERO
	corpo.intencao_correr = false
	var ctl: Node = corpo.get_node_or_null("ControladorLocal")
	if ctl != null:
		ctl.process_mode = Node.PROCESS_MODE_DISABLED


func _ao_renascer() -> void:
	var ctl: Node = corpo.get_node_or_null("ControladorLocal")
	if ctl != null:
		ctl.process_mode = Node.PROCESS_MODE_INHERIT
