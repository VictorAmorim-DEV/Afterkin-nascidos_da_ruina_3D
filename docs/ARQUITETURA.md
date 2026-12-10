# Afterkin 3D — Arquitetura de pastas (referência)

Este é o mapa definitivo do projeto. **As pastas só são criadas quando a primeira coisa delas for feita.** Uma pasta que está aqui e não existe no disco ainda não foi necessária.

## 1. Princípios
1. **Três camadas:**
   - **regra** (`core/`): lógica pura, sem nós 3D;
   - **dado** (`data/`): JSON e recursos de configuração, nunca em código;
   - **visual** (`entidades/`, `mundo3d/`, `ui/`, `assets/`).
2. **Dependências numa direção só:** `core` ← `ponte` ← `entidades` / `mundo3d` / `ui` / `rede`. O `core/` não importa nada de fora dele. A UI não chama entidade, só escuta sinal e lê `core`/`ponte`.
3. **Pasta por assunto, não por tipo de arquivo.** A cena, o script e o recurso de uma coisa ficam juntos (`entidades/jogador/jogador.tscn` + `jogador.gd`). Achar = saber o nome do assunto.
4. **Por jogador desde o início** (regra do co-op). Nada de "o jogador": `Jogadores.todos()`. O estado mora em `core/` e é serializável. A entrada vira **intenção** num controlador, e um controlador de rede entra depois sem mexer no corpo.
5. **Asset = uma pasta.** Modelo, texturas e material próprio ficam juntos. O que é compartilhado vai para `assets/materiais/` e `assets/texturas/`.

## 2. Árvore de referência
```
res://
  CLAUDE.md  project.godot  .gitignore  .gitattributes
  core/                  REGRA: sem Node3D; classes estáticas ou RefCounted; recebe Vector2 (metros), ids e dicionários
    mundo/               relogio (fases do dia), territorio
    personagem/          PersonagemDados (vitais, fome, sede, fôlego, cansaço, peso, doença)
    sobrevivencia/       infeccao, sangue, itens, inventario, origens, agua, respawn
    social/              comunidades, conversas, reputacao, escambo, simulacao, consequencias,
                         vida_comunidade, portaria, vigilancia, rumores, errantes, medicina
    historia/            missao_principal, noite_do_ataque, diario, diario_partida, descobertas
    save/                save_jogo (registro de todos os sistemas: zerar / dados_para_salvar / restaurar)
  ponte/                 ADAPTADORES core ↔ 3D (classes estáticas com class_name, sem autoload): Plano, Jogadores, Controles, preferências (EscalaInterface, PreferenciasJogo, Graficos, Exibicao, AudioJogo); Sinais depois
  entidades/             CORPOS 3D: cada um com <nome>.tscn + <nome>.gd + controlador
    comum/               componentes reaproveitáveis (posturas, sentidos, vida, interação)
    jogador/
    npc/
    inimigos/<especie>/  vampiro, zumbi, rato, mae_da_colonia, morcego
    errante/
    veiculo/
  mundo3d/               REPRESENTAÇÃO DO MUNDO
    camera/              rig isométrico
    ambiente/            sol/lua, WorldEnvironment por fase, clima, biomas
    lugares/<id>/        uma região por pasta: <id>.tscn + navegação + oclusores (unidade do streaming)
    kit/                 cenas modulares montadas (parede, janela, cerca, telhado) que usam assets/
    vegetacao/           espalhamento por MultiMesh e LOD
    streaming/           carga e descarga de lugares
  ui/
    comum/  temas/  hud/  telas/<tela>/
  rede/                  só no M3D de rede; separada da loja (enet/, eos/, steam/)
  data/                  JSON: comunidades/, dialogos/, rumores.json; depois itens/, lugares/, graficos/
  assets/                SÓ ARTE PRONTA PARA A GODOT (.glb, texturas finais, .tres, .gdshader, áudio; sem lógica)
    LICENCAS.md          fonte, autor e licença de tudo que entra
    modelos/<categoria>/<asset>/   <asset>.glb + texturas próprias + material .tres próprio
                         categorias: personagens, criaturas, construcoes, props, veiculos, vegetacao
    materiais/           materiais compartilhados (.tres) e shaders/ (.gdshader)
    texturas/<conjunto>/ conjuntos PBR compartilhados: terreno, trim sheets, atlas, ruídos
    animacoes/<rig>/     AnimationLibrary por esqueleto (humano/, vampiro/...), reaproveitada entre modelos
    audio/               musica/, efeitos/, ambiente/
    ui/                  icones/, fontes/
  tests/                 _teste_<sistema>.gd (regressão; não se apagam), util/, benchmark/
  tools/                 scripts de importação, geração e conversão (blender/: pipeline de assets, ver PIPELINE_BLENDER.md)
  art_source/            ARQUIVOS-FONTE DE ARTE (.blend, .spp, .psd, texturas em alta), com .gdignore e no Git LFS
    <categoria>/<asset>/ espelha assets/modelos/; exporta para lá
  docs/                  documentos + PENDENCIAS.md + DESEMPENHO.md + referencias/
  .claude/skills/        skills do projeto
```
- **Fora do Git e do Godot:** `PACOTE_TRANSICAO_3D/` (backup da transição, com `.gdignore`) e `.godot/`.
- **No Git, fora do Godot:** `docs/` (tem `.gdignore`, então as imagens de referência não viram textura do jogo).
- **No Git (LFS), fora do Godot:** `art_source/` (tem `.gdignore`). Os arquivos-fonte de arte (`.blend`, `.spp`, `.psd`, texturas em alta) ficam lá, nunca em `assets/`. Em `assets/` entra só o exportado e pronto para a Godot.

## 3. Onde fica (busca rápida)
| Procuro | Vá em |
|---|---|
| Uma regra, valor ou cálculo do jogo | `core/<área>/<sistema>.gd` |
| Conversão de posição, lista de jogadores, sinais globais, teclas | `ponte/` |
| Como algo se move, anima ou colide | `entidades/<nome>/` |
| Um lugar do mapa | `mundo3d/lugares/<id>/` |
| Luz, céu e fases visuais | `mundo3d/ambiente/` |
| Texto, NPC, diálogo, rumor, item | `data/` |
| Modelo, textura ou material | `assets/modelos/<categoria>/<asset>/` ou, se compartilhado, `assets/materiais/` e `assets/texturas/` |
| Medição de fps | `tests/benchmark/` → `docs/DESEMPENHO.md` |
| Origem no 2D | cabeçalho do script (`# Portado de: ...`) e `docs/INDICE_CODIGO_2D.md` |

## 4. Convenções
- **Nomes** em português, `snake_case` em pastas e arquivos, sem acento e sem espaço. A `class_name` em `PascalCase` tem o mesmo nome do arquivo (`relogio.gd` → `Relogio`).
- **Script portado do 2D:** primeira linha `# Portado de: scripts/<caminho>.gd (2D v2d-final)`.
- **Texturas PBR:** `<asset>_albedo`, `<asset>_normal`, `<asset>_orm` (oclusão, rugosidade e metal no mesmo mapa).
  - Tamanho: 1K padrão, 512 para miúdos, 2K só para os principais.
  - Sempre com compressão VRAM e mipmaps.
- **Materiais:** um `.tres` por material, reutilizado. Material dentro do `.glb` é substituído pelo `.tres` na importação, nunca duplicado por instância.
- **Colisão:** forma simples (caixa, cápsula, convexa), nunca a malha visual. No `.glb`, usar malhas com sufixo `-colonly`.
- **LOD:** malhas com LOD automático na importação. Os objetos grandes usam visibility range (HLOD).
- **Animação:** rig humanoide padrão, retarget no `SkeletonProfileHumanoid` e uma biblioteca por rig em `assets/animacoes/`.
- **Teste:** `tests/_teste_<sistema>.gd` para cada sistema de `core/` e `ponte/`.

## 5. Multiplayer (o que a estrutura já garante)
> Vale para o co-op da campanha (anfitrião) e servirá de base ao MMORPG (servidor), decidido em 06/12/2026 (`DECISOES_DESIGN.md` A9). Nada de rede ou MMORPG se cria antes do marco dele.
- O estado do mundo e de cada personagem vive em `core/`, em forma de dicionário serializável. É o que o host sincroniza.
- O corpo (`entidades/`) aplica intenções: o controlador local lê `Controles` e um controlador de rede vem depois. O corpo não sabe de onde a intenção veio.
- `rede/` depende de `core`/`ponte`, e nunca o contrário.

## 6. Mundo por regiões
Cada lugar é uma cena independente em `mundo3d/lugares/<id>/`, com navegação e oclusores próprios. A lista de lugares e as posições vão para `data/lugares/` quando o mapa for aprovado (A6.4). Longe do jogador, a simulação continua abstrata em `core/`.
