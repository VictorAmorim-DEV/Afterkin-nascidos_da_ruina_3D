# Afterkin World Editor (AWE) — Roadmap

Decisão do Victor em 02/12/2026 (`DECISOES_DESIGN.md` A8); **arquitetura e cronograma aprovados** no mesmo dia. **Ainda não implementado.** A fundação começa depois do M3D-02. Cada módulo evolui junto do marco do jogo que precisa dele. Os marcos do jogo (M3D-00 a M3D-07, `ROADMAP.md`) continuam valendo e não mudam por causa do AWE.

**08/12/2026:** o AWE passa a ser um módulo do **ADS — Afterkin Development Suite** (`ADS.md`). Este planejamento continua valendo sem mudanças.

## Objetivo
O Victor edita o mundo visualmente no editor da Godot, e o Claude edita o mesmo mundo por script. Os dois trabalham sobre os mesmos dados, assets e cenas do jogo.

**Meta:** construir a Vila dos Pescadores e os ambientes do ato 1 com o AWE desde a fase de blocos cinza.

## Princípios
- **Não é uma engine nova:** é um `EditorPlugin` no mesmo projeto e repositório.
  - Usa o que a Godot já tem: gizmos, seleção, `EditorUndoRedoManager`, `EditorInspector`, `EditorResourcePreview`, GridMap/MultiMesh quando servirem.
- **Separado da gameplay:** o código do editor fica em `addons/afterkin_awe/` (`@tool`).
  - O jogo nunca referencia o addon.
  - A exportação exclui `addons/afterkin_awe/*`, e o build comercial não leva nada dele.
- **Uma fonte de verdade:** o mundo é feito de **dados versionáveis** que o jogo carrega e o AWE edita.
  - O AWE não tem lógica de gameplay própria: usa as mesmas cenas e componentes do jogo.
- **O Claude edita por texto:** formato legível (JSON) com ids estáveis, e um validador headless que serve aos dois.
- **Sem custo em jogo:** o jogo só lê os dados prontos, sem nada do editor rodando.
- **Pipeline Blender → GLB preservado:** o AWE posiciona assets; não os cria.

## Formato de dados (proposta para o AWE-00)
- **Catálogo** `data/catalogo/*.json`: id do asset → cena/GLB, categoria, tags, colisão, se é modular, encaixe na grade e pré-visualização.
- **Mundo por blocos** `data/mundo/<regiao>/<bloco>.json`: lista de colocações.
  - Cada colocação tem `uid` estável, asset, transformação, propriedades e origem (`manual` ou `gerado` + gerador + semente).
  - O bloco é a unidade do streaming.
- **Marcadores de gameplay** no mesmo bloco, por tipo: loot, spawn, NPC, comunidade, missão, cama, gatilho. Cada sistema valida os seus quando existir.
- **Estado do mundo em jogo fica fora** (saqueado, destruído, construído pelo jogador): vai no save e se refere ao `uid`.
  - Os dados de autoria nunca mudam em jogo, e isso serve o multiplayer (o host sincroniza só o que mudou).
- **Versão do formato:** cada bloco e cada save levam `versao`, com migração quando o formato mudar.
- **Validação** `tools/awe/validar.gd` (headless): asset inexistente, `uid` repetido, objeto fora do bloco, colisão faltando, marcador sem sistema e orçamento de draw calls/triângulos por bloco.

## Módulos
| Módulo | Conteúdo | Quando (proposta) |
|---|---|---|
| **AWE-00** | Arquitetura, catálogo, formato do bloco, carregador em jogo (`mundo3d/`), esqueleto do plugin, validador headless, exclusão na exportação | Depois de concluir o M3D-02, antes do M3D-03 (aprovado) |
| **AWE-01** | Biblioteca com busca e pré-visualização; inserir, selecionar (múltipla), mover, girar, escalar, duplicar, apagar; grade e encaixe; desfazer/refazer; salvar/carregar; testar com o jogador; **marcadores básicos** | Começo do M3D-03 (aprovado: montar a Vila e o ato 1 em blocos) |
| **AWE-02** | Construções modulares: paredes, pisos, telhados, portas, janelas, interiores; geradores de prédios | Durante M3D-03 e M3D-04 (aprovado) |
| **AWE-03** | Terreno, relevo e materiais (avaliar transições de integração ambiental: decals, pintura de terreno, distribuição procedural; `DIRECAO_ARTISTICA.md` §10); vegetação por pincel e MultiMesh; estradas, calçadas, pontes; rios, lagos, cachoeiras; biomas | Durante M3D-04 e M3D-05 (aprovado) |
| **AWE-04** | Edição completa dos elementos de gameplay (NPCs, rotinas, comunidades, missões, criaturas) conforme os sistemas existirem | Conforme os sistemas de gameplay (aprovado) |
| **AWE-05** | Automação procedural e validação avançada (orçamentos, navegação, oclusão, acessibilidade) | Do M3D-05 em diante (aprovado) |

## Riscos e cuidados
- **Mapa não aprovado (A6.4):** o tamanho do bloco e a lista de regiões dependem disso. O AWE-00 deixa o tamanho do bloco configurável.
- **Duas fontes de verdade (`.tscn` × JSON):** o lugar é montado a partir dos dados, e cenas `.tscn` à mão ficam para peças (assets, construções, componentes), nunca para o mapa. A mudança da convenção de mapas no `ARQUITETURA.md` está aprovada e entra no AWE-00.
- **Escopo:** o AWE cresce só com o que o marco atual precisa. Ferramenta sem uso no jogo não entra.
- **Terreno:** Terrain3D (MIT) × sistema próprio continua pendente de avaliação técnica e benchmark. Não se instala nada antes da decisão do Victor.
- **Orçamento da GTX 1650:** o validador avisa quando um bloco passa do orçamento do `PADRAO_TECNICO.md`.
- **Geradores × edição manual:** o que é gerado leva semente e marca, e regenerar não apaga a edição manual.
