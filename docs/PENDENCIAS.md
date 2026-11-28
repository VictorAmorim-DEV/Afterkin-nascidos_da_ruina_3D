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

## M3D-01 — Esqueleto 3D  🔄 implementado, aguardando o playtest do Victor
- ✅ `ponte/`: `Plano` (metros, XZ, conversão do 2D), `Jogadores` (lista por jogador) e `Controles` (copiado do 2D, teclas originais + câmera e monitor). Testes `_teste_ponte`, `_teste_controles`.
- ✅ `entidades/jogador/`: cápsula `CharacterBody3D`; andar 1,58, correr 2,59 e agachado 0,85 m/s (valores do 2D); aceleração/frenagem; gravidade; agachar alterna e não levanta embaixo de teto. O corpo só recebe intenções; o `ControladorLocal` lê teclas e câmera. Teste `_teste_jogador`.
- ✅ `mundo3d/camera/`: rig em perspectiva, 55°, FOV 32°, giro inicial 45°, zoom 10–40 m na rodinha, segue suave (interpolação de física), giro em passos de 90° (opção `giro_ativo`, passo ajustável para 45°). Teste `_teste_camera`.
- ✅ `mundo3d/ambiente/`: sol com sombra (2 cascatas, 60 m) e céu procedural; SSAO, SSR, SDFGI, glow e neblina desligados.
- ✅ Cena `mundo3d/lugares/teste_cinza/` (100 × 100 m, gerada por `tools/gerar_teste_cinza.gd`): muros, caixas, pilares, túnel baixo (1,3 m), rampas de 20° e 55°, plataforma.
- ✅ Monitor de desempenho (F3): FPS, tempo de frame (média e pior), objetos, draw calls, primitivas, RAM, VRAM e posição do jogador.
- ✅ Tela provisória de controles (ESC) para remapear e restaurar; pausa o jogo.
- ⬜ Playtest do Victor e medição de fps no PC dele (cena vazia não prova o desempenho do jogo).
- ⬜ `core/mundo/relogio.gd` (lógica do `dia_noite`) e sol/WorldEnvironment das 6 fases — previsto no roadmap, fora do pedido de 28/11; confirmar se entra neste marco.
- ⬜ Posturas deitar (Z) e pular (Espaço) — previstas no roadmap, fora do pedido; as teclas já estão reservadas.
- ⬜ Benchmark Forward+/Mobile/Compatibility com texturas CC0 → `docs/DESEMPENHO.md` — fora do pedido; precisa de uma cena representativa.
- 💭 Degraus: o `CharacterBody3D` sobe rampa, mas não degrau (meio-fio, escada). Resolver quando houver construções (M3D-03).
- 💭 Velocidade de andar do 2D (1,58 m/s) pode parecer lenta com a câmera 3D; avaliar no playtest.
- 💭 Teclas de girar a câmera: `,` e `.` (Q e E já são do 2D). Confirmar no playtest.

## Decisões em aberto
Ver `docs/DECISOES_DESIGN.md` A6 (1, 2 parcial, 4, 5, 6).
