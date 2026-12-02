class_name Cobertura
extends Node3D
## Lugar coberto (casa, tenda, abrigo): embaixo dele não bate sol direto e dá para montar cama (2D: dentro de
## casa ou do abrigo). Volume = caixa de 'tamanho' centrada no nó, do chão para cima. Visual PROVISÓRIO: postes e
## telhado. Configurável pelo AWE depois (tamanho + posição).

@export var tamanho: Vector3 = Vector3(3.5, 2.4, 3.5)
@export var mostrar_visual: bool = true


func _ready() -> void:
	add_to_group("cobertura")
	if not mostrar_visual:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.4, 0.3)
	var teto := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(tamanho.x, 0.08, tamanho.z)
	teto.mesh = b
	teto.material_override = mat
	teto.position = Vector3(0, tamanho.y, 0)
	add_child(teto)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var poste := MeshInstance3D.new()
			var c := BoxMesh.new()
			c.size = Vector3(0.1, tamanho.y, 0.1)
			poste.mesh = c
			poste.material_override = mat
			poste.position = Vector3(sx * (tamanho.x * 0.5 - 0.05), tamanho.y * 0.5, sz * (tamanho.z * 0.5 - 0.05))
			add_child(poste)


func cobre(p: Vector3) -> bool:
	var l: Vector3 = to_local(p)
	return absf(l.x) <= tamanho.x * 0.5 and absf(l.z) <= tamanho.z * 0.5 and l.y >= -0.5 and l.y <= tamanho.y


func para_dict() -> Dictionary:
	return {"tipo": "Cobertura", "pos": [global_position.x, global_position.y, global_position.z], "tamanho": [tamanho.x, tamanho.y, tamanho.z]}
