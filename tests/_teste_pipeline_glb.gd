extends "res://tests/util/teste_base.gd"
## Pipeline Blender → Godot: o GLB de teste (tools/blender/teste_pipeline.py) importa com escala em metros,
## pivô na base, frente em +Z (MODEL_FRONT), materiais PBR com textura, colisão convexa e LOD automático.
## Rodar antes: <godot> --headless --path . --import (para a Godot importar o .glb).

const GLB: String = "res://assets/modelos/_teste/barril_teste/barril_teste.glb"


func rodar() -> void:
	checa(ResourceLoader.exists(GLB), "o GLB foi importado pela Godot")
	if not ResourceLoader.exists(GLB):
		return
	var cena: Node3D = (load(GLB) as PackedScene).instantiate()
	root.add_child(cena)
	await frames(1)

	var malhas: Array[Node] = cena.find_children("*", "MeshInstance3D", true, false)
	checa(malhas.size() == 1, "uma malha só (o pipeline juntou as partes): %d" % malhas.size())
	var mi: MeshInstance3D = malhas[0] as MeshInstance3D
	checa(mi.name == "barril_teste", "nome do nó segue o asset (%s)" % mi.name)
	checa(cena.find_children("*", "Camera3D", true, false).is_empty() and cena.find_children("*", "Light3D", true, false).is_empty(), "câmera e luz da fonte foram descartadas")

	# escala, pivô e orientação
	var caixa: AABB = mi.global_transform * mi.get_aabb()
	checa(perto(caixa.size.y, 0.9, 0.01), "altura 0,90 m em Y (Z do Blender virou Y): %.3f" % caixa.size.y)
	checa(perto(caixa.position.y, 0.0, 0.005), "pivô na base: fundo em y = %.4f" % caixa.position.y)
	checa(perto(caixa.get_center().x, 0.0, 0.01), "centrado em x")
	# o marcador de frente é o único ferro na meia altura (os aros ficam em 0,18 e 0,72 m)
	var mesh: Mesh = mi.mesh
	var z_marcador: float = 0.0
	var n_marcador: int = 0
	for i in mesh.get_surface_count():
		var mat: BaseMaterial3D = mesh.surface_get_material(i) as BaseMaterial3D
		if mat == null or mat.metallic < 0.9:
			continue
		var verts: PackedVector3Array = mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
		for v in verts:
			if v.y > 0.40 and v.y < 0.50:
				z_marcador += v.z
				n_marcador += 1
	checa(n_marcador > 0 and z_marcador / float(n_marcador) > 0.3, "marcador de frente (-Y no Blender) em +Z na Godot (MODEL_FRONT): z médio %.2f" % (z_marcador / maxf(1.0, float(n_marcador))))

	# materiais PBR com textura
	var nomes: Array[String] = []
	var com_textura: bool = false
	var metal: bool = false
	for i in mesh.get_surface_count():
		var m: BaseMaterial3D = mesh.surface_get_material(i) as BaseMaterial3D
		if m == null:
			continue
		nomes.append(m.resource_name)
		if m.albedo_texture != null:
			com_textura = true
		if m.metallic > 0.9:
			metal = true
	nomes.sort()
	checa(nomes == ["barril_teste_ferro", "barril_teste_madeira"], "materiais com o nome padrão: %s" % str(nomes))
	checa(com_textura, "a textura de albedo veio dentro do GLB")
	checa(metal, "o metal do ferro foi preservado (PBR)")

	# colisão: sufixo -convcolonly vira StaticBody3D + forma convexa
	var corpos: Array[Node] = cena.find_children("*", "StaticBody3D", true, false)
	checa(corpos.size() == 1, "um StaticBody3D de colisão")
	var formas: Array[Node] = cena.find_children("*", "CollisionShape3D", true, false)
	var convexa: bool = formas.size() == 1 and (formas[0] as CollisionShape3D).shape is ConvexPolygonShape3D
	checa(convexa, "forma de colisão convexa")
	if convexa:
		var pts: PackedVector3Array = ((formas[0] as CollisionShape3D).shape as ConvexPolygonShape3D).points
		checa(pts.size() > 8 and pts.size() <= 260, "casco simples (%d pontos)" % pts.size())

	# LOD automático da importação
	var tris: int = 0
	for i in mesh.get_surface_count():
		tris += (mesh as ArrayMesh).surface_get_array_index_len(i) / 3
	var sup: Dictionary = RenderingServer.mesh_get_surface(mesh.get_rid(), 0)
	var lods: Array = sup.get("lods", [])
	checa(tris > 1000, "malha com %d triângulos" % tris)
	checa(lods.size() > 0, "a Godot gerou %d níveis de LOD na superfície 0" % lods.size())

	await _modular()


## Asset modular + esqueleto (tools/blender/teste_preservacao.py), exportado no modo padrão (preservar).
func _modular() -> void:
	const MOD: String = "res://assets/modelos/_teste/modular_teste/modular_teste.glb"
	checa(ResourceLoader.exists(MOD), "GLB modular importado")
	if not ResourceLoader.exists(MOD):
		return
	var cena: Node3D = (load(MOD) as PackedScene).instantiate()
	root.add_child(cena)
	await frames(1)
	var porta: MeshInstance3D = cena.find_child("modular_teste_porta", true, false) as MeshInstance3D
	checa(porta != null and porta.get_parent().name == "Casa", "porta é um nó próprio, filho da Casa")
	var maca: Node = cena.find_child("modular_teste_macaneta", true, false)
	checa(maca != null and maca.get_parent() == porta, "maçaneta filha da porta (abre junto)")
	if porta != null:
		var a: AABB = porta.get_aabb()
		checa(perto(a.position.x, 0.0, 0.002) and perto(a.size.x, 0.9, 0.002), "origem da porta na dobradiça (x local de %.3f a %.3f)" % [a.position.x, a.end.x])
	checa(cena.find_child("encaixe_lampada", true, false) is Node3D, "ponto de encaixe vira Node3D")
	var esqueletos: Array[Node] = cena.find_children("*", "Skeleton3D", true, false)
	checa(esqueletos.size() == 1 and (esqueletos[0] as Skeleton3D).get_bone_count() == 2, "Skeleton3D com 2 ossos")
	var band: MeshInstance3D = cena.find_child("modular_teste_bandeira", true, false) as MeshInstance3D
	checa(band != null and band.skin != null and band.get_parent() is Skeleton3D, "bandeira com skin, presa ao esqueleto")
	checa(band != null and band.mesh.get_blend_shape_count() == 1, "shape key vira blend shape")
	var players: Array[Node] = cena.find_children("*", "AnimationPlayer", true, false)
	var tem_anim: bool = false
	for p in players:
		for n in (p as AnimationPlayer).get_animation_list():
			if String(n).begins_with("balancar"):
				tem_anim = true
	checa(tem_anim, "animação 'balancar' no AnimationPlayer")
	# a Godot não aplica a pose do esqueleto na AABB de malha com skin: mede só as partes estáticas
	# (o centro do conjunto inteiro, com o rig, é conferido no Blender pelo teste_preservacao.py)
	var caixa := AABB()
	var primeira: bool = true
	for m in cena.find_children("*", "MeshInstance3D", true, false):
		if (m as MeshInstance3D).skin != null:
			continue
		var g: AABB = (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()
		caixa = g if primeira else caixa.merge(g)
		primeira = false
	checa(perto(caixa.position.y, 0.0, 0.01), "pivô na base: partes estáticas começam em y = %.3f" % caixa.position.y)
