class_name CameraRig
extends Node3D
## Câmera isométrica em perspectiva: segue o alvo com suavização, zoom na rodinha e giro opcional em passos.
## Estrutura: CameraRig (posição e giro em Y) → Pivo (inclinação) → Camera3D (afastada pela distância).
## Roda em _process e lê a posição interpolada do alvo, então não treme com a física a 60 Hz.

@export var alvo: Node3D
## Inclinação da câmera em relação ao chão (graus). 90 = olhando reto para baixo.
@export_range(20.0, 89.0) var inclinacao_graus: float = 55.0
@export_range(20.0, 75.0) var fov_graus: float = 32.0
## Giro inicial em torno de Y (graus).
@export var giro_inicial_graus: float = 45.0
@export var distancia_inicial: float = 22.0    ## m até o alvo
@export var distancia_min: float = 10.0
@export var distancia_max: float = 40.0
@export var passo_zoom: float = 0.12           ## fração da distância por clique
@export var suavidade_seguir: float = 8.0      ## maior = segue mais rápido
@export var suavidade_zoom: float = 10.0
@export var suavidade_giro: float = 10.0
## Giro em passos (opção em teste). Desligado, as teclas de girar não fazem nada.
@export var giro_ativo: bool = true
@export var passo_giro_graus: float = 90.0
## Altura do ponto mirado acima dos pés do alvo (m).
@export var altura_mira: float = 1.0

var distancia: float = 22.0
var distancia_alvo: float = 22.0
var giro: float = 0.0          ## radianos, atual
var giro_alvo: float = 0.0     ## radianos, destino

@onready var pivo: Node3D = $Pivo
@onready var camera: Camera3D = $Pivo/Camera3D


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF    # quem move é o _process
	Controles.iniciar()
	distancia_alvo = clampf(distancia_inicial, distancia_min, distancia_max)
	distancia = distancia_alvo
	giro = deg_to_rad(giro_inicial_graus)
	giro_alvo = giro
	camera.fov = fov_graus
	camera.current = true
	_aplicar()
	if alvo != null:
		global_position = _ponto_alvo(false)


func _process(delta: float) -> void:
	if alvo != null:
		global_position = global_position.lerp(_ponto_alvo(true), 1.0 - exp(-suavidade_seguir * delta))
	distancia = lerpf(distancia, distancia_alvo, 1.0 - exp(-suavidade_zoom * delta))
	giro = lerp_angle(giro, giro_alvo, 1.0 - exp(-suavidade_giro * delta))
	_aplicar()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("camera_zoom_mais", true):
		aproximar(1.0)
	elif evento.is_action_pressed("camera_zoom_menos", true):
		aproximar(-1.0)
	elif evento.is_action_pressed("camera_girar_esq"):
		girar(-1)
	elif evento.is_action_pressed("camera_girar_dir"):
		girar(1)


## sentido > 0 aproxima, < 0 afasta. Respeita os limites.
func aproximar(sentido: float) -> void:
	distancia_alvo = clampf(distancia_alvo * (1.0 - passo_zoom * signf(sentido)), distancia_min, distancia_max)


## Gira um passo (sentido +1 ou -1). Devolve se girou.
func girar(sentido: int) -> bool:
	if not giro_ativo:
		return false
	giro_alvo = wrapf(giro_alvo + deg_to_rad(passo_giro_graus) * float(sentido), -PI, PI)
	return true


## Pula as suavizações (usado ao trocar de lugar e nos testes).
func encaixar() -> void:
	distancia = distancia_alvo
	giro = giro_alvo
	if alvo != null:
		global_position = _ponto_alvo(false)
	_aplicar()


func _ponto_alvo(interpolado: bool) -> Vector3:
	var p: Vector3 = alvo.get_global_transform_interpolated().origin if interpolado else alvo.global_position
	return p + Vector3(0.0, altura_mira, 0.0)


func _aplicar() -> void:
	rotation = Vector3(0.0, giro, 0.0)
	pivo.rotation = Vector3(-deg_to_rad(inclinacao_graus), 0.0, 0.0)
	camera.position = Vector3(0.0, 0.0, distancia)
	camera.rotation = Vector3.ZERO
