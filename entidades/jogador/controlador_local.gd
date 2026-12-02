class_name ControladorLocal
extends Node
## Lê os Controles deste computador e escreve as intenções no corpo (o pai).
## O movimento é relativo à câmera ativa: "para cima" é para onde a câmera olha, achatado no chão.
## Um controlador de rede faria o mesmo papel com as intenções vindas do host.

@onready var corpo: Jogador = get_parent() as Jogador


func _ready() -> void:
	Controles.iniciar()


func _physics_process(_delta: float) -> void:
	if corpo == null:
		return
	var entrada: Vector2 = Input.get_vector("move_left", "move_right", "move_down", "move_up")
	var cam: Camera3D = get_viewport().get_camera_3d()
	corpo.intencao_dir = ControladorLocal.direcao_no_chao(entrada, cam.global_basis if cam != null else Basis.IDENTITY)
	corpo.intencao_correr = Input.is_action_pressed("run")


func _unhandled_input(evento: InputEvent) -> void:
	if corpo == null:
		return
	if evento.is_action_pressed("crouch"):
		corpo.alternar_agachar()
	elif evento.is_action_pressed("prone"):
		corpo.alternar_deitar()
	elif evento.is_action_pressed("jump"):
		corpo.pedir_pulo()
	elif evento.is_action_pressed("interact"):
		var d: PersonagemDados = Jogadores.dados_de(corpo)
		if d != null and d.descansando:          # 2D: E também levanta da cama
			d.avisar(Sono.levantar(d))
			corpo.definir_postura(Jogador.Postura.EM_PE)
		elif d != null and not d.morto:
			Interacoes.interagir(corpo)


## Entrada (x = direita, y = cima na tela) → direção no plano do chão (x, z), usando só o giro da câmera.
static func direcao_no_chao(entrada: Vector2, base_camera: Basis) -> Vector2:
	if entrada.length_squared() < 0.0001:
		return Vector2.ZERO
	var frente: Vector2 = Plano.achatar(-base_camera.z)
	var direita: Vector2 = Plano.achatar(base_camera.x)
	if frente.length_squared() < 0.0001:      # câmera olhando reto para baixo: usa o "cima" dela
		frente = Plano.achatar(base_camera.y)
	frente = frente.normalized()
	direita = direita.normalized()
	return (direita * entrada.x + frente * entrada.y).limit_length(1.0)
