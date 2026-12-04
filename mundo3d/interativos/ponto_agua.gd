# Portado de: scripts/systems/agua.gd (2D v2d-final). No 2D a água vinha do mapa (rio, lago, mar) e das poças da
# rua; no 3D é este ponto, posto à mão na cena (e pelo AWE, depois). As regras estão em Agua (core).
class_name PontoAgua
extends Interativo
## Água para beber e encher garrafas. E: enche as garrafas vazias com água suja e bebe um gole da fonte.

@export_enum("poca", "rio", "mar") var tipo: String = "poca"
@export var tamanho: Vector2 = Vector2(1.6, 1.6)   ## m (x, z) do visual provisório


func _ready() -> void:
	super()
	prioridade = PRIORIDADE_SUPORTE - 1          # abaixo das outras de suporte no empate
	meia_base = tamanho * 0.5
	alcance_m = maxf(RegrasSobrevivencia.num("agua", "raio_m"), maxf(tamanho.x, tamanho.y) * 0.5 + 0.6)
	var cor: Color = {"poca": Color(0.32, 0.27, 0.18), "rio": Color(0.2, 0.38, 0.55), "mar": Color(0.12, 0.42, 0.45)}[tipo]
	if tipo == "poca":
		var c := CylinderMesh.new()
		c.top_radius = tamanho.x * 0.5
		c.bottom_radius = tamanho.x * 0.5
		c.height = 0.03
		malha(c, cor, Vector3(0.0, 0.015, 0.0))
	else:
		var b := BoxMesh.new()
		b.size = Vector3(tamanho.x, 0.04, tamanho.y)
		malha(b, cor, Vector3(0.0, 0.02, 0.0))


func texto(corpo: Node3D) -> String:
	var d: PersonagemDados = _dados(corpo)
	return Agua.texto(tipo, d.inventario) if d != null and not d.morto else ""


func opcoes(corpo: Node3D) -> Array:
	var d: PersonagemDados = _dados(corpo)
	if d == null or tipo == "mar":
		return []
	return [opcao(texto(corpo), func() -> void: Agua.usar_fonte(d, tipo))]


func para_dict() -> Dictionary:
	return super().merged({"agua": tipo, "tamanho": [tamanho.x, tamanho.y]})
