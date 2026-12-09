# Afterkin: Nascidos da Ruína (versão 3D)

RPG de sobrevivência, 3D isométrico realista, em Godot 4.7. Dois modos (06/12/2026): **Modo História** (campanha solo ou cooperativa, 1 a 10 jogadores, hospedada pelo anfitrião) e **Multiplayer — MMORPG** (futuro, sem marco). Objetivo central: **apenas uma raça sobreviverá** (`docs/DECISOES_DESIGN.md` A9). Pitch: *"Um RPG de
sobrevivência em que o mundo lembra do que você fez, e quer te transformar no monstro que você jurou combater."*

Este projeto recomeça em 3D o que o Afterkin 2D já provou. O 2D fica intacto e serve de referência, sem nunca ser alterado:
`C:\Projetos-jogos\Afterkin-nascidos_da_ruina\Afterkin_Nascidos_da_Ruina_Godot4` (GitHub VictorAmorim-DEV/Afterkin-nascidos_da_ruina, último commit `99125e4`).

## Regras do Victor (valem sempre)
- Português do Brasil em comentários, commits, documentos e texto do jogo.
- GDScript com TABS. Tipos explícitos em valores sem tipo conhecido (`var x: float = dic["k"]`); nada de `:=` com Dictionary/Variant.
- Commits `feat: ...`, `fix: ...`, `docs: ...`, em português. Commitar `.uid` e `.import` junto do script ou asset. `.godot/` fora do Git.
- **Git:** remoto `origin` = https://github.com/VictorAmorim-DEV/Afterkin-nascidos_da_ruina_3D (branch `main`). O Claude está autorizado a fazer commit e push ao concluir cada marco **aprovado pelo Victor e testado** (headless sem erros). Fora disso, push só quando ele pedir. **Nunca** `push --force` nem reescrever histórico publicado. **Nunca** commitar, dar push ou mudar remotos no repositório 2D.
- Git LFS ativo para modelos, HDR, áudio e texturas de `assets/` e `art_source/` (regras no `.gitattributes`). Fontes de arte (`.blend`, `.spp`...) ficam em `art_source/`; `assets/` só tem o que vai pronto para a Godot. Formato novo de arquivo pesado: adicionar a regra LFS **antes** do primeiro commit dele.
- Rodar headless e ler os erros ANTES de commitar. Classes novas com `class_name` pedem `godot --headless --import` antes dos testes.
- `docs/PENDENCIAS.md` é a lista viva: ⬜ falta · 🔄 em andamento · ✅ feito (com o hash) · 💭 ideia em avaliação (não começar sem ele confirmar).
- Ideia nova, "e se...", lista de coisas do playtest: passar pelo filtro da skill `afterkin-ideia` antes de programar.
- **Os gráficos nunca mudam sozinhos.** Nada de qualidade automática; efeitos pesados ficam atrás de uma opção do menu.
- **Regra do co-op:** nada no mundo depende de um único jogador. O que é pessoal fica no personagem; o que é do mundo pode ser feito por qualquer um.
- Dados (comunidades, NPCs, diálogos, rumores, itens) ficam em arquivos, nunca em código. Uma comunidade nova = só escrever dados.
- Itens que o Victor disser que "ficam para depois" saem da tarefa atual.
- Nunca mandar e-mail ou dados pessoais do Victor para serviços externos.

## Hardware de referência (orçamento de desempenho)
Acer Nitro 5, Ryzen 7 4800 (2,9 GHz), **GTX 1650 4 GB**, 16 GB de RAM. Meta: 1080p, 40 fps estáveis no preset Médio, buscando 50–60. Orçamento em `PADRAO_TECNICO.md`.

## Godot
- Executável: `C:\Users\victo\OneDrive\Área de Trabalho\Godot\Godot_v4.7.2-stable_win64_console.exe`
- Sem janela: `<exe> --headless --path . --quit-after 300`. Testes: `<exe> --headless --path . --script tests/<teste>.gd`.

## Blender (pipeline de assets)
- Executável: `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe` (5.3.0). Sem janela: `<blender> -b --factory-startup -P tools/blender/<script>.py -- <args>`.
- Fonte em `art_source/`, saída GLB em `assets/modelos/`, scripts em `tools/blender/`. Detalhes em `docs/PIPELINE_BLENDER.md`.

## Marcos
Os marcos oficiais são **M3D-00 a M3D-07** (`docs/ROADMAP.md`), um por vez, cada um aprovado pelo Victor antes do próximo. **Subetapas internas** (M3D-02.1, M3D-02.2...) só organizam a implementação e os testes dentro de um marco: não mudam o escopo nem a numeração oficial.

## Qual documento ler (só o necessário para a tarefa)
| Tarefa | Ler |
|---|---|
| Entender o jogo, a história, as raças, os personagens | `docs/VISAO_DO_JOGO.md` |
| Saber o que já existe no 2D e em que estado | `docs/SISTEMAS_EXISTENTES.md` |
| Valor, regra ou decisão de design específica | `docs/DECISOES_DESIGN.md` (procure a seção com grep; o original do 2D vem anexado, sem cortes) |
| Direção de arte e áudio (regras oficiais) | `docs/BIBLIA_DE_ARTE.md` (só o capítulo da tarefa) |
| Criar, auditar arte/3D/UI/áudio (skills) | `docs/SKILLS_ARTE.md` → a skill `afterkin-*` da tarefa |
| Como um processo funciona de ponta a ponta (desenvolvimento, assets, personagens, animação, mundo, audiovisual, QA, build) | `docs/PIPELINES.md` (índice; aponta para o documento dono) |
| Visual, modelos, materiais, luz, câmera (registros técnicos) | `docs/DIRECAO_ARTISTICA.md` |
| Imagem de referência de arte (modelo, cenário, UI, VFX) | `docs/referencias/3d/INDICE_REFERENCIAS.md` → abrir só as imagens da tarefa |
| O que fazer agora e depois | `docs/ROADMAP.md` + `docs/PENDENCIAS.md` |
| Editor do mundo (AWE, EditorPlugin) | `docs/ROADMAP_AWE.md` |
| Onde fica cada coisa, pastas, convenções de nomes e assets | `docs/ARQUITETURA.md` |
| Preparar/importar um modelo 3D (Blender → GLB → Godot) | `docs/PIPELINE_BLENDER.md` |
| Unidades, desempenho, rede, testes | `docs/PADRAO_TECNICO.md` |
| Portar um sistema do 2D | `docs/INDICE_CODIGO_2D.md` → depois abra só o script indicado no 2D |

## Referências artísticas (`docs/referencias/3d/`)
- Consulte o `INDICE_REFERENCIAS.md` antes de abrir imagens; abra só as da tarefa atual e nunca carregue a biblioteca inteira.
- São referência de arte, não de gameplay: mecânicas, atributos, receitas, espécies, bosses e valores das imagens não se implementam sem decisão oficial. Em conflito, valem os documentos do Afterkin.
- Interface: a referência principal é a Ref. 20 Rev. 02 (`11_interface/ref20_interface_hud_rev02_PRINCIPAL.png`).
- Personagens: corpo-base independente, roupas modulares, equipamentos trocáveis, esqueletos compatíveis. Realismo com mid-poly, PBR e luz equilibrada, dentro do orçamento da GTX 1650.
- Imagens novas: entram na pasta da categoria, com uma linha no índice. Duplicatas e versões antigas só saem com a autorização do Victor.

## Como consultar o 2D sem gastar tokens
- Nunca releia o projeto 2D inteiro. Use o índice, depois `grep -n` e `sed -n 'A,Bp'` em trechos.
- Para portar: copie o arquivo inteiro do 2D, rode o headless e deixe o compilador apontar o que quebrou.
- As trocas repetidas (ex.: `IsoMath.tela_para_mundo(no.global_position)` → `Plano.de(no)`) se fazem com script, não à mão.
- O 2D tem a tag local `v2d-final` no commit `99125e4`.
- Os dados do 2D já estão em `data/`. O pacote original da transição fica em `PACOTE_TRANSICAO_3D/` como backup, fora do Git e do Godot.
