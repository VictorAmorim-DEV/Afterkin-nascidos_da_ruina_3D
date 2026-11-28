extends SceneTree
## Gera mundo3d/lugares/teste_cinza/geometria.tscn: chão de 100 × 100 m e obstáculos em blocos cinza.
## Rodar: <godot> --headless --path . --script tools/gerar_teste_cinza.gd
## A cena gerada pode ser editada no editor depois; rodar de novo sobrescreve.

const SAIDA: String = "res://mundo3d/lugares/teste_cinza/geometria.tscn"
const TAMANHO: float = 100.0

## [nome, tamanho (m), centro (m), giro em graus (x, y, z), material 0 claro / 1 escuro]
## As rampas usam o centro calculado em _rampa().
var obstaculos: Array = [
	# muros
	["Muro_Norte", Vector3(14, 3, 0.4), Vector3(0, 1.5, -12), Vector3.ZERO, 0],
	["Muro_L_A", Vector3(0.4, 3, 8), Vector3(12, 1.5, -6), Vector3.ZERO, 0],
	["Muro_L_B", Vector3(6, 3, 0.4), Vector3(9.2, 1.5, -2), Vector3.ZERO, 0],
	["Muro_Diagonal", Vector3(8, 2, 0.4), Vector3(-12, 1.0, -4), Vector3(0, 45, 0), 0],
	# caixas
	["Caixa_1m", Vector3(1, 1, 1), Vector3(4, 0.5, 4), Vector3.ZERO, 1],
	["Caixa_2m", Vector3(2, 1, 2), Vector3(7, 0.5, 6), Vector3.ZERO, 1],
	["Caixa_3m", Vector3(3, 2, 3), Vector3(-6, 1.0, 6), Vector3.ZERO, 1],
	["Caixa_Girada", Vector3(2, 1.2, 2), Vector3(-3, 0.6, 10), Vector3(0, 30, 0), 1],
	# pilares (corredor estreito entre eles: 0,9 m)
	["Pilar_1", Vector3(0.6, 4, 0.6), Vector3(-16, 2, 10), Vector3.ZERO, 0],
	["Pilar_2", Vector3(0.6, 4, 0.6), Vector3(-14.5, 2, 10), Vector3.ZERO, 0],
	["Pilar_3", Vector3(0.6, 4, 0.6), Vector3(-13, 2, 10), Vector3.ZERO, 0],
	# túnel baixo: vão de 1,3 m (só passa agachado; em pé mede 1,8 m e agachado 1,2 m)
	["Tunel_Parede_A", Vector3(0.3, 1.3, 6), Vector3(16.5, 0.65, 8), Vector3.ZERO, 0],
	["Tunel_Parede_B", Vector3(0.3, 1.3, 6), Vector3(19.5, 0.65, 8), Vector3.ZERO, 0],
	["Tunel_Teto", Vector3(3.3, 0.3, 6), Vector3(18, 1.45, 8), Vector3.ZERO, 1],
	# meio-fio (0,15 m) e degrau alto (0,45 m: não sobe andando, sobe pulando)
	["Meio_Fio", Vector3(10, 0.15, 0.3), Vector3(0, 0.075, 24), Vector3.ZERO, 1],
	["Degrau_Alto", Vector3(2, 0.45, 2), Vector3(-8, 0.225, 20), Vector3.ZERO, 1],
	# fresta de 0,9 m: só passa deitado (deitado 0,7 m; agachado 1,2 m)
	["Fresta_Parede_A", Vector3(0.3, 0.9, 4), Vector3(-18.5, 0.45, 20), Vector3.ZERO, 0],
	["Fresta_Parede_B", Vector3(0.3, 0.9, 4), Vector3(-15.5, 0.45, 20), Vector3.ZERO, 0],
	["Fresta_Teto", Vector3(3.3, 0.3, 4), Vector3(-17, 1.05, 20), Vector3.ZERO, 1],
	# plataforma alta para a rampa suave
	["Plataforma", Vector3(6, 2.73, 6), Vector3(-24, 1.365, -18.4), Vector3.ZERO, 1],
]

## [nome, comprimento, largura, ângulo (graus), ponto baixo (x, z), giro em Y]
var rampas: Array = [
	["Rampa_20graus", 8.0, 3.0, 20.0, Vector2(-24, -7.8), 0.0],
	["Rampa_55graus", 5.0, 3.0, 55.0, Vector2(26, -4), 0.0],
]


func _initialize() -> void:
	var raiz := Node3D.new()
	raiz.name = "Geometria"

	var mat_chao := ShaderMaterial.new()
	mat_chao.shader = load("res://assets/materiais/shaders/grade_prototipo.gdshader")
	var mats: Array[StandardMaterial3D] = [_material(Color(0.62, 0.62, 0.6)), _material(Color(0.45, 0.46, 0.48))]

	# chão
	var chao := StaticBody3D.new()
	chao.name = "Chao"
	raiz.add_child(chao)
	var malha_chao := MeshInstance3D.new()
	malha_chao.name = "Malha"
	var plano := PlaneMesh.new()
	plano.size = Vector2(TAMANHO, TAMANHO)
	plano.material = mat_chao
	malha_chao.mesh = plano
	chao.add_child(malha_chao)
	var col_chao := CollisionShape3D.new()
	col_chao.name = "Colisao"
	var caixa_chao := BoxShape3D.new()
	caixa_chao.size = Vector3(TAMANHO, 1.0, TAMANHO)
	col_chao.shape = caixa_chao
	col_chao.position = Vector3(0, -0.5, 0)
	chao.add_child(col_chao)

	# muros da borda (não deixam cair do mapa)
	var meio: float = TAMANHO * 0.5
	obstaculos.append(["Borda_N", Vector3(TAMANHO, 1.5, 0.5), Vector3(0, 0.75, -meio), Vector3.ZERO, 1])
	obstaculos.append(["Borda_S", Vector3(TAMANHO, 1.5, 0.5), Vector3(0, 0.75, meio), Vector3.ZERO, 1])
	obstaculos.append(["Borda_L", Vector3(0.5, 1.5, TAMANHO), Vector3(meio, 0.75, 0), Vector3.ZERO, 1])
	obstaculos.append(["Borda_O", Vector3(0.5, 1.5, TAMANHO), Vector3(-meio, 0.75, 0), Vector3.ZERO, 1])

	var obst := Node3D.new()
	obst.name = "Obstaculos"
	raiz.add_child(obst)
	for o in obstaculos:
		var giro: Vector3 = o[3]
		_bloco(obst, o[0], o[1], o[2], giro * (PI / 180.0), mats[int(o[4])])
	for r in rampas:
		_rampa(obst, r, mats[1])
	# escada: 5 degraus de 0,18 × 0,30 m subindo para -Z, com patamar de 0,90 m
	for i in 5:
		var h: float = 0.18 * float(i + 1)
		_bloco(obst, "Escada_%d" % (i + 1), Vector3(2, h, 0.3), Vector3(8, h * 0.5, 20.0 - 0.3 * float(i)), Vector3.ZERO, mats[i % 2])
	_bloco(obst, "Escada_Patamar", Vector3(2, 0.9, 2), Vector3(8, 0.45, 20.0 - 1.5 - 0.85), Vector3.ZERO, mats[1])

	_dono(raiz, raiz)
	var cena := PackedScene.new()
	var erro: int = cena.pack(raiz)
	if erro == OK:
		erro = ResourceSaver.save(cena, SAIDA)
	print("gerar_teste_cinza: ", "ok → " + SAIDA if erro == OK else "ERRO %d" % erro)
	raiz.free()
	quit(0 if erro == OK else 1)


func _bloco(pai: Node3D, nome: String, tamanho: Vector3, centro: Vector3, giro: Vector3, mat: Material) -> void:
	var corpo := StaticBody3D.new()
	corpo.name = nome
	corpo.position = centro
	corpo.rotation = giro
	pai.add_child(corpo)
	var malha := MeshInstance3D.new()
	malha.name = "Malha"
	var bm := BoxMesh.new()
	bm.size = tamanho
	bm.material = mat
	malha.mesh = bm
	corpo.add_child(malha)
	var col := CollisionShape3D.new()
	col.name = "Colisao"
	var bs := BoxShape3D.new()
	bs.size = tamanho
	col.shape = bs
	corpo.add_child(col)


## Rampa com a ponta baixa da face de cima no chão e subindo para -Z.
func _rampa(pai: Node3D, r: Array, mat: Material) -> void:
	var comp: float = r[1]
	var larg: float = r[2]
	var ang: float = deg_to_rad(float(r[3]))
	var baixo: Vector2 = r[4]
	var esp: float = 0.3
	# centro: meio do comprimento projetado, a partir da ponta baixa
	var y: float = (comp * 0.5) * sin(ang) - (esp * 0.5) * cos(ang)
	var dz: float = (comp * 0.5) * cos(ang) + (esp * 0.5) * sin(ang)
	_bloco(pai, r[0], Vector3(larg, esp, comp), Vector3(baixo.x, y, baixo.y - dz), Vector3(ang, deg_to_rad(float(r[5])), 0.0), mat)


func _material(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.roughness = 0.9
	return m


func _dono(no: Node, dono: Node) -> void:
	for f in no.get_children():
		f.owner = dono
		_dono(f, dono)
