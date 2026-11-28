# Afterkin — Sistemas existentes (estado do 2D em 28/11/2026, commit `99125e4`)

Legenda:
- **P**: implementado e testado em playtest pelo Victor.
- **H**: implementado e testado só por testes automáticos headless; ainda sem playtest.
- **I**: implementado, sem teste dedicado.
- **◐**: parcial.
- **⬜**: planejado.
- **✖**: substituído ou descartado.

Valores são provisórios até o playtest de cada marco. Regras completas e números estão em `DECISOES_DESIGN.md`; o código, em `INDICE_CODIGO_2D.md`.

**Playtests feitos:**
- Marco 1: aprovado em 18/11/2026 (`PLAYTEST_MARCO1.md` no 2D).
- Etapa 2a: 21/11/2026 (`PLAYTEST_MARCO2.md`).
- **Marco 3: ainda sem playtest (3.8)**, só testes headless. Os scripts de teste foram apagados do repositório depois de passar.

## 1. Sobrevivência (marco 1 — P)
| Sistema | Estado | Resumo |
|---|---|---|
| Relógio de 6 fases | P | Madrugada 0–5, Amanhecer 5–7, Manhã 7–12, Tarde 12–16, Tardezinha 16–19, Noite 19–24; dia = 40 min reais; temperatura, alcance de visão e de ruído contínuos |
| Fome e sede | P | Por hora de jogo; sede cai mais rápido e acelera no calor e correndo |
| Água | P | Poça/rio (suja) e limpa; ferver na fogueira; garrafa (até 4 por pilha); disenteria 2–5 h depois de beber água suja, fase aguda curta + 36 h de efeito ou até o antibiótico |
| Peso da mochila | P | 35 kg; acima disso até −50% de velocidade, 2× fôlego, +80 de ruído; 20 slots |
| Fôlego, posturas, ruído | P | Correr, agachar, deitar, pular; anel de barulho; lanterna que denuncia |
| Cansaço e cama | P | Descanso cai ~5/h acordado e limita o teto do fôlego (100/80/60/40/15%); "descansar" (tempo normal) e "dormir" (6–7 h passam); não deita com inimigo acordado a < 14 m |
| Fogueira | P | Receita 5 madeira + 3 pedra; ferve água; faz luz e barulho; apaga em ~3 h |
| Doenças | P | Leptospirose (rato), disenteria; sintomas por estágio (fôlego, velocidade, fome, vida) e avisos ao piorar |
| Febre da carniça (zumbi) | H | 3 dias de piora; antibiótico ou Medicina; ignorada, mata (morte comum) |
| Coleta | P | Galho/pedra soltos (E); árvore com machado, pedra grande com picareta |
| Fabricar | P | Machado, picareta, fogueira, cama, totem; receitas de Medicina; cachecol e capuz |
| Loot | P | Recipientes por cômodo (estante, guarda-roupa, cômoda, geladeira, armário de remédios, arquivo, gaveta...), bueiro (sucata, rato), caixas; vasculhar uma vez |
| Combate corpo a corpo | P | Bônus por arma (machado 1,35, picareta 1,2); stamina limita |
| Tiro | P | Pistola mira no mouse, 12 m, dano 30 caindo a 60%, ruído alto; munição rara |
| Guarda/esquiva/bloqueio | ⬜ | Só existe o anel da V13, sem efeito |
| Veículos | P | Dirigíveis, faróis, poeira; 22% queimados; sem combustível (decisão: sem sistema novo no MVP) |
| Totem e abrigo | I | Legado da V13: o totem protege o vampiro do sol no raio; rever no marco 6 |
| Morte e respawn | P | Mochila fica no corpo ("M" no mapa); tela de respawn com mapa (camas construídas + lugares padrão); renasce com vida cheia, fome/sede 70, sem doença |
| Cama fabricável | P | 6 madeira + 3 panos, dentro de lugar coberto, até 5 |
| Save/load | P | `user://partida.json`; F5/F8; mundo + jogador + memória do mundo (coletados, portões, inimigos mortos, ninhos) |
| Mapa do mundo (M) e minimapa | P | Névoa revelada ao passar; ícones por tipo; acampamentos começam "?"; marcador próprio; minimapa de um tamanho só |
| Modo desenvolvedor (F1) | P | Itens, teleporte, voo 4×–16×, fôlego infinito, tempo, curas, reputação, simulação, "Noite do ataque agora" |
| Menu de configurações (ESC) | P | Controles remapeáveis, Vídeo, Áudio, Partida |
| Áudio | ◐ | O jogo não tem áudio; só os sons da cutscene, gerados no código |

## 2. Comunidade e rumores (marco 2, etapa 2a — P, salvo indicação)
| Sistema | Estado | Resumo |
|---|---|---|
| Comunidades em dados | P | `data/comunidades/<id>.json`; Vila dos Pescadores (7 NPCs) e Santuário do Sol (5) |
| Rotina dos NPCs | P | Por fase: casa, portão, fogueira, praça, trabalho; dormem visíveis na cama ou na entrada da barraca e acordam com barulho; aparecem a ~100 m e somem a ~145 m |
| Diálogo em árvore | P | Condições (reputação, fase, origem, gênero, flags, rumores, item, lembra, morto/vivo); efeitos (rep, flags, rumor, item, trocas, missão); não pausa; diálogo que emenda ("Mais alguma coisa?") |
| Reputação por testemunha e boato | P | Por comunidade (−100 a +100) + humana geral; a testemunha conta 1–2 h depois; aliadas ~12 h (½), neutras ~24 h (¼), rivais não; visível no HUD e no mapa com faixas (odiado ≤ −40 … de casa) |
| Escambo | P | Sem moeda; valor por escassez, saturação (−12% por unidade, recupera ⅓/dia), demanda, reputação; balança só com palavras |
| Simulação das comunidades | P | A cada 6 h: reservas, feridos, ação por necessidade (expedição, pedir médico, trocar, aprender) |
| Rumores | P | Fixos (`data/rumores.json`, 18) + novidades da simulação; 4 canais (conversa, conversas ouvidas, mural/bilhete, rádio 0–5h); região no mapa como "?" âmbar e "Local descoberto"; no máximo 1 novidade espontânea a cada 3 h |
| Errantes (ecossistema) | P | ~30 agentes persistentes (índole, necessidades, objetivos), abstratos longe e reais perto (160/60/80 m); 3 bandos de saqueadores com toca; reputação "saqueadores"; mortalidade-alvo 10–15% em 5 dias |
| Monstros caçam humanos | P | O inimigo escolhe a presa entre o jogador e os NPCs |
| Medicina | P | Mestre Dr. Heitor; 4 habilidades (Diagnóstico → Tratar ferimentos → Preparar remédios → Cirurgia de campo), uma por passo da cadeia gerada pela necessidade; reputação 15/20/30/40; Enfermeiro(a) pula o 1º |
| Consequências pessoais | P | Vítima/viu/ouviu; desculpa, reparação, mentir, ameaçar; luto, sucessão, aprendiz de médico com nível; parentes investigam e se vingam (atacar, emboscar, contratar bando, justiça); a comunidade expulsa o assassino |
| Vida na comunidade | P | Cama de hóspede (rep 30+), barril de água, bancada (−25%), enfermaria 1×/dia; trabalhos (vigia, forte, muro; teto +8/dia), recados (buscar, encomenda) |
| Portão com reputação baixa | P | ≤ −20 só pela grade, com tarefa de redenção ou presente; ≤ −40 ninguém fala |
| Diário da partida (playtest) | P | Exporta sozinho ao morrer, fechar e a cada 5 min: `diarios/partida_<data>/` (txt, json, html com mapa) |
| Trabalhos com o que fazer | 💭 | Hoje são "ficar parado numa área" (crítica do playtest) |
| Cama de hóspede dentro de casa | ⬜ | Hoje fica ao lado da fogueira (12b) |
| Etapa 2b | ⬜ | Mangue Vermelho (Assassinos), Vila Nova da Serra, Rancho do Cânion, Lago da Águia; sprites novos; skill `afterkin-npc` |

## 3. Dilema da infecção (marco 3 — H, sem playtest)
| Sistema | Estado | Resumo |
|---|---|---|
| Todos começam humanos | H | A raça sai da criação; só origem e gênero |
| Infecção vampírica | H | 48 h em 4 estágios: Marca 0–12, Fome 12–24, Sede 24–40, Limiar 40–48; poderes e custos por estágio; o estágio aparece, as horas só com diagnóstico; o Limiar é anunciado e daí nada cura |
| Mordida do vampiro | H | Aviso 0,6 s, recarga 20 s; chance 25% de frente, 50% por trás/agachado, 80% caído; cachecol −15%; mordida em infectado adianta +6 h |
| Beber sangue (tecla B) | H | Bicho (½ efeito, +1 h), corpo até 1 h (+3 h), pessoa viva caída (2×, +6 h, crime); força +30/50%, velocidade +20%; fareja sangue da Sede em diante |
| Rapto e arrastar | H | Golpe na nuca agachado e por trás; arrastar devagar; quem acorda lembra (salvo de capuz) |
| Corpos | H | Ficam até o jogador ir a mais de 70 m (aí 5 min reais); marcas de dentes põem a comunidade em alerta |
| Cura | H | Antídoto (estágios 1–2); estágio 3: antídoto + médico, 70% (sozinho com Cirurgia 50%), sequela −10 de vida máxima por 72 h; soro de contenção pausa 6 h |
| Mãe da Colônia | H | Mini boss do ninho; forte, morde, chama revoadas; um sangue antigo por jogador perto; renasce 1 h real |
| Morte infectada | H | Estágios 3–4 acorda transformado; 1–2 morte comum e a infecção some |
| Portaria (controle no portão) | H | Por reputação: 0–50 revista e recolhe armas de fogo; 50–70 pergunta e olha; 70–100 só pergunta; negativa barrado |
| Vistoria e quarentena | H | Pescoço e olhos; mentir 85% (coberto) / 25% (descoberto); quarentena social (só médico e líder); alerta de 72 h; quem acoberta e quem denuncia |
| Disfarce (acessórios) | H | 3 encaixes: pescoço (cachecol), cabeça (capuz), olhos (óculos escuros) |
| Transformado conhecido | H | Reconhecido a < 6 m; guarda ataca de dia e de noite com 2–3 moradores; reputação −40 |
| Diário do jogador (J) | H | Agora (objetivo, tempo vivo, abates, "O que está acontecendo comigo?"), Registro ([✓] marcos), Raças e espécies |
| Cutscene provisória | H | 8 telas, sons gerados, olho que abre; pular aos 5 s segurando ESC 2 s; opção no menu |
| Início fixo na enfermaria | H | Teleporta à casa do médico, ao lado da cama |
| Missão principal do ato 1 | H | 7 passos (ver `VISAO_DO_JOGO.md` §8); do mundo; painel "Missões" recolhível sob o minimapa |
| A noite do ataque | H | 22h; 6 vampiros por portão + 3 por jogador; arrombam o portão (conserto 4 madeiras, ou sozinho em 24 h); moradores lutam com as armas da ficha (lutadores com vida 100 só nessa noite); termina sem vampiros ou na hora-limite; vampiros fogem ao amanhecer sem atacar |
| Vampiro jogável | ◐ | O do fim do marco 3 é o provisório da V13 (sol, vinheta, dano) até o marco 4 |
| Formas de rato / tecla de forma | ✖ | Legado da V13; F9 e as raças ficam só como debug |
| 3.8 Playtest do marco 3 | ⬜ | Pergunta: o jogador hesita, sente a tentação, a decisão pesa? |

## 4. Mundo e visual do 2D (não vai para o 3D; só referência)
Isto não se porta; serve de referência de conteúdo:
- **Mapa e terreno:** ilha gerada do mapa-múndi (~5 × 4,7 km), 16 áreas urbanas e streaming por chunks.
- **Prédios:** feitos por BSP de cômodos, com fachadas e telhados procedurais e atlas de texturas procedurais.
- **Efeitos:** sombras falsas do sol, vento por shader 2D, normal maps gerados, partículas, plantações.
- **Objetos urbanos:** pilar, bomba, contêiner, lápide, estátua, banco, caixa d'água, barricada, caçamba, correio, postes.
- **Quarteirões:** comercial, hospital, mercado, escola, igreja com cemitério, posto, industrial, praça, casas com quintal, cais, base militar, aeroporto.

## 5. Decisões antigas substituídas (não implementar)
| Antes | Agora |
|---|---|
| Escolher a raça no início | Todos começam humanos; raça só pela transformação |
| Profissão (GDD) | Origem |
| Nível e XP do personagem | Eliminados; cada habilidade tem o seu nível (próximo passo depois do marco 3) |
| Máximo de 2 especializações | Sem limite fixo; o custo limita |
| Raridade em cores (Comum → Lendário) | Condição/durabilidade + qualidade de fabricação + poucos artefatos com nome |
| Loop de 13 etapas | Loop de incursão |
| Missões genéricas | Rumores + cadeias curtas de especialização + missão principal por atos |
| Single-player com MMO no futuro | Co-op de 1 a 10 no PC do host; sem MMO |
| Linhagem/legado | Descartado (o mundo é do grupo) |
| Pacto vampírico | Virou o ritual de transformação (marco 5) |
| Três desfechos com o Ancestral | Quatro finais da guerra das raças |
| Mordida de zumbi transforma | Febre da carniça (doença curável) |
| Começar num lugar escolhido (casa sorteada), bilhete, prólogo e "primeiros passos" | Cutscene + enfermaria da Vila + missão principal + painel Missões |
| Comunidade sem hostilidade ativa (Q52) | Comunidade expulsa e ataca o assassino conhecido (11b) |
| "Suba na torre de vigia" (passo 4) | Encontrar o ninho; torres ficam nas muralhas, fora da missão |
| Portões abrem sozinhos 6h–18h | Portão sempre fechado, com guarda que controla a passagem |
| Rumor/novidade gera aviso | Novidade é notícia, não pista |
| Qualidade gráfica automática (V13) | Proibida; só pelo menu |
| Teste curto de 3D num ramo (decidir 3D/sprite/2D) | Decidido: projeto 3D novo; o 2D fica intacto |
| Ilha de ~5 × 4,7 km | Mapa bem menor, tamanho ainda não aprovado |

## 6. Bugs e pendências conhecidos
- **Balanceamento da noite do ataque:** sem o jogador, os 6 lutadores caem em ~20 s e matam ~5 de 15 vampiros. É intencional que o jogador faça falta, mas precisa de playtest.
- **Ninhos mal colocados:** os ninhos de morcegos precisam ser realocados. O passo "Veja com seus olhos" usa o mais perto que existir.
- **Torres de vigia** com escada nas muralhas (uma de cada lado do portão) ainda não existem.
- **Cama de hóspede** fica ao lado da fogueira, sem lógica.
- **59 pontos em 37 scripts supõem um jogador só** (`get_first_node_in_group("player")` e afins). O código novo já nasce "por jogador".
- **Sobras da V13:**
  - a coleta solta ainda cita "2 de XP";
  - a tecla de alternar forma (ratos);
  - o totem/abrigo.
- **Etapa 2a:** as redes do trabalho no forte provavelmente não chegaram ao fim no playtest.
- **Ainda não existem:**
  - guarda e bloqueio;
  - durabilidade;
  - armas além da pistola para o jogador (os NPCs têm espingarda, pistola, facão e katana só como dado de luta);
  - roupas e armaduras (só os 3 acessórios).
- **Sem arte de NPC:** todos usam o sprite humano provisório.
- **Menu Vídeo:** faltam as opções de vento e sombra (no 3D vira a lista de opções gráficas).
- **💭 em avaliação** (não começar sem confirmar):
  - loot por recipiente;
  - função de cada construção;
  - dificuldade e nome dos monstros ("Transformados"?);
  - Bestiais e Necróticos jogáveis;
  - servidor 24 h;
  - tamanho do mapa;
  - dose única (Jajá mordido junto).
