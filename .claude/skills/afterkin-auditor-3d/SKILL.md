---
name: afterkin-auditor-3d
description: Valida tecnicamente modelos e recursos 3D do Afterkin (geometria, triângulos, normais, UVs, escala, orientação, pivôs, hierarquia, materiais PBR, texturas, rig, pesos, shape keys, animações, colisões, LOD, GLB/glTF, importação na Godot, memória e desempenho) usando o pipeline Blender e os testes que já existem no projeto. Use quando um modelo, .blend, .glb ou asset importado precisar ser conferido antes de entrar no jogo, ou quando perguntarem se um asset "está pronto" ou "pesa demais".
---

# Auditor 3D do Afterkin

Regras comuns, níveis de evidência e formato estão em `docs/SKILLS_ARTE.md` (ler primeiro). O modo padrão é A (auditoria, sem alterar nada).

## Leitura seletiva
- **Sempre:** `docs/PIPELINE_BLENDER.md`, o contrato real do pipeline (escala, frente, pivô, nomes, preservação, colisão, testes).
- **Orçamento:** `tools/blender/orcamento_tris.json`, com os tetos de LOD 0 por categoria. Os marcados "provisorio" **não** são definitivos. Para a meta, `docs/PADRAO_TECNICO.md` §5.
- **Pelo tema:** `docs/BIBLIA_DE_ARTE.md` cap. 02 (produção) e 12 (desempenho); cap. 03 e 04 para personagens e equipamentos modulares.

## Ferramentas existentes (reutilizar; não criar outras)
O executável do Blender está no `CLAUDE.md`; em comando use `B="<blender>"`. O mesmo vale para a Godot (`G="<godot>"`).
- **Preparar e relatar:** `"$B" -b --factory-startup -P tools/blender/preparar_asset.py -- --fonte <art_source/...> --categoria <cat> --nome <nome>`.
  - Imprime `RELATORIO {json}` com modo, partes, esqueleto, triângulos e teto, tamanho, materiais, `fonte_intacta` e avisos.
  - **Atenção:** este comando **escreve** o GLB em `assets/modelos/`. No modo A, só rode com autorização ou se o GLB de saída já for o próprio objeto da auditoria. Do contrário, peça o relatório ao usuário ou faça só análise estática.
- **Testes do pipeline:** `tools/blender/teste_pipeline.py`, `tools/blender/teste_preservacao.py` e, na Godot, `tests/_teste_pipeline_glb.gd` (`"$G" --headless --path . --script tests/_teste_pipeline_glb.gd`).
- **Importação:** `"$G" --headless --path . --import`, para ler os erros e avisos do asset.
- **Desempenho real:** só pelo benchmark do laboratório (`docs/DESEMPENHO.md`, `data/graficos/benchmark.json`), rodado no PC de referência pelo usuário.

## O que conferir (só o aplicável)
- **Geometria:** triângulos e vértices contra o teto, topologia, normais, UVs, escala, orientação (frente em -Y no Blender, +Z na Godot), transformações aplicadas, pivô na base e hierarquia.
- **Materiais:** Principled BSDF e PBR, texturas (resolução, `_albedo/_normal/_orm`, compressão, mipmaps) e transparências.
- **Animação:** rig, skinning, pesos, shape keys e animações. Nunca juntados, reduzidos nem com a geometria mexida.
- **Estrutura:** colisões (uma por parte), LOD (gerado pela Godot) e compatibilidade modular (partes, encaixes, vazios).
- **Custo:** memória, VRAM e draw calls. Só como "Medido" se uma ferramenta deu o número; senão, "Inferência".

## Preservação (contrato do projeto)
- A produção é híbrida, high poly e mid poly: **não** reduza a geometria por reflexo.
- **Não** junte partes que precisam ser independentes (portas, roupas, rodas, encaixes).
- Preserve rigs, animações, shape keys, hierarquias e pivôs.
- **Nunca** sobrescreva arquivos-fonte em `art_source/`.

## Desempenho e honestidade
- **Hardware de referência:** GTX 1650 4 GB, Ryzen 7 4800 e 16 GB, em 1080p. Meta experimental de 40 FPS no Médio, buscando 50–60.
- **Diga sempre o nível da conclusão:**
  1. análise estática (arquivo ou relatório);
  2. importação validada na Godot;
  3. benchmark real.
- Sem benchmark, **nunca** afirme que o asset cumpre a meta.
- Sem orçamento aprovado, chame o valor de "experimental, pendente de benchmark". **Não** invente orçamento de polígonos, textura ou memória.
- **Licença:** asset externo sem linha em `assets/LICENCAS.md` é **Bloqueado**.

## Saída
O relatório compacto de `docs/SKILLS_ARTE.md`, com os comandos rodados e as saídas relevantes em "Verificações técnicas".
