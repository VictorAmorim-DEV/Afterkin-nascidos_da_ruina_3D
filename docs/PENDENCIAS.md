# Afterkin 3D — Pendências

⬜ falta · 🔄 em andamento · ✅ feito (hash) · 💭 ideia em avaliação (só com o ok do Victor)

## M3D-00 — Preparação
- ✅ Godot 4.7.2 verificado; projeto Forward+ criado.
- ✅ Pacote distribuído (`CLAUDE.md`, `docs/`, `data/`, `.claude/skills/`); `PACOTE_TRANSICAO_3D/` mantido como backup fora do Git.
- ✅ 4 imagens de referência em `docs/referencias/`.
- ✅ Tag local `v2d-final` no commit `99125e4` do 2D (sem push).
- ✅ Arquitetura de pastas em `docs/ARQUITETURA.md`.
- ✅ Marcos renomeados para M3D-xx; meta de fps atualizada (40 estáveis, buscando 50–60).
- ✅ Repositório GitHub `Afterkin-nascidos_da_ruina_3D` ligado como `origin` (sem vínculo com o 2D); `.gitignore` revisado; Git LFS configurado (`ea07d4d`).
- ✅ Fontes de arte (`.blend`, `.spp`) em `art_source/`, fora de `assets/`, com `.gdignore` e Git LFS.
- ⬜ Renomear a pasta para `Afterkin_nascidos_da_ruina_3D`.

## M3D-01 — Esqueleto 3D  ✅ aprovado pelo Victor (28/11/2026)
Commit da base: `ab43604`. Complementos: `36990e1`.
- ✅ Testes automatizados: 94 verificações headless passando (`_teste_ponte` 15, `_teste_controles` 16, `_teste_camera` 21, `_teste_jogador` 42).
- ✅ `ponte/`: `Plano` (metros, XZ, conversão do 2D), `Jogadores` (lista por jogador) e `Controles` (copiado do 2D, teclas originais + câmera e monitor). Testes `_teste_ponte`, `_teste_controles`.
- ✅ `entidades/jogador/`: cápsula `CharacterBody3D`; andar 1,58, correr 2,59 e agachado 0,85 m/s (valores do 2D); aceleração/frenagem; gravidade; agachar alterna e não levanta embaixo de teto. O corpo só recebe intenções; o `ControladorLocal` lê teclas e câmera. Teste `_teste_jogador`.
- ✅ `mundo3d/camera/`: rig em perspectiva, 55°, FOV 32°, giro inicial 45°, zoom 10–40 m na rodinha, segue suave (interpolação de física), giro em passos de 90° (opção `giro_ativo`, passo ajustável para 45°). Teste `_teste_camera`.
- ✅ `mundo3d/ambiente/`: sol com sombra (2 cascatas, 60 m) e céu procedural; SSAO, SSR, SDFGI, glow e neblina desligados.
- ✅ Cena `mundo3d/lugares/teste_cinza/` (100 × 100 m, gerada por `tools/gerar_teste_cinza.gd`): muros, caixas, pilares, túnel baixo (1,3 m), rampas de 20° e 55°, plataforma.
- ✅ Monitor de desempenho (F3): FPS, tempo de frame (média e pior), objetos, draw calls, primitivas, RAM, VRAM e posição do jogador.
- ✅ Tela provisória de controles (ESC) para remapear e restaurar; pausa o jogo.
- ✅ Playtest do Victor: 13/13 critérios da base e todos os complementos, sem erros nem travamentos.
- ✅ Teclas de girar a câmera mantidas: `,` e `.`.
- ✅ Complementos (aprovados no playtest):
  - Pular (Espaço, 0,55 m no ápice); agachado ou deitado, o pulo primeiro levanta (como no 2D).
  - Deitar (Z, alterna): 0,38 m/s (19 u/s do 2D), colisão de 0,7 m; Ctrl deitado → agachado.
  - Subir degraus até 0,35 m andando (meio-fio, escada); 0,45 m só pulando; rampa íngreme continua barrada.
  - Não levanta (nem agacha a partir de deitado, nem pula) com obstáculo acima.
  - Velocidades, alturas, pulo e degrau como `@export` no Inspetor do `jogador.tscn` (grupos Velocidades, Corpo, Pulo e degraus).
  - Pular e Deitar na tela de controles (ESC).
  - Cena: meio-fio, escada de 5 degraus, degrau alto de 0,45 m e fresta de 0,9 m. `_teste_jogador`: 42 verificações.
- 💭 Velocidade de andar do 2D (1,58 m/s): avaliar em playtests futuros.

## M3D-04 — itens vindos do M3D-01
- ⬜ Rever a colisão do personagem deitado com o modelo definitivo: hoje é a cápsula mínima (0,7 m) no lugar do corpo, e as pernas do visual podem entrar em paredes.

## M3D-02.1 — Preparação gráfica ✅ aprovada pelo Victor após playtest (30/11/2026) — `c858ab5`
- ✅ Laboratório `mundo3d/lugares/benchmark/benchmark.tscn`: terreno de 100 × 100 m e 260 blocos de carga, determinístico; reaproveita jogador, câmera, controles e monitor. A cena do M3D-01 ficou intacta.
- ✅ `ponte/graficos.gd` + `data/graficos/perfis.json`: perfis Baixo/Médio/Alto e opções de sombras, escala, AA, distância, SSAO, brilho, neblina simples e V-Sync. Nada automático; avisos por renderizador. Tela F2 (`ui/telas/graficos/`). Ação "graficos" nos Controles.
- ✅ Benchmark padronizado (`data/graficos/benchmark.json`, coletor com média, mínimo e 1% low); pela tela ou pela linha de comando, nos três renderizadores. Resultados em `docs/DESEMPENHO.md`.
- ✅ Pasta de dados própria (`afterkin_3d`): o 3D usava a mesma pasta `user://` do 2D, e o `configuracoes.cfg` tinha o mesmo nome. O arquivo do 2D não foi alterado.
- ✅ `_teste_graficos`: 41 verificações. Regressão: 161 na Godot + 15 no Blender.
- ✅ Conflito de escopo decidido: vale o escopo oficial. Subetapas reorganizadas no `ROADMAP.md` (02.2 núcleo + lógica do relógio, 02.3 itens, 02.4 sobrevivência, 02.5 HUD/diário/save, 02.6 ciclo solar, 02.7 benchmark CC0 e integração). Arte definitiva fica no M3D-04/05.
- ✅ Forward+ mantido como renderizador principal experimental; perfis seguem configuráveis. Os números do benchmark são referência inicial, não o desempenho do jogo final.
- 💭 Revisar os valores dos perfis no benchmark final (02.7), com carga representativa.

## M3D-02 — próximas subetapas
- ⬜ 02.2 `PersonagemDados` e núcleo de gameplay + `core/mundo/relogio.gd` (lógica do `dia_noite`, vinda do M3D-01) e testes.
- ⬜ 02.3 Itens, inventário, loot e fabricar.
- ⬜ 02.4 Água, fogueira, cama, doenças e infecção (+ sangue).
- ⬜ 02.5 HUD, diário, Missões, menu ESC, modo dev (F1) e save/load.
- ⬜ 02.6 Ciclo e fases do sol (sol/lua e WorldEnvironment das 6 fases), vindo do M3D-01.
- 🔄 02.7 Benchmark Forward+/Mobile/Compatibility com texturas CC0 → `docs/DESEMPENHO.md`: metodologia e ferramenta prontas (02.1). Baixar as texturas pede o ok do Victor.

## Referências artísticas 3D (28/11/2026)
- ✅ Biblioteca (folhas 00 a 44 e folhas conjuntas) organizada em `docs/referencias/3d/` (12 categorias, 45 imagens) com `INDICE_REFERENCIAS.md`; imagens no Git LFS. Aprovada pelo Victor (`20535ac`).
- ✅ Duplicata exata dos sobreviventes removida com autorização; a Ref. 20 Rev. 01 fica como referência secundária; a Rev. 02 (principal) foi conferida visualmente.

## Pipeline Blender (29–30/11/2026)
- ✅ Blender 5.3.0 verificado (headless + bpy). `tools/blender/`:
  - `preparar_asset` com padrão **preservar** (partes, hierarquia, origens, vazios, esqueletos, pesos, shape keys, animações);
  - `--juntar` e `--reduzir` opcionais, nunca em malha com esqueleto;
  - teto de triângulos por categoria em `orcamento_tris.json`;
  - fonte nunca sobrescrita (hash conferido);
  - licença registrada automaticamente.
  - Testes: `teste_pipeline` (prop), `teste_preservacao` (15 verificações) e `_teste_pipeline_glb` na Godot (26). Doc: `docs/PIPELINE_BLENDER.md`. Aprovado pelo Victor (`f537e08`).

## M3D-04 — itens do pipeline de arte (personagens, rig, animação, texturas)
- ⬜ Rig humanoide padrão e retarget no `SkeletonProfileHumanoid`; o mesmo esqueleto para humano e vampiro (corpo-base independente).
- ⬜ Animações por rig (biblioteca em `assets/animacoes/<rig>/`): parado, andar, correr, agachar, deitar e pular, as posturas do M3D-01.
- ⬜ Roupas e equipamentos modulares no mesmo esqueleto (pesos transferidos), trocáveis em jogo.
- ⬜ Texturização PBR: bake alta → baixa, mapas `_albedo/_normal/_orm`, tamanhos de `ARQUITETURA.md` §4, atlas e trim sheets.
- ⬜ Troca automática dos materiais do GLB pelos `.tres` compartilhados (script de importação da Godot).
- ⬜ Trocar a cápsula pelo modelo do jogador: o visual atual olha para -Z, e os modelos chegam olhando para +Z (MODEL_FRONT). Girar o nó `Visual` 180°.
- ⬜ Revisar os tetos provisórios de `orcamento_tris.json` (construções, veículos, vegetação) com o teste de desempenho da fatia.

## M3D-05 — itens do pipeline de arte
- ⬜ Vegetação: kits em MultiMesh, LOD agressivo e impostores; texturas de terreno.

## M3D-07 — itens do pipeline de arte
- ⬜ Rigs próprios das espécies Bestiais (lobisomem, homem-rato) e animações de transformação (marcos 4 e 5).

## Decisões em aberto
Ver `docs/DECISOES_DESIGN.md` A6 (1, 2 parcial, 4, 5, 6).
