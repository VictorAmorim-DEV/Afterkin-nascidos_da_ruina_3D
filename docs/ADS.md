# ADS — Afterkin Development Suite (direção conceitual)

Aprovado pelo Victor em 08/12/2026 **como direção conceitual**: não é autorização para implementar. Cada ferramenta nasce de
uma necessidade concreta do marco em andamento, com a aprovação do Victor.

## O que é (e o que não é)
- **É:** um conjunto modular de ferramentas internas para produzir, editar, automatizar, integrar e validar o Afterkin.
- **Não é** uma engine nova nem seis programas separados. A base continua sendo **Godot** (EditorPlugin, inspector,
  desfazer/refazer, AnimationPlayer, cenas) e **Blender** (pipeline `tools/blender/`).
- Nada duplica um recurso que a Godot ou o Blender já têm. O código de ferramenta fica fora do jogo exportado (como o AWE).
- O ADS serve ao jogo, sem virar um projeto de engine à parte.

## Módulos
| Módulo | Função | Base que já existe | Estado |
|---|---|---|---|
| **AWE** — World Editor | mapas, biblioteca de objetos, transformações, terreno, vegetação, estradas, água, construções, colisões, pontos de interesse, integração ambiental | planejamento aprovado em `ROADMAP_AWE.md` (A8) | aprovado, **não iniciado** (AWE-00 depois do M3D-02) |
| **AAW** — Asset Workshop | preparar/importar modelos, automatizar o pipeline Blender, objetos procedurais simples, materiais, colisões, LOD, miniaturas, GLB, registro no catálogo | `tools/blender/`, `PIPELINE_BLENDER.md`, teste `pipeline_glb` | conceito |
| **ACE** — Character Editor | espécies e personagens, peças modulares, roupas, armaduras, equipamentos, compatibilidade de rigs, pré-visualização, animações | — (depende do M3D-04) | conceito |
| **AGE** — Gameplay Editor | itens, NPCs, loot, missões, habilidades, árvores, atributos, balanceamento | dados em `data/` (JSON) | conceito |
| **ASE** — Scene Editor | cenas cinematográficas, menus animados, câmeras, personagens, eventos, cutscenes, luz, efeitos, áudio | AnimationPlayer/Tween da Godot | conceito (o menu 3D definitivo seria o primeiro uso) |
| **AQ** — Quality Tools | auditoria artística e técnica, validação de assets, capturas, relatórios, testes, benchmarks, desempenho | `tests/_teste_*.gd` (892 verificações), `tests/util/captura_menus.gd`, `mundo3d/lugares/benchmark`, `DESEMPENHO.md` | **parcial**: o que existe já conta como AQ |

**ADS × AWE:** o AWE passa a ser **um módulo do ADS**. Seu planejamento (`ROADMAP_AWE.md`: AWE-00 a AWE-05, formato de dados,
validador, exclusão da exportação) continua **integralmente válido e sem mudança de cronograma**. Os princípios do AWE (dados
versionáveis, uma fonte de verdade, o Claude edita por texto, nada em jogo) viram os princípios de todo o ADS.

## Operações reutilizáveis (automação e economia de tokens)
O Claude chama operações prontas em vez de reescrever código repetitivo. Exemplos conceituais (nomes e contratos a definir):
`place_asset`, `paint_terrain`, `scatter_vegetation`, `create_road`, `place_npc`, `set_loot_table`, `validate_world`,
`capture_scene`, `benchmark_scene`.

Princípios:
- **Mesma lógica e mesmos dados** para a interface visual dos desenvolvedores e para as operações do Claude.
- Identificadores estáveis (`uid`), dados versionados (`versao`), validação headless.
- Operações reversíveis quando fizer sentido (`EditorUndoRedoManager` no editor; diff do Git nos dados).
- Relatórios objetivos (o que mudou, o que falhou, números).
- Arquivos originais preservados; integração com o Git; dados divididos por bloco para evitar conflito entre desenvolvedores.
- **Economia medida:** uma operação só entra quando substitui trabalho repetido de verdade, e o ganho (tokens, tempo,
  retrabalho) é anotado.
- **Sem infraestrutura antecipada:** a primeira operação nasce junto com a primeira necessidade (provavelmente no AWE-00/01).

## Skills do Claude Code (aprovadas em 09/12/2026; regras comuns em `SKILLS_ARTE.md`)
As pipelines de produção (`PIPELINES.md`) dizem onde cada módulo e cada skill entra. Nem as pipelines nem as skills são módulos executáveis do ADS.

`afterkin-diretor-de-arte`, `afterkin-auditor-de-arte`, `afterkin-auditor-3d`, `afterkin-auditor-ui` e
`afterkin-diretor-de-audio`. Ficam no repositório (`.claude/skills/`), são compartilháveis e só carregam quando a tarefa
pede. Todas seguem a Bíblia de Arte (`BIBLIA_DE_ARTE.md`) e as referências aprovadas. São instruções, não módulos do ADS; quando o AQ existir, as medições dele viram a evidência "Medido" das auditorias.

Princípios:
- apontar problemas concretos, separando a verificação técnica (mensurável) da avaliação subjetiva (opinião, marcada como tal);
- nunca afirmar que uma arte foi gerada por IA só pela aparência;
- não modificar asset aprovado nem aprovar referência oficial por conta própria;
- validar os assets dentro do jogo, e não só no arquivo;
- preservar os arquivos-fonte e verificar a licença e a proveniência;
- priorizar a coerência visual;
- **a aprovação final é sempre humana (do Victor).**

Dependência: as skills de arte vêm depois da Bíblia de Arte (v1.0 aprovada em 09/12/2026) e só são criadas com a autorização do Victor.

## Dependências
- **AWE-00:** depois do M3D-02 (já aprovado).
- **AAW:** cresce com os primeiros assets reais (M3D-03/04).
- **ACE:** depende do pipeline de personagens do M3D-04.
- **AGE:** conforme os sistemas existirem (progressão no M3D-03, missões no M3D-07).
- **ASE:** depende de cenário e personagens 3D (o menu definitivo).
- **AQ:** contínuo.
