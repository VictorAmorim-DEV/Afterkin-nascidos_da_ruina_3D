class_name Jogador
extends CharacterBody3D
## Corpo 3D do jogador. Só aplica INTENÇÕES (direção no chão, correr, postura, pulo): não lê teclado nem câmera.
## Quem preenche as intenções é um controlador (controlador_local.gd agora; um de rede depois).
## Não conhece sistemas de gameplay (fôlego, peso, doença...). Eles entram depois como fatores de velocidade.

signal postura_mudou(postura: int)

enum Postura { EM_PE, AGACHADO, DEITADO }

## Velocidades do 2D convertidas (78, 128, 42 e 19 u/s; aceleração 300 e frenagem 420 u/s²; 1 m = 49,48 u).
@export_group("Velocidades")
@export var vel_andar: float = 1.58         ## m/s
@export var vel_correr: float = 2.59        ## m/s
@export var vel_agachado: float = 0.85      ## m/s
@export var vel_deitado: float = 0.38       ## m/s
@export var aceleracao: float = 6.06        ## m/s²
@export var frenagem: float = 8.49          ## m/s²
@export_group("Corpo")
@export var altura_em_pe: float = 1.8       ## m
@export var altura_agachado: float = 1.2    ## m
@export var altura_deitado: float = 0.7     ## m (mínimo = 2 × raio)
@export var raio: float = 0.35              ## m
@export_group("Pulo e degraus")
@export var altura_pulo: float = 0.55       ## m no ápice
@export var altura_degrau: float = 0.35     ## m: o maior degrau ou meio-fio que sobe andando
@export_group("")
## Este computador controla este corpo (para Jogadores.local()).
@export var eh_local: bool = true

# --- intenções (escritas pelo controlador) ---
## Direção desejada no plano do chão (x, z), comprimento até 1.
var intencao_dir: Vector2 = Vector2.ZERO
var intencao_correr: bool = false

# --- estado ---
var postura: Postura = Postura.EM_PE
var agachado: bool:
	get: return postura == Postura.AGACHADO
var deitado: bool:
	get: return postura == Postura.DEITADO
var correndo: bool = false
## Velocidade horizontal no plano do chão (m/s).
var vel_plano: Vector2 = Vector2.ZERO
## Para onde o corpo olha (radianos, em torno de Y; 0 = -Z).
var face: float = 0.0
## Quantas vezes subiu um degrau (para os testes e o monitor).
var degraus_subidos: int = 0

@onready var _colisao: CollisionShape3D = $Colisao
@onready var _visual: Node3D = $Visual
@onready var _pose: Node3D = $Visual/Pose
var _capsula: CapsuleShape3D
var _gravidade: float = 9.8
var _pulo_pedido: bool = false


func _enter_tree() -> void:
	Jogadores.registrar(self)


func _exit_tree() -> void:
	Jogadores.remover(self)


func _ready() -> void:
	_gravidade = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	_capsula = (_colisao.shape as CapsuleShape3D).duplicate() as CapsuleShape3D
	_colisao.shape = _capsula
	_aplicar_postura()
	face = _visual.rotation.y


func _physics_process(delta: float) -> void:
	var dir: Vector2 = intencao_dir.limit_length(1.0)
	var movendo: bool = dir.length_squared() > 0.0001
	correndo = intencao_correr and movendo and postura == Postura.EM_PE

	var alvo: Vector2 = dir * velocidade_atual()
	vel_plano = Jogador.acelerar(vel_plano, alvo, aceleracao if movendo else frenagem, delta)

	var no_chao: bool = is_on_floor()
	if _pulo_pedido:
		_pulo_pedido = false
		if no_chao and postura == Postura.EM_PE:
			velocity.y = sqrt(2.0 * _gravidade * altura_pulo)
			no_chao = false
	if not no_chao:
		velocity.y -= _gravidade * delta
	velocity.x = vel_plano.x
	velocity.z = vel_plano.y

	if no_chao and movendo and _subir_degrau(delta):
		velocity.y = 0.0
	else:
		move_and_slide()
		# se bateu em algo, a velocidade real mudou: mantém a do plano em sincronia
		vel_plano = Vector2(velocity.x, velocity.z)

	if movendo:
		_virar_para(dir, delta)


## Velocidade máxima do estado atual (m/s). Os sistemas futuros entram aqui como fatores.
func velocidade_atual() -> float:
	match postura:
		Postura.AGACHADO: return vel_agachado
		Postura.DEITADO: return vel_deitado
	return vel_correr if correndo else vel_andar


## Pede um pulo. Se não está em pé, primeiro levanta (como no 2D). Devolve se fez algo.
func pedir_pulo() -> bool:
	if postura != Postura.EM_PE:
		return definir_postura(Postura.EM_PE)
	if not is_on_floor():
		return false
	_pulo_pedido = true
	return true


## Ctrl: agachado ↔ em pé (deitado → agachado), como no 2D.
func alternar_agachar() -> bool:
	return definir_postura(Postura.EM_PE if postura == Postura.AGACHADO else Postura.AGACHADO)


## Z: deitado ↔ em pé.
func alternar_deitar() -> bool:
	return definir_postura(Postura.EM_PE if postura == Postura.DEITADO else Postura.DEITADO)


func definir_agachado(quer: bool) -> bool:
	return definir_postura(Postura.AGACHADO if quer else Postura.EM_PE)


## Troca a postura. Para ficar mais alto, precisa de espaço livre acima. Devolve se mudou.
func definir_postura(nova: Postura) -> bool:
	if nova == postura:
		return false
	var h: float = altura_da(nova)
	if h > _capsula.height + 0.001 and not cabe_com_altura(h):
		return false
	postura = nova
	_aplicar_postura()
	postura_mudou.emit(postura)
	return true


func altura_da(p: Postura) -> float:
	match p:
		Postura.AGACHADO: return altura_agachado
		Postura.DEITADO: return altura_deitado
	return altura_em_pe


## Há espaço para ficar de pé aqui?
func cabe_em_pe() -> bool:
	return cabe_com_altura(altura_em_pe)


## Nada ocupa o volume de uma cápsula dessa altura no lugar do corpo?
func cabe_com_altura(h: float) -> bool:
	var forma := CapsuleShape3D.new()
	forma.radius = raio * 0.95
	forma.height = maxf(h - 0.1, forma.radius * 2.0)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = forma
	q.transform = Transform3D(Basis.IDENTITY, global_position + Vector3(0.0, h * 0.5 + 0.05, 0.0))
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


## Degrau: se o passo horizontal bate numa "parede" baixa, testa subir, avançar e descer sobre ela.
## Só aceita se cair num chão andável e a subida for até altura_degrau. Devolve se subiu.
func _subir_degrau(delta: float) -> bool:
	var passo := Vector3(velocity.x, 0.0, velocity.z) * delta
	if passo.length_squared() < 0.000001:
		return false
	var inicio: Transform3D = global_transform
	var r := PhysicsTestMotionResult3D.new()
	var p := PhysicsTestMotionParameters3D.new()
	p.from = inicio.translated(Vector3(0.0, 0.05, 0.0))     # um pouco acima, para não acusar o próprio chão
	p.motion = passo + passo.normalized() * 0.1             # sonda um pouco além do passo do frame
	if not PhysicsServer3D.body_test_motion(get_rid(), p, r):
		return false                                           # nada na frente
	# Rampa suave fica com o move_and_slide. Quina de degrau dá normal inclinada (~0,7) pela ponta da cápsula,
	# por isso o limite aqui é mais alto que o floor_max_angle.
	if r.get_collision_normal().y > 0.9:
		return false
	# sobe
	p.motion = Vector3(0.0, altura_degrau, 0.0)
	PhysicsServer3D.body_test_motion(get_rid(), p, r)
	var em_cima: Transform3D = inicio.translated(r.get_travel())
	# avança
	p.from = em_cima
	p.motion = passo
	var bateu: bool = PhysicsServer3D.body_test_motion(get_rid(), p, r)
	if bateu and r.get_travel().length() < passo.length() * 0.5:
		return false                                           # parede alta
	var frente: Transform3D = em_cima.translated(r.get_travel() if bateu else passo)
	# desce
	p.from = frente
	p.motion = Vector3(0.0, -altura_degrau - 0.05, 0.0)
	if not PhysicsServer3D.body_test_motion(get_rid(), p, r):
		return false                                           # sem chão (beirada)
	var fim: Vector3 = frente.translated(r.get_travel()).origin
	# a varredura pousa na quina (normal inclinada); um raio um pouco à frente lê a face de cima
	var dir3: Vector3 = passo.normalized()
	var de: Vector3 = Vector3(fim.x, inicio.origin.y + altura_degrau + 0.3, fim.z) + dir3 * (raio + 0.05)
	var q := PhysicsRayQueryParameters3D.create(de, de + Vector3(0.0, -(altura_degrau + 0.5), 0.0), collision_mask, [get_rid()])
	var chao: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	if chao.is_empty():
		return false
	var normal: Vector3 = chao["normal"]
	if normal.y < cos(floor_max_angle):
		return false                                           # rampa íngreme
	var topo: float = (chao["position"] as Vector3).y
	if topo - inicio.origin.y > altura_degrau + 0.01:
		return false                                           # o topo é alto demais (a varredura pousou na quina)
	var subida: float = fim.y - inicio.origin.y
	if subida < 0.003 or subida > altura_degrau + 0.01:      # 0,003: acima da folga de colisão
		return false
	global_position = fim
	degraus_subidos += 1
	return true


func _virar_para(dir: Vector2, delta: float) -> void:
	var taxa: float = 14.0                                    # mesmas taxas do 2D
	match postura:
		Postura.AGACHADO: taxa = 9.0
		Postura.DEITADO: taxa = 5.0
	if correndo:
		taxa = 7.0
	var alvo_face: float = Jogador.angulo_da_direcao(dir)
	face = wrapf(face + wrapf(alvo_face - face, -PI, PI) * minf(1.0, delta * taxa), -PI, PI)
	_visual.rotation.y = face


## Ajusta a colisão e o visual provisório à postura.
## Deitado, a colisão é a cápsula mínima (0,7 m) no lugar do corpo; o visual deita para a frente.
func _aplicar_postura() -> void:
	var h: float = altura_da(postura)
	_capsula.radius = raio
	_capsula.height = h
	_colisao.position.y = h * 0.5
	if postura == Postura.DEITADO:
		_pose.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
		_pose.position = Vector3(0.0, raio, altura_em_pe * 0.5)
		_pose.scale = Vector3.ONE
	else:
		_pose.rotation = Vector3.ZERO
		_pose.position = Vector3.ZERO
		_pose.scale = Vector3(1.0, h / altura_em_pe, 1.0)
