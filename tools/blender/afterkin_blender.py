"""Funções comuns do pipeline Blender → Godot do Afterkin 3D (roda dentro do Blender: bpy).

Padrões (docs/PIPELINE_BLENDER.md):
- 1 unidade = 1 metro; Blender Z para cima vira Y para cima na Godot (o exportador glTF converte).
- Frente do asset = -Y no Blender (a vista Frontal mostra a frente) → +Z na Godot (Vector3.MODEL_FRONT).
- Pivô na base, no centro (pés do personagem, fundo do objeto), salvo pedido contrário.
- Nomes em snake_case ASCII; materiais "<asset>_<material>"; colisão "<asset>-convcolonly" (convexa) ou "-colonly" (malha).
- Materiais Principled BSDF (PBR: albedo, normal, ORM). Saída GLB.
- PRESERVAR por padrão: partes, hierarquia, origens, vazios, esqueletos, pesos, shape keys e animações.
"""
import math
import os
import re
import unicodedata

import bmesh
import bpy
from mathutils import Matrix, Vector

FORMATOS_ENTRADA = (".blend", ".glb", ".gltf", ".fbx", ".obj")


def slug(texto: str) -> str:
	"""'Barril de Madeira.001' -> 'barril_de_madeira_001'."""
	t = unicodedata.normalize("NFKD", texto).encode("ascii", "ignore").decode("ascii")
	t = re.sub(r"[^a-zA-Z0-9]+", "_", t).strip("_").lower()
	return t or "sem_nome"


def cena_vazia() -> None:
	bpy.ops.wm.read_homefile(use_empty=True)
	unidades = bpy.context.scene.unit_settings
	unidades.system = "METRIC"
	unidades.scale_length = 1.0
	unidades.length_unit = "METERS"


def importar(caminho: str) -> None:
	"""Abre/importa a fonte numa cena limpa."""
	ext = os.path.splitext(caminho)[1].lower()
	if ext not in FORMATOS_ENTRADA:
		raise ValueError("formato não suportado: %s (use %s)" % (ext, ", ".join(FORMATOS_ENTRADA)))
	if ext == ".blend":
		bpy.ops.wm.open_mainfile(filepath=caminho)
		return
	cena_vazia()
	if ext in (".glb", ".gltf"):
		bpy.ops.import_scene.gltf(filepath=caminho)
	elif ext == ".fbx":
		bpy.ops.import_scene.fbx(filepath=caminho)
	elif ext == ".obj":
		bpy.ops.wm.obj_import(filepath=caminho)


SUFIXOS_COLISAO = ("-convcolonly", "-colonly", "-col", "-convcol")


def eh_colisao(obj) -> bool:
	return obj.name.lower().split(".")[0].endswith(SUFIXOS_COLISAO)


def malhas() -> list:
	"""Malhas visuais (sem as de colisão)."""
	return [o for o in bpy.context.scene.objects if o.type == "MESH" and not eh_colisao(o)]


def colisoes_da_fonte() -> list:
	return [o for o in bpy.context.scene.objects if o.type == "MESH" and eh_colisao(o)]


def tratar_colisoes_da_fonte(nome: str, manter: bool) -> int:
	"""manter: renomeia para '<asset>[_n]-<sufixo>' e deixa como está; senão apaga (o pipeline gera outra)."""
	cols = colisoes_da_fonte()
	for i, c in enumerate(cols):
		if manter:
			base = c.name.lower().split(".")[0]
			sufixo = next(s for s in SUFIXOS_COLISAO if base.endswith(s))
			c.name = (nome if i == 0 else "%s_%d" % (nome, i)) + sufixo
			c.data.materials.clear()
		else:
			bpy.data.objects.remove(c, do_unlink=True)
	return len(cols)


def limpar_extras() -> None:
	"""Tira só câmeras e luzes. Vazios ficam: podem ser pontos de encaixe (mão, arma, porta) ou hierarquia."""
	for o in list(bpy.context.scene.objects):
		if o.type in ("CAMERA", "LIGHT"):
			bpy.data.objects.remove(o, do_unlink=True)


def tem_rig() -> bool:
	return any(o.type == "ARMATURE" for o in bpy.context.scene.objects)


def eh_deformavel(obj) -> bool:
	"""Malha ligada a esqueleto ou com shape keys: não se junta, não se reduz, não se mexe na geometria."""
	if obj.type != "MESH":
		return False
	if any(m.type == "ARMATURE" for m in obj.modifiers):
		return True
	p = obj.parent
	while p is not None:
		if p.type == "ARMATURE":
			return True
		p = p.parent
	return obj.data.shape_keys is not None


def _no_rig(obj) -> bool:
	"""O objeto é um esqueleto, está debaixo de um, ou é malha deformável."""
	if obj.type == "ARMATURE" or eh_deformavel(obj):
		return True
	p = obj.parent
	while p is not None:
		if p.type == "ARMATURE":
			return True
		p = p.parent
	return False


def _selecionar(objs: list) -> None:
	bpy.ops.object.select_all(action="DESELECT")
	for o in objs:
		o.select_set(True)
	bpy.context.view_layer.objects.active = objs[0]


def raizes() -> list:
	return [o for o in bpy.context.scene.objects if o.parent is None]


def aplicar_escala(escala: float) -> None:
	"""Escala as raízes (a hierarquia vai junto). Rigs ficam com a escala no nó, sem mexer em ossos e ações."""
	if escala == 1.0:
		return
	for o in raizes():
		o.scale = o.scale * escala
		o.location = o.location * escala


def aplicar_transformacoes(objs: list) -> None:
	"""Aplica rotação e escala só em malhas estáticas (a geometria fica em metros reais). Rigs não são tocados."""
	estaticas = [o for o in objs if not _no_rig(o)]
	if estaticas:
		_selecionar(estaticas)
		bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)


def aplicar_modificadores(objs: list) -> None:
	"""Aplica modificadores de geometria; o Armature fica (o exportador leva o skin)."""
	for o in objs:
		bpy.context.view_layer.objects.active = o
		for m in list(o.modifiers):
			if m.type != "ARMATURE":
				bpy.ops.object.modifier_apply(modifier=m.name)


def juntar(objs: list, nome: str):
	_selecionar(objs)
	if len(objs) > 1:
		bpy.ops.object.join()
	obj = bpy.context.view_layer.objects.active
	obj.name = nome
	obj.data.name = nome
	obj.parent = None
	return obj


def limites(obj) -> tuple:
	return limites_de([obj])


def limites_de(objs: list) -> tuple:
	cantos = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
	mn = Vector((min(c.x for c in cantos), min(c.y for c in cantos), min(c.z for c in cantos)))
	mx = Vector((max(c.x for c in cantos), max(c.y for c in cantos), max(c.z for c in cantos)))
	return mn, mx


def _alvo_pivo(mn: Vector, mx: Vector, modo: str) -> Vector:
	centro = (mn + mx) * 0.5
	return Vector((centro.x, centro.y, mn.z if modo == "base" else centro.z))


def definir_pivo(obj, modo: str = "base") -> Vector:
	"""Para o modo juntado: move a geometria para que a origem fique na base/centro e leva o objeto à origem.
	Devolve o deslocamento aplicado no mundo (para mover junto a colisão que veio da fonte)."""
	if modo == "manter":
		return Vector((0.0, 0.0, 0.0))
	alvo = _alvo_pivo(*limites(obj), modo)
	obj.data.transform(Matrix.Translation(obj.location - alvo))
	obj.location = Vector((0.0, 0.0, 0.0))
	return -alvo


def definir_pivo_conjunto(visuais: list, modo: str = "base") -> Vector:
	"""Para o modo preservado: desloca só as RAÍZES, sem tocar na geometria. Cada parte guarda a própria origem
	(dobradiça da porta, eixo da roda) e a posição relativa. Devolve o deslocamento."""
	if modo == "manter" or not visuais:
		return Vector((0.0, 0.0, 0.0))
	alvo = _alvo_pivo(*limites_de(visuais), modo)
	for o in raizes():
		o.location = o.location - alvo
	return -alvo


def mover_mundo(obj, desloc: Vector) -> None:
	"""Move a geometria no mundo e zera a posição do objeto."""
	obj.data.transform(Matrix.Translation(obj.location + desloc))
	obj.location = Vector((0.0, 0.0, 0.0))


def triangulos(obj) -> int:
	obj.data.calc_loop_triangles()
	return len(obj.data.loop_triangles)


def reduzir(obj, max_tris: int) -> int:
	"""Junta vértices duplicados e reduz até max_tris. Só para malha estática; deformável é recusada antes."""
	bm = bmesh.new()
	bm.from_mesh(obj.data)
	bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
	bm.to_mesh(obj.data)
	bm.free()
	tris = triangulos(obj)
	if max_tris > 0 and tris > max_tris:
		mod = obj.modifiers.new("reduzir", "DECIMATE")
		mod.ratio = max(0.01, max_tris / float(tris))
		bpy.context.view_layer.objects.active = obj
		bpy.ops.object.modifier_apply(modifier=mod.name)
		tris = triangulos(obj)
	return tris


def padronizar_materiais(obj, nome: str) -> list:
	"""Renomeia para '<asset>_<material>' e avisa o que não for Principled BSDF. Devolve os avisos."""
	avisos = []
	for slot in obj.material_slots:
		m = slot.material
		if m is None:
			avisos.append("slot de material vazio")
			continue
		base = slug(m.name)
		if not base.startswith(nome + "_"):
			m.name = "%s_%s" % (nome, base)
		if not m.use_nodes or not any(n.type == "BSDF_PRINCIPLED" for n in m.node_tree.nodes):
			avisos.append("material %s não usa Principled BSDF (o glTF só leva PBR)" % m.name)
	if not obj.material_slots:
		avisos.append("sem material")
	return avisos


def criar_colisao(obj, nome: str, modo: str):
	"""caixa | convexa | malha | nenhuma. A Godot transforma o sufixo em StaticBody3D + CollisionShape3D."""
	if modo == "nenhuma":
		return None
	if modo == "caixa":
		mn, mx = limites(obj)
		bpy.ops.mesh.primitive_cube_add(size=1.0, location=(mn + mx) * 0.5)
		col = bpy.context.active_object
		col.scale = mx - mn
		bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
		col.name = nome + "-convcolonly"
	else:
		col = obj.copy()
		col.data = obj.data.copy()
		bpy.context.scene.collection.objects.link(col)
		col.data.materials.clear()
		if modo == "convexa":
			bm = bmesh.new()
			bm.from_mesh(col.data)
			res = bmesh.ops.convex_hull(bm, input=bm.verts)
			apagar = list(set(res["geom_interior"]) | set(res["geom_unused"]))
			bmesh.ops.delete(bm, geom=[g for g in apagar if isinstance(g, bmesh.types.BMVert)], context="VERTS")
			bm.to_mesh(col.data)
			bm.free()
			if triangulos(col) > 250:                     # casco simples: barato para a física
				mod = col.modifiers.new("reduzir", "DECIMATE")
				mod.ratio = 250.0 / triangulos(col)
				bpy.context.view_layer.objects.active = col
				bpy.ops.object.modifier_apply(modifier=mod.name)
			col.name = nome + "-convcolonly"
		else:
			col.name = nome + "-colonly"
	col.data.name = col.name
	# presa à parte: acompanha a porta que abre, a parte que se move
	mundo = col.matrix_world.copy()
	col.parent = obj
	col.matrix_world = mundo
	return col


def exportar_glb(caminho: str) -> None:
	os.makedirs(os.path.dirname(caminho), exist_ok=True)
	bpy.ops.export_scene.gltf(
		filepath=caminho,
		export_format="GLB",
		export_yup=True,
		export_apply=True,
		export_materials="EXPORT",
		export_image_format="AUTO",
		export_cameras=False,
		export_lights=False,
		export_extras=False,
		use_selection=False,
	)


def registrar_licenca(arquivo_licencas: str, pasta_asset: str, fonte: str, autor: str, licenca: str, data: str) -> bool:
	"""Acrescenta a linha em assets/LICENCAS.md se a pasta ainda não estiver lá."""
	texto = open(arquivo_licencas, encoding="utf-8").read() if os.path.exists(arquivo_licencas) else ""
	if "`%s`" % pasta_asset in texto:
		return False
	with open(arquivo_licencas, "a", encoding="utf-8", newline="\n") as f:
		if not texto.endswith("\n"):
			f.write("\n")
		f.write("| `%s` | %s | %s | %s | %s |\n" % (pasta_asset, fonte, autor, licenca, data))
	return True
