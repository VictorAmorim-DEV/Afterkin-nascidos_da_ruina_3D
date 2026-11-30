# Pipeline Blender → Godot

Automatiza a preparação de assets, para não depender de quem sabe modelar. **Blender 5.3.0** (Python 3.13):
`C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`. Tudo roda sem janela (`-b`).

## Pastas
| O quê | Onde |
|---|---|
| Fontes de trabalho (`.blend`, `.spp`, texturas em alta, downloads originais) | `art_source/<categoria>/<asset>/` (`.gdignore`, LFS) |
| Saída pronta para a Godot (`.glb` + o que a Godot extrai) | `assets/modelos/<categoria>/<asset>/` (LFS) |
| Scripts e teto de triângulos | `tools/blender/` (`orcamento_tris.json`) |
| Licenças de assets externos | `assets/LICENCAS.md` |

## Regra principal: PRESERVAR
Por padrão o pipeline **não destrói nada que será útil depois**:
- partes separadas (porta, janela, telhado, roda, roupa, equipamento);
- hierarquia (maçaneta filha da porta);
- a origem de cada parte (dobradiça, eixo);
- vazios de encaixe (mão, arma, lâmpada);
- esqueletos, pesos, shape keys e animações.

O **arquivo-fonte nunca é salvo**: o script confere o hash antes e depois e para com erro se ele mudar.

Opcionais, só quando pedidos:
- `--juntar`: junta as malhas **estáticas** num objeto só. Serve para prop simples; menos draw calls.
- `--reduzir`: reduz as malhas estáticas que passarem do teto, de forma proporcional.

Malha ligada a esqueleto ou com shape keys **nunca** é juntada, reduzida nem tem a geometria mexida.

## Padrões aplicados sempre
- **Escala:** 1 unidade = 1 m. `--escala` escala as raízes; em malha estática a escala é aplicada na geometria, e em rig fica no nó. O relatório avisa se o asset passa de 300 m ou fica abaixo de 2 cm.
- **Orientação:** a frente do asset fica em **-Y no Blender** (vista Frontal, tecla 1) e vira **+Z na Godot** (`Vector3.MODEL_FRONT`).
- **Pivô:** centro da base do conjunto. No modo preservado, só as raízes se movem, e cada parte guarda a própria origem. `--pivo centro|manter`.
- **Nomes:** snake_case ASCII. As partes viram `<asset>_<parte>`, os materiais `<asset>_<material>` e as texturas `<asset>_albedo/_normal/_orm`.
- **Materiais:** Principled BSDF (PBR). O relatório avisa se não for.
- **Modificadores:** os de geometria são aplicados; o **Armature fica**, e o exportador leva o skin.
- **Descartados:** só câmeras e luzes. Vazios ficam.
- **Colisão:** `auto` gera convexa no modo juntado e nenhuma no preservado (o relatório avisa).
  - `caixa`, `convexa` e `malha` geram **uma colisão por parte**, presa à parte (a colisão da porta abre junto).
  - A colisão que vem na fonte (`-colonly`, `-convcolonly`) é trocada, ou mantida com `manter`.
- **Triângulos:** teto por categoria em `tools/blender/orcamento_tris.json`, editável, com valores de `PADRAO_TECNICO.md` §5. `--max-tris` sobrepõe. Sem `--reduzir`, o relatório **só avisa**.
- **LOD:** a **Godot** gera na importação; o Blender não cria níveis de LOD.
- **Saída:** GLB com as texturas, a hierarquia, o skin e as animações dentro.

## Comandos (da raiz)
```
B="/c/Program Files/Blender Foundation/Blender 5.3/blender.exe"

# modular, personagem, veículo (padrão: preserva tudo)
"$B" -b --factory-startup -P tools/blender/preparar_asset.py -- \
  --fonte art_source/construcoes/casa_pescador/casa_pescador.blend --categoria construcoes --nome casa_pescador

# prop simples: junta, reduz ao teto e faz colisão convexa
"$B" -b --factory-startup -P tools/blender/preparar_asset.py -- \
  --fonte art_source/props/barril/barril.blend --categoria props --nome barril --juntar --reduzir

# asset externo: registra a licença
... --origem "Poly Haven (url)" --autor "Nome" --licenca "CC0"
```
Opções: `--juntar`, `--reduzir`, `--max-tris N`, `--escala`, `--pivo base|centro|manter`, `--colisao auto|convexa|caixa|malha|manter|nenhuma`, `--origem`, `--autor`, `--licenca`.

O script imprime `RELATORIO {json}`: modo, partes, esqueleto, triângulos e teto, tamanho, materiais, `fonte_intacta` e avisos. Sai com código 1 em caso de erro. **Leia os avisos antes de commitar.** Depois: `<godot> --headless --path . --import`.

## Testes
| Teste | Confere |
|---|---|
| `tools/blender/teste_pipeline.py` | Prop simples (barril provisório) no modo juntado e reduzido |
| `tools/blender/teste_preservacao.py` | Asset modular + esqueleto no padrão. Partes, hierarquia, dobradiça, encaixe, ossos, pesos, shape key, animação, pivô, fonte intacta; `--reduzir` não toca no rig (15 verificações; sai com 1 se falhar) |
| `tests/_teste_pipeline_glb.gd` | Na Godot: escala, pivô, frente, PBR, textura, colisão, LOD, nós das partes, Skeleton3D, skin, blend shape e animação (26 verificações) |

## Licenças
- Asset externo só entra com a licença conferida. Prefira **CC0** (Poly Haven, ambientCG, Kenney, Quaternius).
- Guarde o download original em `art_source/` e passe `--origem/--autor/--licenca`: a linha vai para `assets/LICENCAS.md`.
- CC-BY exige crédito no jogo; licença "editorial" ou "sem uso comercial" não serve.

## Ainda não coberto (ver `PENDENCIAS.md`)
O pipeline avançado de personagens fica para o **M3D-04**:
- rig padrão e retarget (`SkeletonProfileHumanoid`);
- biblioteca de animações por rig;
- roupas modulares no mesmo esqueleto;
- bake de texturas e ORM;
- troca de material pelos `.tres` compartilhados.

O pipeline atual só garante que nada disso seja destruído.
