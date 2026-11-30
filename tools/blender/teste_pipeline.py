"""Teste do pipeline (prop simples, modo juntado): gera um barril PROVISÓRIO por código e o prepara para a Godot.

Uso (da raiz):  blender -b --factory-startup -P tools/blender/teste_pipeline.py
Fonte:  art_source/_teste/barril_teste/barril_teste.blend (+ barril_teste_albedo.png)
Saída:  assets/modelos/_teste/barril_teste/barril_teste.glb
Na Godot: tests/_teste_pipeline_glb.gd confere escala, pivô, frente, material, textura, colisão e LOD.
"""
import math
import os
import sys

import bpy

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import afterkin_blender as ab  # noqa: E402
import preparar_asset as pa  # noqa: E402

PASTA = os.path.join(pa.RAIZ, "art_source", "_teste", "barril_teste")
ALTURA = 0.9
RAIO = 0.3


def textura_madeira(caminho: str):
	"""Albedo 256 × 256 de tábuas (listras), gerada por código."""
	img = bpy.data.images.new("barril_teste_albedo", 256, 256)
	px = []
	for y in range(256):
		for x in range(256):
			tabua = (x // 32) % 2
			veio = 0.06 * math.sin(y * 0.35 + x * 0.05)
			r = (0.42 if tabua else 0.36) + veio
			px += [r, r * 0.68, r * 0.42, 1.0]
	img.pixels = px
	img.filepath_raw = caminho
	img.file_format = "PNG"
	img.save()
	return img


def material(nome: str, cor: tuple, rugosidade: float, metal: float, imagem=None):
	m = bpy.data.materials.new(nome)
	m.use_nodes = True
	bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
	bsdf.inputs["Base Color"].default_value = cor
	bsdf.inputs["Roughness"].default_value = rugosidade
	bsdf.inputs["Metallic"].default_value = metal
	if imagem is not None:
		tex = m.node_tree.nodes.new("ShaderNodeTexImage")
		tex.image = imagem
		m.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
	return m


def gerar_fonte() -> str:
	ab.cena_vazia()
	os.makedirs(PASTA, exist_ok=True)
	madeira = material("madeira", (0.4, 0.27, 0.16, 1.0), 0.85, 0.0, textura_madeira(os.path.join(PASTA, "barril_teste_albedo.png")))
	ferro = material("ferro", (0.25, 0.25, 0.27, 1.0), 0.45, 1.0)

	# corpo: cilindro com anéis (dá triângulos para a Godot gerar LOD), barriga e chanfro
	bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=RAIO, depth=ALTURA, location=(0, 0, ALTURA / 2))
	corpo = bpy.context.active_object
	corpo.name = "Corpo do Barril"
	bpy.ops.object.mode_set(mode="EDIT")
	bpy.ops.mesh.select_all(action="SELECT")
	bpy.ops.mesh.subdivide(number_cuts=10)
	bpy.ops.object.mode_set(mode="OBJECT")
	for v in corpo.data.vertices:                       # barriga: mais largo no meio
		h = v.co.z / ALTURA
		k = 1.0 + 0.12 * math.sin(math.pi * h)
		v.co.x *= k
		v.co.y *= k
	corpo.data.materials.append(madeira)

	# dois aros de ferro
	for i, z in enumerate((0.18, 0.72)):
		r = RAIO * (1.0 + 0.12 * math.sin(math.pi * z / ALTURA)) + 0.005
		bpy.ops.mesh.primitive_torus_add(major_radius=r, minor_radius=0.012, major_segments=48, minor_segments=8, location=(0, 0, z))
		aro = bpy.context.active_object
		aro.name = "Aro %d" % (i + 1)
		aro.data.materials.append(ferro)

	# marcador de FRENTE: tampinha no lado -Y (vista Frontal do Blender) → deve virar +Z na Godot
	bpy.ops.mesh.primitive_cube_add(size=0.08, location=(0, -RAIO * 1.12 - 0.03, ALTURA * 0.5))
	frente = bpy.context.active_object
	frente.name = "Marcador Frente"
	frente.data.materials.append(ferro)

	# uma câmera e uma luz, para conferir que o pipeline as descarta
	bpy.ops.object.camera_add(location=(2, -2, 1.5))
	bpy.ops.object.light_add(type="SUN", location=(0, 0, 3))

	caminho = os.path.join(PASTA, "barril_teste.blend")
	bpy.ops.wm.save_as_mainfile(filepath=caminho)
	return caminho


def main() -> None:
	fonte = gerar_fonte()
	args = pa.ler_argumentos([
		"--fonte", os.path.relpath(fonte, pa.RAIZ), "--categoria", "_teste", "--nome", "barril_teste",
		"--juntar", "--reduzir", "--colisao", "convexa",     # prop simples: junta e reduz ao teto de _teste (6000)
		"--origem", "gerado por tools/blender/teste_pipeline.py", "--autor", "Afterkin (teste)", "--licenca", "própria (teste)",
	])
	import json
	print("RELATORIO " + json.dumps(pa.preparar(args), ensure_ascii=False))


if __name__ == "__main__":
	main()
