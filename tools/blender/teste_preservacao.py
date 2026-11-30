"""Teste de PRESERVAÇÃO do pipeline (modo padrão): nada que será útil depois pode ser destruído.

Gera por código uma fonte PROVISÓRIA com:
  - asset modular: Casa (vazio raiz) → parede pesada, porta com origem na dobradiça → maçaneta; vazio de encaixe;
  - esqueleto com 2 ossos, bandeira com pesos e shape key, e uma ação de animação.
Roda o preparar_asset no padrão e com --reduzir, e confere no próprio Blender (reimportando o GLB).
Na Godot: tests/_teste_pipeline_glb.gd confere hierarquia, dobradiça, esqueleto e animação.

Uso (da raiz):  blender -b --factory-startup -P tools/blender/teste_preservacao.py   (sai com 1 se falhar)
"""
import os
import shutil
import sys

import bpy
from mathutils import Vector

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import afterkin_blender as ab  # noqa: E402
import preparar_asset as pa  # noqa: E402

PASTA = os.path.join(pa.RAIZ, "art_source", "_teste", "modular_teste")
FALHAS = []


def checa(cond: bool, texto: str) -> None:
	print(("  ok  " if cond else "  FALHOU  ") + texto)
	if not cond:
		FALHAS.append(texto)


def caixa(nome: str, tam: tuple, origem_em: tuple = (0.5, 0.5, 0.0)):
	"""Caixa com a origem num ponto relativo do volume (0..1 em cada eixo): (0, 0.5, 0) = borda esquerda, base."""
	bpy.ops.mesh.primitive_cube_add(size=1.0)
	o = bpy.context.active_object
	o.name = nome
	for v in o.data.vertices:
		v.co = Vector(((v.co.x + 0.5 - origem_em[0]) * tam[0], (v.co.y + 0.5 - origem_em[1]) * tam[1], (v.co.z + 0.5 - origem_em[2]) * tam[2]))
	return o


def material(nome: str, cor: tuple):
	m = bpy.data.materials.new(nome)
	m.use_nodes = True
	next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = cor
	return m


def gerar_fonte() -> str:
	ab.cena_vazia()
	os.makedirs(PASTA, exist_ok=True)
	cinza = material("reboco", (0.6, 0.58, 0.55, 1))
	madeira = material("madeira", (0.4, 0.25, 0.12, 1))

	bpy.ops.object.empty_add(location=(4.0, 1.0, 0.0))
	casa = bpy.context.active_object
	casa.name = "Casa"

	parede = caixa("Parede", (3.0, 0.2, 2.5))
	bpy.context.view_layer.objects.active = parede
	bpy.ops.object.mode_set(mode="EDIT")
	bpy.ops.mesh.subdivide(number_cuts=40)              # pesada de propósito (~20 mil tris), para testar o teto
	bpy.ops.object.mode_set(mode="OBJECT")
	parede.data.materials.append(cinza)
	parede.parent = casa

	porta = caixa("Porta", (0.9, 0.05, 2.1), origem_em=(0.0, 0.5, 0.0))   # origem na dobradiça
	porta.location = (-0.45, -0.15, 0.0)
	porta.data.materials.append(madeira)
	porta.parent = casa

	maca = caixa("Macaneta", (0.08, 0.06, 0.04))
	maca.location = (0.8, -0.05, 1.0)
	maca.data.materials.append(cinza)
	maca.parent = porta

	bpy.ops.object.empty_add(location=(0.0, -0.3, 2.3))
	enc = bpy.context.active_object
	enc.name = "encaixe_lampada"
	enc.parent = casa

	# esqueleto com bandeira deformável
	bpy.ops.object.armature_add(location=(7.0, 1.0, 0.0))
	rig = bpy.context.active_object
	rig.name = "Rig"
	bpy.ops.object.mode_set(mode="EDIT")
	b1 = rig.data.edit_bones[0]
	b1.name = "mastro"
	b1.head, b1.tail = (0, 0, 0), (0, 0, 1.5)
	b2 = rig.data.edit_bones.new("pano")
	b2.head, b2.tail, b2.parent = (0, 0, 1.5), (0.8, 0, 1.5), b1
	bpy.ops.object.mode_set(mode="OBJECT")

	bpy.ops.mesh.primitive_plane_add(size=1.0, location=(7.4, 1.0, 1.5), rotation=(1.5708, 0, 0))
	band = bpy.context.active_object
	band.name = "Bandeira"
	bpy.ops.object.mode_set(mode="EDIT")
	bpy.ops.mesh.subdivide(number_cuts=6)
	bpy.ops.object.mode_set(mode="OBJECT")
	band.data.materials.append(madeira)
	g1 = band.vertex_groups.new(name="mastro")
	g2 = band.vertex_groups.new(name="pano")
	for v in band.data.vertices:
		x = (band.matrix_world @ v.co).x - 7.0
		g1.add([v.index], max(0.0, 1.0 - x / 0.8), "REPLACE")
		g2.add([v.index], min(1.0, x / 0.8), "REPLACE")
	band.shape_key_add(name="Basis")
	band.shape_key_add(name="amassada")
	band.parent = rig
	band.modifiers.new("Armature", "ARMATURE").object = rig

	# ação: o pano balança
	bpy.context.view_layer.objects.active = rig
	bpy.ops.object.mode_set(mode="POSE")
	pb = rig.pose.bones["pano"]
	pb.rotation_mode = "XYZ"
	for quadro, ang in ((1, 0.0), (12, 0.5), (24, 0.0)):
		pb.rotation_euler = (0.0, 0.0, ang)
		pb.keyframe_insert("rotation_euler", frame=quadro)
	bpy.ops.object.mode_set(mode="OBJECT")
	rig.animation_data.action.name = "balancar"

	caminho = os.path.join(PASTA, "modular_teste.blend")
	bpy.ops.wm.save_as_mainfile(filepath=caminho)
	return caminho


def reimportar(glb: str) -> dict:
	ab.cena_vazia()
	bpy.ops.import_scene.gltf(filepath=glb)
	return {o.name: o for o in bpy.context.scene.objects}


def main() -> None:
	fonte = os.path.relpath(gerar_fonte(), pa.RAIZ)
	vgs_fonte = len(bpy.data.objects["Bandeira"].vertex_groups)
	verts_band = len(bpy.data.objects["Bandeira"].data.vertices)
	mtime = os.path.getmtime(os.path.join(pa.RAIZ, fonte))

	print("== padrão (preservar)")
	rel = pa.preparar(pa.ler_argumentos(["--fonte", fonte, "--categoria", "_teste", "--nome", "modular_teste"]))
	print("RELATORIO", rel)
	checa(rel["modo"] == "preservado" and rel["partes"] == 4, "não juntou: %d partes visuais" % rel["partes"])
	checa(rel["triangulos"] > rel["teto"] and any("passa do teto" in x for x in rel["avisos"]), "passou do teto: só avisou, não reduziu (%d tris)" % rel["triangulos"])
	checa(rel["fonte_intacta"] and os.path.getmtime(os.path.join(pa.RAIZ, fonte)) == mtime, "arquivo-fonte intacto (hash e data)")
	objs = reimportar(os.path.join(pa.RAIZ, rel["glb"]))
	porta = objs.get("modular_teste_porta")
	checa(porta is not None and porta.parent is not None and porta.parent.name == "Casa", "porta continua filha da Casa")
	checa("modular_teste_macaneta" in objs and objs["modular_teste_macaneta"].parent == porta, "maçaneta continua filha da porta")
	checa("encaixe_lampada" in objs and objs["encaixe_lampada"].type == "EMPTY", "vazio de encaixe preservado")
	if porta is not None:
		xs = [v.co.x for v in porta.data.vertices]
		checa(abs(min(xs)) < 0.001 and abs(max(xs) - 0.9) < 0.001, "porta com a origem na dobradiça (x local de %.3f a %.3f)" % (min(xs), max(xs)))
	rigs = [o for o in objs.values() if o.type == "ARMATURE"]
	checa(len(rigs) == 1 and len(rigs[0].data.bones) == 2, "esqueleto com 2 ossos")
	band = objs.get("modular_teste_bandeira")
	checa(band is not None and len(band.data.vertices) == verts_band, "bandeira com os mesmos %d vértices" % verts_band)
	checa(band is not None and len(band.vertex_groups) == vgs_fonte, "pesos (grupos de vértices) preservados")
	checa(band is not None and band.data.shape_keys is not None, "shape key preservada")
	checa(any(a.name.startswith("balancar") for a in bpy.data.actions), "animação 'balancar' exportada")
	bpy.context.scene.frame_set(1)                        # quadro 1 da ação = pose de descanso
	dg = bpy.context.evaluated_depsgraph_get()
	pts = []
	for o in objs.values():
		if o.type == "MESH" and o.name.startswith("modular_teste"):   # o importador cria um "Icosphere" para exibir ossos
			ev = o.evaluated_get(dg)
			pts += [ev.matrix_world @ v.co for v in ev.to_mesh().vertices]
			ev.to_mesh_clear()
	mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
	mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
	c = (mn + mx) * 0.5
	checa(abs(mn.z) < 0.01 and abs(c.x) < 0.01 and abs(c.y) < 0.01, "pivô do conjunto inteiro na base, centrado (x %.3f, y %.3f, z mín %.3f)" % (c.x, c.y, mn.z))

	print("== com --reduzir")
	rel2 = pa.preparar(pa.ler_argumentos(["--fonte", fonte, "--categoria", "_teste", "--nome", "modular_teste_reduzido", "--reduzir"]))
	print("RELATORIO", rel2)
	checa(rel2["triangulos"] < rel["triangulos"], "--reduzir reduziu (%d → %d)" % (rel["triangulos"], rel2["triangulos"]))
	objs2 = reimportar(os.path.join(pa.RAIZ, rel2["glb"]))
	band2 = objs2.get("modular_teste_reduzido_bandeira")
	checa(band2 is not None and len(band2.data.vertices) == verts_band, "a malha com esqueleto não foi reduzida")
	shutil.rmtree(os.path.join(pa.RAIZ, "assets", "modelos", "_teste", "modular_teste_reduzido"), ignore_errors=True)

	print("== %s" % ("tudo ok" if not FALHAS else "%d FALHA(S)" % len(FALHAS)))
	sys.exit(1 if FALHAS else 0)


if __name__ == "__main__":
	main()
