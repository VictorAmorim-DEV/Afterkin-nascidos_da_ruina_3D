# Índice das referências artísticas 3D

Biblioteca inicial (folhas 00 a 44 e folhas conjuntas), organizada em 28/11/2026. **Consulte este índice antes de abrir qualquer imagem** e abra só as da tarefa atual.

## Regras de uso
- São **referências artísticas**, não documentação de gameplay. Mecânicas, habilidades, atributos, receitas, espécies, bosses, nomes e números que aparecem nas imagens **não são implementados automaticamente**.
- Em conflito, valem os documentos oficiais (`VISAO_DO_JOGO.md`, `DECISOES_DESIGN.md`, `ROADMAP.md`).
- Personagens: corpo-base independente, roupas modulares, equipamentos trocáveis e esqueletos compatíveis quando der (ver `08_animacoes/`).
- Visual realista com mid-poly otimizado, PBR e luz equilibrada, dentro do orçamento da GTX 1650 4 GB (`PADRAO_TECNICO.md` §5).
- As imagens originais foram preservadas. Os arquivos só foram renomeados (sem acento nem espaço) e movidos; o nome original está na tabela.

## Numeração, duplicidades e versões
- Só algumas folhas trazem o número impresso: Ref. 20, 34, 35, 36, 38 e Folha 44. Elas levam o prefixo `refNN_` no nome. As outras ficam sem número (—), para não inventar uma numeração.
- **Interface:** a principal é `11_interface/ref20_interface_hud_rev02_PRINCIPAL.png` (Ref. 20, Rev. 02), conferida visualmente em 28/11/2026:
  - o painel diz "Sem sistema de nível/XP", e a anterior mostrava nível 7, EXP e recompensa em XP;
  - usa "Escambo", o termo oficial;
  - acrescenta Sono/Fadiga e a opção "Câmera isométrica (rotação)";
  - é o arquivo mais recente.
- **Gameplay e HUD:** o alvo é `11_interface/AFTERKIN_VISUAL_TARGET_GAMEPLAY_01.png`, aprovada pelo Victor em 08/12/2026. Ela vale para acabamento, realismo, materiais, luz, vegetação, integração ambiental e a estética da HUD, mas não para a câmera, as mecânicas, os valores ou os atalhos que aparecem nela. **Proveniência:** imagem enviada pelo Victor em 08/12/2026 (arquivo original "f6d727c6-1682-42b2-8de1-4d4958ab1403.png"), sem autoria nem ferramenta registradas. É **referência conceitual interna**: não é asset, não entra no build e não prova desempenho.
- **Menu principal:** o alvo é `11_interface/AFTERKIN_VISUAL_TARGET_MENU_01.png`, aprovada pelo Victor em 08/12/2026. Ela substitui as referências anteriores como objetivo visual do menu, mas não o fundo provisório implementado na C1. **Proveniência:** imagem enviada pelo Victor em 08/12/2026 (arquivo original "Nascidos da Ruína_ Menu ao Entardecer.png"), sem autoria nem ferramenta registradas. É **referência conceitual interna**: não é asset do jogo, não entra no build e não serve de prova de desempenho.
- A `ref20_interface_hud_rev01_anterior.png` fica como **referência secundária**, a pedido do Victor (layout alternativo, painel de gamepad). Ela traz nível/XP, que não é oficial.
- **Duplicata exata removida** com a autorização do Victor (28/11/2026): `e407c39d-141c-4c65-88d3-272e6b2e9378.png`, idêntica a `06_personagens/sobreviventes_humanos.png`.
- **Sobreposições** (não são duplicatas): `corpos_base_especies_comparativo`, `personalizacao_cabecas_detalhes` e `08_animacoes/esqueletos_e_slots_modulares` repetem os corpos-base com outro foco. `01_mundo/folha_conjunta_sintese_geral` resume várias categorias numa folha só.

## Conflitos conhecidos com os documentos oficiais
- **Felino e homem-tigre** (`trajes_especies_nao_humanas`) não são oficiais. O homem-tigre só aparece como "talvez" em `VISAO_DO_JOGO.md` §7.
- **Bestiais e Necróticos jogáveis**, **veículos jogáveis**, **agricultura** e **criação de animais** estão fora do escopo ou sem marco (`ROADMAP.md`, "Fora do escopo").
- **Nomes de bosses e totens** ("Colosso Infectado", "Nexo do Fungo"...), **habilidades** e **fraquezas** (prata, alho, símbolos religiosos), **durações da infecção**, **receitas**, **níveis de colapso** e **valores de atributos** mostrados nas imagens não são oficiais.
- **Rato:** na visão oficial, o Ratman é Bestial e "rato = ameaça, não jogável".

## Referências
| Nome | Caminho | Finalidade | Marco | Nome original |
|---|---|---|---|---|
| Colagem de biomas | `01_mundo/biomas_colagem.png` | Paleta e variedade de biomas: mata, serra, alagado, semiárido, cânion | M3D-05 | Colagem de Biomas para Jogo 3D.png |
| Arte-chave da vila costeira | `01_mundo/arte_chave_vila_costeira.png` | Tom visual da Vila dos Pescadores com a câmera alta | M3D-04 | Sobrevivente na Vila Costeira Abandonada.png |
| Síntese geral (folha conjunta) | `01_mundo/folha_conjunta_sintese_geral.png` | Visão geral: corpos-base, roupas, rigs, animações, VFX, recursos | consulta geral | Painel de Referência para Jogo de Sobrevivência.png |
| Vila em seis horários | `02_ambientes/vila_seis_horarios.png` | Luz e céu das 6 fases do dia na mesma rua | M3D-02 (fases do sol), M3D-04 | Vila Abandonada em Seis Horários һөкүм.png |
| Iluminação e fontes de luz | `02_ambientes/iluminacao_fontes_de_luz.png` | Lanterna, lampião, tocha, fogueira, alcance e clima à noite | M3D-04 | Guia de Iluminação Pós-Apocalíptica.png |
| Terreno, pisos e materiais | `02_ambientes/terreno_pisos_e_materiais.png` | Pedaços de terreno e materiais PBR do chão (asfalto, areia, mato, lama) | M3D-04, M3D-05 | Imagem do ChatGPT 28 de nov. de 2026, 22_38_16.png |
| Covis e ninhos | `02_ambientes/covis_ninhos_kit.png` | Kit de covis e ninhos das espécies | M3D-03 (ninho), M3D-07 (bases) | Kit Modular de Covis Pós-Apocalípticos.png |
| Casa abandonada | `03_construcoes/casa_abandonada_interior_modular.png` | Interior modular: paredes, portas, janelas, pisos, tetos, mobília | M3D-03 (blocos), M3D-04 (arte) | Ficha de Referência_ Casa Abandonada.png |
| Ref. 44 — Deterioração | `03_construcoes/ref44_deterioracao_construcoes.png` | Estágios visuais de desgaste por fora e por dentro | M3D-04 (as regras de colapso não são oficiais) | Folha de Deterioração das Construções.png |
| Ruínas tropicais | `03_construcoes/ruinas_tropicais_comercio.png` | Comércio, hospital e mercado arruinados, com fachadas e interiores | M3D-05 (Porto Atlântico) | Catálogo de Ruínas Tropicais Pós-Apocalípticas.png |
| Casas costeiras | `03_construcoes/casas_costeiras_kit.png` | Kit de casas de pescador, palafitas e torres de vigia | M3D-04 (rua da Vila) | Imagem do ChatGPT 28 de nov. de 2026, 22_37_57.png |
| Industrial e militar | `03_construcoes/industrial_militar_kit.png` | Galpões, bunker, contêineres, cercas, props industriais | M3D-05 | Kit Industrial Militar Abandonado.png |
| Construção do jogador | `03_construcoes/construcao_do_jogador_kit.png` | Peças de construção e progressão de estruturas | M3D-07 (marco 6, base e cercos) | Painel de Construção Pós-Apocalíptica.png |
| Estradas, pontes, postes, cercas | `04_infraestrutura/estradas_pontes_postes_cercas.png` | Kit de ruas, cruzamentos, pontes, postes, portões, trilhas | M3D-04, M3D-05 | Atlas Modular de Ruínas Pós-Apocalípticas.png |
| Props urbanos | `04_infraestrutura/props_urbanos_barricadas.png` | Carros abandonados, barricadas, tambores, entulho e lixo | M3D-04 | Imagem do ChatGPT 28 de nov. de 2026, 22_38_12.png |
| Ref. 34 — Veículos | `04_infraestrutura/ref34_veiculos.png` | Carros e estados de conservação, como cenário | M3D-04 (cenário); veículo jogável fora do escopo | Afterkin_ Veículos e Sobrevivência Modular.png |
| Vegetação de serra e rochas | `05_natureza/vegetacao_serra_rochas.png` | Pinheiros, árvores, arbustos, rochas, troncos | M3D-05, M3D-07 (Vila Nova da Serra) | Catálogo de Vegetação e Rochas Montanhosas.png |
| Vegetação tropical | `05_natureza/vegetacao_tropical.png` | Árvores, palmeiras, bananeiras, arbustos, trepadeiras, gramas | M3D-04 | Ficha de Vegetação Tropical Afterkin.png |
| Vegetação de caatinga | `05_natureza/vegetacao_caatinga.png` | Árvores secas, cactos, gramíneas, solo rachado | M3D-05 (semiárido) | Kit Modular de Vegetação da Caatinga.png |
| Fauna | `05_natureza/fauna_domestica_selvagem.png` | Animais domésticos e selvagens do Brasil | sem marco (💭) | Imagem do ChatGPT 28 de nov. de 2026, 22_46_07.png |
| Criaturas (conceito) | `06_personagens/criaturas_conceito.png` | Silhueta e tom de vampiro, zumbi, lobisomem e homem-rato | M3D-03 (inimigos), M3D-04 | Criaturas de Afterkin em Destaque.png |
| Corpos-base comparados | `06_personagens/corpos_base_especies_comparativo.png` | Proporções e alturas de todas as espécies lado a lado | M3D-04 | Ficha de Referência de Personagens Modulares.png |
| Corpo-base humano masculino | `06_personagens/corpo_base_humano_masculino.png` | Modelagem do corpo-base masculino (~1,78 m) | M3D-04 | Ficha de Referência_ Base Humano Masculino.png |
| Corpo-base humano feminino | `06_personagens/corpo_base_humano_feminino.png` | Modelagem do corpo-base feminino (~1,65 m) | M3D-04 | Folha de referência de personagem feminina.png |
| Corpo-base vampiro | `06_personagens/corpo_base_vampiro.png` | Vampiro masculino e feminino, compatível com as roupas humanas | M3D-04 | Ficha de Referência_ Vampiros Afterkin.png |
| Corpo-base lobisomem | `06_personagens/corpo_base_lobisomem.png` | Lobisomem: vistas, detalhes e escala | M3D-07 (Bestiais) | Ficha de Referência do Lobisomem 3D.png |
| Corpo-base homem-rato | `06_personagens/corpo_base_homem_rato.png` | Homem-rato: vistas, detalhes e escala | M3D-03 (ameaça), M3D-07 | Folha de Modelo do Homem-Rato Realista.png |
| Sobreviventes humanos | `06_personagens/sobreviventes_humanos.png` | Sobrevivente masculino e feminino vestidos, variações de traje | M3D-04 | Ficha de Referência dos Sobreviventes.png |
| Personalização | `06_personagens/personalizacao_cabecas_detalhes.png` | Cabelos, barbas, olhos, peles, presas, orelhas, marcas | M3D-04+ (personalização a definir) | Referência de Personalização de Personagens.png |
| Transformações | `06_personagens/transformacoes_especies.png` | Progressão visual humano → vampiro, rato, zumbi e bestial | M3D-07 (marco 4) | Infográfico de Transformações Pós-Apocalípticas.png |
| Ref. 38 — Infecção e vampirismo | `06_personagens/ref38_infeccao_vampirismo.png` | Visual dos estágios da infecção e da transformação | M3D-02 (infecção), M3D-07 (marco 4); durações e habilidades não são oficiais | Referência de Infecção e Vampirismo.png |
| Bosses e totens | `06_personagens/bosses_e_totens.png` | Escala e tom de bosses e totens por raça | M3D-07 (marco 5); nomes não são oficiais | Painel Conceitual Afterkin 3D_ Chefes e Totens.png |
| Armas, ferramentas e equipamentos | `07_equipamentos/armas_ferramentas_equipamentos.png` | Machados, facas, armas de fogo, mochilas, coletes, utensílios | M3D-02 (ícones), M3D-04 (modelos) | Atlas de Equipamentos de Sobrevivência Desgastados.png |
| Roupas modulares | `07_equipamentos/roupas_modulares.png` | Biblioteca de roupas por camada, combinações e compatibilidade | M3D-04 | Guia Modular de Roupas e Equipamentos.png |
| Trajes de espécies não humanas | `07_equipamentos/trajes_especies_nao_humanas.png` | Trajes adaptados a rato, vampiro, zumbi e bestiais | M3D-07; felino não é oficial | Referência de Trajes Bestiais Pós-Apocalípticos.png |
| Animação e modularização | `08_animacoes/animacao_e_modularizacao.png` | Ciclos de andar, correr, agachar e pular, ações, combate, rig | M3D-04 | Referência 3D de Animação e Rigging.png |
| Esqueletos e slots modulares | `08_animacoes/esqueletos_e_slots_modulares.png` | Esqueleto humanoide, pontos de conexão, camadas de roupa, compatibilidade de rig | M3D-04 | Referência Técnica de Espécies e Rigs Modulares.png |
| Consumíveis | `09_sobrevivencia/consumiveis_comida_agua_medicina.png` | Comida, água, recipientes, kits médicos, remédios | M3D-02 (itens e ícones) | Inventário de sobrevivência detalhado.png |
| Recursos naturais e crafting | `09_sobrevivencia/recursos_naturais_crafting.png` | Madeira, minério, fibras, peles, reciclados, exemplos de fabricação | M3D-02 (fabricar); receitas não são oficiais | Imagem do ChatGPT 28 de nov. de 2026, 22_46_34.png |
| Ref. 36 — Bancadas e estações | `09_sobrevivencia/ref36_bancadas_estacoes.png` | Bancadas, forja, fogueira, coletor de água, níveis de melhoria | M3D-02, M3D-07 (marco 6); estações e receitas não são oficiais | Referência de Bancadas e Estações Afterkin.png |
| Ref. 35 — Agricultura e criação | `09_sobrevivencia/ref35_agricultura_criacao.png` | Cultivos, canteiros, currais, processamento | sem marco (💭) | Referência agrícola pós-apocalíptica AFTERKIN.png |
| Acampamento fortificado | `10_comunidades/acampamento_fortificado.png` | Comunidade murada: torres, portões, tendas, horta, caixa d'água | M3D-03 (comunidades em blocos), M3D-04 | Acampamento Fortificado Pós-Apocalíptico.png |
| **Ref. 20 — Interface (Rev. 02) — PRINCIPAL** | `11_interface/ref20_interface_hud_rev02_PRINCIPAL.png` | HUD, condição, mapa, inventário, personagem, crafting, diálogo/escambo, diário, configurações | M3D-02 (HUD, mochila, diário, menu) | Interface de Sobrevivência AFTERKIN.png |
| Ref. 20 — Interface (versão anterior, secundária) | `11_interface/ref20_interface_hud_rev01_anterior.png` | Consulta secundária: layout alternativo e controles de gamepad. Nível/XP não é oficial | M3D-02 (secundária) | Imagem do ChatGPT 28 de nov. de 2026, 22_45_47.png |
| **Alvo visual do menu principal — APROVADA** | `11_interface/AFTERKIN_VISUAL_TARGET_MENU_01.png` | Composição, enquadramento, atmosfera, luz, logo, tipografia, acabamento e integração personagens/ambiente do menu principal. **Não** muda as opções do menu (valem Modo História, Multiplayer, Configurações, Créditos, Sair) nem o gameplay | Menu definitivo (vídeo ou 3D; `ESPEC_FUNDO_MENU.md`) | Nascidos da Ruína_ Menu ao Entardecer.png |
| **Alvo visual do gameplay e da HUD — APROVADA** | `11_interface/AFTERKIN_VISUAL_TARGET_GAMEPLAY_01.png` | Acabamento, realismo, materiais, luz, vegetação, integração ambiental e **principal referência da HUD** (retrato, barras, minimapa, missões, acesso rápido, hotbar, molduras). **Não** valem: a câmera (fica a isométrica aprovada), mecânicas, valores, missões, equipamentos e atalhos ilustrativos | Revisão da HUD (02.5); Bíblia de Arte; M3D-04 | f6d727c6-1682-42b2-8de1-4d4958ab1403.png |
| VFX, clima e sobrenatural | `12_efeitos/vfx_clima_sobrenatural.png` | Fogo, fumaça, chuva, neblina, raio, sangue, aura de infecção, queimadura solar | M3D-04 (fogo: M3D-02) | Imagem do ChatGPT 28 de nov. de 2026, 22_46_15.png |

## Referências iniciais (M3D-00, em `docs/referencias/`)
| Nome | Caminho | Finalidade | Marco |
|---|---|---|---|
| Rua estilizada ao pôr do sol | `../01_rua_estilizada_por_do_sol.jpg` | Paleta e luz quente | M3D-04 |
| Horda vista de cima | `../02_horda_vista_de_cima.png` | Câmera alta e leitura de horda | M3D-03, M3D-04 |
| Subúrbio tomado pelo mato | `../03_suburbio_tomado_pelo_mato.jpg` | Natureza retomando a cidade | M3D-04 |
| Cidade arruinada (conceito) | `../04_cidade_arruinada_conceito.png` | Escala urbana arruinada | M3D-05 |

## Folhas complementares
Folhas que se sobrepõem, mas trazem conteúdo diferente, ficam todas: os corpos-base aparecem em 3 folhas com focos diferentes, e a síntese geral é uma folha conjunta.

## Tamanho e Git
47 imagens PNG, ~124 MB no total (2 a 3,5 MB cada, entre 1448 × 1086 e 1672 × 941 px). Vão para o **Git LFS** (regra `docs/referencias/3d/**` no `.gitattributes`), para não pesar o histórico. Este índice continua no Git normal.
