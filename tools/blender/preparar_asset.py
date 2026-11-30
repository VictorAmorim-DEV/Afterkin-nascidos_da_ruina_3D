"""Prepara um asset para a Godot: importa → padroniza → (opcional: junta, reduz) → colisão → exporta GLB → licença.

PADRÃO = PRESERVAR: partes, hierarquia, origens das partes (dobradiça, eixo), vazios de encaixe, esqueletos,
pesos, shape keys e animações ficam como vieram. Juntar (--juntar) e reduzir (--reduzir) só quando pedido,
e nunca em malha ligada a esqueleto. O arquivo-fonte nunca é salvo nem sobrescrito.

Uso (da raiz do projeto):
  blender -b --factory-startup -P tools/blender/preparar_asset.py -- \
      --fonte art_source/props/barril/barril.blend --categoria props --nome barril \
      [--juntar] [--reduzir] [--max-tris N] [--escala 1] [--pivo base|centro|manter] \
      [--colisao auto|convexa|caixa|malha|manter|nenhuma] [--origem ... --autor ... --licenca ...]

Saída: assets/modelos/<categoria>/<nome>/<nome>.glb. Sai com código 1 se der erro.
"""
import argparse
import datetime
import hashlib
import json
import os
import sys

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import afterkin_blender as ab  # noqa: E402

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
ORCAMENTO = os.path.join(os.path.dirname(os.path.abspath(__file__)), "orcamento_tris.json")


def orcamento() -> dict:
	with open(ORCAMENTO, encoding="utf-8") as f:
		dados = json.load(f)
	return {k: int(v["tris"]) for k, v in dados.items() if not k.startswith("_c")}


def ler_argumentos(argv: list) -> argparse.Namespace:
	p = argparse.ArgumentParser(prog="preparar_asset")
	p.add_argument("--fonte", required=True, help="arquivo em art_source/ (.blend, .glb, .gltf, .fbx, .obj)")
	p.add_argument("--categoria", required=True, choices=sorted(orcamento().keys()))
	p.add_argument("--nome", required=True, help="nome do asset (vira snake_case)")
	p.add_argument("--juntar", action="store_true", help="junta as malhas estáticas num objeto só (prop simples)")
	p.add_argument("--reduzir", action="store_true", help="reduz as malhas estáticas que passarem do teto")
	p.add_argument("--max-tris", type=int, default=0, help="teto de triângulos (0 = o da categoria em orcamento_tris.json)")
	p.add_argument("--escala", type=float, default=1.0, help="multiplica o tamanho (0.01 para fonte em cm)")
	p.add_argument("--pivo", default="base", choices=("base", "centro", "manter"))
	p.add_argument("--colisao", default="auto", choices=("auto", "convexa", "caixa", "malha", "manter", "nenhuma"),
		help="auto = convexa se juntado, nenhuma se preservado; manter = usa a colisão da fonte (-colonly/-convcolonly)")
	p.add_argument("--origem", default="", help="de onde veio (asset externo)")
	p.add_argument("--autor", default="")
	p.add_argument("--licenca", default="", help="ex.: CC0, CC-BY 4.0")
	return p.parse_args(argv)


def _hash(caminho: str) -> str:
	h = hashlib.sha256()
	with open(caminho, "rb") as f:
		for bloco in iter(lambda: f.read(1 << 20), b""):
			h.update(bloco)
	return h.hexdigest()


def preparar(a: argparse.Namespace) -> dict:
	nome = ab.slug(a.nome)
	fonte = os.path.normpath(a.fonte if os.path.isabs(a.fonte) else os.path.join(RAIZ, a.fonte))
	pasta_rel = "assets/modelos/%s/%s" % (a.categoria, nome)
	saida = os.path.normpath(os.path.join(RAIZ, pasta_rel, nome + ".glb"))
	if os.path.normcase(saida) == os.path.normcase(fonte):
		raise RuntimeError("a saída seria o próprio arquivo-fonte; escolha outro --nome")
	if not os.path.exists(fonte):
		raise RuntimeError("fonte não encontrada: %s" % fonte)
	hash_fonte = _hash(fonte)
	teto = a.max_tris if a.max_tris > 0 else orcamento()[a.categoria]
	avisos = []

	ab.importar(fonte)                       # abre/importa; nada aqui salva o .blend
	ab.limpar_extras()
	rig = ab.tem_rig()
	if rig and a.juntar:
		avisos.append("a fonte tem esqueleto: --juntar ignorado para as malhas do rig")
	n_col = ab.tratar_colisoes_da_fonte(nome, a.colisao == "manter")
	if a.colisao == "manter" and n_col == 0:
		avisos.append("--colisao manter, mas a fonte não tem colisão")
	cols = ab.colisoes_da_fonte()
	visuais = ab.malhas()
	if not visuais:
		raise RuntimeError("nenhuma malha na fonte")

	ab.aplicar_escala(a.escala)
	ab.aplicar_modificadores(visuais)
	ab.aplicar_transformacoes(visuais + cols)

	deformaveis = [o for o in visuais if ab.eh_deformavel(o)]
	estaticas = [o for o in visuais if o not in deformaveis]
	juntado = a.juntar and len(estaticas) > 0
	if juntado:
		unico = ab.juntar(estaticas, nome)
		desloc = ab.definir_pivo(unico, a.pivo) if not deformaveis else ab.definir_pivo_conjunto([unico] + deformaveis, a.pivo)
		if not deformaveis:
			for c in cols:
				ab.mover_mundo(c, desloc)
		estaticas = [unico]
		visuais = estaticas + deformaveis
	else:
		ab.definir_pivo_conjunto(visuais, a.pivo)
		for o in visuais:
			if not ab.slug(o.name).startswith(nome):
				o.name = "%s_%s" % (nome, ab.slug(o.name))

	# triângulos: só avisa; reduz com --reduzir, proporcional, e nunca o que deforma
	por_obj = {o.name: ab.triangulos(o) for o in visuais}
	total = sum(por_obj.values())
	if total > teto:
		if a.reduzir:
			fixos = sum(por_obj[o.name] for o in deformaveis)
			sobra = max(0, teto - fixos)
			soma_est = sum(por_obj[o.name] for o in estaticas) or 1
			for o in estaticas:
				ab.reduzir(o, max(1, int(sobra * por_obj[o.name] / soma_est)))
			if deformaveis:
				avisos.append("malhas com esqueleto/shape keys não foram reduzidas (%d tris)" % fixos)
			total = sum(ab.triangulos(o) for o in visuais)
			if total > teto * 1.05:
				avisos.append("ficou com %d tris (teto %d)" % (total, teto))
		else:
			avisos.append("passa do teto da categoria: %d tris (teto %d). Use --reduzir ou otimize na fonte" % (total, teto))

	for o in visuais:
		avisos += ab.padronizar_materiais(o, nome)
	mn, mx = ab.limites_de(visuais)
	maior = max(mx - mn)
	if maior > 300.0:
		avisos.append("maior que 300 m (%.1f m): veio em centímetros? use --escala 0.01" % maior)
	if maior < 0.02:
		avisos.append("menor que 2 cm (%.4f m): escala errada?" % maior)

	modo_col = a.colisao
	if modo_col == "auto":
		modo_col = "convexa" if juntado and not deformaveis else "nenhuma"
		if modo_col == "nenhuma" and not rig:
			avisos.append("asset preservado sem colisão automática: use --colisao caixa|convexa (uma por parte) ou faça à mão")
	if modo_col not in ("manter", "nenhuma"):
		for o in estaticas:
			ab.criar_colisao(o, o.name, modo_col)

	ab.exportar_glb(saida)

	licenca_registrada = False
	if a.licenca:
		licenca_registrada = ab.registrar_licenca(os.path.join(RAIZ, "assets", "LICENCAS.md"), pasta_rel,
			a.origem or "—", a.autor or "—", a.licenca, datetime.date.today().isoformat())
	elif a.origem:
		avisos.append("asset externo sem --licenca: registre em assets/LICENCAS.md antes do commit")

	fonte_intacta = _hash(fonte) == hash_fonte
	if not fonte_intacta:
		raise RuntimeError("o arquivo-fonte mudou durante o processo (não deveria)")
	return {
		"asset": nome, "glb": os.path.relpath(saida, RAIZ).replace("\\", "/"), "modo": "juntado" if juntado else "preservado",
		"partes": len(visuais), "esqueleto": rig, "triangulos": total, "teto": teto,
		"tamanho_m": [round(v, 3) for v in (mx - mn)], "colisao": modo_col,
		"materiais": sorted({s.material.name for o in visuais for s in o.material_slots if s.material}),
		"fonte_intacta": fonte_intacta, "licenca_registrada": licenca_registrada, "avisos": avisos,
	}


def main() -> None:
	argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	try:
		rel = preparar(ler_argumentos(argv))
	except SystemExit:
		raise
	except Exception as e:  # noqa: BLE001
		print("ERRO preparar_asset: %s" % e)
		sys.exit(1)
	print("RELATORIO " + json.dumps(rel, ensure_ascii=False))


if __name__ == "__main__":
	main()
