# Afterkin 3D — Pendências

⬜ falta · 🔄 em andamento · ✅ feito (hash) · 💭 ideia em avaliação (só com o ok do Victor)

## M3D-00 — Preparação
- ✅ Godot 4.7.2 verificado; projeto Forward+ criado.
- ✅ Pacote distribuído (`CLAUDE.md`, `docs/`, `data/`, `.claude/skills/`); `PACOTE_TRANSICAO_3D/` mantido como backup fora do Git.
- ✅ 4 imagens de referência em `docs/referencias/`.
- ✅ Tag local `v2d-final` no commit `99125e4` do 2D (sem push).
- ✅ Arquitetura de pastas em `docs/ARQUITETURA.md`.
- ✅ Marcos renomeados para M3D-xx; meta de fps atualizada (40 estáveis, buscando 50–60).
- ✅ Repositório GitHub `Afterkin-nascidos_da_ruina_3D` ligado como `origin` (sem vínculo com o 2D); `.gitignore` revisado; Git LFS configurado.
- ⬜ Renomear a pasta para `Afterkin_nascidos_da_ruina_3D`.

## M3D-01 — Esqueleto 3D
- ⬜ `ponte/`: `Plano` e `Jogadores` + testes.
- ⬜ `core/mundo/relogio.gd` (lógica do `dia_noite`) + teste.
- ⬜ `mundo3d/ambiente/`: sol, lua e WorldEnvironment das 6 fases.
- ⬜ `mundo3d/camera/`: rig isométrico, zoom e rotação 45°/90° (opção em teste).
- ⬜ `entidades/jogador/`: cápsula, movimento relativo à câmera e posturas.
- ⬜ `Controles` copiado do 2D, com as ações de câmera.
- ⬜ Cena em blocos cinza (`mundo3d/lugares/teste_cinza/`).
- ⬜ Benchmark Forward+/Mobile/Compatibility com texturas CC0 do Poly Haven → `docs/DESEMPENHO.md`.

## Decisões em aberto
Ver `docs/DECISOES_DESIGN.md` A6 (1, 2 parcial, 4, 5, 6). Pasta dos arquivos-fonte de arte (`.blend`, `.spp`): decidir antes do primeiro pacote de modelos (o LFS já está pronto).
