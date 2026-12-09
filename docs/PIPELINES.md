# Pipelines do Afterkin 3D (índice central)

Este documento conecta os processos de desenvolvimento e produção. **Não é ferramenta, framework nem módulo do ADS**: cada procedimento técnico continua no documento dono dele, e este índice só aponta.

**Situação:**
- **Implementado:** em uso, com ferramenta ou teste.
- **Parcial:** parte em uso.
- **Documentado:** procedimento escrito, ainda sem uso.
- **Planejado:** previsto no roadmap ou no ADS.
- **Pendente de decisão.**

## Quem define o quê
| Camada | Papel | Onde |
|---|---|---|
| Bíblia de Arte | Padrões artísticos e audiovisuais | `BIBLIA_DE_ARTE.md` |
| Gameplay | Regras e mecânicas (prevalecem na sua área) | `DECISOES_DESIGN.md`, `VISAO_DO_JOGO.md` |
| Pipelines | Procedimentos de produção | este arquivo e os documentos citados |
| Skills | Orientam e auditam tarefas especializadas | `.claude/skills/` (as 5 de arte: `SKILLS_ARTE.md`) |
| ADS | Ferramentas e operações reutilizáveis, planejadas | `ADS.md`, `ROADMAP_AWE.md` |
| Blender e Godot | Executam os processos técnicos | `PIPELINE_BLENDER.md`, `PADRAO_TECNICO.md` |
| Desenvolvedores | Aprovação final | — |

Skills existentes, todas versionadas em `.claude/skills/`:
- `afterkin-ideia` e `afterkin-playtest`;
- `afterkin-diretor-de-arte`, `afterkin-auditor-de-arte`, `afterkin-auditor-3d`, `afterkin-auditor-ui` e `afterkin-diretor-de-audio`.

---

## 1. Development Pipeline — **Implementado**
- **Objetivo:** levar uma tarefa da decisão ao repositório sem quebrar o que foi aprovado.
- **Entradas:** pedido do Victor, marco atual (`ROADMAP.md`) e lista viva (`PENDENCIAS.md`).
- **Etapas:**
  1. Ideia nova passa pela skill `afterkin-ideia`.
  2. Consultar as decisões oficiais (tabela do `CLAUDE.md`).
  3. Implementar por subetapas do marco.
  4. Testes headless: `tests/_teste_*.gd`, com regressão completa antes do commit.
  5. Capturas: `tests/util/captura_*.gd`.
  6. Playtest do Victor; os dados vão para `afterkin-playtest`.
  7. Correções.
  8. Aprovação humana.
  9. Revisão de `git status` e diff, checagem de dados pessoais e LFS.
  10. Commit e push, só quando autorizados.
- **Saídas:** commit em `main`, hash registrado em `ROADMAP.md` e `PENDENCIAS.md`.
- **Validação:** regressão sem erros, avisos nem vazamentos; playtest aprovado.
- **Referências:** `CLAUDE.md` (regras do Victor), `PADRAO_TECNICO.md`.
- **Marcos:** todos (M3D-00 a 07, um por vez).

## 2. Asset Production Pipeline — **Parcial**
- **Objetivo:** levar um asset da necessidade ao jogo, coerente e dentro do orçamento.
- **Entradas:** necessidade aprovada, referências (`referencias/3d/INDICE_REFERENCIAS.md`) e Bíblia (cap. 02 e o capítulo do tipo de asset).
- **Etapas:** a sequência oficial é a Bíblia §2.2 e §14.7. Em resumo:
  1. Necessidade e conceito: `afterkin-diretor-de-arte`.
  2. Produção ou aquisição autorizada.
  3. High poly, quando necessário.
  4. Otimização.
  5. UV e bake.
  6. PBR.
  7. Preparação técnica.
  8. Colisões e LOD.
  9. GLB.
  10. Importação na Godot.
  11. Auditorias: `afterkin-auditor-3d`, depois `afterkin-auditor-de-arte`.
  12. Validação no jogo.
  13. Aprovação.
  14. Registro em `assets/LICENCAS.md`.
- **Implementado:**
  - `tools/blender/preparar_asset.py` (preserva partes e rig, gera colisão, relatório JSON, linha de licença);
  - `tools/blender/orcamento_tris.json`;
  - `teste_pipeline.py`, `teste_preservacao.py` e `tests/_teste_pipeline_glb.gd`.
- **Planejado:** bake PBR e pipeline avançado (M3D-04); AAW do ADS (cresce com os primeiros assets reais, M3D-03/04).
- **Validação:** relatório sem avisos críticos, testes do pipeline, auditorias, licença registrada e aprovação humana.
- **Referências:** `PIPELINE_BLENDER.md`, que detalha tudo e não se repete aqui; `PADRAO_TECNICO.md` §5.

## 3. Character Pipeline — **Planejado** (M3D-04)
- **Objetivo:** personagens e espécies modulares, animáveis e coerentes.
- **Entradas:**
  - raças e espécies oficiais (`VISAO_DO_JOGO.md` §7);
  - Bíblia cap. 03 e 04;
  - slots e camadas de equipamento (`DECISOES_DESIGN.md`).
- **Etapas (Bíblia cap. 03 e 04):**
  1. Corpo-base e anatomia.
  2. Identidade da espécie.
  3. Rosto e cabelo.
  4. Roupas e equipamentos modulares, nos slots oficiais.
  5. Rig e skinning.
  6. Compatibilidade de esqueleto, ou rig próprio para anatomia incompatível.
  7. Transformações.
  8. Integração na Godot.
  9. Auditoria técnica e artística.
- **Hoje:** só o retrato provisório da HUD (`RetratoHud`) e a silhueta do inventário. O pipeline preserva esqueleto, pesos e shape keys (`teste_preservacao.py`).
- **Planejado (M3D-04, `ROADMAP.md`):**
  - rig padrão e retarget (`SkeletonProfileHumanoid`);
  - roupas modulares no mesmo esqueleto;
  - um humano e um vampiro animados;
  - o personagem real no inventário e no retrato.
  - ACE do ADS, depois disso.
- **Skills:** diretor de arte, auditor 3D e auditor de arte.

## 4. Animation Pipeline — **Planejado** (M3D-04)
- **Objetivo:** animações com peso, ligadas aos estados reais do jogo.
- **Entradas:** estados implementados (posturas, fôlego e velocidades em `DECISOES_DESIGN.md`; código em `entidades/jogador/`) e Bíblia cap. 08.
- **Etapas:**
  1. Listar os estados reais.
  2. Animações corporais e transições.
  3. Combate (preparação, execução, recuperação nos tempos do sistema).
  4. Habilidades.
  5. Interações.
  6. Física secundária e vento compartilhado.
  7. Compatibilidade com o rig.
  8. Integração (AnimationTree).
  9. Validação visual.
  10. Teste de desempenho.
- **Regra:** a animação se adapta ao sistema, nunca o contrário (movimento, combate e áreas de acerto não mudam).
- **Hoje:** o pipeline Blender preserva as animações e o teste GLB confere a presença delas; não há animação de personagem.
- **Planejado:** biblioteca de animações por rig e animações e VFX das primeiras habilidades (M3D-04, A10.9).

## 5. World Production Pipeline — **Parcial** (AWE planejado)
- **Objetivo:** regiões jogáveis, integradas e otimizadas.
- **Entradas:** lista de lugares e mapa aprovados (M3D-05), Bíblia cap. 05 e 06, e a fatia da Vila (M3D-03/04).
- **Etapas:**
  1. Planejamento da região.
  2. Graybox.
  3. Terreno.
  4. Construções modulares.
  5. Vegetação.
  6. Estradas e água.
  7. Integração ambiental (Bíblia §6.3).
  8. Colisões.
  9. Pontos interativos.
  10. Validação.
  11. Otimização (MultiMesh, LOD, streaming).
  12. Aprovação.
- **Hoje:** a graybox do lugar de teste (`mundo3d/lugares/teste_cinza/`, gerada por `tools/gerar_teste_cinza.gd`).
- **Planejado:** AWE-00 a AWE-05, sem mudanças (`ROADMAP_AWE.md`); Vila em blocos no M3D-03; arte final da rua no M3D-04; mundo e streaming no M3D-05.

## 6. Audiovisual Pipeline — **Parcial**
- **Objetivo:** som, VFX e cinematics coerentes com a Bíblia.
- **Entradas:** Bíblia cap. 10 e 11 (e o 08 para VFX); licenças.
- **Etapas:**
  1. Direção: `afterkin-diretor-de-audio` e `afterkin-diretor-de-arte`.
  2. Produção ou aquisição autorizada: música, efeitos, vozes, ambiente, VFX, cenas.
  3. Licença em `assets/LICENCAS.md`.
  4. Integração (barramentos, players, partículas, AnimationPlayer).
  5. Mixagem.
  6. Validação: escuta humana, mais análise técnica de arquivo.
- **Hoje:**
  - trilha provisória do menu, gerada por `tools/menu/gerar_trilha_menu.py`;
  - logo animado e fundo vivo provisório do menu;
  - especificação do vídeo de fundo (`ESPEC_FUNDO_MENU.md`).
- **Planejado:** volumes por barramento (C2); VFX das habilidades (M3D-04); cutscene do ato 1 (M3D-03); ASE do ADS (depois de cenário e personagens 3D).
- **Pendente de decisão:** produção da trilha definitiva e do vídeo do menu.

## 7. Quality Assurance Pipeline — **Parcial**
- **Objetivo:** aprovar só o que foi verificado, com evidência rotulada.
- **Etapas e ferramentas:**

| Verificação | Situação | Como |
|---|---|---|
| Testes automatizados | Implementado | `tests/_teste_*.gd` (regressão completa antes de cada commit) |
| Capturas | Implementado | `tests/util/captura_hud.gd`, `captura_inventario.gd`, `captura_menus.gd` |
| Benchmark | Implementado | laboratório (`DESEMPENHO.md`, `data/graficos/benchmark.json`), no PC de referência |
| Validação de assets | Implementado | testes do pipeline Blender e `_teste_pipeline_glb` |
| Auditorias de arte, 3D e UI | Implementado (skills) | `afterkin-auditor-de-arte`, `-auditor-3d` e `-auditor-ui` |
| Validação sonora | Parcial | `afterkin-diretor-de-audio` (técnica); a escuta é humana |
| Playtest | Implementado | o Victor joga; diários pela `afterkin-playtest` |
| Licenciamento | Implementado | `assets/LICENCAS.md`, conferido antes de cada commit |
| Registro de problemas | Implementado | `PENDENCIAS.md` |
| AQ (ADS) | Planejado | contínuo; vira a fonte do "Medido" das auditorias |

- **Evidência:** Verificado, Observado, Medido, Inferência, Não avaliado (`SKILLS_ARTE.md`). Teste passando não é aprovação visual; benchmark não substitui playtest.
- **Saída:** situação da auditoria e aprovação humana.

## 8. Build, CI/CD & Release Pipeline — **Planejado (sem implementação)**
- **Hoje:** sem `.github/`, sem workflows, sem exportação de builds documentada. O Git é manual, com push autorizado, e o Git LFS está ativo.
- **A avaliar antes de qualquer implementação (pendente de decisão):**
  - integração contínua com GitHub Actions: testes headless da Godot a cada alteração;
  - validação de dependências, arquivos e LFS: tamanho, regras, licenças;
  - builds de desenvolvimento e de teste;
  - versionamento e distribuição (ex.: Steam, ligada ao M3D-06 e EOS);
  - proteção da branch `main`.
- **Pontos a avaliar:**
  - custo de minutos de Actions e de banda e armazenamento do LFS;
  - Godot headless e templates de exportação no runner;
  - segredos e assinatura;
  - compatibilidade com o fluxo atual de aprovação humana.
- **Não fazer sem decisão do Victor:** criar workflows, ativar publicação automática, mudar permissões ou configurações do repositório.

---

## Divergências encontradas
Nenhuma. Os marcos, as dependências do ADS e do AWE e os procedimentos citados são os já aprovados.
