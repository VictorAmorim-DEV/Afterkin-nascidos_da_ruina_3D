class_name Jogador
extends CharacterBody3D
## Corpo 3D do jogador. Só aplica INTENÇÕES (direção no chão, correr, agachar): não lê teclado nem câmera.
## Quem preenche as intenções é um controlador (controlador_local.gd agora; um de rede depois).
## Não conhece sistemas de gameplay (fôlego, peso, doença...). Eles entram depois como fatores de velocidade.

signal postura_mudou(agachado: bool)

## Velocidades do 2D convertidas (78, 128 e 42 u/s; aceleração 300 e frenagem 420 u/s²; 1 m = 49,48 u).
@export var vel_andar: float = 1.58         ## m/s
@export var vel_correr: float = 2.59        ## m/s
@export var vel_agachado: float = 0.85      ## m/s
@export var aceleracao: float = 6.06        ## m/s²
@export var frenagem: float = 8.49          ## m/s²
@export var altura_em_pe: float = 1.8       ## m
@export var altura_agachado: float = 1.2    ## m
@export var raio: float = 0.35              ## m
## Este computador controla este corpo (para Jogadores.local()).
@export var eh_local: bool = true

# --- intenções (escritas pelo controlador) ---
## Direção desejada no plano do chão (x, z), comprimento até 1.
var intencao_dir: Vector2 = Vector2.ZERO
var intencao_correr: bool = false

# --- estado ---
var agachado: bool = false
var correndo: bool = false
## Velocidade horizontal no plano do chão (m/s).
var vel_plano: Vector2 = Vector2.ZERO
## Para onde o corpo olha (radianos, em torno de Y; 0 = -Z).
var face: float = 0.0

@onready var _colisao: CollisionShape3D = $Colisao
@onready var _visual: Node3D = $Visual
var _capsula: CapsuleShape3D
var _gravidade: float = 9.8


func _enter_tree() -> void:
	Jogadores.registrar(self)


func _exit_tree() -> void:
	Jogadores.remover(self)


func _ready() -> void:
	_gravidade = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	_capsula = (_colisao.shape as CapsuleShape3D).duplicate() as CapsuleShape3D
	_colisao.shape = _capsula
	_aplicar_altura(altura_em_pe)
	face = _visual.rotation.y


func _physics_process(delta: float) -> void:
	var dir: Vector2 = intencao_dir.limit_length(1.0)
	var movendo: bool = dir.length_squared() > 0.0001
	correndo = intencao_correr and movendo and not agachado

	var alvo: Vector2 = dir * velocidade_atual()
	vel_plano = Jogador.acelerar(vel_plano, alvo, aceleracao if movendo else frenagem, delta)

	if not is_on_floor():
		velocity.y -= _gravidade * delta
	velocity.x = vel_plano.x
	velocity.z = vel_plano.y
	move_and_slide()
	# se bateu em algo, a velocidade real mudou: mantém a do plano em sincronia
	vel_plano = Vector2(velocity.x, velocity.z)

	if movendo:
		_virar_para(dir, delta)


## Velocidade máxima do estado atual (m/s). Os sistemas futuros entram aqui como fatores.
func velocidade_atual() -> float:
	if agachado:
		return vel_agachado
	return vel_correr if correndo else vel_andar


## Liga/desliga o agachar. Só levanta se houver espaço acima. Devolve se mudou.
func alternar_agachar() -> bool:
	return definir_agachado(not agachado)


func definir_agachado(quer: bool) -> bool:
	if quer == agachado:
		return false
	if not quer and not cabe_em_pe():
		return false
	agachado = quer
	_aplicar_altura(altura_agachado if agachado else altura_em_pe)
	postura_mudou.emit(agachado)
	return true


## Há espaço para ficar de pé aqui (nada no volume da cápsula em pé)?
func cabe_em_pe() -> bool:
	var forma := CapsuleShape3D.new()
	forma.radius = raio * 0.95
	forma.height = altura_em_pe - 0.1
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = forma
	q.transform = Transform3D(Basis.IDENTITY, global_position + Vector3(0.0, altura_em_pe * 0.5 + 0.05, 0.0))
	q.exclude = [get_rid()]
	q.collision_mask = collision_mask
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func altura_atual() -> float:
	return _capsula.height


## Aproxima a velocidade do alvo com aceleração constante (m/s²). Pura, para os testes.
static func acelerar(atual: Vector2, alvo: Vector2, taxa: float, delta: float) -> Vector2:
	return atual.move_toward(alvo, taxa * delta)


## Ângulo em Y que faz o -Z do corpo apontar para a direção do chão.
static func angulo_da_direcao(dir: Vector2) -> float:
	return atan2(-dir.x, -dir.y)


func _virar_para(dir: Vector2, delta: float) -> void:
	var taxa: float = 9.0 if agachado else (7.0 if correndo else 14.0)     # mesmas taxas do 2D
	var alvo_face: float = Jogador.angulo_da_direcao(dir)
	face = wrapf(face + wrapf(alvo_face - face, -PI, PI) * minf(1.0, delta * taxa), -PI, PI)
	_visual.rotation.y = face


func _aplicar_altura(h: float) -> void:
	_capsula.height = h
	_capsula.radius = raio
	_colisao.position.y = h * 0.5
	_visual.scale.y = h / altura_em_pe
