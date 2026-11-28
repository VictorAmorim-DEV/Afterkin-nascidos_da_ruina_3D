# Afterkin — Índice do código 2D (referência para portar)

Raiz do 2D: `C:\Projetos-jogos\Afterkin-nascidos_da_ruina\Afterkin_Nascidos_da_Ruina_Godot4`, commit `99125e4`. São 98 scripts e ~24,7 mil linhas.
**Não abra o 2D inteiro.** Ache aqui o script, copie-o e consulte trechos com `grep -n` / `sed -n`.

## Como portar
- **A — copiar quase igual** (25 scripts): regras e telas sem visual de mundo. Só nomes de pasta, tipos e o adaptador `Plano`.
- **B — copiar e adaptar a posição** (26): a regra fica; troque `IsoMath`, `Vector2` em u e `* IsoMath.METRO` por `Plano` e metros.
- **C — reescrever o corpo e o visual, aproveitar as regras e as constantes** (28): a parte de decisão e os números valem; o nó 3D é novo.
- **D — não portar** (19): é do motor 2D (projeção, desenho por polígonos, texturas procedurais). Serve só de referência de conteúdo.

O idiom mais comum de acoplamento ao 2D é `IsoMath.tela_para_mundo(no.global_position)`, que vira `Plano.de(no)`. Troque com script.
Os 13 sistemas com quase nenhuma referência a 2D: consequencias, controles, conversas, dev, escambo, inventario, itens, medicina, origens, relevo, simulacao, vento, dia_noite (a lógica).

## Ordem sugerida de porte
1. itens, inventario, origens, controles, dev.
2. infeccao, sangue, agua, respawn.
3. comunidades, conversas, reputacao, escambo, simulacao, consequencias, medicina, rumores, vida_comunidade, portaria, vigilancia.
4. diario, missao_principal, noite_do_ataque, descobertas, save_jogo, diario_partida.
5. As telas de `ui/`.
6. errantes.
7. Os corpos (`player`, `npc`, `inimigo`, `errante`).

## Dados e recursos reaproveitáveis diretamente
Os dados vêm copiados em `dados_reaproveitaveis/`:

| Arquivo | Conteúdo | Uso no 3D |
|---|---|---|
| `data/comunidades/vila_dos_pescadores.json`, `santuario_do_sol.json` | Comunidade (nome, local, forte, portão, relações, simulação, figurantes, mural, conversas ouvidas) e os NPCs (id, arma, nome, título, gênero, idade, quem, fala, quer, segredo, com_jogador, papel, habilidades, casa, rotina, loja) | **Direto.** `local` e `casa` passam a apontar marcadores da cena 3D |
| `data/dialogos/*.json` | Uma árvore por NPC: `inicio` (lista `{se, no}`) e `nos` (`fala`, `opcoes` com `texto`/`vai`/`se`/`efeitos`, `variantes`, `volta`) | **Direto** (o motor é `Conversas`) |
| `data/rumores.json` | 18 rumores: título, rótulo, texto, `regiao` (tipo, ref, raio_m, desvio_m), canal, `descoberta` | **Direto**; recalibrar `raio_m`/`desvio_m` no mapa menor |
| `data/resumo_partida.html` | Modelo do resumo visual do diário de playtest | Direto; troca a imagem do mapa |
| Textos no código | Falas da missão (`missao_principal.gd`: FALA_TONE, TONE_ORIGEM, FALA_IRACEMA, FALA_HEITOR), história do Heitor (`medicina.gd` HISTORIA), cutscene (`cutscene_inicio.gd` LINHAS), espécies e marcos do diário (`diario.gd`), avisos da infecção (`infeccao.gd`), tabelas de itens e receitas (`itens.gd`) | Copiar com o script |

**Recursos do 2D:**
- **Ícones dos itens** (`assets/ui/icons/icon_*.png`): servem de provisório na UI.
- **Fonte e tema da UI** (`assets/ui`, `assets/fonts`): conferir antes de usar.
- **Sprites, tilesets e folhas HD** (`assets/sprites*`, `assets/tilesets`, `assets/new_assets`): **não** servem como asset 3D; só como referência de clima e paleta.
- **Mapa-múndi** (`assets/new_assets/mapa_mundi_hd.png`): é a referência geográfica da ilha. O mapa novo é menor.
- **`data/mapa_dados.res`:** não reaproveitar (é o raster do mapa grande).

**Ferramentas e skills:**
- `tools/` do 2D: geradores de ícones (`gerar_icones_*.gd`) podem ser úteis; o resto é do pipeline 2D.
- Skills do projeto: `skills/afterkin-ideia` e `skills/afterkin-playtest`, copiadas neste pacote. O playtest lê `diarios/partida_*/eventos.json`, então manter o formato do `DiarioPartida`.

## Scripts

### scripts/systems/

| Script | class_name | Linhas | Função | Depende de | Reaproveitamento |
|---|---|---|---|---|---|
| `systems/agua.gd` | Agua | 130 | Água para beber e encher garrafas (docs/DECISOES_DESIGN.md Q29). | IsoMath, MapaMundi, Quadras | **B** Regras de beber/encher valem; "onde há água" passa a ser Area3D no grupo "agua". |
| `systems/comunidades.gd` | Comunidades | 185 | Comunidades humanas do marco 2 (docs/DECISOES_DESIGN.md, Q35–Q56). | GerenteComunidades, MundoGen | **B** Carrega data/comunidades/*.json. Trocar a localização via MundoGen por marcadores da cena. |
| `systems/consequencias.gd` | Consequencias | 860 | Consequências pessoais do que o jogador faz com os moradores (retorno do teste de 21/11/2026, etapa 11b; docs/DECISOES_DESIGN.md "Etapa 11b"). | Comunidades, Conversas, Errantes, Escambo, IsoMath, Itens, Medicina, Reputacao … | **A** Cobrança, luto, sucessão, aprendiz, investigação, vingança. Quase sem 2D. |
| `systems/controles.gd` | Controles | 187 | Controles remapeáveis e configurações salvas (V13: defaultBindings, bindingLabels, setBinding, resetBindings e o localStorage — aqui um ConfigFile em  | deps: | **A** Ações remapeáveis + ConfigFile; acrescentar as da câmera. |
| `systems/conversas.gd` | Conversas | 213 | Diálogo em árvore com os NPCs das comunidades (marco 2, etapa 5; docs/DECISOES_DESIGN.md Q37). | Comunidades, Consequencias, DialogoUI, Errante, Itens, Medicina, MissaoPrincipal, NoiteDoAtaque … | **A** Motor da árvore de diálogo (condições/efeitos). Reaproveitar inteiro. |
| `systems/descobertas.gd` | Descobertas | 134 | O que o jogador já conhece do mundo (docs/DECISOES_DESIGN.md, ajustes do playtest, item 3): - a névoa do mapa: uma máscara de células de 8 px do mapa- | Edificio, IsoMath, MinimapaBase, MundoGen, Quadras | **B** Lugares descobertos e névoa do mapa; a máscara sai do minimapa novo. |
| `systems/dev.gd` | Dev | 36 | Chaves do modo desenvolvedor (PainelDev, F1). | PainelDev | **A** Chaves do modo dev. |
| `systems/dia_noite.gd` | — | 133 | Relógio e ciclo de dia e noite. | Infeccao, Mundo, SombraSol | **C** Relógio, fases, temperatura, multiplicadores de visão/ruído: copiar. A cor do CanvasModulate vira sol (DirectionalLight3D) + WorldEnvironment. |
| `systems/diario.gd` | Diario | 305 | Diário do jogador (tecla J; marco 3, etapa 3.6; docs/DECISOES_DESIGN.md, "Diário do jogador"). | Comunidades, Conversas, Descobertas, DiarioPartida, DiarioUI, Infeccao, Inicio, IsoMath … | **A** Diário do jogador (J): por jogador, sem visual. |
| `systems/diario_partida.gd` | DiarioPartida | 278 | Diário da partida para os testadores (marco 2, etapa 13; docs/DECISOES_DESIGN.md Q54, respostas de 21/11/2026). | Comunidades, Consequencias, GerenteComunidades, IsoMath, Medicina, MinimapaBase, Origens, Reputacao … | **B** Registro de playtest + exportação HTML; o mapa do resumo usa a imagem do mapa novo. |
| `systems/errantes.gd` | Errantes | 682 | Ecossistema vivo de sobreviventes errantes (marco 2, etapa 10b; pedido de 20/11/2026). | Comunidades, Consequencias, Errante, GerenteErrantes, IsoMath, MapaMundi, MundoGen, Reputacao … | **B** Ecossistema abstrato vale; distâncias em metros e geografia do mapa novo. |
| `systems/escambo.gd` | Escambo | 180 | Escambo sem moeda (marco 2, etapa 7; docs/DECISOES_DESIGN.md Q22, Q30, Q41 e Q52). | DiarioPartida, Inventario, Itens, Npc, Reputacao, Simulacao | **A** Valores, saturação, demanda, reputação. |
| `systems/infeccao.gd` | Infeccao | 208 | Infecção vampírica do marco 3 (docs/DECISOES_DESIGN.md, "Marco 3 — o dilema da infecção"). | Diario, DiarioPartida, IsoMath, Medicina | **A** Regras da infecção vampírica (4 estágios). Centro do marco 3. |
| `systems/inicio.gd` | Inicio | 106 | Onde o personagem estava quando tudo começou (docs/DECISOES_DESIGN.md, ajustes do playtest 1 e 2). | Edificio, IsoMath, Mundo, MundoGen, Quadras | **B** Lugares de início/respawn padrão; hoje todos começam na enfermaria. |
| `systems/inventario.gd` | Inventario | 290 | Mochila do jogador (V13: inventory, addToSlots, canAdd, removeItem, moveSlot, craft). | Itens, Respawn, Rumores | **A** 20 slots, peso, acessórios, fabricar. |
| `systems/iso_camera.gd` | — | 48 | Câmera que segue o jogador com suavização e zoom na rodinha do mouse. | deps: | **D** Substituída por um rig de Camera3D. |
| `systems/iso_math.gd` | IsoMath | 17 | Projeção isométrica 2:1 do protótipo V13: tela.x = (x - y) * 0.5      tela.y = (x + y) * 0.25 "Mundo" = coordenadas lógicas do mapa (1 tile = 64 u). | Mundo | **D** Substituída pelo adaptador Plano (posição no plano do chão, em metros). |
| `systems/itens.gd` | Itens | 180 | Tabelas de itens, receitas e loot — portadas da V13 (ITEMS, RECIPES, CONTEM, SAQUE). | EstruturaNo, Fogueira, Inventario, MaeColonia, Medicina, Origens, Sangue | **A** Tabela de itens, receitas e loot. Só revisar o caminho dos ícones. |
| `systems/mae_colonia.gd` | MaeColonia | 57 | Mãe da Colônia (marco 3): mini boss de cada ninho de morcegos, um vampiro antigo e inchado. | DiarioPartida, IsoMath, ItemNoChao | **B** Mini boss do ninho: regras valem, posição/spawn adaptar. |
| `systems/medicina.gd` | Medicina | 510 | Especialização Medicina (marco 2, etapa 11; docs/DECISOES_DESIGN.md Q19, Q38, Q44, Q48 e Q52). | Comunidades, Consequencias, Conversas, DialogoUI, Diario, DiarioPartida, Infeccao, ItemNoChao … | **A** Especialização Medicina, cadeia do mestre, habilidades. |
| `systems/minimapa_base.gd` | MinimapaBase | 233 | Mapa-base do minimapa (V13: construirMinimapa, l.1763): 1 px a cada 2 tiles (128 u). | MapaMundi, MundoGen, Quadras | **C** Reescrever: o minimapa 3D sai de uma câmera ortográfica de cima ou de uma imagem pintada do mapa. |
| `systems/missao_principal.gd` | MissaoPrincipal | 250 | Missão principal do ato 1 (marco 3, etapa 3.7; docs/DECISOES_DESIGN.md, "O começo" e "Ato 1"). | Comunidades, Conversas, Descobertas, DialogoUI, Diario, DiarioPartida, DiarioUI, Edificio … | **B** Passos do ato 1; enfermaria/ninho por marcadores da cena. |
| `systems/noite_do_ataque.gd` | NoiteDoAtaque | 284 | "A noite do ataque" (marco 3, etapa 3.7c; docs/DECISOES_DESIGN.md, ato 1): evento do mundo no fim do ato 1. | Comunidades, GerenteComunidades, Inimigo, IsoMath, MissaoPrincipal, Npc, Reputacao, Simulacao | **B** Evento do fim do ato 1; portões e spawn por marcadores. |
| `systems/origens.gd` | Origens | 49 | Origens: o que o personagem era antes da queda (docs/DECISOES_DESIGN.md Q5, Q18, Q28). | deps: | **A** Origens e kits. |
| `systems/portaria.gd` | Portaria | 268 | Portão de comunidade como posto de controle (marco 3.5, docs/DECISOES_DESIGN.md Q60–Q71). | Comunidades, Consequencias, DialogoUI, GerenteComunidades, Infeccao, IsoMath, ItemNoChao, Itens … | **B** Controle no portão pela reputação; distâncias em metros. |
| `systems/relevo.gd` | Relevo | 60 | Relevo (normal maps) para a luz 2D: a lanterna e os faróis passam a marcar volumes nos prédios, pedras, veículos, caixotes, barris e barricadas. | TexturasParede | **D** Normal maps gerados para luz 2D; no 3D o PBR já tem normal map. |
| `systems/reputacao.gd` | Reputacao | 282 | Reputação por testemunha e boato (marco 2, etapa 6; docs/DECISOES_DESIGN.md Q40 e Q44). | Comunidades, Consequencias, Conversas, DiarioPartida, GerenteComunidades, IsoMath, Medicina, Npc … | **B** Testemunha e boato; o "quem viu" passa a usar raycast 3D (linha de visão). |
| `systems/respawn.gd` | Respawn | 255 | Camas, mochila deixada no corpo e renascimento (docs/DECISOES_DESIGN.md, Q51, Q55 e Q56). | CamaNo, Comunidades, Descobertas, DiarioPartida, Inicio, IsoMath, MochilaNoChao, MundoGen … | **B** Camas, mochila no corpo, renascer. |
| `systems/rumores.gd` | Rumores | 250 | Rumores (marco 2, etapa 9; docs/DECISOES_DESIGN.md Q23 e Q47). | Comunidades, Conversas, Descobertas, DiarioPartida, IsoMath, MundoGen, Simulacao | **B** Rumores com região (centro/raio) em metros; regiões apontam marcadores do mapa novo. |
| `systems/sangue.gd` | Sangue | 292 | Beber sangue (marco 3, docs/DECISOES_DESIGN.md): o jeito de ceder à infecção. | Controles, DiarioPartida, Errante, Infeccao, Inimigo, IsoMath, Npc, Reputacao | **B** Beber sangue, rapto, arrastar; alcances em metros. |
| `systems/save_jogo.gd` | SaveJogo | 164 | Salvar e carregar a partida (RECURSO NOVO: a V13 não tem save). | Consequencias, Conversas, Descobertas, DiarioPartida, Errantes, Escambo, IsoMath, MaeColonia … | **B** Estrutura do save (mundo × personagem); posições em Vector3. |
| `systems/simulacao.gd` | Simulacao | 556 | Ecossistema das comunidades (marco 2, etapa 8; docs/DECISOES_DESIGN.md Q39, Q43 e Q44). | Comunidades, Consequencias, Conversas, Errantes, GerenteComunidades, Itens, Medicina, Npc … | **A** Simulação abstrata das comunidades. |
| `systems/sombra_sol.gd` | SombraSol | 144 | Sombras do sol (V13: sol, sombraSol, sombraChar, silhueta — l.1520-1530): a silhueta de cada objeto e personagem achatada no chão (f) e inclinada para | deps: | **D** Sombras falsas de 2D; o 3D tem sombra real. |
| `systems/territorio.gd` | Territorio | 131 | Totem de território e abrigo (V13: placeTotem, removeTotem, build, player.totem/shelter). | AbrigoNo, Inventario, IsoMath, Itens, Origens, SaveJogo, TotemNo | **B** Totem e abrigo (legado V13; rever no marco 6). |
| `systems/vento.gd` | Vento | 61 | Vento nas plantas: um shader 2D que entorta a copa (o topo da imagem) e deixa a base parada. | IsoProp | **C** Ideia vale (fase pela posição); reescrever como shader de vértice 3D. |
| `systems/vida_comunidade.gd` | VidaComunidade | 520 | Vida na comunidade (marco 2, etapa 12; docs/DECISOES_DESIGN.md Q49 e Q52, respostas de 21/11/2026). | CamaHospede, Comunidades, Consequencias, DialogoUI, DiarioPartida, GerenteComunidades, IsoMath, Itens … | **B** Dormir, estrutura, trabalhos, recados, portão com reputação baixa. |
| `systems/vigilancia.gd` | Vigilancia | 232 | A comunidade e a infecção (marco 3.5c, docs/DECISOES_DESIGN.md Q60–Q66). | Comunidades, Conversas, DialogoUI, DiarioPartida, Infeccao, IsoMath, Npc, Portaria … | **A** Vistoria, quarentena, quem nota, acoberta e denuncia. |

### scripts/ui/

| Script | class_name | Linhas | Função | Depende de | Reaproveitamento |
|---|---|---|---|---|---|
| `ui/cutscene_inicio.gd` | CutsceneInicio | 247 | Cutscene provisória do começo (marco 3, etapa 3.7a; docs/DECISOES_DESIGN.md, "O começo" e Q51–Q52). | Sangue | **A** Cutscene provisória com sons gerados. |
| `ui/dialogo_ui.gd` | DialogoUI | 239 | Janela de conversa com um NPC (Conversas): nome, a fala e as respostas possíveis (clique ou teclas 1–9). | Comunidades, Consequencias, Conversas, Escambo, IsoMath, Medicina, MissaoPrincipal, NoiteDoAtaque … | **A** Janela de conversa; posição do NPC vem do adaptador. |
| `ui/diario_ui.gd` | DiarioUI | 221 | Diário do jogador (tecla do diário, J por padrão; marco 3, etapa 3.6). | Controles, Diario, MissaoPrincipal | **A** Tela do diário. |
| `ui/hud.gd` | — | 272 | HUD: relógio, barra de fôlego e estado do jogador. | Controles, DiarioUI, Inventario, Itens, Medicina, MenuConfig, Minimapa, MissoesUI … | **A** HUD (Control). Rever layout para 3D. |
| `ui/inventario_ui.gd` | InventarioUI | 295 | Tela da mochila (V13: renderInventory). | Inventario, Itens, SlotInv, Territorio | **A** Tela da mochila. |
| `ui/mapa_mundo.gd` | MapaMundo | 324 | Mapa do mundo inteiro, norte para cima (docs/DECISOES_DESIGN.md, ajustes do playtest, item 3). | Descobertas, Inicio, IsoMath, Minimapa, MinimapaBase, Mundo, MundoGen, Respawn … | **C** Lógica de ícones, legenda, rumores e marcador vale; projeção e textura novas. |
| `ui/menu_cama.gd` | MenuCama | 86 | Menu da cama (E perto dela): deitar e descansar, deitar e dormir, recolher ou cancelar. | CamaNo, IsoMath, Respawn | **A** Menu da cama. |
| `ui/menu_config.gd` | MenuConfig | 303 | Menu de configurações (V13: showModal("settings"), renderBindings, setBinding, abas Controles/Vídeo/Áudio). | Controles, SaveJogo, SelecaoRaca, TelaMapa | **A** Menu ESC; aba Vídeo ganha as opções 3D (sombras, SSAO, distância etc.). |
| `ui/minimapa.gd` | Minimapa | 223 | Minimapa (V13: desenharMinimapa, l.1784-1818): círculo no canto superior direito com o mapa na MESMA projeção isométrica do jogo (andar para o "N" do  | Controles, IsoMath, MinimapaBase, TelaMapa | **C** Reescrever sobre o minimapa 3D; manter bússola/ícones. |
| `ui/missoes_ui.gd` | MissoesUI | 112 | Painel "Missões" à direita, embaixo do minimapa (25/11/2026; substitui os primeiros passos). | MissaoPrincipal | **A** Painel Missões recolhível. |
| `ui/mural_ui.gd` | MuralUI | 105 | O que está pregado no mural de uma comunidade (MuralNo). | Comunidades, Consequencias, Conversas, MuralNo, Reputacao, Rumores, Simulacao | **A** Tela do mural. |
| `ui/painel_dev.gd` | PainelDev | 399 | Modo desenvolvedor (F1): ferramentas para testar sem esperar o jogo acontecer. | Comunidades, Consequencias, Descobertas, Dev, Errantes, Infeccao, Inimigo, IsoMath … | **B** F1; teleporte e voo em 3D. |
| `ui/selecao_raca.gd` | SelecaoRaca | 258 | Tela inicial (V13: #startCard). | Comunidades, Consequencias, Controles, Conversas, CutsceneInicio, Descobertas, DiarioPartida, Errantes … | **B** Criação (origem + gênero) e início; zera os sistemas estáticos (lista útil). |
| `ui/slot_inv.gd` | SlotInv | 80 | Um slot da mochila: ícone, quantidade, borda de seleção e arrastar-e-soltar. | Itens | **A** Slot com arrastar. |
| `ui/tela_escambo.gd` | TelaEscambo | 217 | Tela de escambo (Escambo): sua mochila à esquerda, o estoque do comerciante à direita e, no meio, o que você oferece, a balança e o que vai levar. | Comunidades, Escambo, IsoMath, Itens, Npc | **A** Tela de escambo em duas colunas + balança. |
| `ui/tela_mapa.gd` | TelaMapa | 149 | Mapa do mundo no meio da tela (tecla do mapa, M por padrão), com legenda. | Comunidades, Controles, Conversas, Descobertas, IsoMath, MapaMundo, Reputacao, Rumores | **B** Mapa no meio da tela + descobertas. |
| `ui/tela_respawn.gd` | TelaRespawn | 191 | Tela de renascimento (docs/DECISOES_DESIGN.md, Q51 e Q55), aberta alguns segundos depois da morte. | Comunidades, Inicio, MapaMundo, Reputacao, Respawn | **B** Tela de renascimento com mapa. |

### scripts/items/

| Script | class_name | Linhas | Função | Depende de | Reaproveitamento |
|---|---|---|---|---|---|
| `items/coleta_solta.gd` | ColetaSolta | 86 | Galho ou pedra pequena solta no chão (V13: branch / pebble, l.1398-1404). | IsoMath, Mundo, MundoGen | **C** Regra pequena (1–3 madeira/pedra); remover o XP que sobrou da V13. |
| `items/coletavel.gd` | Coletavel | 85 | Árvore ou pedra grande que se colhe com ferramenta equipada (V13: NODE, harvestHit). | IsoMath, Itens | **C** Regra de colher com ferramenta; o corpo vira o modelo 3D da árvore/pedra. |
| `items/item_no_chao.gd` | ItemNoChao | 99 | Item solto no mundo. | IsoMath, Itens | **C** Item solto vira RigidBody3D/Area3D com o mesmo dado {id, qtd}. |
| `items/loot.gd` | Loot | 27 | Lógica comum de vasculhar (V13: EDIF_interagir / loot): sorteia, confere espaço e guarda. | Comunidades, IsoMath, Itens, Reputacao, Rumores | **A** Lógica de vasculhar; independe do visual. |
| `items/lootavel.gd` | Lootavel | 62 | Recipiente solto no cenário (caixote, entulho/sucata). | IsoMath, Itens, Loot, Mundo | **C** Tabelas valem; o recipiente vira cena 3D. |
| `items/mochila_no_chao.gd` | MochilaNoChao | 108 | Mochila que ficou no corpo quando o jogador morreu (Respawn, Q7/Q51): guarda todos os slots. | IsoMath, Respawn | **C** Dados dos slots e regra do mapa valem; corpo 3D novo. |

### scripts/player/

| Script | class_name | Linhas | Função | Depende de | Reaproveitamento |
|---|---|---|---|---|---|
| `player/player.gd` | — | 1694 | Jogador — movimentação, posturas, fôlego, mira e lanterna migrados do protótipo V13. | Agua, Coletavel, Controles, Conversas, Dev, Diario, DiarioPartida, Fogueira … | **C** O maior arquivo. Separar PersonagemDados (vitais, fome, sede, fôlego, cansaço, doença, diário, origem, gênero) do corpo 3D (CharacterBody3D, posturas, mira, tiro, lanterna). |

### scripts/enemies/

| Script | class_name | Linhas | Função | Depende de | Reaproveitamento |
|---|---|---|---|---|---|
| `enemies/inimigo.gd` | Inimigo | 392 | Zumbi ou rato gigante (V13: atualizarInimigos). | Comunidades, Corpo, Diario, DiarioPartida, Edificio, IsoMath, ItemNoChao, MaeColonia … | **C** Sentidos (ouvir/ver), estados (dorme, caça, foge, invasão), mordida e drops valem; movimento vira NavigationAgent3D. |

### scripts/world/

| Script | class_name | Linhas | Função | Depende de | Reaproveitamento |
|---|---|---|---|---|---|
| `world/abrigo_no.gd` | AbrigoNo | 34 | Abrigo básico do totem: cabana simples (3 × 2,4 m) desenhada com polígonos, sem colisão (como na V13). | IsoMath | **D** Polígonos 2D. |
| `world/atmosfera.gd` | Atmosfera | 132 | Partículas do ambiente em volta da câmera: poeira suspensa no ar (forte no semiárido, no deserto e nas cidades, fraca na mata) e folhas caindo na mata | IsoMath, MapaMundi, MundoGen | **C** Poeira/folhas: GPUParticles3D funcionam no Forward+. |
| `world/cachoeira.gd` | Cachoeira | 59 | Cachoeira (na saída do lago norte do mapa-múndi): paredão de rocha atravessando o rio e uma cortina d'água animada. | IsoMath, MundoGen | **D** Refazer como cena 3D. |
| `world/cacto.gd` | Cacto | 55 | Cacto desenhado por código (não há arte de cacto no projeto). | deps: | **D** Desenho 2D. |
| `world/cama_hospede.gd` | CamaHospede | 44 | Cama de hóspede de uma comunidade (etapa 12, VidaComunidade): só para quem tem reputação alta. | CamaNo, Comunidades, MenuCama, Reputacao, VidaComunidade, Vigilancia | **C** Regra (reputação 30+, sem respawn) vale. |
| `world/cama_no.gd` | CamaNo | 90 | Cama montada pelo jogador (Respawn): estrado de madeira com colchão de pano, 1 × 2 m, desenhada com polígonos e sem colisão (como o abrigo). | AbrigoNo, IsoMath, MenuCama, Respawn | **C** Regra vale; modelo 3D. |
| `world/cerca_no.gd` | CercaNo | 110 | Trecho de cerca (até ~256 u) entre dois pontos do mundo. | IsoMath | **C** Estilos (madeira, arame, paliçada, alambrado, muro) viram peças do kit modular. |
| `world/chao_chunk.gd` | ChaoChunk | 534 | Chão de UM chunk (1024 × 1024 u), desenhado em isométrico 2:1 a partir do mapa-múndi (MapaMundi) e do MundoGen. | Desenho, IsoMath, MapaMundi, MundoGen, Quadras, TerrenoTexturas | **D** Chão 2D por polígonos; o 3D usa Terrain3D/malha + materiais. |
| `world/corpo.gd` | Corpo | 117 | O que fica de quem morreu (marco 3): preso ao nó morto (inimigo, morador ou errante), que entra no grupo "corpo". | IsoMath, Npc, Reputacao, Respawn, Sangue, Simulacao | **B** Regras do corpo (some longe, arrastar, marcas de dentes). |
| `world/desenho.gd` | Desenho | 76 | Nó que acumula polígonos e linhas e desenha tudo de uma vez. | TexturasParede | **D** Otimização específica de 2D. |
| `world/edificio.gd` | Edificio | 1380 | Edifício procedural — tradução do sistema de construções do protótipo V13 (docs/prototipo_html_v13/index.html: novoEdificio, bsp, porta, mobiliar, edi | Desenho, Fachada, IsoMath, Itens, Loot, MundoGen, TerrenoTexturas, TexturasParede | **C** BSP de cômodos, portas, mobília e moradores podem orientar; a construção visual é nova (prédios feitos à mão ou kit modular). |
| `world/errante.gd` | Errante | 454 | Corpo de um agente do ecossistema de errantes (Errantes) quando ele está perto do jogador (etapa 10b). | Comunidades, Conversas, Corpo, DialogoUI, Errantes, Inimigo, IsoMath, ItemNoChao … | **C** Comportamento do errante perto (vasculhar, emboscar, pedir ajuda, lutar) vale; corpo novo. |
| `world/estrutura_no.gd` | EstruturaNo | 107 | Estrutura de uma comunidade que o jogador pode usar (etapa 12, VidaComunidade): o barril de água limpa e a bancada. | Comunidades, IsoMath, Itens, Reputacao, Simulacao, VidaComunidade, Vigilancia | **B** Barril e bancada da comunidade. |
| `world/fachada.gd` | Fachada | 603 | Fachada e cobertura dos prédios — tradução de fachadaPredio, janelaAndar, vitrines, placaFace, pichar, deteriorar, escadaIncendio, telhadoPlano e torr | Desenho, Edificio, Quadras, TexturasParede | **D** Fachadas 2D procedurais. |
| `world/fogueira.gd` | Fogueira | 131 | Fogueira: pedras, chamas que tremem e uma luz quente (só aparece de noite). | IsoMath | **C** Regras (ferve água, apaga em ~3 h, luz/barulho); OmniLight3D e partículas. |
| `world/gerente_comunidades.gd` | GerenteComunidades | 193 | Põe os moradores das comunidades no mundo quando o jogador chega perto e os tira quando ele se afasta ("abstrata longe, real perto", Q43: a simulação  | CamaHospede, Comunidades, Consequencias, Conversas, DiarioPartida, EstruturaNo, IsoMath, MuralNo … | **B** Põe/tira moradores perto do jogador, portões, horários. |
| `world/gerente_errantes.gd` | GerenteErrantes | 70 | Ponte entre o ecossistema abstrato de errantes (Errantes) e o mundo (etapa 10b): roda as horas da simulação e, a cada segundo, dá corpo (Errante) aos  | Comunidades, Errante, Errantes, IsoMath, Npc | **B** Ponte abstrato ↔ corpo dos errantes. |
| `world/ground.gd` | — | 29 | Chão da cena de teste: grama e estrada HD (texturas vistas de cima) projetadas em isométrico 2:1. | IsoMath | **D** Cena de teste antiga. |
| `world/iso_prop.gd` | IsoProp | 230 | Objeto de cenário isométrico com profundidade pela BASE INTEIRA. | Relevo, SombraSol | **D** Profundidade isométrica 2D. |
| `world/main.gd` | — | 13 | Cena principal de Afterkin: Nascidos da Ruína. | DiarioPartida | **D** Cena principal 2D. |
| `world/mapa_mundi.gd` | MapaMundi | 204 | Dados geográficos do mundo, tirados do mapa-múndi (assets/new_assets/mapa_mundi_hd.png → tools/gerar_mapa_dados.gd → data/mapa_dados.res). | deps: | **D** Raster da ilha grande; o mapa novo é menor e ainda não aprovado. Usar só como referência geográfica. |
| `world/mundo.gd` | Mundo | 623 | Mundo aberto contínuo: carrega e descarrega CHUNKS de 1024 × 1024 u em volta da câmera (a pé ou de carro), sem tela de carregamento. | Atmosfera, Cachoeira, Cacto, CercaNo, ChaoChunk, ColetaSolta, Coletavel, Comunidades … | **C** Streaming por chunks e memória do mundo (coletados, portões, inimigos mortos, ninhos) valem como ideia. |
| `world/mundo_gen.gd` | MundoGen | 991 | Geração do mundo aberto. | Cachoeira, Comunidades, MapaMundi, Quadras | **C** Lista de lugares (AREAS, VILAREJOS, ACAMPAMENTOS) e regras de densidade de inimigos são referência; o mapa novo é feito à mão. |
| `world/mural_no.gd` | MuralNo | 57 | Mural de recados da praça de uma comunidade (Rumores, Q47): uma tábua em dois mourões com papéis pregados. | IsoMath, MuralUI, Rumores | **C** Regra vale; modelo 3D. |
| `world/ninho_morcegos.gd` | NinhoMorcegos | 91 | Ninho de morcegos (RECURSO NOVO: a V13 só cita "encontre um antídoto em ninhos de morcegos"): toca de pedra na mata fechada, com guano escorrendo e mo | IsoMath, Lootavel | **C** Regra do ninho (antídoto/saque único, vampiros dormindo perto, Mãe da Colônia); o ninho vira um interior feito à mão. |
| `world/npc.gd` | Npc | 656 | Morador de uma comunidade (Comunidades, marco 2). | Comunidades, Consequencias, Conversas, Corpo, DialogoUI, Edificio, Errante, Inimigo … | **C** Rotina por fase, sono, luta com armas, fuga, reação: valem. Movimento vira NavigationAgent3D; animações novas. |
| `world/objeto_urbano.gd` | ObjetoUrbano | 293 | Objetos urbanos desenhados em código (V13: codObj/COD, LAMP, caçamba e caixa de correio — l.294, 690-727): pilar, cobertura e bomba do posto, totem co | IsoMath | **D** Lista de objetos (pilar, bomba, contêiner, lápide, estátua, banco, caixa d'água, barricada, caçamba, correio) serve de checklist de assets. |
| `world/plantacao.gd` | Plantacao | 85 | Pés de milho (roça verde) ou de capim seco (roça do semiárido) em pé sobre as fileiras que o ChaoChunk pinta, balançando com o Vento. | ChaoChunk, IsoMath, Vento | **D** Refazer com MultiMesh. |
| `world/portao_no.gd` | PortaoNo | 195 | Portão no vão de uma cerca (V13: gate, toggleGate, nearGate, drawGate — l.289, 991-994, 1571). | Comunidades, Consequencias, DialogoUI, GerenteComunidades, IsoMath, Mundo, Portaria, VidaComunidade | **B** Estados (aberto, fechado, arrombado) e ligação com Portaria valem; malha nova. |
| `world/quadras.gd` | Quadras | 1207 | Quarteirões da cidade (V13: quadraComercial, quadraHospital, quadraMercado, quadraEscola, quadraIgreja, quadraPosto, quadraIndustrial, quadraPraca, qu | ChaoChunk, Fachada, MundoGen | **C** Programa dos quarteirões (hospital, mercado, escola, igreja, posto, industrial, praça, casas) é referência de conteúdo. |
| `world/revoada.gd` | Revoada | 45 | Revoada de morcegos chamada pela Mãe da Colônia: cerca o jogador por alguns segundos, bicando (pouca vida, muito fôlego). | deps: | **C** Regra (cerca o jogador, pouca vida, muito fôlego). |
| `world/tenda.gd` | Tenda | 38 | Barraca de acampamento (prisma triangular em isométrico) desenhada por código. | IsoMath | **D** Desenho 2D. |
| `world/terreno_texturas.gd` | TerrenoTexturas | 141 | Texturas de chão desenhadas por código (sem arquivos novos): areia, solo rachado, terra, asfalto, calçada, concreto, água, madeira, solo lavrado, roch | deps: | **D** Texturas procedurais 2D; o 3D usa PBR. |
| `world/texturas_parede.gd` | TexturasParede | 199 | Materiais de parede e telhado desenhados por código (V13: tex/GTEX — madeira, tijolo, reboco, telha, zinco, papel), no estilo dos atlas de referência  | Desenho, Relevo, TerrenoTexturas | **D** Atlas procedural 2D. |
| `world/totem_no.gd` | TotemNo | 35 | Totem no chão: o ícone do totem em pé e o anel do território (círculo do mundo projetado em isométrico). | IsoMath, Itens | **C** Anel do território. |
| `world/veiculo.gd` | Veiculo | 308 | Veículo dirigível (RECURSO NOVO: a V13 só tem carros de cenário, sem dirigir nem combustível). | Atmosfera, IsoMath, MundoGen, Relevo, SombraSol | **C** Regras (entrar/sair, faróis, queimado) valem; VehicleBody3D. |
