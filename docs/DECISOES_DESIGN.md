# Afterkin — Decisões de design (versão 3D)

Este documento junta duas partes:
- **Parte A:** as decisões novas da versão 3D (28/11/2026) e como ler a Parte B.
- **Parte B:** o documento de decisões do 2D (`docs/DECISOES_DESIGN.md`, commit `99125e4`), **anexado sem nenhum corte**.

Regra de precedência:
1. A Parte A vale sobre a Parte B.
2. Dentro da Parte B, a seção mais nova vale sobre a mais antiga. "Marco 3 e o formato do jogo" e "Marco 3.5" valem sobre §7–§12 e a Q31.
3. A Parte B vale sobre o GDD do 2D (`docs/GDD_AFTERKIN.md`), que fica só como visão de longo prazo.

Para achar uma regra, use `grep -n "<termo>"` neste arquivo e leia só a seção.

---

# PARTE A — Diretrizes da versão 3D (28/11/2026)

## A1. Projeto
- **Projeto Godot novo**, nativo em 3D isométrico, numa pasta nova e com Git novo.
- **O 2D fica exatamente como está:** não se altera, não se migra, não se apaga. É referência.
- **Nada muda nas mecânicas.** O 3D reimplementa o que o 2D decidiu. Mudança de regra passa pelo Victor e pela skill `afterkin-ideia`.

## A2. Visual
- **3D isométrico realista:** modelos mid-poly otimizados, materiais PBR, iluminação equilibrada.
- **Não** à estética low poly facetada e **não** ao fotorrealismo de alto custo.
- **Direção oficial (09/12/2026): realismo estilizado detalhado** (`BIBLIA_DE_ARTE.md`), com geometria mid-poly. Direção e complexidade se combinam (A11.2). Registros técnicos em `DIRECAO_ARTISTICA.md`.

## A3. Hardware
- **Não exigir hardware de alto desempenho.** A referência é o PC do Victor:
  - Acer Nitro 5;
  - Ryzen 7 4800, 2,9 GHz;
  - GTX 1650 com 4 GB de VRAM;
  - 16 GB de RAM.
- Tudo é desenvolvido e medido primeiro nele.
- Os gráficos nunca se ajustam sozinhos; as opções ficam no menu.

## A4. Mapa
- **Bem menor que o do 2D** (lá: ilha de ~5 × 4,7 km). A extensão definitiva **ainda não foi aprovada**.
- Preserva-se a geografia e os lugares essenciais da história (`VISAO_DO_JOGO.md` §9). As dimensões e as distâncias antigas não são fixadas.
- **Distâncias que dependem do tamanho do mapa ficam em aberto** e se calibram no mapa novo:
  - a velocidade dos errantes;
  - os raios de rumor;
  - os tempos de viagem dos boatos;
  - o "perto" das comunidades (100/145 m);
  - a duração das expedições.
- **Distâncias de interação e combate continuam valendo** (todas em metros): mordida, alcance do tiro, testemunha, portão, 14 m para dormir.

## A5. Multiplayer
> Atualizado em 06/12/2026: o jogo tem dois modos (Modo História, com cooperativo integrado, e Multiplayer MMORPG).
> Ver **A9**. O que está abaixo vale para o **cooperativo da campanha**.

Continua planejado para **até 10 jogadores**, sujeito a validação técnica:
- sala no PC do host;
- Epic Online Services para amigos, lobby e retransmissão;
- convite da Steam e código da sala;
- a rede separada da loja no código.

O código nasce "por jogador" desde o primeiro dia (regra do co-op, Parte B).

## A6. Em aberto (perguntar ao Victor quando a tarefa depender disso)
1. Fazer o playtest do marco 3 (3.8) no 2D antes de começar o 3D, ou pular?
2. Assets: comprar packs, usar gratuitos (CC0) ou produzir (Blender, geração por IA)? *Parcial (28/11/2026): texturas CC0 do Poly Haven liberadas; o resto continua em aberto.*
3. ~~Nome exato da pasta do projeto 3D.~~ **Decidido (28/11/2026):** `C:\Projetos-jogos\Afterkin_nascidos_da_ruina_3D`.
4. Tamanho do mapa e lista final de lugares.
5. Realocação dos ninhos de morcegos.
6. NPC do ato 2 que explica as raças.
7. Conflitos das decisões de 06/12/2026: **resolvidos** (A10.1). Conflitos da progressão RPG (07/12/2026): **resolvidos** (A10.8); distribuição nos marcos aprovada (A10.9).

## A7. Mapa de leitura da Parte B
| Assunto | Seção da Parte B |
|---|---|
| Experiência central, loop, fases do dia, escambo, especialização, infecção | §1–§3 |
| Identidade (origem/especialização/natureza), origens, vampiro, Ancestral, ninho | §5, §8 |
| Ajustes do marco 1 (mapa do mundo, nomes, começo antigo) | "Ajustes do playtest do marco 1" (o começo foi substituído no marco 3) |
| Comunidades, NPCs, reputação, escambo, simulação, rumores, errantes, Medicina, consequências, vida na comunidade, diário de playtest | "Marco 2", rodadas 1–6 e etapas 3–13 |
| Rumo e filtro de ideias | "Rumo depois do marco 2" |
| Ajustes da 2a (diálogo que emenda, reputação visível, menos rumores) | "Ajustes do playtest da etapa 2a" |
| Co-op, vocabulário, raças, guerra, finais, infecção, cura, começo, ato 1, noite do ataque | "Marco 3 e o formato do jogo" |
| Portão, controle, vistoria, disfarce, quarentena, quem nota | "Marco 3.5 — reação social" |

## A8. Decisões do 3D que substituem regras do 2D
Valem sobre a Parte B. Os valores **experimentais** se revisam em playtest.

### Fôlego e movimento por postura (Victor, 30/11/2026, M3D-02.2; experimental)
- **Shift = modo rápido da postura atual.** Nunca muda a postura e respeita a altura e as colisões dela.
  - Substitui o 2D, em que só se corria em pé e correr levantava quem estava agachado ou deitado.
  - Sem fôlego, volta à velocidade normal da postura, sem levantar.

| Postura | WASD | Shift + WASD | Gasto de fôlego no modo rápido |
|---|---|---|---|
| Em pé | andar 1,8 m/s | correr 4,5 m/s | 100% da taxa de referência |
| Agachado | 0,9 m/s | 1,8 m/s | 75% |
| Deitado | rastejar 0,38 m/s | 0,75 m/s | 50% |

- Substitui as velocidades do 2D (1,58 / 2,59 / 0,85 / 0,38 m/s). A aceleração e a frenagem continuam as do 2D.
- **Fôlego** (humano saudável, descansado, sem modificadores):
  - ~30 s de corrida com o fôlego cheio; recupera tudo em ~15 s parado e em ~30 s andando;
  - depois da exaustão, volta a correr com **20%** do fôlego;
  - exausto, anda 15% mais devagar.
  - Substitui o 2D: 20/s correndo, recarga de 13 parado e 8 andando, saída da exaustão com 30.
  - Agachado e deitado recarregam mais, na proporção do 2D (18 e 24 contra 13).
- Só gasta fôlego o **deslocamento rápido efetivo**. Segurar Shift parado, ou empurrar uma parede, não gasta.
- **Modificadores do 2D mantidos:**
  - calor (+30% de gasto), sobrecarga e pulo (10);
  - teto pelo cansaço, sede abaixo de 20 (recarga ×0,6) e exaustão (recarga ×0,8);
  - espécie (zumbi −15%, rato +25%) e doença.
- O extra de sede (+30%) e de cansaço (+60%) do 2D "correndo" agora vale para o modo rápido, escalado pelo gasto da postura (100%, 75%, 50%).
- Sem condicionamento físico nem progressão.
- Parâmetros:
  - fôlego em `core/personagem/personagem_dados.gd` (`gasto_correr`, `consumo_*`, `regen_*`, `limite_exaustao`);
  - velocidades em `entidades/jogador/jogador.gd` (`vel_*`).

### Movimento e mira (Victor, 30/11/2026; a mira se implementa no M3D-03)
- **Sem mirar (vale desde o M3D-01):**
  - WASD é relativo à câmera, e o personagem se vira para onde anda;
  - o cursor não gira o personagem nem muda a direção do deslocamento;
  - o Shift é o modo rápido da postura.
  - Substitui o 2D, em que o corpo seguia o mouse o tempo todo (`mirar_com_mouse`) e só se corria para a frente da mira.
- **Mirando (segurar o botão direito):**
  - o personagem gira só no plano horizontal para o cursor;
  - WASD continua relativo à câmera, não à mira, e dá para andar de frente, de costas, de lado ou na diagonal mirando;
  - girar a câmera mantém essa lógica;
  - ao soltar, volta ao comportamento normal.
- **Animações:** escolhem o clipe pela direção do deslocamento em relação à orientação do corpo (frente, costas, lados, diagonais).
- A ação do botão direito é a **ação contextual de combate** (abaixo); a guarda do 2D deixa de ser uma tecla própria.

### Ação contextual de combate (Victor, 30/11/2026; implementação no M3D-03)
- **Uma ação só, remapeável (botão direito por padrão), para mira, guarda e escudo.** Sem tecla separada de guarda (nada de Alt).
  - Substitui o `guard` do 2D.
- **O que o botão direito faz depende do equipamento:**
  - arma de fogo, arco ou outra arma de disparo → **mira**;
  - punhos ou arma branca → **guarda** (postura de preparação para o combate);
  - escudo na mão, com uma combinação de equipamentos compatível → **erguer o escudo** (postura defensiva).
- **Movimento em combate:**
  - com o botão direito pressionado, o corpo acompanha o cursor (só no plano horizontal);
  - WASD continua relativo à câmera, com deslocamento para frente, de lado, de costas e na diagonal;
  - sem o botão direito, vale o movimento normal já aprovado.
- **Guarda e ataque:**
  - a guarda **sem escudo não reduz dano** sozinha;
  - o botão esquerdo ataca conforme o equipamento, e atacar tira o personagem da guarda durante o ataque;
  - depois da animação e da recuperação, volta à guarda se o botão direito continuar pressionado; senão, volta ao normal.
- **Escudos:**
  - proteção **direcional frontal**, só quando o impacto acerta mesmo o escudo;
  - a redução depende do material, da condição, da resistência e do tipo de ataque;
  - impactos físicos, golpes corpo a corpo e projéteis se tratam de formas diferentes;
  - um impacto pode gastar fôlego, desgastar o escudo e desequilibrar quem o segura;
  - projéteis mais fortes podem atravessar ou destruir o escudo. **Proposta experimental:** um tiro de calibre .50 destrói escudos convencionais;
  - tipos com características próprias: **improvisado**, **reforçado** e **balístico**;
  - um ataque que tira o escudo da posição pode interromper a proteção por um tempo.
- **Valores** (ângulos, reduções, resistências, durabilidade, custo de fôlego, desequilíbrio) se definem e se balanceiam no M3D-03.

### Equipamento modular (Victor, 02/12/2026; implementação futura, valores nos marcos correspondentes)
- **Roupas, armaduras e equipamentos** são independentes do corpo-base, vestidos em **camadas compatíveis**.
- **Encaixes:** cabeça, olhos, rosto, pescoço, tronco, roupa externa, proteção corporal, mãos, pernas, pés, cintura e costas.
  - Os três do 2D (pescoço, cabeça, olhos) continuam e entram nessa lista.
- **Mãos:**
  - mão principal e mão secundária;
  - arma de duas mãos ocupa as duas;
  - escudo na mão secundária, quando compatível.
- **Mochilas:**
  - têm peso, capacidade e durabilidade próprios;
  - o conteúdo fica **dentro da mochila** quando ela é tirada, trocada ou largada;
  - a capacidade de carga passa a vir das mochilas, bolsas e bolsos.
  - **Capacidade (Victor, revisão 2 da 02.5B, 03/12/2026; categorias PROVISÓRIAS, não são nível nem XP):** sem mochila 15 espaços / 30 kg; categoria 1: 20 / 45 kg; categoria 2: 27 / 70 kg; categoria 3: 40 / 100 kg. A capacidade é a da mochila vestida (não soma com a base). Os modificadores de sobrecarga do 2D continuam, calculados sobre a capacidade atual.
  - **Espaços:** os 15 primeiros são do corpo (bolsos); os seguintes são da mochila vestida e saem com ela. Espaço que a mochila não libera aparece escuro, com cadeado, e não recebe item.
  - **Tirar a mochila com coisas dentro:** pode ir para um espaço livre do corpo (o peso do conteúdo vai junto e pode dar sobrecarga sobre os 30 kg) ou ser largada no chão, onde vira um armazenamento que qualquer um abre, igual a um baú.
  - **Mochila cheia** só fica nos espaços do corpo ou no chão: não entra nos espaços de outra mochila nem em baú. Vazia, entra em qualquer lugar.
  - Trocar de mochila: a antiga vai para o espaço que a nova liberou (ou, sem espaço, para o chão), com o conteúdo dentro.
- **Peso total** = roupas + equipamentos + mochila + conteúdo, sem contar nada duas vezes. **Em vigor desde a revisão 2 da 02.5B** (o vestido pesa; a mochila vestida pesa com o que tem dentro).
  - Substitui o 2D, em que o vestido não pesava.
- **Compatibilidade** por corpo-base, espécie e transformação. Os itens já aceitam os campos `corpos` e `especies`, sem restrição ainda.

### Sobrevivência no 3D: chão, fogueira e combustível (Victor, playtest da 02.4, 02/12/2026)
Valores **experimentais** em `data/sobrevivencia/regras.json` (seções `fogueira`, `rachar`, `itens_no_chao`). Substituem o 2D onde ele não tinha regra.
- **Recipiente com a mochila cheia:** consumir nunca é bloqueado pela falta de espaço. A garrafa vazia volta para a mochila ou, sem espaço, cai no chão perto do personagem, onde pode ser recolhida ou deixada. Vale para todo consumível que devolve recipiente, e para a água fervida.
- **Itens no chão:** largar e recolher antecipados da 02.5 (só o básico, visual provisório). Pegar leva o que couber; o resto fica. O save desses itens continua na 02.5.
- **Fogueira persistente:** a estrutura (lugar, origem, ser da comunidade) fica no mundo quando o fogo apaga. O fogo é um estado à parte: aceso ou não, combustível guardado.
  - O combustível só é gasto aceso, no relógio único do mundo. Acaba: apaga sozinha. Apagar na mão guarda o que resta. Reacender é igual a acender.
  - Abastece acesa ou apagada. Não acende sem combustível.
  - Acesa: ferve água suja (regra do 2D) e aquece (ajuste final de 02/12/2026):
    - influência de +10 °C até 0,5 m, caindo em linha reta até 0 aos 2,5 m; várias fogueiras não somam (vale a mais forte);
    - temperatura ambiente (relógio), influência alvo (fogueiras) e influência atual (acumulada) são valores separados; sentida = ambiente + atual;
    - a atual anda até o alvo a 0,5 °C/s subindo e 0,25 °C/s descendo (segundos reais, independente do FPS, parada com o jogo pausado).
    - Ainda sem efeito no corpo: hipotermia, hipertermia, doenças do frio e temperatura corporal ficam para avaliação.
  - Fogueira da comunidade: sempre acesa, não gasta combustível, não se apaga na mão, e a comunidade cuida dela (não aceita combustível).
  - Fogueira montada pelo item: apagada, com 3 h de lenha (a madeira da receita; o mesmo que o 2D durava).
  - Capacidade da fogueira comum: 24 h de combustível. O que passaria do limite é recusado e o item fica na mochila.
- **Combustíveis:** folhas secas 15 min, galho 45 min, lenha 120 min. O tronco é o item **Madeira** e não queima inteiro: tem de ser rachado.
- **Lenha:** tronco no chão + machado na mão + um golpe com o botão esquerdo = o tronco vira 2 lenhas no chão. Até o combate (M3D-03), a interação é provisória (E no tronco). Golpe, animação e desgaste do machado ficam para o M3D-03.
- **Ignição:** isqueiro (2 s, 30 cargas; vazio, sai da mochila) e broca manual (10 s, 20 usos; gasta, sai da mochila). Precisa ficar ao lado até o fogo pegar; afastar-se não gasta nada.
  - Broca manual: receita simples, 2 madeiras + 1 pano. Isqueiro: sem receita, só no saque (cômoda 5%, armário da cozinha 8%, gaveta da mesa 4%; chances aprovadas provisoriamente).
- Valores aprovados **experimentalmente** pelo Victor em 02/12/2026 (folhas, galhos, lenha, isqueiro, broca, fogueira montada).
- **Origem:** tudo o que está no mundo tem `origem` = `mapa` (posto na cena ou pelo AWE) ou `partida` (montado ou largado jogando). O save da 02.5 recria só o que é da partida e guarda o estado dos dois.
- **Comer com a fome cheia** continua permitido (2D), sem passar de 100.
- **Fim da infecção:** fica no Limiar até o marco de transformação. **Sono no multiplayer:** decidido no marco do multiplayer.

### Interface do 3D: identidade visual e HUD (Victor, 02/12/2026; M3D-02.5A)
Referência: Ref. 20 Rev. 02 + imagens complementares do Victor (só inspiração; não viram regra de jogo).
- **Escala e legibilidade (rev. 2, playtest de 03/12/2026):** margem de segurança de **32 px** nos quatro lados (base 1920×1080). Barras +30%, ícones das barras +40%, relógio/fase/temperatura +25%, atalhos e habilidades +25%, equipamento +40%; números maiores. Texto com contorno fino (2) + sombra; fundo escuro sutil (50%) atrás do objetivo e de cada condição. **Escala da interface** independente da resolução: 80, 100, 115, 130 e 150% (100% = esta revisão), salva nas configurações (`EscalaInterface`); a margem cresce junto e os atalhos se desviam dos blocos dos cantos quando falta largura. A opção entra no menu na 02.5C (hoje: botões no diagnóstico DEV).
- **Ajuste fino (rev. 3 e 4, 03/12/2026):** margem de 32 px em todas as bordas (os 48 px embaixo da rev. 3 foram revertidos: o corte vinha do jogo integrado ao editor, e em janela própria a HUD ficava alta demais); o bloco de dia/hora/fase/temperatura ficou na proporção que tinha em 80% (passa a ser o 100% dele e escala junto); texto do objetivo −10%.
- **Identidade:** sombria, realista, fina e discreta, sem cara de arcade. Fundos quase pretos translúcidos, traço de 1 px cinza quente, texto cor de osso, um único destaque ferrugem/âmbar; cores funcionais apagadas nas barras. Theme feito em código (`ui/tema/tema_afterkin.gd`), sem texturas nem shaders de interface. Fonte padrão da Godot com contorno até haver uma fonte OFL aprovada.
- **Layout da HUD (base 1920×1080, stretch `canvas_items`):**
  - superior esquerdo: objetivo atual (título + 2–3 linhas). Sem missões antecipadas: objetivo de teste ou vazio;
  - **topo central livre** (sem bússola);
  - superior direito: condições do personagem (ícone pequeno + nome), só o que ele sabe: incubação não aparece; infecção mostra o nome do estágio, sem %; estágio e horas só com Diagnóstico. Sangramento ainda não existe no 3D e entra quando existir;
  - esquerda, acima do minimapa: **vida, fome, sede, fôlego, fadiga**, barras finas e curtas com ícone, sempre visíveis (ocultar sozinho fica como opção futura). Vampiro: a barra de sede vira **tolerância ao sol** (o quanto falta para queimar) e o efeito do sangue aparece como condição;
  - inferior esquerdo: **minimapa circular fixo** (não recolhe) com a bússola na moldura: N, E, S, W maiores; NE, SE, SW, NW menores. Orientação geográfica real (**norte = −Z, leste = +X**); a frente da câmera fica para cima e tudo gira com vírgula/ponto. Ao lado: ícone da fase (6 fases do relógio), "Dia N", "HH:MM", termômetro e a temperatura sentida (com o calor gradual da fogueira);
  - inferior direito: arma/ferramenta na mão (silhueta), munição carregada/disponível (ex.: 30/120) e o arremessável selecionado com a quantidade. Só dados reais: a pistola mostra "– / N" (N = munição na mochila) até existir carregador; o arremessável fica vazio;
  - centro inferior: **8 atalhos (1–8)** e, acima, **4 habilidades (F1–F4)** menores. Dicas e avisos ficam acima das duas barras.
- **Atalhos 1–8 (integração na 02.5B):** recebem da mochila arma, ferramenta, bandagem, consumíveis, equipáveis etc., **menos arremessáveis** (que têm lugar próprio). Habilidades: só o espaço, sem habilidades antecipadas.
- **Teclas DEV (rev. 2, 03/12/2026):** F1–F4 ficam para as habilidades e 1–8 para os atalhos. F5–F12 sozinhas são do editor da Godot quando o jogo roda integrado (conferido no editor 4.7: F5/F6 rodar, F7 pausar, F8 parar, F9 pausa forçada, F10–F12 depurador; também Ctrl+F12 captura e Ctrl+Shift+F5 cena específica). Por isso: painel DEV = **Ctrl+F5**, perfis gráficos = **Ctrl+F6**, monitor = **Ctrl+F7**, diagnóstico = **Ctrl+F8**, salvar rápido = **Ctrl+F9**, carregar rápido = **Ctrl+F10** (livres no editor). Os controles aceitam Ctrl/Shift/Alt; na tela de troca, Ctrl/Shift/Alt sozinhos valem ao soltar. Arquivo de teclas antigo recebe as novas uma vez (`versao_teclas` 3); as outras trocas do jogador ficam.
  - Efeito conhecido: o Ctrl sozinho é o agachar (alterna), então apertar Ctrl+F… também alterna o agachar. Nas ferramentas DEV não pesa; para o salvar rápido (jogador), decidir na 02.5E. Painel DEV, monitor e diagnóstico só existem em build de depuração (`Dev.ativo()` = `OS.is_debug_build()`), nunca na versão comercial. Os gráficos (F6) são do jogador e ficam.
- **Ícones:** os do 2D (`assets/ui/icones`) e ícones vetoriais finos desenhados em código, provisórios até os ícones originais no novo estilo.
- **Decisões da 02.5 (para as próximas etapas):** diário em caderno de papel envelhecido; save versionado desde a v1, **3 espaços** no modo individual, escrita segura (temporário, validação e backup), salvamento automático ao dormir e ao sair; mundo e personagens separados; compatível com o AWE. Criação do personagem: as quatro espécies liberadas só no modo DEV; no normal, as regras oficiais de disponibilidade.

### Inventário visual e fabricação (M3D-02.5B, 03/12/2026; aprovado, `63f8ef0`)
- **Uma janela, duas abas** (Inventário e Fabricação), centrada entre a margem de cima e os atalhos da HUD, que continuam visíveis. Segue a escala da interface; se não couber, só a janela reduz.
- **Atalhos 1–8 apontam para itens reais:** o individual pelo uid, o empilhável pelo id (a soma das pilhas). Nada se copia. Item individual que sai da mochila desfaz o vínculo; o empilhável que acaba fica apagado até voltar. Um item tem no máximo um atalho. São pessoais (moram no personagem e vão no save dele).
- **Tecla de atalho:** ferramenta equipa ou desequipa, vestível veste, item de usar usa (mesmas regras da mochila). Não age com um menu de interação aberto nem com o inventário aberto.
- **Encaixes na tela:** os 12 do A8 + mão principal e secundária; só os ativos aceitam itens, os outros aparecem apagados como futuros.
- **Ferramentas artificiais** (adicionar item, kit, simular habilidade/bancada) nunca aparecem no inventário normal: só no DEV.
- **Layout (revisão 2, 03/12/2026):** Inventário em três áreas — Equipamento | Mochila | armazenamento externo — sem painel fixo de detalhes nem barra de atalhos repetida. Fabricação em três áreas — categorias | pesquisa e receitas | detalhe e Fabricar — sem a mochila repetida.
- **Dica do item:** aparece com o mouse parado 0,5 s sobre o item (era 1 s; 0,75 s na revisão 3; 0,5 s na revisão 5) (mochila, equipamento, chão, contêiner, atalho), ao lado dele sem cobri-lo e dentro da tela; some ao sair, ao clicar (só volta saindo e entrando de novo), durante o arraste e com o menu aberto.
- **Atalhos direto na HUD:** com o inventário aberto, arrastar da mochila para os atalhos 1–8 da própria HUD vincula; arrastar entre eles reordena; arrastar para fora (mochila) desfaz. A HUD não muda de lugar, tamanho nem aparência.
- **Armazenamento externo (estilo "chão + contêineres por perto"):** um painel à direita e uma coluna de ícones: o chão sempre (é o escolhido ao abrir), e um ícone para cada baú ou mochila no chão ao alcance (mesmo raio e regras de antes). Nome ao passar o mouse; o escolhido fica destacado. A lista acompanha o movimento; afastou-se, volta ao chão.
- **Teclas (revisão 3, 03/12/2026):** I abre direto o Inventário e Tab direto a Fabricação (ação nova `fabricacao`, remapeável). Com a tela aberta, a tecla da outra aba troca de aba e a da aba atual fecha. Digitando na pesquisa, I e Tab não fazem nada. As abas continuam clicáveis.
- **Posição escolhida pelo jogador:** arrastar para um slot põe o item exatamente nele (mochila, contêiner, chão → mochila, encaixe → mochila, entre inventários). Sobre outro item: troca (ou empilha, se compatível). Nada se reorganiza sozinho; o primeiro espaço livre só vale quando não se indica slot (pegar com E, recolher, fabricar).
- **Auto-organizar:** botão discreto no cabeçalho da mochila, só no clique. Agrupa por categoria (ferramentas, vestíveis, consumíveis, materiais), junta pilhas compatíveis (mesmo id e estado, até o máximo) e tira os buracos; os 15 do corpo e os da mochila se organizam cada um no seu lugar. Instâncias, condição, conteúdo, item na mão e atalhos ficam.
- **Vínculo de atalho** não mostra mensagem de confirmação (o slot da HUD já mostra); só os impedimentos.
- **Tamanho:** slots e ícones do inventário ~15% maiores (55 px a 100%), quantidade um pouco maior; HUD sem mudança. Revisão 4: os 15 do corpo e os slots da mochila voltam a ter uma pequena separação, só com "Mochila: [nome]" (ou "Sem mochila equipada") em texto pequeno; sem outro cabeçalho.
- **Vestir direto do chão ou de um contêiner ao alcance:** arrastar a mochila para Costas (ou "Vestir (costas)" no menu) veste sem passar por um espaço livre, mesmo com os 15 do corpo cheios. A antiga, com o conteúdo, vai para onde a nova estava (chão; no baú, só se estiver vazia) ou, cheia e vinda de baú, para um espaço livre do corpo; sem destino seguro, nada muda. A entrada (`Inventario.vestir_de_fora`) servirá às roupas quando existirem.
- **Desequipar direto (revisão 4, 03/12/2026):** arrastar um encaixe (mão, costas, acessórios) para um slot de contêiner, para o chão ou para fora da janela tira a peça sem passar pela mochila. Só se ela couber inteira (mochila com conteúdo nunca vai para baú); senão nada muda. Peso, capacidade e sobrecarga atualizam na hora.
- **Ícones de armazenamento como destino:** soltar sobre o ícone de um baú, armário ou mochila no chão guarda no primeiro lugar compatível (pilha igual ou vazio), sem escolher o contêiner antes; sobre o ícone do chão, larga. Vale para itens da mochila, de encaixes, de outros contêineres e do chão. Destino destacado (válido/inválido); sem espaço para a quantidade inteira, nada sai. Distância e acesso continuam valendo.
- **Soltar fora da janela:** sobre a área de jogo, larga no chão perto do personagem (com quantidade, identidade, condição e conteúdo). Sobre um atalho da HUD continua vinculando; sobre controles da janela ou destinos inválidos não faz nada; arraste cancelado não larga.
- **Shift + arrastar:** com Shift ao começar o arraste, só 1 unidade da pilha (capturada no início; a prévia mostra "1"). Vale entre slots, contêineres, chão, ícones de armazenamento e fora da janela; empilha em pilha compatível; destino inválido = nada sai. Pilha de 1: arraste normal. Sobre atalho só vincula. A divisão pelo menu continua.
- **Fabricar em quantidade:** seletor [−] [n] [+] ao lado de Fabricar (1 a 99; começa em 1; só números; acima de 99 vira 99; vazio volta a 1 ao confirmar ou sair do campo; teclas digitadas não acionam o jogo). Materiais, descontos, devolução, espaço, produção e o botão usam a mesma análise do core (`analisar_receita(..., qtd)`), que confere a quantidade inteira antes de gastar: sem material ou espaço para tudo, nada é gasto nem fabricado. Custos unitários e receitas sem mudança; totem continua um por jogador (quantidade > 1 recusada).
- **Personagem na área de equipamento (futuro):** a silhueta cinza é só provisória. Quando os personagens 3D e as roupas modulares existirem, essa área mostrará o personagem real (espécie e corpo-base, aparência, roupas, armaduras, acessórios, mochila e equipamentos visíveis), reaproveitando o mesmo modelo e recursos do jogo, sem modelos duplicados. Avaliar uma pré-visualização 3D com atualização econômica (só quando algo muda), dentro do orçamento da GTX 1650. Não agora: entra no marco de personagens e equipamentos definitivos.
- **Sem rodapé (revisão 5, 03/12/2026):** nas duas abas, sem as dicas fixas de teclas e sem mensagens de confirmação ("X fabricado. Gastou: ..."). Erros e impedimentos aparecem num aviso temporário (cerca de 3,5 s) sobre a borda de baixo da janela, sem ocupar espaço fixo; a janela ficou mais baixa, com os mesmos slots e a mesma largura.
- **Rodinha do mouse** nunca dá zoom com o inventário aberto; fechado, o zoom volta na hora.
- **Acabamento visual (revisão de 03/12/2026):** painéis com faixa de cabeçalho e cantoneiras, traço fino e um grão leve de desgaste, sem brilho nem efeito arcade. Slots desenhados em código: ocupado mais claro que o vazio, seleção em traço ferrugem duplo, equipado com marca no canto, futuro tracejado. Arrastar mostra o ícone no tamanho do slot com o cursor no centro e destaca o destino (ferrugem = pode, vermelho apagado = não pode). Encaixes alinhados às partes do corpo; a silhueta e os glifos são provisórios até o personagem 3D equipado (M3D-04) e os ícones definitivos.

### Alvo da interação contextual (tecla E) (Victor, 03/12/2026; correção da 02.5B)
- **Um único alvo por vez**, o mesmo para a dica da HUD e para o E (escolhido em `Interacoes.melhor`; o E revalida na hora).
- **Critérios, em ordem:** (1) estar ao alcance, ter algo a fazer agora e não ter obstáculo entre o personagem e o objeto; (2) a menor distância até a BORDA do objeto (`Interativo.meia_base`), não até o centro; (3) praticamente à mesma distância (até 0,25 m de diferença): o mais alinhado com a frente do personagem; (4) ainda empatados: a prioridade contextual — principal (contêineres, loot, portas, camas, bancadas, e depois NPCs, veículos, cadáveres) acima de suporte (fogueiras, água). A prioridade nunca faz um objeto mais distante vencer um mais próximo. A ordem dos nós na cena não conta.
- **Sem oscilar:** o alvo atual leva uma pequena vantagem (0,1 m e um pouco de alinhamento) enquanto continua válido. Removido, inacessível ou fora do alcance, sai na hora.
- A direção do personagem é a do corpo (não segue o mouse fora da mira); a câmera não muda.
- **Expansão:** portas, janelas, NPCs, veículos, cadáveres, bancadas e estruturas entram só sendo um `Interativo` (prioridade, alcance, meia_base, texto, opções). Sem seleção manual de alvo, menus extras nem teclas novas por enquanto.

### Arremessáveis (Victor, 02/12/2026; só documentado, implementação no M3D-03 ou no marco do combate)
- **Ctrl+G** alterna entre os arremessáveis que estão na mochila; **G** prepara o selecionado e entra na postura de mira de arremesso; **botão esquerdo** arremessa. Para não arremessar: G de novo ou trocar de item.
- Cada item tem alcance máximo, trajetória e influência da gravidade próprios. A mira segue o mouse, com o WASD relativo à câmera (regras de combate já aprovadas).
- Cancelamento, trajetória, animações e balanceamento: decididos no marco correspondente. Catálogo de arremessáveis: só o que for aprovado.

### Afterkin World Editor — AWE (Victor, 02/12/2026)
- **O que é:** uma ferramenta própria de edição do mundo, no editor da Godot (`EditorPlugin`), no mesmo projeto.
  - O Victor edita visualmente e o Claude edita os mesmos dados por script.
  - Fica separado da gameplay e excluído das exportações comerciais.
- **Pode e não pode:**
  - não é engine nova e não substitui a Godot, o Blender nem o Tripo;
  - preserva o pipeline GLB e não duplica lógica de gameplay;
  - o modo DEV do jogo continua, para diagnóstico e simulações temporárias.
- **Planejamento:** módulos AWE-00 a AWE-05 em `ROADMAP_AWE.md`. A fundação começa depois do M3D-02, e cada módulo cresce junto do marco do jogo correspondente.
- **Aprovado em 02/12/2026:**
  - **Integração:** EditorPlugin no mesmo projeto, reaproveitando as ferramentas nativas da Godot.
  - **Fonte de verdade:** uma só para os mapas, em dados por bloco, com ids estáveis e únicos.
  - **Peças:** cenas Godot reutilizáveis para assets, construções e componentes.
  - **Mundo × partida:** o mundo original fica separado do estado da partida.
  - **Versões:** o formato dos mapas e dos saves tem versão.
  - **Blocos:** tamanho configurável; a dimensão do mundo continua aberta (A6.4).
  - **Validação e exportação:** validador headless; o AWE fica de fora das exportações comerciais.
  - **Arquitetura:** a convenção de mapas do `ARQUITETURA.md` muda no AWE-00.
  - **Cronograma:**
    - AWE-00 depois do M3D-02;
    - AWE-01 no começo do M3D-03, com marcadores de loot, spawn, NPC e cama;
    - AWE-02 durante o M3D-03 e o M3D-04;
    - AWE-03 durante o M3D-04 e o M3D-05;
    - AWE-04 conforme os sistemas;
    - AWE-05 do M3D-05 em diante.
  - **Meta:** a Vila dos Pescadores e o ato 1 montados no AWE desde os blocos cinza.
  - **Pendente:** Terrain3D × sistema próprio, por avaliação técnica e benchmark.

### Menu principal e menu de pausa (M3D-02.5C1, 07/12/2026; aguardando aprovação)
- **Tela inicial** = menu principal (`ui/telas/menu_principal/`). Estrutura da A9.1: Modo História · Multiplayer ·
  Configurações · Créditos · Sair. AFTERKIN, "Nascidos da Ruína", "Apenas uma raça sobreviverá.", opções à esquerda,
  versão de desenvolvimento discreta (`application/config/version`).
- **Bloqueadas, com o motivo na nota:** Continuar/Carregar (02.5E), Novo jogo (02.5D), Entrar com código (M3D-06),
  as três do Multiplayer (fase MMORPG); na pausa, Salvar/Carregar (02.5E) e Convidar amigos (M3D-06). Nada fictício.
- **Acesso DEV (refinamento):** "Novo jogo · DEV" dentro do Modo História, logo abaixo do "Novo jogo" bloqueado,
  com a marca DEV e a nota "sem criação de personagem nem salvamento". Só existe em build de depuração
  (`Dev.ativo()`); no lançamento não aparece e o "Novo jogo" segue bloqueado. O botão do canto saiu. Continua
  valendo `-- --cena-teste` e rodar a cena direto no editor.
- **M3D-02.5C1 concluída (08/12/2026):** o Victor aprovou os menus, a pausa, a hierarquia do ESC e o fluxo DEV. O fundo rev. 4 (com o vento mais forte na vegetação e no capim) fica como solução **provisória**, e não como referência audiovisual definitiva: o vídeo em loop é a solução intermediária preferencial e o cenário 3D, a definitiva (`docs/ESPEC_FUNDO_MENU.md`). Sem novos refinamentos artísticos nesta etapa.

### Configurações (M3D-02.5C2, 09/12/2026; aprovada pelo Victor em 10/12/2026)
- **Uma tela só** (`PainelConfiguracoes`) para o menu principal, a pausa e a engrenagem da HUD. Categorias à esquerda
  (JOGO, GRÁFICOS, ÁUDIO, CONTROLES), conteúdo à direita com rolagem, Barlow Semi Condensed, dourado envelhecido só na
  seleção. Usa a escala da interface do jogador **sem reduzir**: o que não cabe rola.
- **Aplicar:** tudo vale na hora e fica salvo (`user://configuracoes.cfg`); Voltar/ESC nunca descartam em silêncio.
  Só **modo de exibição e resolução** esperam: "Aplicar exibição" + confirmação de 15 s, senão voltam ao anterior;
  sair com uma escolha de exibição não aplicada pergunta antes. **Restaurar padrões** vale para a categoria aberta,
  pede confirmação e não toca personagens nem mundos (02.5E).
- **Exibição:** Janela (resolução escolhida), Janela sem bordas (`WINDOW_MODE_FULLSCREEN`) e Tela cheia exclusiva; em
  tela inteira vale a resolução do monitor (a "Escala de renderização" já reduz o 3D). Sem nada salvo, a janela fica
  como a Godot abriu. Limite de FPS: sem limite, 30, 40, 60, 90, 120, 144. V-Sync continua no perfil gráfico.
- **Áudio:** barramentos por categoria (`AudioJogo`): Volume geral (Master, padrão 70%) e Música (barramento
  "Musica", padrão 100%). 0% silencia. Ambiente, efeitos, interface e vozes ficam listados, sem controle, até haver som.
- **Controles:** lista por grupos (`ListaControles`). Tecla já usada por outra ação: pop-up "A tecla X já está em uso para Y. Deseja substituir o atalho?" com Sim/Não (Victor, 09/12/2026); Sim troca e a ação que perdeu a tecla fica destacada até o próximo clique ou tecla; Não (ou ESC) não altera nada. Ações sem efeito marcadas "em breve"; ESC do menu fixo; atalhos
  DEV só no build de desenvolvimento. **Ctrl combinado:** se o Ctrl era o começo de uma combinação configurada
  (Ctrl+F5…F10, e o futuro Ctrl+G), a postura volta; o Ctrl sozinho continua alternando o agachar.
- **Animações do menu** (JOGO): desativadas, o fundo congela, as brasas e o brilho do logo param; a música segue.
- **Identidade do menu (rev. 4, playtest de 07/12/2026; PROVISÓRIO):** a vila costeira como CENÁRIO VIVO, sem
  criaturas. As presenças da rev. 3 (olhos na janela e sob o carro, lanterna da torre, urubus) foram rejeitadas como
  truques sem corpo e retiradas; com a arte atual (uma imagem só) não há como fazer personagens vivos convincentes, e
  a regra é: sem arte própria, sem presença improvisada. Os zumbis que já estão na arte ficam. Um vento só, a brisa
  do mar (de cima à direita para baixo à esquerda), move tudo de forma coerente (`menu_fundo.gdshader`): folhagem,
  palmeiras e mato balançando com rajadas que atravessam a cena e folhas tremulando; pano vermelho da torre e lona da
  barraca ondulando presos pela borda de cima; papéis soltos rolando pela rua nas rajadas, com sombra e a luz do chão;
  chama de verdade no tambor (língua de fogo inclinada pelo vento), luz pulsando no entorno, fumaça que sobe e deita,
  brasas levadas para a esquerda; mar ondulando com brilhos correndo para a praia e névoa sobre ele; neblina baixa em
  duas camadas; sombras de nuvens passando; câmera lenta (deriva ~2% e aproximação, `MenuPrincipal.camera_em`) e
  parallax. Hash de ruído sem seno (o de seno fazia blocos retangulares na neblina). Desligar a animação congela
  tudo. Medido na GTX 1650 a 1080p sem vsync: ~3,1 ms por quadro (~320 fps). Logo mantido.
- **Trilha do menu (refinamento rev. 2):** PROVISÓRIA, composta e sintetizada pelo projeto
  (`tools/menu/gerar_trilha_menu.py`), sem nenhum material de terceiros. A rev. 1 não foi ouvida no playtest: a
  energia ficava quase toda abaixo de 200 Hz (drones graves), que alto-falante de notebook não reproduz, e tocava a
  -9 dB. A rev. 2 vive nos médios: acordes lentos em lá menor (pad), melodia esparsa de sino distante, vento médio,
  grave só de base, reverberação; laço de 96 s; RMS -18 dBFS; volume do player -4 dB. Toca num player filho da
  raiz, em laço por `AudioStreamPlaylist`, com fade de entrada (3 s) e de saída (0,4 s, que interrompe o de entrada).
  Sair e fechar a janela param a música antes de fechar; sem janela (`--headless`) ela não toca. Diagnóstico de
  áudio DEV no menu: Ctrl+F8 (faixa, posição, laço, volumes, bus, mudo, sinal no bus, driver e saída). A C2 traz o
  volume de música. Opções de trilha definitiva em `PENDENCIAS.md`.
- **ESC:** a ação "menu" (trocável). Quem está por cima fecha primeiro: menu de contexto → menu do E →
  inventário/fabricação → (jogo livre) abre a pausa; na pausa: confirmação → tela de configurações aberta →
  submenu → volta ao jogo. Ordem garantida pela posição do `MenuPausa` na cena (antes do inventário e do menu do E).
- **Pausa:** `get_tree().paused` (só a campanha solo offline existe): relógio, física/gravidade, movimento,
  necessidades, fôlego, descanso, doenças, incubação, efeitos, fogueiras e temperatura param; nada acumula e a
  retomada não dá salto. Ainda não há NPCs nem inimigos 3D; quando vierem, rodam por quadro e param igual.
  Futuro: co-op online e MMORPG abrem o menu sem pausar (`MenuPausa._deve_pausar()`).
- **Configurações (até a C2):** gráficos (tela de perfis do 02.1), controles (troca de teclas) e escala da
  interface 80–150%, em `PainelConfiguracoes`, usado nos dois menus. A tela de controles saiu da cena de testes
  (abria com ESC); a do benchmark continua como era.
- **Escala nos menus:** a da interface, limitada a 720 px lógicos de altura (1366×768 a 150% fica em ~107%).
- **Confirmação** para voltar ao menu e sair do jogo durante a partida, avisando que a sessão de teste será perdida
  (sem salvamento). A 02.5E troca o aviso por "salvar antes de sair". No menu principal, Sair fecha direto.
- **Créditos** em `data/ui/creditos.json`, só com informação real.

### Diário do sobrevivente (M3D-02.5C3, 10/12/2026; aprovado pelo Victor em 11/12/2026, `1406030`)
- **Base oficial:** "Diário do jogador (tecla J)" (marco 3 do 2D, acima) e o caderno de papel envelhecido das decisões da 02.5.
- **Visual (refino C3B, 10/12/2026; o livro aberto da C3A não foi aprovado, por ser cenográfico demais):** volta à base do primeiro modelo (cabeçalho com o título e a data, categorias à esquerda, a categoria aberta numa folha à direita, rodapé discreto), com acabamento sutil. Moldura de couro escuro quase preto (grão leve, relevo de 1 px, costura quase apagada, sem metal nem ornamento). Navegação num painel rebaixado: cada categoria tem o ícone num selo redondo; a aberta tem fundo âmbar leve, barra dourada e o aro do selo aceso; as futuras ficam apagadas, com a etiqueta "em breve" em pílula. Folha de papel envelhecido com borda levemente ondulada, uma folha por baixo, pautas e margem quase apagadas, uma mancha antiga fraca, riscos finos, o canto dobrado e uma fita marcadora. Títulos com a mesma Barlow (a fonte não muda sem decisão do Victor), com as letras espaçadas e um traço de pena que se apaga. O botão de ação é uma placa de couro escuro; desligado, só o contorno. Tudo desenhado em código (`CapaDiario`, `PapelDiario`), sem arquivo externo.
- **Visual (refinamento artístico, 11/12/2026; substitui o acabamento da C3B, que não foi aprovado):** o alvo é a imagem completa do diário aprovada pelo Victor. Capa de couro envelhecido com moldura de metal gasto e rebites, título claro e a data numa etiqueta de papel, categorias em placas de couro (a aberta em latão), bússola e alça de couro decorando a coluna, a categoria num painel rebaixado com abas em placa. **O papel deixa de ser o fundo de todas as categorias** e fica nos cartões (missão, efeitos, atributos, influências, condições, páginas em branco), com bordas rasgadas e queimadas, fita, clipe e faixa vermelha pintada nos cabeçalhos. Medalhões de ferro e couro no diagrama de atributos. Texturas rasterizadas geradas pelo próprio projeto (`tools/ui/gerar_texturas_diario.gd`, ruído procedural, licença própria, ~1,2 MB), usadas em 9-patch (`TexturasDiario`); textos, valores e estados continuam dinâmicos. Mesma Barlow. Janela de 1180x800 (proporção da referência). **Efeitos dos atributos:** indicadores candidatos (vida máxima, fôlego máximo, capacidade de carga, precisão, resistência à infecção), sem valor nem fórmula aprovada. **Mapa corporal** (Status): cabeça, tronco, braços, mãos, pernas e pés, num tom neutro "sem registro" (nunca "saudável", que seria diagnóstico); dano localizado ainda não existe.
- **Aprovação (11/12/2026):** o Victor aprovou a C3 após o playtest; o visual do refinamento artístico é a direção artística oficial do diário.
- **Atalhos do diário (11/12/2026):** J Missões > Principal, P Personagem > Status, K Habilidades, O Comunidades, L Conhecimento, remapeáveis (versão 6 das teclas; o G continua reservado aos arremessáveis). O atalho abre direto na categoria e na aba inicial, sem lembrar a última página; com o diário aberto, o de outra categoria navega e o da categoria atual fecha. O botão do diário na HUD abre em Missões > Principal. Ações novas nunca tomam a tecla que o jogador já usa em outra ação: ficam sem tecla.
- **Ferimentos localizados (decisão de planejamento, 11/12/2026):** o núcleo entra no **M3D-03**, integrado ao combate e à Medicina, com expansão gradual depois; o mapa corporal do Status é a interface dele. Nada implementado antes do marco.
- **Abas internas e páginas novas (C3C, 11/12/2026):** Missões ganha as abas **Principal | Secundária**, uma lista com grupos recolhíveis (Em andamento, Concluídas) e o **cartão da missão** (papel antigo com fita, canto dobrado, espaço de foto, título, descrição e objetivos). Só o real: a única missão é o objetivo atual da HUD (principal); secundárias, concluídas, fotos e descrições ficam vazias e dizem que chegam no M3D-03. Personagem ganha **Status | Atributos | Influências**. Status: retrato (silhueta neutra), origem, as mesmas barras e condições da HUD, a temperatura e os registros ainda não registrados. **Atributos e Influências são estrutura preparada, não sistema:** diagrama circular, lista com −/+, pontos disponíveis, prévia e Redefinir/Cancelar/Confirmar, tudo sem valor ("—") e desligado. Os nomes são a proposta A10.5 (FOR, DES, CON, AGI, INT, PER), com resumos que só explicam a palavra; as áreas de Influências vêm da referência visual do Victor, provisórias, com as relações vazias. Dados em `data/ui/diario_personagem.json`; atributos definitivos, relações, valores e fórmulas ficam para o sistema RPG (M3D-03).
- **Categorias:** Missões e Personagem funcionam com dados reais; Habilidades, Comunidades e Conhecimento aparecem "em breve", com a página em branco dizendo quando chegam (M3D-03). Anotações não entram sem decisão.
- **Uma fonte só:** Missões lê o objetivo da HUD (`HudJogo.objetivo_atual()`, todas as linhas) e reativa o painel; Personagem usa `EstadoHud.condicoes` (incubação escondida; estágio e horas só com Diagnóstico). Nada de nível, XP, reputação ou progresso fictício.
- **Contrato:** igual ao do inventário (não pausa; o andar continua; ESC e J fecham; rodinha sem zoom; ações de jogo de tecla retidas). Uma tela por vez: diário e inventário se fecham um ao outro. Escala do jogador sem redução; o que não cabe rola.

### Painel DEV e validação geral (M3D-02.5C4, aprovada pelo Victor após o playtest em 11/12/2026)
- **O que é:** ferramenta interna para testar mais depressa, só na build de depuração. Não é o ADS nem o AWE: não edita dados nem o mundo, só chama o que o jogo já tem.
- **Atalho:** Ctrl+F5 (contrato da rev. 2 da 02.5A), remapeável no grupo DEV dos controles. Abre sempre na Visão geral.
- **Acesso centralizado (playtest do Victor, 11/12/2026):** o painel é o acesso às ferramentas DEV da partida. O monitor e o diagnóstico perderam os atalhos próprios (Ctrl+F7/Ctrl+F8), saíram da lista de controles e ligam por botões do painel; continuam na tela depois de fechá-lo. O diagnóstico de áudio do menu principal fica no Ctrl+F8 fixo, só no menu. Ctrl+F6 vale só no laboratório de benchmark (substitui "os gráficos (F6) são do jogador e ficam": na partida, os gráficos estão nas Configurações). Ctrl+F9/F10 seguem reservados para a 02.5E.
- **Travas de teste:** invencível, necessidades congeladas e fôlego infinito, na página Personagem. Começam desligadas, ficam só na memória do personagem (fora do salvamento e das preferências) e mostram um selo no alto da tela enquanto ligadas.
- **Organização:** cinco páginas pelo que existe hoje: Visão geral, Personagem, Inventário, Mundo e Desempenho. Nenhuma página nem botão de sistema que ainda não existe (RPG, combate, missões com progresso, ferimentos localizados, salvamento).
- **Leitura × ações:** cada página separa LEITURA (azul, só lê) de AÇÕES (âmbar, muda o estado do jogo). O rodapé diz o que aconteceu, ou que nada mudou.
- **Segurança:** todos os comandos passam por `AcoesDev`, que confere `Dev.ativo()` em cada chamada e usa só funções do core, com valores nas faixas válidas. Pedido inválido (sem personagem, morto, espécie inexistente) é recusado sem mexer em nada. O que reinicia o personagem pede um segundo clique.
- **Isolamento:** fora da build de depuração, o painel, o monitor e o diagnóstico se removem da árvore ao entrar na partida, os atalhos não fazem nada e os comandos recusam mesmo chamados direto. A lista de controles do jogador não mostra o grupo DEV (C2).
- **Integração:** o painel não pausa o jogo e não é modal. Só usa o próprio atalho e o ESC, que o fecha antes de qualquer outra tela. Com a pausa aberta, ele não abre. Botões sem foco de teclado (Espaço continua sendo pulo); clique e rodinha em cima dele não chegam ao mundo.
- **Visual:** técnico e escuro, Barlow do tema, sem o acabamento do diário. Acompanha a escala da interface do jogador, sem reduzir; o que não cabe rola.
- **Condições de saúde modulares (Victor, 11/12/2026):** lista de condições ativas por personagem (`Condicoes`), no lugar do campo único do 2D.
  - Coexistência: tipos distintos coexistem (várias doenças comuns, doença + infecção vampírica); nenhuma substitui outra por ter chegado depois; reaplicar não duplica; incompatibilidade só por regra explícita (`motivo_incompativel`, e `incompativel_com` nos dados).
  - Cada condição tem o seu prazo, estágio e fim; tratar ou remover uma não mexe nas outras.
  - Efeitos: por tipo, o pior entre as condições (fôlego e velocidade, o menor fator; fome, sede e vida por segundo, o maior). Com uma condição só, o resultado é o de antes. Comida, sol e visão continuam só da infecção.
  - Fins: todas andam primeiro, depois os fins na ordem de aplicação; morto não dispara mais nada; o fim da infecção avisa uma vez.
  - Salvamento: `condicoes` (lista); o `doenca` antigo vira lista ao carregar. O formato definitivo é da 02.5E.
  - Aprovado (Victor, 11/12/2026): reaplicar não duplica nem reinicia o prazo; água suja pode incubar disenteria ao lado de outras condições compatíveis.
  - Provisório: antibiótico numa condição por dose (até a Medicina, M3D-03); vida por segundo pelo maior efeito (até o balanceamento, M3D-03); fins na ordem de aplicação, **sem valor de regra de design**, a revisar na 02.5F com morte, renascimento e morte infectada.
- **Sangue do vampiro (playtest C4, 11/12/2026):** recupera fome e sede (+10 × fonte, até 100) e não mexe no sol. Provisório até as espécies da M3D-03 (Victor): o valor da sede, a sede do vampiro sem cair com o tempo e o humano infectado recuperando só a fome.
- **Princípio de design (Victor, 11/12/2026):** condições poderão provocar outras condições, por regras específicas (por exemplo, uma doença prolongada causar fraqueza; o exemplo não aprova essa relação). As relações serão planejadas com a Medicina, o combate e as condições do M3D-03; nada disso é implementado antes.
- **Desempenho:** fechados, o painel, o monitor e o diagnóstico não rodam nada por frame. Abertos, atualizam a leitura 4 a 5 vezes por segundo, só a da página visível.

### Notas sobre trechos da Parte B que o 3D já não segue
- "1 tile = 64 u, 1 metro = 49,48 u", chunks de 1024 u, `IsoMath`, sprites, `CanvasModulate`: são do motor 2D. No 3D tudo é em **metros**.
- "Uma única cidade da ilha e o entorno" (§12) e os lugares de início e respawn padrão (Q55): revisar quando o mapa menor for aprovado.
- "Teste curto de 3D em ramo separado" (PENDENCIAS do 2D): substituído pelo projeto 3D novo.
- "Sem MMO e sem servidor dedicado por enquanto" ("Marco 3 e o formato do jogo"): substituído em 06/12/2026 pelo modo **Multiplayer — MMORPG**, independente da campanha (A9). O formato da campanha (sala no PC do anfitrião) continua.
- "Apenas uma espécie sobreviverá" (quando aparecer em textos antigos): substituído por **"Apenas uma raça sobreviverá"** (A9).
- "Sem nível de personagem" / "cada habilidade tem o seu nível" / "sem hotbar": substituídos em 07/12/2026 pela progressão RPG (nível, XP, atributos, habilidades, árvores); a hotbar aprovada fica (A10).

## A9. Modos de jogo, MMORPG e guerra das raças (Victor, 06/12/2026; só documentado)
Decisões oficiais de 06/12/2026. Valem sobre a Parte B onde houver conflito. Nenhum sistema de rede, MMORPG ou
cooperativo se implementa agora: o desenvolvimento continua na fundação do jogo e na campanha.

### A9.1 Decisões aprovadas
**Objetivo central: "APENAS UMA RAÇA SOBREVIVERÁ."** Uma raça pode ter várias espécies aliadas. As raças e espécies
oficiais continuam as mesmas (Vocabulário, Parte B); nenhuma nova é criada.

**Modo História (campanha)**
- Campanha narrativa jogada **sozinho ou em cooperativo**, no mesmo modo (não há "solo" e "co-op" separados).
- História, atos, personagens e acontecimentos já definidos continuam (VISAO_DO_JOGO §8).
- Começa humano; as transformações seguem as regras existentes (infecção, mordida do vampiro, ritual).
- Cutscene inicial com o contexto do mundo e o resgate do humano (Toné).
- Missões principais, secundárias e específicas de cada espécie.

**Cooperativo integrado à campanha**
- Começar sozinho; convidar amigos ao criar a campanha ou numa campanha já em andamento.
- Convite pela Steam (ou plataforma compatível) e por **código de convite**.
- Quem cria é o **anfitrião** e hospeda o mundo.
- O código aparece no menu da sessão cooperativa, com botão para copiar; há "Entrar com código".

**Multiplayer — MMORPG** (experiência independente da campanha)
- Mundo online compartilhado; narrativa livre, com missões opcionais e específicas de cada espécie.
- Escolha inicial de **raça e espécie** entre as opções oficiais disponíveis.
- Espécies da mesma raça são aliadas; raças diferentes são inimigas.
- Cutscene inicial própria (contexto do mundo), **sem** o resgate do humano, que é exclusivo da campanha.
- Comércio, construção, invasões, cooperação entre aliados e guerras entre raças.
- **Um personagem por servidor** por jogador; personagens diferentes em servidores diferentes. Personagens,
  equipamentos, habilidades e progresso **não** se transferem entre servidores.
- Infraestrutura, hospedagem, capacidade e modelo comercial: **não definidos**.

**Menu principal:** Modo História · Multiplayer · Configurações · Créditos · Sair.
- **Modo História:** Continuar · Novo jogo · Carregar jogo · Entrar com código · Voltar.
- **Multiplayer:** Continuar · Criar novo personagem · Selecionar servidor · Voltar.
- O que depende de sistema ainda inexistente fica **indisponível** (visível e desligado) até o marco dele.

**Fluxos do MMORPG**
- **Continuar:** bloqueado sem personagem multiplayer; com personagem, abre a seleção com o último personagem
  usado expandido. Não conecta direto ao mundo.
- **Criar novo personagem:** abre a lista de servidores; só servidores onde o jogador ainda não tem personagem;
  depois a criação de personagem, vinculada só àquele servidor. Segundo personagem no mesmo servidor é impedido.
- **Selecionar servidor:** lista de servidores, marcando onde o jogador já tem personagem. Escolhido o servidor,
  abre a seleção de personagem: mostra o personagem, se existir, ou "Criar personagem" (criação vinculada a ele).

**Tela de seleção de personagem do MMORPG** (uma só, compartilhada pelos fluxos)
- Personagem 3D real no centro, com o que tem de fato equipado (roupas, armaduras, mochila, armas, acessórios),
  animações discretas de repouso, fundo da base principal da espécie.
- Topo: informações do servidor escolhido. Coluna direita: os servidores onde o jogador tem personagem; clicar
  expande o personagem dele, clicar de novo retrai; um expandido por vez; trocar de servidor atualiza personagem,
  cenário e informações.
- Informações: nome, raça, espécie, vida, fôlego, fome, sede (ou o equivalente da espécie), infecção e condições
  **conhecidas**, descanso, habilidades e especialização atual. Ex. ilustrativo: "Humano — Médico atirador" (não
  cria classes fixas; níveis e XP passaram a existir em 07/12/2026, A10). Vale a regra de descoberta: estágio e prazo
  só com **Diagnóstico**.
- Botões: **Acordar** (centro, embaixo do personagem; só ele entra no mundo), **Voltar** (canto inferior direito),
  **Criar personagem** (servidor sem personagem). Antes de Acordar o personagem não fica vulnerável no mundo.

**Bases, bosses e guerras** (conceitos anteriores preservados e adaptados)
- Bases de jogadores podem sofrer invasões. Cada espécie tem sua base principal; cada raça, sua **base mestra**.
- Espécies da mesma raça cooperam e pedem reforços.
- Os bosses exigidos de **todas** as espécies da raça precisam cair para liberar o ataque à base mestra, que tem
  boss próprio. O **totem mestre** fica protegido até cumprir os requisitos; destruí-lo **extingue a raça**.
- Objetivo final: restar uma raça.

**Comércio:** mesma raça negocia normalmente nas bases autorizadas; raças diferentes, em **mercados negros** (ou
estrutura equivalente).

**Morte no MMORPG:** renasce; os itens perdidos ficam no **cadáver e na mochila**; inimigos podem saquear; nada se
perde indevidamente nem se duplica; o equipamento perdido não volta sozinho ao personagem renascido.

**Menu ESC e pausa:** campanha **solo offline** pausa o mundo; campanha **cooperativa online** e **MMORPG** abrem o
menu sem pausar. No co-op, o menu ganha depois: convidar amigos, informações da partida, código, copiar código e
quem é o anfitrião.

**Configurações gráficas:** os sistemas atuais continuam. Expansão futura para **Baixo, Médio, Alto, Ultra e
Personalizado**, com ajuste individual de cada recurso (níveis e "Desativado" quando fizer sentido). Nenhuma opção
fictícia ou sem efeito real. Os gráficos continuam nunca mudando sozinhos (A3).

**Arquitetura futura** (nos marcos apropriados, sem antecipar): separar campanha local, co-op hospedado pelo jogador
e MMORPG; autoridade do anfitrião (co-op) e do servidor (MMORPG); sincronizar entidades, combate, inventários,
equipamentos e estruturas; identificação persistente de personagens, servidores, itens e estruturas; persistência de
mundos e personagens; validação de ações; proteção contra trapaça e duplicação; testes de desempenho e escala.

### A9.2 Conceitos anteriores substituídos
- "Sem MMO e sem servidor dedicado por enquanto" → existe o modo **Multiplayer — MMORPG** (futuro, sem marco
  oficial ainda). A sala no PC do anfitrião continua para a campanha.
- "Apenas uma espécie sobreviverá" → **"Apenas uma raça sobreviverá."**
- Co-op como formato do jogo inteiro → co-op é **parte do Modo História**, que também se joga sozinho.
- "Código da sala" → **código de convite** da campanha, mostrado e copiável no menu da sessão cooperativa.

### A9.3 Regras preservadas
- Raças, espécies, características, habilidades, transformações, vantagens e desvantagens (Parte B, Vocabulário e
  Marco 3).
- Campanha: começar humano; a natureza é conquistada ou sofrida no mundo (o "contra o escolha sua raça" vale para a
  campanha); os quatro finais (todos terminam com uma raça só: a cura global devolve todos à forma humana); raça
  extinta; trégua de 2 dias quando o amigo vira; regra do co-op; reputação por jogador; caído e reanimação; morte
  comum e permanente opcional; personagem salvo por mundo.
- ~~Sem nível de personagem; cada habilidade tem o seu nível~~ (substituído em 07/12/2026, A10.3); sem classes fixas.
- Bases por espécie com boss que não renasce, mini bosses que renascem, base-mestra com totem.
- Diagnóstico e descoberta de informações; HUD e inventário aprovados.
- Gráficos nunca mudam sozinhos; perfis atuais (02.1).

### A9.4 Questões pendentes (não decidir sem o Victor)
- **Co-op da campanha:** limite definitivo (até 10 continua como objetivo, a validar); tecnologia de conexão,
  descoberta de sessões e retransmissão; persistência dos personagens convidados; entrada narrativa de quem chega
  numa campanha em andamento; desconexões; transformação e alianças entre os participantes.
- **MMORPG – guerra:** renascimento dos bosses; janelas de invasão; proteção offline; consequências da extinção;
  destino dos personagens extintos; fim ou reinício dos servidores; temporadas ou ciclos de guerra; equilíbrio de
  população entre raças.
- **MMORPG – comércio:** segurança, neutralidade, economia, taxas, NPCs intermediários e onde ficam os mercados negros.
- **MMORPG – morte:** saque entre aliados, o que se preserva das habilidades, locais de renascimento, duração dos
  cadáveres, consequências da extinção da raça.
- **MMORPG – servidores:** infraestrutura, hospedagem, capacidade, modelo comercial.
- **Especializações:** como funcionam e como aparecem na seleção de personagem.

### A9.5 Impactos futuros nos sistemas e marcos
- **02.5C:** menu ESC com a regra de pausa e espaço para as opções do co-op (sem controles falsos); configurações
  só com o que tem efeito real. Requisitos em `PENDENCIAS.md`.
- **02.5D (criação de personagem):** na campanha todos começam humanos; a escolha de raça e espécie é só do MMORPG.
  A criação deve servir aos dois modos sem antecipar o MMORPG.
- **02.5E (salvamento):** "Continuar" e "Carregar jogo" do Modo História; identificação persistente de personagens,
  itens e estruturas (base para o co-op e o MMORPG).
- **02.5F (morte):** a regra do MMORPG (cadáver com itens, saque por inimigos) é outra; a da campanha continua.
- **M3D-04:** personagem 3D real reaproveitado na área de equipamento e, depois, na seleção do MMORPG; presets de
  gráficos crescem para Ultra e Personalizado quando houver recursos reais para ajustar.
- **M3D-06 (rede):** co-op da campanha: convite (Steam/código), entrar numa campanha em andamento, menu da sessão.
- **M3D-07, marco 5 (guerra das raças):** base mestra, totem mestre, bosses de todas as espécies, extinção.
- **MMORPG:** sem marco oficial; precisa de decisão do Victor (A9.7).

### A9.6 Requisitos da M3D-02.5C vindos destas decisões
Ver `PENDENCIAS.md`, seção "M3D-02.5C — requisitos".

### A9.7 Conflitos e lacunas para decisão do Victor
> **Resolvidos pelo Victor em 07/12/2026: ver A10.1.** O texto abaixo fica como histórico.

1. **"Contra o escolha sua raça"** (VISAO §5: a natureza nunca é escolhida num menu) × MMORPG com escolha inicial de
   raça e espécie. Proposta registrada: vale só para a campanha. Confirmar.
2. **Humanos não têm espécie** na tabela oficial. No MMORPG, "raça e espécie" para humano: só "Humano"? Confirmar.
3. **Quais naturezas são jogáveis no MMORPG?** Hoje só Humano e vampiro são jogáveis; Necróticos e Bestiais são
   ameaças e "jogáveis" estão fora do escopo (ROADMAP). Confirmar quais entram e quando.
4. **Fora do escopo do ROADMAP:** "servidor dedicado 24 h" e "PvP fora da guerra das raças". O MMORPG precisa dos
   dois. Mantido fora do escopo atual; falta decidir em que marco o MMORPG entra (os oficiais vão até o M3D-07).
5. **Identidade "sem nível, raridade em cores nem hotbar"** (VISAO §5, "contra os MMOs"): presume-se que vale também
   no MMORPG. Confirmar.
6. **Cutscene para quem entra depois** (VISAO §8: quem entra depois na sala vê a cutscene, com o resgate) × entrada
   narrativa dos convidados em campanha em andamento (pendente). Hoje fica a regra antiga, até a decisão.
7. **"Se o host sai, a sala fecha"** (Parte B) continua; convites para campanha em andamento só com o anfitrião online.
   Confirmar se é isso ou se a campanha deve poder continuar sem ele no futuro.
8. **Raça extinta na campanha** (render-se e transformar-se ou morrer como os últimos) continua; no MMORPG é pendente.
9. **Onde fica o menu principal:** a 02.5C (ESC, configurações) não lista o menu principal. Proposta: o esqueleto
   do menu (com as opções indisponíveis desligadas) na 02.5C ou na 02.5E (quando houver Continuar/Carregar). Decidir.

---

## A10. Progressão RPG, balanceamento e formato do MMORPG (Victor, 07/12/2026; só documentado)
Complementa a A9 e resolve os conflitos da A9.7. Nada disto está implementado; nenhum valor aqui é definitivo.

### A10.1 Resolução dos conflitos da A9.7 (aprovada)
1. **Escolha de raça:** "a natureza nunca se escolhe num menu" vale **só no Modo História** (começa humano, pode se
   transformar). No MMORPG, raça e espécie se escolhem no início, entre as opções jogáveis disponíveis.
2. **Humano** é a espécie única da raça humana (nomenclatura oficial). Raça com uma só espécie disponível: a espécie
   se seleciona sozinha na criação. Sem subdivisões humanas novas.
3. **Espécies jogáveis:** o objetivo futuro se amplia, inclusive Necróticos e Bestiais, preservando a classificação
   oficial. Humano e vampiro continuam a prioridade. Cada espécie é decidida individualmente (gameplay, lore,
   animações, equipamentos, balanceamento); nenhuma é jogável automaticamente.
4. **MMORPG** é uma **fase futura independente**, depois da validação dos sistemas fundamentais e do co-op. Os marcos
   oficiais M3D-00 a M3D-07 ficam como estão; os marcos do MMORPG não têm numeração nem roadmap ainda.
5. **Progressão:** a regra "sem nível nem XP" é substituída pelo sistema da A10.2. A **hotbar** aprovada (1–8 e
   F1–F4) fica. **Sem raridade por cores** por enquanto. **Sem classe fixa** escolhida na criação.
6. **Convidados na campanha:** o resgate inicial fica na narrativa. Quem entra depois recebe uma introdução própria,
   sem reiniciar a história nem repetir a cutscene ao anfitrião. Começando todos juntos, avaliar uma introdução para
   vários participantes. Detalhes narrativos pendentes.
7. **Saída do anfitrião:** fica a regra atual. Ele hospeda; ao encerrar, o mundo é salvo, a sessão co-op termina e os
   convidados são desconectados de forma adequada. Migração de anfitrião e hospedagem dedicada da campanha estão fora
   do escopo.
8. **Extinção na campanha:** ficam a rendição, a transformação permitida ou a morte, os quatro finais e a trégua;
   adapta-se só o que conflitar com "apenas uma raça sobreviverá". No MMORPG, as consequências seguem pendentes.
9. **Menu principal** entra na **M3D-02.5C**, com as estruturas da A9.1. O que depende de criação de personagem,
   salvamento, co-op ou MMORPG fica indisponível até o sistema funcionar. Nada fictício.

### A10.2 Decisões aprovadas (direção geral)
- **Progressão híbrida**, inspirada no conceito de evolução de personagem e classe de Lineage 2, com identidade própria.
  O núcleo é **compartilhado** entre o Modo História (solo ou co-op) e o MMORPG.
- Contempla: nível de personagem; experiência (XP); **pontos de atributo** e **pontos de habilidade** (sistemas
  distintos); aprendizado pela prática e pelo conhecimento; habilidades básicas, ativas, passivas, reativas, técnicas,
  biológicas da espécie e de suporte/cooperação; árvores de habilidades; missões de especialização; especializações
  avançadas e possibilidade de híbridas.
- Sem classe fixa inicial: a especialização se constrói na jornada. Em certos níveis abrem-se caminhos, que podem
  pedir missão, treinamento, conhecimento ou outro requisito coerente com a lore; cumprido, desbloqueia a árvore.
- As árvores obrigam escolhas: ninguém domina todas as especializações ao mesmo tempo. Híbridos ganham versatilidade
  sem necessariamente superar o especialista puro.
- **Habilidades usáveis** reaproveitam no futuro os atalhos **F1–F4** da HUD. Podem ter: requisitos (nível, atributo,
  conhecimento, habilidade anterior, missão), custos (fôlego, recurso específico, materiais), equipamento compatível,
  preparação, recarga, duração, alcance e condições de interrupção. Nem todas usam os mesmos recursos.
- **Balanceamento assimétrico** entre raças e espécies (vantagens, desvantagens, biologia e especializações próprias).
  Humanos competitivos por tecnologia, armas, equipamento, conhecimento, treino e habilidades próprias.
- Poderes fortes têm limites, custos, fraquezas e resposta possível de outras espécies; a origem do sobrenatural é
  coerente com a lore (infecção, mutação). Nível alto **não** torna o veterano praticamente invulnerável a iniciantes;
  equipamento, estratégia, preparo, posição e habilidade do jogador continuam decisivos. Ajustes PvE/PvP separados
  quando necessário.
- **Campanha:** finais narrativos definitivos; nenhum wipe automático. O núcleo de gameplay é compartilhado entre os
  modos sempre que possível; as regras de campanha, co-op e MMORPG ficam separadas.

### A10.3 Conceitos anteriores substituídos
- "Sem nível de personagem; cada habilidade tem o seu nível" (VISAO §5; A9.3) → nível de personagem + XP + pontos;
  o aprendizado pela prática continua como uma das fontes de progressão (coexistem: A10.8, item 1).
- "Contra os MMOs: não há nível, raridade em cores nem hotbar" → há nível; a hotbar aprovada fica; raridade por cores
  continua fora (por enquanto).
- "O diário mostra o progresso sem nível" → o diário continua; o nível passa a existir.
- Ex. da seleção do MMORPG "não cria níveis nem XP" (A9.1) → níveis e XP existem; classe fixa continua não existindo.

### A10.4 Regras preservadas
- Sem classe fixa na criação; sem raridade por cores; hotbar 1–8 e F1–F4 da HUD aprovada.
- Balanceamento atual de vida, fôlego, movimento, carga e sobrevivência: **não muda** com estas decisões.
- Classificação oficial das raças e espécies; nenhuma espécie ou poder novo sem decisão.
- Campanha com finais definitivos, trégua, rendição/transformação/morte; regra do co-op; Diagnóstico e descoberta.
- Os gráficos nunca mudam sozinhos; dados (habilidades, árvores, receitas) em arquivos, nunca em código.

### A10.5 Propostas conceituais (em estudo; não aprovadas como regra)
- **Atributos (proposta inicial):** Força (FOR), Destreza (DES), Constituição (CON), Agilidade (AGI),
  Inteligência (INT), Percepção (PER). Cada espécie pode ter atributos naturais diferentes; o jogador recebe e
  distribui pontos ao evoluir. Definitivos, fórmulas, quantidade de pontos, limites e efeitos: aprovação posterior.
- **Capacidades especiais em estudo:** invisibilidade/camuflagem, invocações, regeneração, barreiras, manipulação de
  energia, habilidades psíquicas e outras manifestações. Não autorizam criar espécies nem poderes específicos.
- **Transformação × progressão (direção proposta):** preservar nível e XP; preservar conhecimentos biologicamente
  compatíveis; adaptar os atributos naturais à nova espécie; desabilitar habilidades incompatíveis; abrir caminhos
  biológicos novos; avaliar missões de adaptação e de especialização depois da transformação. (Combina com o já
  oficial: especializações humanas adormecidas, "eco" na espécie.)
- **MMORPG – formato dos servidores (alternativas):** partidas de duração limitada; persistentes; com wipes;
  organizados em **Eras** (conceito preferido, ainda não decidido). Numa Era, cada servidor vive sua história
  (sobrevivência, reconstrução, conflitos, guerras, extinções); quando restar uma raça, a Era pode se encerrar.
  Wipes, temporadas e reinícios **não** são regras aprovadas e não bloqueiam o desenvolvimento atual.
- **Novo Jogo+** na campanha: só possibilidade futura.

### A10.6 Valores ilustrativos (não usar como definitivos)
- Nível 1 sobrevivente; nível 20 primeira missão de especialização e escolha de caminho; nível 40 especialização
  avançada ou híbrida.
- Caminhos: Médico, Atirador, Engenheiro, Explorador; híbrido Médico atirador.

### A10.7 Questões pendentes (não decidir sem o Victor)
- Fontes de XP e ritmo; atributos definitivos, fórmulas, pontos por nível, limites e efeitos; nível máximo.
- Conversão de atributos, pontos, especializações e habilidades na transformação.
- Lista de habilidades, árvores, caminhos, níveis de escolha e requisitos de cada missão de especialização.
- Proteção contra diferença de nível (PvP e co-op); ajustes PvE/PvP.
- Espécies jogáveis além de humano e vampiro (uma a uma).
- MMORPG – Eras: wipe total ou parcial; reinício do mundo; o que se preserva (personagens, níveis, habilidades);
  legado da conta; títulos, conquistas, recompensas cosméticas; histórico de guerras; eventos ambientais por Era;
  duração dos ciclos; entrada em Eras avançadas; consequências da extinção; rendição e transformação; proteção
  offline; declaração de guerra; janelas de invasão; equilíbrio populacional; outras condições de encerramento;
  hospedagem e capacidade.
- Introdução narrativa dos convidados e versão para vários participantes (A10.1, item 6).

### A10.8 Conflitos da progressão: resolvidos pelo Victor (07/12/2026)
1. **Nível do personagem e nível da habilidade coexistem.** O do personagem é a evolução geral; o da habilidade, o
   grau de domínio. Habilidades podem exigir nível, atributos, pontos, prática, conhecimento e missões. Nem toda
   habilidade tem nível, nem o mesmo máximo.
2. **Sem limite numérico de especializações** por enquanto. O limite natural vem de pontos, requisitos, caminhos das
   árvores e escolhas. Conhecimentos e habilidades básicas de várias áreas são permitidos; ninguém domina todas as
   especializações avançadas ao mesmo tempo; híbridos preservados (versáteis, sem necessariamente superar o puro).
3. **Fontes de XP:** atividades relevantes: missões, exploração e descobertas, combate, bosses e mini bosses,
   aprendizado, fabricação, construção, Medicina, sobrevivência ativa e outras coerentes com a especialização. A
   progressão não se concentra em matar. Reputação e consequências preservadas. Morte de aliado não dá XP por padrão.
   Ficar AFK não dá XP. No futuro: proteção contra exploração, repetição artificial e mortes combinadas entre jogadores.
4. **Sem escala global automática** dos inimigos pelo nível. Ameaças naturais, com dificuldade por região, inimigo,
   evento e contexto; o inimigo comum não fica mais forte porque o personagem subiu. Regiões perigosas acessíveis
   antes da hora (salvo restrição narrativa). Evoluir dá sensação real de melhora. No co-op, níveis diferentes
   dividem o mesmo mundo e as mesmas ameaças. No futuro: ajuste de bosses, invasões e eventos pelo número de
   participantes.
5. **Sem distribuição de atributos na 02.5D**; o escopo aprovado da criação e das origens fica.
6. **Balanceamento atual preservado:** vida, fôlego, movimento, carga, necessidades e características das espécies.
   No futuro, avaliar o status efetivo = atributos naturais da espécie + atributos distribuídos + equipamentos +
   habilidades + condições e modificadores temporários. Nenhuma fórmula ou valor muda agora.

**Ainda pendente (não impede os marcos atuais; decidir no marco indicado):**
- Valores, fórmulas, requisitos e progressão de cada habilidade; curvas e limites de XP; fontes específicas (M3D-03).
- Redistribuição de pontos e troca de especialização (M3D-07 item 1).
- Pontos iniciais livres, atributos vindos da origem ou só por evolução (M3D-03, ao criar os atributos).
- Níveis recomendados, dificuldade das regiões, ajuste por número de participantes (M3D-03 para o Ato 1; M3D-06 co-op).
- Antiexploração de XP (M3D-03 básico; M3D-06 co-op; fase MMORPG para PvP).
- Fórmula do status efetivo (M3D-03, junto dos atributos).

### A10.9 Distribuição nos marcos (aprovada pelo Victor em 07/12/2026)
- **02.5C a 02.5G:** escopo atual, sem progressão RPG. A 02.5C inclui o menu principal.
- **02.5E (salvamento):** formato versionado e com migração, para receber depois níveis, atributos, habilidades e
  especializações. **Sem campos fictícios antecipados.**
- **M3D-03:** núcleo mínimo: níveis, XP, pontos de atributo, pontos de habilidade, aprendizado pela prática e
  primeiras habilidades utilizáveis (F1–F4). **Testes de balanceamento começam aqui**, junto das primeiras
  implementações, sem esperar o M3D-07. Dados em arquivos.
- **M3D-04:** animações e efeitos audiovisuais das primeiras habilidades.
- **M3D-06:** autoridade do anfitrião, sincronização e persistência da progressão no co-op.
- **M3D-07 item 1:** árvores de habilidades, missões de especialização, especializações avançadas e híbridas.
- **M3D-07 marco 4:** habilidades biológicas e relação entre transformação e progressão.
- **M3D-07 marco 5:** balanceamento aprofundado entre raças e espécies.
- **Fase MMORPG:** integração online, PvP, persistência, guerras e sistemas próprios. O formato dos servidores segue
  pendente (Eras preferidas, sem aprovação de wipes, reinícios, preservação, capacidade ou hospedagem) e não bloqueia
  os próximos marcos.
- Arquitetura: estado da progressão serializável em `core/`; operações (ganhar XP, gastar ponto, usar habilidade)
  validáveis por quem tem a autoridade; nada de rede ou abstração antecipada.


## A11. Direção audiovisual e ferramentas (Victor, 08/12/2026; só documentado)
Legenda: **[aprovado]** decisão · **[conceito]** direção conceitual · **[futuro]** proposta sem data.
1. **[aprovado] Referência do menu principal:**
   - a referência é `docs/referencias/3d/11_interface/AFTERKIN_VISUAL_TARGET_MENU_01.png`, válida só para o menu;
   - o fundo da C1 continua como provisório;
   - as opções do menu não mudam;
   - o logo da imagem é o alvo do logo definitivo (K avermelhado, subtítulo, animação mantida), sem implementar agora;
   - a frase "Apenas uma raça sobreviverá" deixa de ser obrigatória na identidade oficial (Victor, 08/12/2026): é opcional no logo definitivo, e o menu atual continua com ela.

   Detalhes em `ESPEC_FUNDO_MENU.md`.
2. **[aprovado em 09/12/2026] Direção artística do gameplay:**
   - **realismo estilizado detalhado**, com o V Rising entre as principais referências gráficas e a identidade
     pós-apocalíptica brasileira preservada (`BIBLIA_DE_ARTE.md`);
   - os protótipos A/B/C, produzidos fora do projeto, **não escolhem mais a direção**: validam intensidades de
     estilização, qualidade gráfica, coerência visual e desempenho dentro dela;
   - **não conflita com a A2:** o realismo estilizado é a direção artística, e o mid-poly é a complexidade da geometria;
     os dois se combinam com PBR, proporções realistas e otimização;
   - a validação técnica acontece nos marcos correspondentes;
   - Bíblia de Arte v1.0 aprovada em 09/12/2026: `BIBLIA_DE_ARTE.md` (realismo estilizado detalhado).
3. **[aprovado] Estratégia do menu:**
   - **A:** o provisório atual;
   - **B:** o vídeo em loop, possível intermediário;
   - **C:** o cenário 3D, preferencial de longo prazo;
   - **[futuro]** vários cenários por região e espécie.
4. **[aprovado] Integração ambiental:** é princípio de arte e de técnica (`DIRECAO_ARTISTICA.md` §10). As ferramentas
   ficam para avaliação no AWE-03.
5. **[conceito] ADS — Afterkin Development Suite** (`ADS.md`):
   - ferramentas modulares sobre a Godot e o Blender: AWE, AAW, ACE, AGE, ASE e AQ;
   - o AWE vira um módulo do ADS, com o plano aprovado (A8) intacto;
   - operações reutilizáveis para o Claude (`place_asset`, `validate_world`...), com contratos a definir;
   - cada ferramenta só quando houver necessidade concreta.
6. **[aprovadas em 09/12/2026] Skills do Claude Code** (no repositório, em `.claude/skills/`; regras comuns em `SKILLS_ARTE.md`): `afterkin-diretor-de-arte`, `-auditor-de-arte`, `-auditor-3d`, `-auditor-ui` e
   `-diretor-de-audio`, depois da Bíblia de Arte. A aprovação final é sempre humana.
7. **[aprovado] Hardware e metas mantidos** (A3, `PADRAO_TECNICO.md` §5). A qualidade se valida na Godot; imagem
   conceitual não prova desempenho.
8. **[aprovado] Referência do gameplay e da HUD** (08/12/2026):
   - A referência é `docs/referencias/3d/11_interface/AFTERKIN_VISUAL_TARGET_GAMEPLAY_01.png`.
   - Vale para acabamento gráfico, realismo, materiais, iluminação, vegetação, integração ambiental, identidade e estética
     da HUD.
   - **Não** valem: a câmera da imagem (a isométrica aprovada continua), mecânicas, valores, missões, equipamentos e
     atalhos ilustrativos.
   - **Direção de produção** (detalhe na Bíblia de Arte):
     - fonte high poly quando preciso; final mid/high poly otimizado por categoria;
     - PBR, retopologia, bake, LOD e colisão simplificada;
     - validação técnica e de desempenho.
9. **[aprovado] HUD revisada pela referência** (aguarda o playtest; `PENDENCIAS.md`):
   - Layout:
     - retrato e barras no canto superior esquerdo;
     - minimapa, relógio (cápsula com fase e hora; temperatura embaixo) e objetivo à direita;
     - o dia não fica fixo: "Dia N" aparece no alto, no centro, e some em ~15 s, ao entrar na partida e quando o dia vira;
     - barra de acesso rápido vertical no canto inferior esquerdo;
     - atalhos no centro;
     - equipamento e F1–F4 no canto inferior direito.
   - **Teclas** (invertidas pelo Victor em 09/12/2026, versão 5 das teclas): Inventário **I**, Fabricação **B**, Mapa M, Diário J; **Tab livre**; Beber sangue foi de B para **V**,
     por conflito (provisório e remapeável na tela de controles).
   - **Acabamento final** (08/12/2026, aprovado o layout): cores mais vivas nas barras, tipografia própria da HUD
     (Barlow Semi Condensed, SIL OFL 1.1; Regular, Medium e SemiBold) e nível integrado ao retrato.
   - **Aprovada pelo Victor em 08/12/2026:** esta HUD é a referência funcional e visual (substitui o layout da 02.5A).
     Paleta e tipografia registradas na Bíblia de Arte (`BIBLIA_DE_ARTE.md` §9).
   - **Minimapa:** Norte fixo no topo por padrão (mapa, rumos, marcadores e seta na mesma referência geográfica:
     Norte = -Z, Leste = +X). "Acompanhar câmera" fica como opção em Configurações; a definitiva vai para JOGO, na C2.
   - A barra de acesso rápido começa expandida em toda partida, salvo a preferência "mostrar ao iniciar" (categoria
     JOGO da C2). Minimizar ou fechar vale só para a partida.
   - A engrenagem abre as configurações; o ESC mantém a hierarquia.

---

# PARTE B — Documento de decisões do 2D (anexado sem cortes)

# Afterkin — Decisões de design (validação do GDD, 16/11/2026)

Resultado da entrevista de validação do `docs/GDD_AFTERKIN.md` (perguntas Q1–Q34).
**Quando este documento e o GDD discordarem, vale este documento.** O GDD continua como visão de longo prazo.

---

## 1. Experiência central
**"Humano à beira de virar monstro."** Você começa humano; o mundo tenta te transformar (mordida, tentação, pacto);
você decide resistir ou aceitar, e o que fazer com o que se tornou. Sobrevivência é a base; a transformação é o
drama que a atravessa. (Q1)

## 2. Core loop — a incursão (30–60 min)
> Preparar no abrigo → sair com um objetivo (rumor, recurso, cura) → explorar/vasculhar com o risco subindo
> (barulho, peso, hora, sede, ferimentos, infecção) → **decidir quando voltar** → processar (fabricar, aprender,
> trocar, consertar) → o mundo responde (reputação, cerco, nova oportunidade).

A decisão repetida é **"forço mais um prédio ou volto?"**. Como vampiro, o loop se inverte: sai à noite, volta
antes do sol, caça sangue. Todo sistema novo precisa dizer como alimenta ou tensiona essa decisão. (Q16)

## 3. Loops secundários
- **Dia e noite em 6 fases** (Q17, Q27), dia de ~40 min reais (valores em `@export`):

  | Fase | Horas | Efeito |
  |---|---|---|
  | Madrugada | 0–5 | escuro máximo, frio, vampiros e ratos no auge, som vai mais longe |
  | Amanhecer | 5–7 | vampiros voltam para casa, neblina reduz a visão, janela segura do humano |
  | Manhã | 7–12 | mais seguro, NPCs ativos, comércio aberto |
  | Tarde | 12–16 | calor: sede mais rápida, correr cansa mais, o sol queima mais o vampiro |
  | Tardezinha | 16–19 | luz baixa, sombras longas, a comunidade fecha os portões, vampiros acordam |
  | Noite | 19–24 | humano com visão curta e lanterna que denuncia; expediente do vampiro |

  "Física real" = ângulo do sol/sombras, luz ambiente, temperatura (sede e stamina), alcance de visão e de ruído,
  rotina dos NPCs. Sem estações nem latitude no MVP.
- **Escambo** (Q22, Q30): sem moeda. Valor base inverso à escassez
  (sucata < madeira < comida < minério < água limpa < antibiótico < munição); **saturação** por NPC (estoque que se
  recupera com os dias); **demanda** variável por NPC/comunidade, anunciada por rumores. Vampiros trocam sangue,
  artefatos e informação.
- **Comunidade e rumores** (Q15, Q23): reputação abre acesso; rumores marcam uma *região*, não um ponto;
  cadeias de especialização com 3–4 passos, cada um pedindo escolha ou habilidade; rumores vampíricos só com afinidade.
- **Especialização** (Q19): no máximo 2, sem desaprender no MVP.
- **Dilema da infecção** (Q9, Q10): ~2 dias de jogo (~80 min reais) com estágios; os estágios do meio dão poderes
  e custos (tentação); ponto sem volta no último; cura cara (antídoto do ninho ou mestre de Medicina com reputação);
  pacto como caminho deliberado, com termos melhores. A transformação é permanente no MVP.
- **Base e cercos** (Q14): cercos noturnos atraídos por barulho, luz e tempo no território; abrigo do sol obrigatório
  para o vampiro; ponto de respawn.

## 4. Por que o jogador continua
A pergunta "quem eu vou me tornar?" e a tentação concreta da infecção; o **diário** que torna o progresso visível sem
nível (Q24); os três desfechos com o Ancestral (Q31); rejogar com outra origem/especialização/natureza.

## 5. Identidade do personagem
Três eixos sem sobreposição: **Origem** (o que você era) · **Especializações** (o que aprendeu) ·
**Natureza** (o que se tornou). Ex.: *"Enfermeira, Medicina + Furtividade, Vampira que serviu o Ancestral"*.

## 6. Diferencial
- vs. DayZ/Zomboid: a sobrevivência tem arco; a infecção é escolha com tentação; virar monstro abre um segundo jogo.
- vs. Perfect World/MMOs: sem nível, sem raridade em cores, sem hotbar; poder = o que você sabe, carrega, é e conhece.
- vs. "escolha sua raça": a natureza é conquistada ou sofrida no mundo, nunca escolhida num menu.

## 7. O que fica do GDD
Começar humano; especializações aprendidas no mundo (máx. 2); transformação por requisito + afinidade + oportunidade;
dois caminhos para o vampiro (mordida e pacto); ficar humano é válido e nenhuma natureza é "a melhor"; reputação por
facção; crafting central; Ninho Vampírico e Vampiro Ancestral; mundo existente evoluído; território por risco em vez
de nível; dados em tabelas.

## 8. O que muda
| GDD | Decisão |
|---|---|
| Profissão escolhida (§4, §51) | **Origem** (Q5, Q18, Q28): Policial (pistola + poucas balas; comunidade confia mais), Mecânico (ferramentas; conserta com menos peças), Enfermeiro(a) (bandagens + antibiótico; vê o estágio das doenças), Mestre de Obras (martelo, pregos, tábuas; estruturas mais baratas e resistentes, conserta a base mais rápido) |
| Nível e XP (§43) | **Eliminados** (Q4): progresso = conhecimento, equipamento, natureza e relações |
| Loop de 13 etapas (§47) | Loop de incursão (Q16) |
| Raridade Comum→Lendário (§23) | Condição/durabilidade + qualidade de fabricação + poucos artefatos com nome e história; anel/colar só para artefatos (Q13) |
| Combate com habilidades (§19) | Letal e evitável: poucos golpes matam, stamina limita, barulho atrai, armas de fogo raras e barulhentas, esquiva e bloqueio simples; 2–3 habilidades por especialização, 1–2 por natureza (Q12) |
| Missões (§40) | Rumores + cadeias curtas de especialização (Q23) |
| Morte | Humano sem infecção: respawn na base, mochila fica no corpo. **Morreu infectado: acorda transformado** pelo caminho ruim. Permadeath como modo opcional (Q7) |
| Sobrevivência (§36) | Humano: fome, **sede**, stamina, vida, doença. Vampiro: **sangue** no lugar de fome e sede, mais exposição ao sol (Q20, Q29) |
| Sede | Água parada perto e contaminada; rio/cachoeira limpo mas longe e exposto; ferver exige fogo (luz e barulho); garrafa/cantil limitam a carga; sede cai mais rápido que a fome e acelera no calor e na corrida (Q29) |
| Infâmia (§14) | Adiada para quando houver PvP; no MVP crimes contra NPCs baixam a reputação humana e sobem a vampírica (Q15) |
| Bônus de construção da raça humana | Passa para a origem Mestre de Obras (Q28) |
| Raças na tela inicial (código) | Removidas; F9 fica só como debug (Q3) |

**Kits das origens não dão vantagem grande** (17/11/2026): armas e equipamentos bons se conseguem no mundo ou se
fabricam. A pistola do Policial no marco 1 é provisória, só para testar o barulho do tiro; os perks do Mecânico
(fabricar com menos sucata, veículo gasta menos combustível), do Mestre de Obras (abrigo e totem mais baratos e
resistentes) e do Enfermeiro(a) (vê estágio e tempo das doenças) também são provisórios até existirem durabilidade e
comunidade.

**Origem × Engenharia** (Q28): a origem constrói a estrutura (parede, porta, chão, teto); a Engenharia faz funcionar
(armadilhas, gerador, luz UV, alarme, torre).

**Especializações do MVP** (Q19): Medicina (médica da comunidade; caminho da cura), Engenharia (mecânico da
comunidade; defesas para os cercos), Furtividade (território vampírico; exige reputação vampírica para humanos).

**Vampiro** (Q11): o balanço é por **troca de acesso**, não por números iguais. O território vampírico vira refúgio
(comerciantes, mestre exclusivo, áreas novas), o dia se inverte, a comunidade humana fecha as portas.

**Ancestral** (Q31): **matar** (humano ou vampiro rebelde; luz UV, fogo, estaca, entrar de dia), **servir** (vampiro
ou humano com pacto; vira vassalo, a comunidade humana passa a sofrer cercos), **substituir** (vampiro com reputação
alta; os vampiros da região obedecem e os humanos te veem como inimigo). Sem tela de fim: a região muda e fica no diário.

**Ninho** (Q25): prédio grande feito à mão dentro do mundo (igreja ou hospital com subsolo); cheio de vampiros
dormindo de dia, perigoso à noite.

**Infecções do MVP** (Q21): só a mordida vampírica transforma. Zumbi e rato causam doenças curáveis que matam se
ignoradas (morte comum). A arquitetura infecção → natureza fica genérica.

**Veículos** (Q26): ficam como estão, com combustível escasso, sem sistemas novos no MVP.

## 9. Descartado / adiado
- Descartado: nível e XP; escolha de raça no início; raridade em cores com atributos sorteados.
- Adiado (pós-MVP): multiplayer, PvP, estados de envolvimento, infâmia separada, guildas, economia entre jogadores,
  Bestiais, Necróticos, Profanos, estações, novos sistemas de veículos, as outras 15 cidades como conteúdo.
- *(23/11/2026: o co-op de 1 a 10 virou o formato do jogo; ver "Marco 3 e o formato do jogo" no fim.)*
- Aspiração da Fase 3 (Q2): co-op com host e depois PvP. Regra: não pagar nada de rede agora, mas manter o estado do
  jogo serializável e centralizado.

## 10. O que falta no código
NPCs humanos com diálogo e rotina (a maior lacuna); rumores; escambo; reputação; sede e fontes de água; fases do dia
com temperatura; origens; especializações e mestres; infecção com tentação e ponto sem volta; loop do vampiro
(sangue, abrigo diurno, território); diário; prédio-ninho e Ancestral; cercos; armas de fogo, esquiva e bloqueio;
log de eventos para playtest.

## 11. Primeira hora (Q32)
Acorda num abrigo improvisado com o kit da origem → fome, sede e um bilhete com rumor levam à comunidade (10–15 min) →
a comunidade fecha os portões na tardezinha; quem não se preparou passa a primeira noite fora → na primeira ou segunda
sessão o jogador vê o território vampírico e ouve o rumor da cura antes de ser mordido. Sem pop-ups: só dicas
contextuais curtas na primeira vez que algo acontece.

## 12. MVP: 6 marcos com playtest (Q6, Q33, Q34)
Uma única cidade da ilha e o entorno, single-player. *(23/11/2026: o jogo passa a ser co-op de 1 a 10, e os marcos
4–5 mudam com a guerra das raças; ver "Marco 3 e o formato do jogo" no fim.)*

1. **Incursão humana**: o loop sair → arriscar → voltar é divertido sozinho? (fases do dia, sede e fome, fim do XP, origens)
2. **Comunidade e rumores**: o jogador quer voltar e se relacionar? (NPCs, escambo, reputação, uma especialização).
   A partir daqui, 5–10 testadores externos, log local de eventos e exportação do diário.
3. **Dilema da infecção**: o jogador hesita, sente tentação, a decisão pesa? (estágios, cura, morte infectada, diário)
4. **Vida de vampiro**: o loop invertido é um segundo jogo? (sangue, sol, território vampírico, Furtividade)
5. **Ninho e Ancestral**: o clímax fecha a trajetória? (prédio-ninho, chefe, três desfechos)
6. **Base e cercos**: a base cria tensão? (construção, Engenharia, cercos, Mestre de Obras)

Se o marco 1 não for divertido, nada depois salva o jogo.

---

## Riscos
1. NPCs e diálogo são caros (arte, escrita, rotina); uma comunidade vazia esvazia reputação e especializações.
2. Arte: faltam sprites de NPCs, marcas da infecção e o Ancestral.
3. Vampiro inferior ao humano: se a troca de acesso não compensar, a mordida vira só castigo.
4. Incursão repetitiva: a cidade gerada precisa de locais feitos à mão com densidade de decisões.
5. Escambo virando grind: calibrar a saturação no playtest.
6. Sede e fome como tarefas domésticas: precisam gerar escolhas, não manutenção.
7. A ambição do MMO voltar antes da hora.

## Hipóteses a validar
- ~80 min de infecção dão tempo para hesitar sem irritar.
- Provar os poderes nos estágios do meio cria tentação real.
- Os diários contam histórias diferentes (métrica do GDD §67).
- O jogo de pressionar a sorte, sozinho, já prende no marco 1.
- Dia de ~40 min com 6 fases tem o ritmo certo para incursões de 30–60 min.

## Em aberto
1. **Linhagem/legado**: um novo personagem herda mundo, base e rumores do anterior? Decidir no marco 3.
2. ~~**Peso da mochila**~~ — decidido: 35 kg (era 25; subiu e os itens ficaram ~40% mais leves depois do primeiro playtest); acima disso, até −50% de velocidade, o dobro de fôlego e +80 de ruído andando (marco 1, etapa 4).
3. **Receitas por especialização**: definir no balanceamento de cada marco.
4. **Cura do vampirismo**: conteúdo tardio, fora do MVP.

---

## Ajustes do playtest do marco 1 (17/11/2026)

1. **Onde você estava quando tudo começou** (escolha depois da origem): escolhe-se o **lugar** — Porto Atlântico,
   Baía Dourada, São Jorge, Vila Nova da Serra, Vila das Roças ou o Acampamento Santuário do Sol — e o **prédio é
   sorteado** a cada partida: uma casa ou um prédio de apartamentos qualquer dentro dele (pode ser perto de um ponto
   de interesse, mas nunca dentro de hospital, mercado, delegacia, farmácia, oficina, posto etc.). Motivo: nascer
   dentro do hospital entregaria o melhor loot sem incursão. Padrão: Porto Atlântico; Mestre de Obras, acampamento.
   A tela dessa escolha mostra o **mapa** com os nomes e os ícones dos locais (a casa não tem ícone).
2. **Começo seguro**: dentro do prédio escolhido, às 08:00, sem inimigos lá dentro. O perigo está do lado de fora.
3. **Mapa do mundo** (M, no meio da tela; o minimapa fica com um tamanho só, área pequena ao redor):
   - nomes de cidades e vilarejos visíveis desde o início;
   - **acampamentos começam como "?"** numa cor própria ("Local desconhecido" na legenda); ao chegar perto,
     "Local descoberto: Acampamento ...". O acampamento onde você começou já vem descoberto;
   - terreno e ícones aparecem conforme você passa perto ou entra (e, no marco 2, por rumores);
   - ícones: hospital, farmácia, supermercado, delegacia, posto, oficina, escola, igreja, restaurante (novo tipo de
     loja), acampamento, vilarejo, cidade, você, totem e abrigo; **NPC principal** reservado para o marco 2;
   - marcador próprio: clicar no mapa para marcar um ponto.
4. **Nomes e categorias** dos lugares (cidade grande, cidade, povoado, vilarejo, acampamento, local especial) em
   `MundoGen.AREAS`, `VILAREJOS` e `ACAMPAMENTOS`; categorias provisórias, sujeitas a mudança.
5. **Começo guiado**, sem travar o jogo (compatível com a Q32): prólogo de 2–3 telas escrito para a combinação local
   + origem (pode pular) e uma lista de **primeiros passos** na voz do personagem (água → juntar coisas → fogo →
   ferver → lugar seguro antes de escurecer → sobreviver à primeira noite), com dica de tecla só na primeira vez.
   Opção de pular e chave no menu. A lista vira a primeira página do diário (Q24, marco 3).
6. Ordem: nomes → início → prólogo e primeiros passos → mapa.

---

## Marco 2 — Comunidade e rumores (entrevista a partir de 18/11/2026)

### Rodada 1 (Q35–Q38)
- **Q35. Rede de comunidades, não uma só.** Os acampamentos têm comunidades menores e os vilarejos, maiores; as
  **cidades são zona perigosa de exploração**, com sobreviventes soltos que o jogador pode ajudar, roubar ou matar.
  Cada comunidade pode ter um forte (agricultura, caça, pesca...) e sempre tem guardas.
  - **Comunidades:** vilarejos **Vila Nova da Serra**, **Vila dos Pescadores** e **Rancho do Cânion**; acampamentos
    **Lago da Águia**, **Santuário do Sol** e **Mangue Vermelho** (o **covil dos Assassinos**: saqueiam a cidade e
    atacam quem está explorando; ameaça humana de dia, que ocupa o lugar da infâmia adiada).
  - **As comunidades se comunicam:** rumores de uma apontam especialistas, necessidades e conflitos de outra (ex.: no
    acampamento X falam de um mestre de Medicina no vilarejo Y, que por sua vez precisa de um mecânico do acampamento
    Z). Relações entre comunidades (parcerias, acordos, conflitos de interesse) mudam com os eventos e com o que o
    jogador faz, no espírito de roleplay. Os especialistas podem estar numa comunidade ou noutra.
  - **Conteúdo em camadas, sistema completo:** comunidades, NPCs, relações, rumores e diálogos ficam em **arquivos
    de dados**, para que uma comunidade nova seja só escrever dados.
    - **2a** (vai para o playtest): um vilarejo e um acampamento completos, ligados por uma parceria em aberto (o
      mestre de Medicina numa, a necessidade na outra), mais 2–3 tipos de sobrevivente errante na cidade.
    - **2b**: Mangue Vermelho (Assassinos) e as demais comunidades.
- **Q36. 5–10 NPCs com nome por comunidade** (mais figurantes sem diálogo), podendo crescer no futuro.
- **Q37. Árvore de diálogo** para os NPCs principais, com condições (reputação, hora, rumores conhecidos, origem) e
  consequências (reputação, novos rumores, relação entre comunidades); figurantes só com falas curtas.
- **Q38. Especialização do marco 2: Medicina** (prepara a cura do marco 3).

### Rodada 2 (Q39–Q42)
- **Q39. Etapa 2a: Vila dos Pescadores + Acampamento Santuário do Sol.** É só o ponto de partida para testar.
  **O objetivo é um ecossistema vivo**, não roteiro fixo: as comunidades têm necessidades e decidem sozinhas (ex.: alguém
  volta ferido da cidade, o acampamento não tem quem saiba Medicina → vão buscar ajuda na comunidade que tem médico →
  depois tentam aprender Medicina, fazer parceria etc.). A parceria inicial da 2a é só a primeira situação; as
  seguintes nascem da simulação.
- **Q40. Reputação por testemunha e boato.** Cada NPC **lembra o que viu ou ouviu** de você, dentro ou fora da comunidade.
  Ninguém viu = ninguém sabe (matar alguém sem testemunha não afeta a reputação; se uma testemunha escapar, ela conta).
  O NPC espalha o que sabe na comunidade dele, e a **reputação da comunidade** (−100 a +100) sobe ou desce conforme o
  boato corre; a **reputação humana geral** leva esses boatos às comunidades aliadas, com atraso e mais fraco.
- **Q41. Escambo em duas colunas + balança:** mochila de um lado, estoque do NPC do outro, itens arrastados para o meio;
  a balança diz "aceita / quer mais / recusa", sem números de preço (valor por escassez, saturação e demanda, Q22/Q30).
- **Q42. Sobreviventes soltos na cidade:** pedem ajuda, trocam, podem ser ameaçados/roubados/mortos, alguns são hostis
  (saqueadores; na 2b, Assassinos) e **alguns estão em combate**: ajudar rende agradecimento, recompensa, reputação por
  boato e até **convite para uma comunidade ou clã**; o jogador também pode **convidar** sobreviventes para uma
  comunidade ou clã.

### Rodada 3 (Q43–Q46)
- **Q43. Simulação abstrata longe, real perto.** Cada comunidade tem membros, habilidades, estoque, necessidades e
  relações; a cada hora de jogo decide ações (expedição, pedir ajuda, trocar, aprender) e sorteia o resultado com
  risco. Perto do jogador, os NPCs aparecem e agem de verdade (caravana na estrada, grupo saqueando um prédio).
- **Q44. NPCs com nome morrem de vez, e a comunidade se refaz:** sente a perda (habilidade, estoque, relações) e com o
  tempo acolhe errantes. Se o mestre de Medicina morre, a Medicina some dali até alguém aprender.
- **Q45. Convidar = encaminhar o sobrevivente para uma comunidade** (ela cresce, você ganha reputação lá).
  Companheiros que te seguem e um clã próprio ficam para o marco 6, com a base.
- **Q46. Arte dos NPCs: o Victor traz folhas de sprite novas**; eu preparo recorte e animações. Até chegarem, os NPCs
  usam o humano atual como provisório.

### Rodada 4 (Q47–Q50)
- **Q47. Rumores chegam por todos os canais:** conversa com NPCs (o que ele conta depende da reputação e do que ele viu
  ou ouviu), conversas ouvidas entre NPCs, bilhetes no loot e mural de recados em cada comunidade, e rádio
  (transmissões de outras comunidades em certas horas).
- **Q48. A cadeia para aprender Medicina nasce da necessidade:** o mestre pede coisas ligadas ao que a comunidade dele
  precisa naquele momento (remédios do hospital, salvar um ferido, trazer um livro), escolhidas pela simulação;
  exige reputação mínima para começar.
- **Q49. Na comunidade onde é bem-vindo, o jogador pode:** dormir em segurança com os portões fechados, usar a
  estrutura (fogueira, água limpa, bancada, enfermaria; pagando ou por reputação) e trabalhar por reputação (vigiar o
  portão, ajudar na pesca/roça). Baú próprio na comunidade: não.
- **Q50. Escrita:** Claude rascunha os NPCs (nome, história, personalidade, falas) num arquivo de dados legível e o
  Victor revisa, corta e aprova.

### Rodada 5 (Q51–Q54)
- **Q51. Comunidade não é ponto de respawn.** Ao morrer, abre uma **tela de respawn com o mapa ao lado** (como a tela
  de início, sem escolher a origem de novo) para escolher entre as **camas que o jogador construiu** e os **pontos de
  respawn padrão do mapa**. A mochila continua ficando no corpo.
- **Q52. Reputação muito baixa:** portão fechado (só se fala pelo portão), trocas piores e mestres que não ensinam;
  **redenção possível** (tarefas, presentes, ajudar aliados; o boato bom também corre). Sem caçada/hostilidade ativa
  das comunidades no marco 2.
- **Q53. A origem muda só falas e opções** do diálogo (o Enfermeiro oferece ajuda médica, o Policial usa a autoridade)
  e a primeira impressão; sem bônus fixo de reputação.
- **Q54. Para os testadores:** arquivo de eventos automático em `user://` (mortes, trocas, reputação, tempo em cada
  lugar), botão para exportar o diário da partida em texto e uma ferramenta de resumo visual (mapa de mortes, rotas,
  tempos) que lê esses arquivos.

### Rodada 6 (Q55–Q56)
- **Q55. Pontos de respawn padrão = os lugares de início** (casa sorteada dentro do lugar). **Onde há comunidade não é
  ponto de início nem de respawn**: o jogador precisa ir até ela e descobri-la. **Lugares de início (18/11/2026):**
  Porto Atlântico, Baía Dourada, São Jorge, Cruz das Almas, Cruzeiro e Areal (saíram Vila Nova da Serra, Vila das
  Roças e o Acampamento Santuário do Sol). Lugar sugerido por origem (só pré-seleção): Policial → Porto Atlântico, Mecânico → Areal, Enfermeiro(a) → Baía Dourada, Mestre de Obras → Cruz das Almas. O Areal ganhou
  um quarteirão de casas ao lado da oficina para ter onde nascer.
- **Q56. Cama: fabricar e colocar** (tábuas + pano/colchão do loot), dentro de um lugar coberto; pode haver várias; o
  Mestre de Obras faz mais barato; no marco 6 pode ser destruída num cerco.
  - Implementação (valores provisórios): receita 6 madeira + 3 panos (pano no guarda-roupa e na cômoda); monta-se
    dentro de um prédio ou do abrigo; até 5 camas; E perto dela recolhe. Ao morrer, a mochila inteira fica no chão
    (aparece no mapa como "M") e abre a tela de respawn; renasce com vida cheia, fome e sede em 70, sem doença e de
    mochila vazia.
- **Cansaço e cama** (pedido de 18/11/2026): E na cama abre um menu (sem pausar o jogo; fecha ao se afastar) com **Deitar e descansar** (o tempo corre normal,
  o descanso volta aos poucos; mexer-se levanta), **Deitar e dormir** (passam 6–7 h de jogo, descanso 100%; fome e
  sede caem no ritmo do sono, 60%) e **Recolher**. Com inimigo acordado a menos de 14 m não dá para deitar; com
  descanso acima de 90 você "não está com sono". O **descanso** (100 = descansado) cai ~5 por hora acordado (+60%
  correndo) e limita até onde o fôlego recarrega: ≥70 → 100%, ≥50 → 80%, ≥30 → 60%, ≥15 → 40%, abaixo → 15%
  ("esgotado"). Na cama, volta ~14 por hora. Valores provisórios, para o playtest.

### Etapa 3 — como ficou (provisório até o playtest)
- Cada comunidade é um arquivo em `data/comunidades/<id>.json`: nome, local (vilarejo/acampamento do mapa), forte,
  horário do portão e os NPCs (nome, papel, habilidades, casa e rotina por fase: casa, portão, fogueira, praça ou
  trabalho), mais figurantes. Nomes ainda provisórios: a etapa 4 escreve os personagens.
- **Vila dos Pescadores** ganhou muro de paliçada com um portão de ferro em cada ponta da rua e uma fogueira na
  praça; as roças ficam do lado de fora. O **Santuário do Sol** usa a cerca e o portão que já tinha.
- **Portões das comunidades: abrem às 6h e fecham às 18h**, sozinhos (o jogador não mexe neles; fora do horário a
  dica diz "fechado até de manhã"). Pedir para entrar fica para a etapa 12 (reputação e portão).
- Dentro das comunidades não nascem inimigos nem moradores-monstro nas casas.
- Os NPCs aparecem quando o jogador chega a ~100 m da comunidade e somem a ~145 m. Quem está "em casa" na
  madrugada e à noite entra e dorme (some até a rotina mudar). E num NPC: por enquanto, uma fala curta pelo papel.

### Etapa 4 — personagens (aprovados em 18/11/2026)
- **Vila dos Pescadores:** Dona Iracema (líder), Toné (guarda do dia), Neide (guarda da noite), Seu Valdir
  (comerciante), Dr. Heitor (médico, mestre de Medicina), Jajá (pescador) e Dona Marlene (pescadora, mãe do Jajá).
- **Santuário do Sol:** Caio (líder), Rosa (guarda), Seu Bento (caçador), Tati (catadora) e Guga (ferido, irmão da Rosa).
- Fichas completas em `data/comunidades/*.json`; o tom: gente comum, desconfiada, fala curta, sem palavrão pesado.
- Respostas do Victor: os humanos dizem **"os da noite"**, não "vampiro"; **Neide** mantém o lenço no pescoço (gancho
  do marco 3); **Seu Valdir** troca com os Assassinos (gancho da 2b); o **portão da primeira noite** (Dona Iracema
  deixou o irmão do Caio do lado de fora) é o conflito central; o **Guga pode morrer** se ninguém ajudar;
  7 + 5 personagens bastam para o playtest. O tremor do Dr. Heitor fica como o motivo de ele precisar de aprendiz.
- A Dona Iracema chama o jogador de "meu filho" ou "minha filha" conforme o personagem: o jogo precisa saber o
  gênero do personagem (pendência 4b).

### Etapa 5 — diálogo em árvore (provisório até o playtest)
- **Criação do personagem** pergunta "Você é: Homem / Mulher"; as falas usam a forma certa (`{filho/filha}` no texto).
- **Conversas** em `data/dialogos/<comunidade>.json` (uma árvore por NPC) e **rumores** em `data/rumores.json`.
  Condições: reputação na comunidade, fase do dia, origem, gênero, flags, rumores conhecidos, já ter conversado,
  ter um item. Efeitos: reputação, flags, rumor anotado, dar/pedir item, abrir as trocas (etapa 7).
- A janela de conversa fica embaixo, **sem pausar o jogo**: o NPC para e olha para você; respostas por clique ou
  teclas 1–9; afastar-se, ESC ou "Até mais" encerra. Figurantes continuam só com uma fala curta.
- Primeiras conversas dos 12 personagens escritas (90 falas, 11 rumores). Faixas de reputação usadas: 15 (já te
  conhecem) e 35 (confiam em você). A parceria do médico já anda pelas conversas: Guga pede → Dr. Heitor explica as
  três saídas → Dona Iracema aceita ajudar se o Caio pedir → o Caio aceita por orgulho ferido ou pelo recado.
- A reputação, por enquanto, é um número por comunidade mexido pelas conversas; a etapa 6 a liga a testemunhas e
  boatos.

### Etapa 6 — reputação por testemunha e boato (valores provisórios)
- **Atos que contam:** furto (vasculhar qualquer coisa dentro de uma comunidade: −8), agressão a um morador (−15),
  assassinato (−45) e defesa (matar um monstro a até 15 m do muro: +4). As conversas continuam mexendo na hora.
- **Quem viu:** NPC acordado, no alcance em que um inimigo te veria (luz, noite, lanterna, postura) e no mesmo
  ambiente (os dois na rua ou no mesmo prédio). Furto de noite numa casa: o morador que dorme ali acorda e vê
  (60%). O jogador é avisado ("Seu Valdir e Dona Iracema viram você mexendo no que é dos outros"); se ninguém viu,
  nada acontece.
- **Boato:** a testemunha conta 1–2 h de jogo depois; aí a reputação da comunidade muda e todos passam a lembrar
  ("ouviu"). Se a testemunha morrer antes, o boato morre junto. Depois viaja: aliadas em ~12 h com metade do peso,
  neutras em ~24 h com um quarto, rivais não. A **reputação humana geral** acompanha metade de cada boato.
  Vila dos Pescadores e Santuário do Sol são **neutras** entre si (`"relacoes"` no arquivo da comunidade).
- **Morador:** tem 40 de vida; atacado, foge. **Atacar um morador pede confirmação** (o primeiro clique só avisa).
  Morto, não volta (Q44).
- **Na conversa:** o NPC cobra uma vez o que lembra ("Eu vi você mexendo no que não é seu", "Soube que você enfrentou
  um monstro perto do muro. A gente agradece") e depois segue normal. Com reputação −40 ou menos, ninguém conversa
  ("Some daqui"). Condição nova nos diálogos: `"lembra": "furto"`.
- **Modo dev (F1):** mostra a reputação de cada comunidade, a humana geral e os boatos a caminho; botões ±20 e
  "Espalhar boatos já".

### Etapa 7 — escambo (valores provisórios)
- **Comerciantes:** Seu Valdir (Vila: peixe seco, água, sucata, pano; quer munição, antibiótico e madeira), Tati
  (Santuário: sucata, pano, madeira, garrafa, bandagem e munição; quer comida, água limpa e antibiótico) e o
  **Dr. Heitor** (bandagem e antibiótico; antibiótico só a partir da reputação 15). Abre pela conversa.
- **Valor base** pela escassez (`Escambo.VALORES`): sucata 1 · madeira e pedra 1,5 · garrafa, pano, água suja 2 ·
  comida 4 · munição 6 · fogueira e água limpa 8 · bandagem 10 · machado e picareta 15 · cama 20 · antibiótico 25 ·
  pistola e antídoto 60. O totem não se troca. O comerciante cobra 25% acima do que paga.
- **Demanda** por comerciante (multiplica o que ele paga; sucata vale pouco para quem já tem). **Saturação:** cada
  unidade do mesmo item recebida baixa 12% o que ele paga pela próxima; some 1/3 por dia. O estoque se repõe por
  dia até o inicial. **Reputação:** de +60 (cobra 20% menos e paga mais) a −60 (cobra 40% mais).
- **Tela:** mochila à esquerda, estoque à direita; no meio, "Você oferece", a balança e "Você leva". Clique passa 1,
  Shift + clique passa 5. A balança diz só "Nem pensar", "Quer bem mais", "Quer um pouco mais", "Aceita" ou "Aceita
  na hora (você está dando mais do que precisa)". Não pausa o jogo.
- Tudo isso fica nos arquivos da comunidade (`"loja"` dentro do NPC): estoque, reposição, demanda e reputação mínima
  por item.

### Etapa 8 — ecossistema das comunidades (valores provisórios)
- Cada comunidade tem **reservas** (comida em dias, remédio, munição), população, feridos, habilidades e a **relação**
  com as outras (`"simulacao"` no arquivo da comunidade: Vila 40 pessoas, 6 dias de comida, 3 remédios, pesca rende um
  pouco mais do que come; Santuário 15 pessoas, 3 dias de comida, sem remédio, caça rende um pouco menos, e o Guga
  ferido em 35%).
- A cada **6 h de jogo** (também durante o sono) ela produz, consome, cuida dos feridos e decide **uma ação** pela
  necessidade: levar o ferido a quem sabe Medicina, expedição à cidade (remédio, comida, material), trocar munição por
  comida com a vizinha, aprender Medicina com a vizinha amiga (relação 30+, 3 dias) ou ficar quieta. Expedição: 18 h
  fora, 3% de morte, 15% de ferido, 42% de achar o que foi buscar; metade das vezes vai um grupo de moradores e não um
  personagem com nome.
- **Ferido** sem tratamento piora 8% por dia e morre em 100%; com médico e remédio (ou tratado pelo jogador) melhora 25%
  por dia. **O orgulho do Caio:** o Santuário só leva o Guga à Vila depois do recado (flag `caio_aceita_ajuda`) ou,
  no desespero (acima de 75%), com 8% de chance por turno. Em 8 rodadas de teste sem o jogador o Guga sobreviveu em 3.
- **O jogador interfere:** as trocas com os comerciantes entram e saem das reservas da comunidade; o que falta faz o
  comerciante pagar mais (comida, remédio, munição); o Guga pode ser tratado com antibiótico, com as instruções do
  Dr. Heitor (flag `heitor_sabe_guga`) ou pela origem Enfermeiro(a).
- **Perto do jogador:** quem saiu em expedição ou foi levado para tratamento some da comunidade; quem está ferido fica
  em casa; quem morreu não volta.
- Tudo vai para o **diário** ("Seu Bento voltou da cidade de mãos vazias", "O Santuário do Sol levou Guga até a Vila dos
  Pescadores para ser tratado"), que a etapa 9 transforma em rumores. O modo dev (F1) mostra reservas, feridos, a ação
  de cada comunidade e as últimas linhas do diário, com um botão "Simular 1 dia".

### Etapa 9 — rumores
- **Fixos** em `data/rumores.json` (18 hoje): título, texto e a **região** aproximada (Q23): o centro do círculo é
  deslocado de forma fixa do lugar real, e o raio vai de ~110 m a ~420 m. Tipos de região: comunidade, acampamento,
  área urbana, ponto de interesse (ex.: o hospital de Porto Atlântico) e o ninho mais perto de uma comunidade.
  Rumor que aponta um acampamento o descobre no mapa.
- **Novidades** saem do diário da simulação: um NPC conta as da comunidade dele (até 3 dias) e as das outras depois de
  meio dia (o tempo de a notícia viajar).
- **Quatro canais (Q47):**
  1. **Conversa:** os efeitos das falas e, em todo NPC com novidade, a opção "Alguma novidade por aqui?".
  2. **Conversas ouvidas:** dois moradores parados a até 5 m um do outro e o jogador a até 8 m conversam em balões a
     cada 30–50 s; contam uma novidade ou uma das conversas fixas da comunidade (`"conversas_ouvidas"`), cada uma
     uma vez; algumas dão rumor.
  3. **Mural** na praça de cada comunidade (E — ler): portão, pedidos que saem da simulação (comida, remédio, quem
     saiba tratar ferida), recados fixos (`"mural"`), quem morreu e as novidades. **Bilhete:** 7% de chance ao
     vasculhar, de um grupo de rumores do canal "bilhete".
  4. **Rádio de pilha** (item novo, raro na cômoda e na estante, vale 30 no escambo): usado das 0h às 5h, pega uma
     transmissão por noite (canal "radio"); de dia, só chiado.
- **Mapa (pedido do Victor, 19/11/2026):** cada rumor com região é um **"?" âmbar** (para não confundir com o "?"
  roxo dos acampamentos não visitados) no meio de um círculo tracejado, com o rótulo curto sempre visível
  ("Rumor: ninho de morcegos"). Ao chegar perto do **lugar de verdade** (30% do raio, entre 40 e 90 m; o centro do
  círculo é deslocado, então é preciso procurar), aparece **"Local descoberto: Ninho de morcegos"** e o "?" vira o
  ícone do que foi achado, no ponto exato: morcego (ninho), "!" (perigo), suprimentos, transmissão de rádio, pessoa
  procurada, coisa estranha, comunidade ou acampamento. Cada rumor do JSON tem `"rotulo"` e
  `"descoberta": {"nome", "icone"}`. A legenda lista os ícones e os últimos 10 rumores ("?" a conferir, "✓" achado).

### Etapa 10b — ecossistema vivo de errantes (pedido de 20/11/2026; substitui o "aparece perto" da etapa 10)
- **População persistente** (`Errantes`): ~30 errantes no começo (sozinhos, em duplas/famílias e **3 bandos de
  saqueadores** de 3–4 com uma **toca** numa cidade); chegam novos pelas estradas quando a população cai abaixo de 24;
  morrem de vez. Cada um: nome, gênero, papel (andarilho, catador, caçador, saqueador, expedição), **índole**
  (pacífico, desconfiado, oportunista, hostil), fome, sede, vida, munição, o que carrega, objetivo, posição e a
  **opinião sobre o jogador**.
- **Longe do jogador (a cada hora de jogo):** necessidades (fome −1,8/h, sede −3,5/h; água em rio/poça, comida achada na
  cidade ou caçando; no desespero sempre acha um pouco — quem sobreviveu três semanas sabe se virar), objetivo (vasculhar a cidade mais perto, água, caçar, abrigo numa comunidade quando ferido, trocar,
  vagar; os bandos emboscam perto da toca ou saem para saquear com fome; quem anda em grupo segue o líder), anda
  **~200 m por hora de jogo** (a mesma velocidade de um corpo), e os encontros são sorteados: **monstros** pelo perigo
  da zona (cidade 3,5%/h, mato 2%/h, ×1,8 de noite; vence, se fere, foge ou morre conforme a força do grupo, a vida, a
  munição e a índole), **outros errantes** (o hostil ou o oportunista faminto assalta, às vezes mata; dois em paz se
  ajudam e às vezes viram grupo) e **comunidades** (pede abrigo: fica, se houver comida; quem o jogador encaminhou é
  aceito e dá +4 de reputação). A fome empurra a índole para o saque; ser ajudado acalma.
- **Perto do jogador:** a menos de 160 m o agente anda em tempo real; a 60 m ganha **corpo** onde estiver (quem já
  estava na cidade aparece; quem chega, aparece chegando) e continua o que fazia; a 80 m volta ao abstrato com o estado.
  O corpo vasculha agachado, embosca agachado, cai ferido e pede ajuda, **luta com monstros** (atira se tem munição,
  bate se tem coragem) ou foge.
- **Monstros caçam humanos:** o Inimigo escolhe a presa entre o jogador e os humanos por perto (errantes e moradores)
  que ele perceba; humano atacado perde vida de verdade. Recompensa e "defesa" só quando quem mata é o jogador.
- **Bandos e reputação "saqueadores":** sobe com os crimes do jogador que viram boato (um terço do peso), cai 10 quando
  ele mata um membro na frente do bando. Abaixo de **30**, o bando embosca ("Passa a mochila!"); acima, deixa passar,
  conversa e **convida** ("Tá dentro. Aparece na toca.") — o rumor da toca vira "?" no mapa e "Toca dos saqueadores"
  quando achada. A opinião de cada errante (ajudado +30, roubado −60, atacado −40) muda a conversa.
- **Expedições das comunidades são agentes:** saem, andam até a cidade mais perto, vasculham ~4 h e voltam com o que
  acharam; correm os mesmos riscos (ferido, morte). A comunidade espera (até 60 h) e recebe o que veio.
- Diário: "Marta, uma andarilha, foi morta pelos da noite perto do Mirante do Vale", "Rafael chegou no Santuário do Sol
  pedindo abrigo e foi aceito", "Rosa voltou da cidade com 2 sucata".
- **Mortalidade (ajuste do Victor, 20/11/2026):** a meta é **10–15% dos errantes em 5 dias de jogo** (~2–3% por dia), com
  a morte vindo do perigo (monstros, sobretudo à noite, e emboscadas) e a fome como causa rara — senão ninguém dura o
  bastante para virar relação e cada morte deixa de pesar. Medido com 4 sementes: **13%**, só monstros e emboscadas.
  Valores: vitória contra monstros = força/(força+monstros) + 15%; perdeu: 60% se fere, senão 75% foge; emboscada mata
  15% das vezes.

### Etapa 10 — sobreviventes errantes (valores provisórios; a forma de aparecer foi substituída pela 10b)
- Aparecem nas **ruas das cidades** (zona urbana, longe das comunidades), a 25–40 m do jogador, com 20% de chance a cada
  3 s, no máximo 2 por vez; somem a ~95 m. De dia: assustado 25, ferido 20, andarilho 15, saqueador 18, em combate 22
  (pesos); **à noite metade são saqueadores**. Nomes e gênero sorteados.
- **Assustado:** conversa, pode ser **encaminhado** (Vila ou Santuário: a comunidade cresce, +4 de reputação lá e
  registro no diário, Q45) ou **roubado** (só com machado, picareta ou pistola na mão).
- **Ferido:** caído, pede bandagem, água ou comida; ajudado, dá um item e, 60% das vezes, um rumor (bilhete) — e
  pode ser encaminhado. **Andarilho:** troca o que carrega (escambo, sem comunidade) ou pode ser roubado.
- **Saqueador:** vem para cima a até 11 m ("Passa a mochila!"), bate 7 a cada 1,2 s, foge ferido; atacar não pede
  confirmação e matá-lo não pesa na reputação (larga um item).
- **Em combate:** 1–2 zumbis acordados em volta; perde vida enquanto houver zumbi colado nele. Salvo, fica **grato**:
  recompensa, boato bom e o **convite** para o Santuário (rumor do Guga).
- **Boato do errante (Q40, "a testemunha escapa"):** ajudar (+5) ou roubar (−8) chega à comunidade mais perto 8–16 h
  depois; matar sem testemunha, ninguém sabe. Nas conversas, o NPC cobra: "Passou um andarilho aqui falando bem de
  você" / "...dizendo que você assalta gente na estrada".

### Etapa 11 — Medicina (pedido de 21/11/2026; valores provisórios até o playtest)
- **Respostas do Victor:** as quatro habilidades, **uma por passo da cadeia**; o **Enfermeiro(a) pula o primeiro**
  (já diagnostica); depois de aprender, **as comunidades sem médico pedem ajuda** ao jogador.
- **Mestre:** o NPC com papel `mestre_medicina` (Dr. Heitor). Morto, a cadeia para (Q44). Sistema em `Medicina`.
- **Ordem das habilidades:** **Diagnóstico** (estágio e prazo das doenças; gravidade dos feridos) → **Tratar
  ferimentos** (bandagem +35 de vida em vez de +15; trata feridos com bandagem ou antibiótico; o curativo num errante
  vale o dobro) → **Preparar remédios** (receitas: bandagem = 2 panos + água limpa; soro caseiro = água limpa +
  comida, mata a sede e corta pela metade o que falta da disenteria; kit cirúrgico = 2 sucatas + 2 panos + bandagem;
  a água limpa devolve a garrafa) → **Cirurgia de campo** (com o kit: num ferido grave, a gravidade cai 50%; em si
  mesmo, abaixo de 50% de vida, 1 h de cirurgia devolve a vida a 80%).
- **Cadeia (Q48):** cada passo pede uma tarefa escolhida pela necessidade do momento, sem repetir o tipo: tratar o
  ferido mais grave sem tratamento de outra comunidade (o mestre dá as instruções: basta antibiótico) > remédios da
  vila (2 antibióticos se a reserva está abaixo de 3, senão 1) > comida (6, se a vila tem menos de 2,5 dias) >
  manual de pronto-socorro (item novo: armário de remédios 8%, arquivo e gaveta de escritório 3%) > 3 águas limpas >
  4 panos. O que se entrega vai para as reservas da vila. Cada lição leva **2 h de jogo** (tela escura) e dá +5 de
  reputação.
- **Reputação para começar cada lição (Q52):** 15, 20, 30 e 40 na comunidade do mestre (o Enfermeiro(a): 15, 20,
  30); com reputação negativa ele recebe o que você trouxe, mas não ensina.
- **Conversa:** as opções da Medicina entram sozinhas na conversa do mestre ("O senhor ensinaria Medicina?", "Trouxe
  o que o senhor pediu", "O que era mesmo...?") e na de qualquer ferido ("Deixa eu cuidar desse ferimento", com
  gravidade se tiver Diagnóstico; "Deixa eu operar isso" com o kit). Tratar: +6 de reputação. Se o ferido morre,
  sara ou é levado ao médico antes, o mestre troca a tarefa.
- **HUD:** "MEDICINA 2/4: traga 3 água limpa ao mestre" embaixo da saúde.
- **Depois da cadeia:** a cada turno da simulação, uma comunidade sem médico com ferido sem tratamento (e reputação
  ≥ 0) **manda procurar quem sabe Medicina** (uma vez por ferido): vai para o diário e daí para as novidades, o mural
  e as conversas. Atender o pedido: +10 de reputação além do tratamento. Ensinar NPCs fica para depois.
- **Modo dev (F1):** linha da Medicina no painel e botões "Cumprir a tarefa", "Próxima habilidade", "Esquecer" e
  "Ferir alguém".

### Etapa 11b — consequências pessoais (retorno do teste de 21/11/2026; valores provisórios)
- **Respostas do Victor:** a vítima se recusa a falar, desculpas com reparação, mentir/se justificar e ameaçar; na
  morte, parentes investigam e se vingam, luto e falas que mudam, alguém assume o papel e a comunidade reage ao
  assassino (**muda a Q52**: agora há hostilidade ativa contra quem matou gente da comunidade); vingança por ataque,
  emboscada, saqueadores contratados ou cobrança de justiça. *"Se o médico morre e tem aprendiz, o aprendiz assume
  com a experiência que tem, menor, e vai evoluindo com o tempo e as ações."* Sistema em `Consequencias`.
- **Memória:** cada lembrança guarda o **alvo** e se o NPC foi **vítima**, **viu** ou **ouviu**.
- **Cobrança:** vítima de agressão (ou furto/ameaça) e quem viu um assassinato **não conversam** até você se redimir;
  quem viu uma agressão cobra toda vez, mas deixa mudar de assunto; quem só ouviu pergunta uma vez. Falam do alvo
  pelo nome ou pelo parentesco ("Você bateu no meu filho. Eu vi."). Respostas: **desculpa** (aceita conforme a
  gravidade e a reputação), **desculpa com reparação** (o item mais barato da mochila que chegue ao valor: agressão
  12 para a vítima, 6 para quem viu; assassinato visto 45), **mentir** (só cola com quem ouviu, 60%; com quem viu,
  −3 de reputação) e **ameaçar** (o NPC fica com medo por 3 dias e fala de cabeça baixa, −5 de reputação e, 4–8 h
  depois, o boato "anda ameaçando os moradores", −6).
- **Morte de NPC com nome** (pelo jogador, de ferimento ou na cidade): diário ("A Vila enterrou Dona Iracema"),
  mural "em memória", abertura de luto uma vez por NPC (parente, quem assumiu ou morador) e conversas ouvidas de luto.
  Falas, opções, conversas ouvidas e recados do mural que **citam um morto como vivo** somem; as falas importantes
  ganham versão alternativa (`"variantes"` no nó, condição `"morto"`/`"vivo"`).
- **Quem assume:** a liderança passa ao guarda do dia (senão o próximo da lista; o campo `"sucessor"` no NPC manda);
  o turno de portão do guarda morto passa a outro guarda ou morador; o título na conversa muda ("líder"). Morto o
  Caio, o orgulho do Santuário deixa de segurar o pedido de ajuda.
- **Médico e aprendiz:** o médico tem **nível** (1 = formado) e, com 5% por turno, começa a ensinar um morador
  (catador, pescador...), que sobe ~0,12 por dia até 0,6. Morto o médico, o aprendiz assume com o nível que tem
  (mínimo 0,25), cura no ritmo do nível e melhora 0,03 a cada ferido tratado; com 0,85 ou mais passa a ensinar o
  jogador. Sem aprendiz, a Medicina some da comunidade.
- **Parentes investigam** (quem não viu): perguntam ao jogador uma vez por dia ("Não vi nada", "Vi um bando de
  saqueadores" — 60% de acreditar —, "Fui eu"); acham pistas (8% por turno; com pistas suficientes, 60% de acertar,
  senão culpam o bando); descobrem pelo boato com o nome do morto; desistem em 10 dias. Se a testemunha morre antes
  de contar, ninguém fica sabendo.
- **Vingança** (sorteada pelo papel; quem confessou tende à justiça): **atacar** quando te vê; **emboscar** (sai da
  comunidade como agente dos errantes atrás do seu rastro por 3 dias; voltando, passa a atacar quando te vê);
  **contratar** um bando de saqueadores (caçam você por 5 dias); **justiça** (conta às outras comunidades — meio
  boato de assassinato em cada — e cobra uma reparação de valor 60; recusar ou não pagar em 5 dias leva a outro
  modo). Pagar encerra a vingança (+10 de reputação).
- **Comunidade reage ao assassino:** com o assassinato conhecido e reputação ≤ −30, o portão fecha quando você chega
  perto e, dentro dos muros, o guarda avisa ("Sai agora, ou vai sair carregado") e ataca 8 s depois. Moradores
  hostis não fogem quando apanham (só muito feridos); o guarda às vezes atira.
- **Morto não volta:** um morador que consta como morto e aparece no mundo some na hora (o caso da Dona Iracema não
  se reproduziu). O modo dev (F1) lista os mortos e as investigações.

### Etapa 12 — vida na comunidade (respostas de 21/11/2026; valores provisórios)
- **Respostas do Victor:** dormir **só com reputação alta**; trabalhos de **vigia, pesca/caça/roça, recados e
  consertos**; tudo **em tempo real**; com reputação baixa **só se fala pelo portão**. Sistema em `VidaComunidade`.
- **Dormir:** cama de hóspede perto da fogueira (`CamaHospede`), com reputação 30+: descansar ou dormir como na cama
  do jogador, sem recolher e sem ser ponto de renascimento (Q51). De noite, com 30+, E no portão chama o guarda, que
  abre por ~25 s; dentro dos muros nada ataca.
- **Estrutura:** barril de água limpa (enche as garrafas vazias; de graça com 15+, senão 1 comida por garrafa, que
  vai para a comunidade); bancada (com 15+, perto dela as receitas gastam 25% menos madeira, pedra, sucata e pano);
  enfermaria (o médico da comunidade cuida de você uma vez por dia: de graça com 20+, senão com um item de valor 10;
  cura a vida conforme o nível dele e a disenteria/leptospirose se a comunidade tiver remédio).
- **Trabalhos** (oferecidos na conversa; um de cada vez; com reputação negativa ninguém oferece): **vigiar o portão**
  (guarda; 2 h de jogo perto do portão, +3), **ajudar no forte** (pescador, caçador, catadora; 2 h no ponto de
  trabalho, +2, +3 comidas para a comunidade e 35% de 1 comida para você), **consertar o muro** (líder; 1,5 h num
  trecho do muro, gasta 3 madeiras, +3). Afastar-se pausa; o HUD mostra o progresso e para onde ir. Teto de **+8 de
  reputação por dia** com trabalhos.
- **Recados** (líder, pela necessidade): **buscar** o que falta (comida, bandagem, sucata, madeira, pano, água
  limpa; +5) ou **levar uma encomenda** ao líder da vizinha (item "Encomenda"; +5 na sua, +3 na vizinha e +5 na
  relação entre as duas). Recados não contam no teto.
- **Portão com reputação −20 ou menos:** fecha quando você chega perto; o guarda conversa pela grade ("Daí mesmo...")
  e oferece uma **tarefa de redenção** (buscar o que falta, +8) ou aceita **um presente por dia** (valor 10, +4).
  Abaixo de −40 ninguém conversa; com assassinato conhecido vale a expulsão da 11b.

### Etapa 13 — diário da partida (respostas de 21/11/2026)
- **Respostas do Victor:** **sem botão**; exporta sozinho, em segundo plano, **quando o jogador morre e quando fecha
  o jogo**, na **pasta do jogo**; o resumo visual é uma **página HTML**. Sistema em `DiarioPartida`.
- **Onde:** `diarios/partida_<data>/` ao lado do executável (no editor, na pasta do projeto; `diarios/` fica fora do
  Git). Arquivos: `diario.txt` (texto), `eventos.json` (dados crus) e `resumo.html` (página única, com o mapa da ilha
  embutido; abre em qualquer navegador, sem internet). Também salva a cada 5 min, para não perder tudo se o jogo travar.
- **O que registra:** início (origem, gênero, lugar), mortes (causa e lugar), renascimentos, trocas, cada mudança de
  reputação, crimes (com quantos viram), inimigos mortos por tipo, doenças e curas, habilidades, trabalhos e
  recados, rumores, sono, chegada a cada lugar, a rota (um ponto a cada 20 s reais), o tempo real em cada lugar e as
  notícias do mundo. O diário continua no save (carregar a partida segue o mesmo diário).
- **Resumo HTML:** números da partida; mapa com a rota (clara no começo, escura no fim), mortes (✖) e eventos (passe
  o mouse; roda aproxima, arrastar move); tempo em cada lugar; reputação por comunidade ao longo do tempo; linha do
  tempo com filtros por tipo; inimigos mortos e notícias do mundo. Claro e escuro conforme o sistema.
- **Para exportar o jogo:** o filtro de arquivos da exportação precisa incluir `data/*.json` e `data/*.html` (o
  modelo do resumo é `data/resumo_partida.html`).

## Rumo depois do marco 2 (decidido em 21/11/2026)
O marco 2 cresceu para os lados (sociedade simulada) antes de o jogo crescer para o centro (a transformação). O
Victor aprovou este rumo para recuperar a essência:
1. **Playtest da 2a agora (etapa 14)**, com uma pergunta central: *o social gera histórias que o jogador quer
   contar?* O diário exportado responde.
2. **Congelar sistemas sociais novos** depois do playtest: ajustes sim, sistemas novos não (viram 💭).
3. **Ir para o marco 3 (infecção)**, o diferencial do jogo, amarrando o que já existe: a comunidade reage ao
   infectado, a Medicina leva à cura, o medo e a vingança valem para monstros, o lenço da Neide.
4. **Filtro de toda ideia nova** (skill `afterkin-ideia`): ela alimenta a decisão *"forço mais um prédio ou volto?"*
   ou a pergunta *"quem eu vou me tornar?"*? Se não alimenta nenhuma, vai para 💭.
- **Pitch:** *"Um RPG de sobrevivência em que o mundo lembra do que você fez, e quer te transformar no monstro que
  você jurou combater."*
- Skills do projeto em `.claude/skills/`: `afterkin-ideia` (filtro de ideias) e `afterkin-playtest` (relatório a
  partir dos diários). `afterkin-npc` (rascunho de NPC nos JSON) fica para a etapa 2b.

## Ajustes do playtest da etapa 2a (21/11/2026; relatório em `docs/PLAYTEST_MARCO2.md`)

- **Diálogo que emenda:** quando a conversa volta ao começo (depois de uma reação, de um elogio ou de outro
  assunto), o NPC não repete a saudação: diz "Mais alguma coisa?" ou algo parecido (o nó pode trocar com `volta`).
  Falas sem resposta ganham "Outra coisa..." para a conversa seguir. As condições `flag`/`sem_flag` aceitam lista.
- **Retorno dos trabalhos:** quem deu a vigia, a ajuda no forte ou o conserto comenta quando você volta (até 3 dias),
  com uma pergunta e duas respostas. O aviso de fim de trabalho diz com quem falar.
- **Reputação visível:** cada mudança aparece numa linha própria do HUD, com o motivo, o valor e o nível
  (odiado ≤ −40, barrado ≤ −20, malvisto < 0, desconhecido < 15, conhecido < 30, bem-vindo < 50, respeitado < 75,
  de casa). O mapa (M) lista as comunidades com o valor, o nível e o que a próxima faixa abre.
- **Menos rumores:** novidade é notícia, não pista: não gera aviso, não entra no diário como rumor e não aparece na
  lista de rumores do mapa. Ataques e assaltos de errantes desconhecidos são miudeza (só no mural e no diário do
  mundo). Espontaneamente sai no máximo uma novidade a cada 3 h de jogo (`Rumores.NOVIDADE_H`); quem pergunta
  "Alguma novidade?" ou lê o mural ouve mesmo assim.
- **Nomes únicos dos errantes:** nenhum nome se repete na partida, nem de mortos; quando a lista acaba, o nome volta
  com apelido ("Rita do Cais").
- **Guga e Caio:** a opção "vou falar com o médico" some se o doutor já sabe; "Já falei com o médico" aparece no lugar.
  O Caio fala do Guga tratado ou curado.

## Marco 3 e o formato do jogo (entrevista de 22–23/11/2026)

Esta seção vale sobre as anteriores onde houver conflito (§7, §8, §9, §11, §12 e o Ancestral da Q31).

### Formato do jogo
- **Modo história cooperativo, de 1 a 10 jogadores.** A sala roda no PC de quem a cria (como em Green Hell e
  The Forest); se o host sai, a sala fecha. Sem MMO e sem servidor dedicado por enquanto (💭: servidor 24 h).
- **Amigos e convites sem depender de uma loja:** Epic Online Services (contas, amigos, lobby, retransmissão; conferir
  custo e limites antes do teste de rede), convite da Steam como atalho e **código da sala** como reserva. A rede fica
  separada da loja no código (Steam, Epic ou launcher próprio).
- **Configurações da sala:** dificuldade (Novato, Intermediário, Expert), morte permanente (desligada por padrão) e
  outras que vierem.
- **Regra do co-op:** nada no mundo depende de um único jogador. O que é pessoal fica no personagem (infecção,
  natureza, diário, habilidades, inventário, reputação); o que é do mundo pode ser feito por qualquer um e se repete.
  O código novo não supõe um jogador só (hoje são 59 pontos em 37 scripts, convertidos no teste de rede).
- **Do mundo (do grupo):** missões principais, comunidades e o que lembram, rumores, ninhos, construções. O mundo é
  salvo no host; o personagem de cada jogador fica salvo por mundo.
- **Reputação por jogador:** cada NPC julga cada jogador pelo que ele fez (o Jajá pode acobertar um e denunciar outro).
- **Escala:** loot compartilhado; a pressão dos inimigos cresce com o número de jogadores (+25% por jogador além do
  primeiro, provisório); os recursos das comunidades são limitados. Calibrar para 1–4; 10 é o limite.
- **Caído e reanimação (só co-op):** com a vida zerada, 60 s sangrando; um amigo levanta com o **kit de reanimação**.
  No solo, morre direto.
- **Morte comum:** abre o mapa de renascimento com os locais descobertos, as camas e a base do grupo.
- **Descartado:** linhagem e legado (o mundo é do grupo).

### Vocabulário
- **Raça:** Humano, Profano, Necrótico, Bestial.
- **Espécie** (dentro da raça): Profano: vampiro, feiticeira/bruxo, necromante, banshee · Necrótico: zumbi, carniçal,
  esqueleto, múmia · Bestial: lobisomem, homem-tigre (talvez Bárbaro), Ratman.
- **Origem:** a vida antes do fim (Policial, Mecânico…). **Especialização:** o que se aprende jogando (Medicina,
  Furtividade…).
- Ao se transformar, as especializações humanas ficam adormecidas e surgem as da espécie nova; as antigas podem dar
  um "eco" (ex.: Medicina → regenera mais rápido; desenhar depois). Quem volta a ser humano recupera tudo e ganha um
  bônus contra a espécie que foi (ex.: +10% de dano ou −10% de chance de mordida).
- **MVP:** Humano e Profano (só a espécie vampiro). Necróticos (zumbis) e Bestiais (ratos) são ameaças, sem base e
  não jogáveis.

### História: a guerra das raças
- **A guerra é entre raças;** espécies da mesma raça são aliadas.
- **Bases:** cada espécie tem a sua base (dungeon ou não) com um boss que não renasce. A **base-mestra** da raça, com
  um **totem** que protege o local, só aparece depois que os bosses de todas as espécies da raça caem; o totem é
  destruído depois do boss dela. Profanos no MVP: o ninho do Ancestral. Humanos: uma fortaleza dos militares com um
  comandante. Mini bosses renascem.
- **Quatro finais:** (1) humanos encontram a **cura global** (não é o antídoto: devolve todas as raças à forma
  humana); (2) humanos destroem as outras raças; (3) quem se transformou destrói as outras raças, humanos
  incluídos; (4) quem se transformou obriga as outras raças a se renderem e virarem a sua. Depois do epílogo, o mundo
  continua.
- **Cura global:** pede peças de cada raça (ex.: o sangue do Ancestral) e termina no laboratório, que a lança no ar
  como uma nuvem transparente (cutscene). A Medicina não é obrigatória: sem ela no grupo, o Dr. Heitor faz a cura com
  reputação máxima.
- **Raça extinta:** quando cai a última base-mestra, os jogadores daquela raça escolhem render-se e se transformar,
  ou morrer como os últimos (espectadores até o epílogo, ou personagem novo).
- **Quando o amigo vira:** durante a infecção, aliados. Depois da transformação, **trégua de 2 dias de jogo** (sem
  fogo amigo) para salvar (reversão cara e individual), juntar-se (ritual ou mordida) ou romper; sem decisão, viram
  inimigos e o PvP entre eles liga. Humanos e outras raças só jogam juntos nesses casos.
- **Ritual de transformação** (o antigo pacto): marco 5.

### Especializações e habilidades
- Sem limite fixo de especializações (substitui o "máx. 2"): o custo (tempo, reputação, tarefas) limita.
- **Sem nível de personagem; cada habilidade tem o seu nível** (como no Project Zomboid). Hobbies e trabalhos
  (rede, caça, pesca, vigia) dão níveis baixos em habilidades ligadas; a missão do mestre dá o nível máximo da
  especialização. Entra logo depois do marco 3.

### Marco 3 — o dilema da infecção
- **Pergunta:** o jogador hesita, sente a tentação, a decisão pesa? O marco vai de humano a infectado e daí a
  curado ou transformado; o vampiro do fim é o provisório da V13 até o marco 4.
- **Herança da V13:** todos começam humanos (a raça sai da criação; o F1 continua). A mordida de zumbi vira a
  **febre da carniça** (3 dias de piora; antibiótico ou Medicina; ignorada, mata com morte comum). O rato continua com
  a leptospirose. Só a mordida do vampiro transforma.
- **Mordida como habilidade do vampiro:** aviso de ~0,6 s (dá para esquivar), recarga de 20 s. Chance de infectar:
  de frente e de pé 25%, pelas costas ou agachado/deitado 50%, caído ou atordoado 80%; gola ou cachecol de couro −15%.
  O aviso diz se rompeu fundo. Golpes comuns não infectam. Mordida em quem já está infectado adianta +6 h. Sem
  imunidade depois da cura.
- **48 h de jogo em 4 estágios:** Marca (0–12 h), Fome (12–24 h), Sede (24–40 h), Limiar (40–48 h).

  | Estágio | Vem sozinho | Bebendo sangue | Custo |
  |---|---|---|---|
  | Marca | nada | nada | febre leve: fôlego −15% |
  | Fome | enxerga melhor no escuro | força +30% no corpo a corpo por 10 min | comida sacia metade; o sol cansa |
  | Sede | escuro quase claro; fareja feridos e sangue | força +50% e velocidade +20% por 15 min | o sol queima; comida enjoa; os olhos mudam (NPCs notam) |
  | Limiar | o mesmo | o mesmo, por mais tempo | sol pesado; perde vida sem beber |

- **Sangue:** bicho (meio efeito, +1 h), corpo recém-morto (até ~1 h; efeito inteiro, +3 h), pessoa viva
  dormindo ou caída (efeito dobrado, +6 h, crime grave se alguém vir). **Rapto:** nocautear alguém isolado, arrastar
  devagar até um lugar sem testemunhas e beber sem matar; quem sobrevive conta (a menos que você estivesse de capuz).
  Manter cativo fica para o marco 4.
- **O que se sabe:** o estágio aparece, as horas não; o diagnóstico de Medicina (do jogador ou do Heitor) mostra as
  horas. O Limiar é anunciado ("Algo dentro de você parou de lutar") e daí nada cura.
- **Cura:** estágios 1–2, o antídoto; estágio 3, antídoto mais tratamento de médico, com chance de falhar e sequela
  (vida máxima −10 por alguns dias); o soro de contenção (receita de Medicina; o Heitor vende caro) pausa 6 h nos
  estágios 1–3.
- **Antídoto:** o Heitor conta a expedição antiga, revela o ninho e alerta do perigo; prepara o antídoto com o
  **sangue antigo** da **Mãe da Colônia**, mini boss do ninho de morcegos (forte, morde e chama morcegos). Um drop por
  jogador perto quando ela morre; renasce 1 h real com a sala aberta. Não é preciso destruir o ninho.
- **Morte infectada:** só nos estágios 3–4 acorda transformado; nos estágios 1–2 é morte comum e a infecção some.
- **Reação social:** infectado conhecido fica de **quarentena** (enfermaria, médico e líder); transformado conhecido
  é monstro (o guarda ataca de dia e de noite; reputação no mínimo). Sabem pelos olhos (Sede), pela vistoria no
  portão ou por alguém que conte. **Esconder** (cachecol ou gola cobre a mordida; capuz, sombra ou óculos escuros
  cobrem os olhos), **mentir** na vistoria (chance; se pego, perde reputação e entra em quarentena) ou **contar** ao
  médico ou ao líder (quarentena sem perda e acesso ao tratamento). Um NPC por comunidade pode **acobertar** e um pode
  **denunciar**, conforme o que cada jogador fez.
- **Diário do jogador (tecla J;** separado do registro de playtest, `DiarioPartida`): página 1 com o **Objetivo
  atual**, inimigos mortos por tipo, dias e horas sobrevividos e "O que está acontecendo comigo?" (ex.: "Infecção
  causada por mordida de vampiro — Fome"); páginas seguintes com a lista de rumores, descobertas, locais e habilidades
  marcados com [✅] ("Me tornei médico com o Dr. Heitor", "Sobrevivi à mordida de um vampiro"); página **Raças e
  espécies**, preenchida ao ver ou ouvir falar de cada uma.
- **O começo** (substitui a §11): cutscene na primeira entrada de cada personagem (quem entra depois também vê),
  pulável a partir de 5 s segurando ESC por 2 s. Todos acordam na enfermaria da Vila dos Pescadores, resgatados pelo
  **Toné** (padrão no código); a origem muda só o kit. Primeira fala: "O que aconteceu? Onde estou?". No marco 3 a
  cutscene é provisória (tela preta, textos e sons que citam as quatro raças, o olho fechando e abrindo); a completa
  (queda do mundo, espécies, militares, resgate de carro) vem com a arte.
- **Ato 1 (missão principal):** acordar → Toné (o resgate) → Dona Iracema (a Vila acolhe) → Dr. Heitor (os "da noite",
  um aviso breve de que surgiram outras espécies, a expedição, o ingrediente, o soro) → "Veja com seus olhos" (avistar
  o território vampírico de um ponto alto antes de escurecer) → **A noite do ataque** (os vampiros atacam a Vila; a
  mordida é possível) → desfecho: mordido, buscar a cura ou ceder; não mordido, "eles voltam" e o jogo fica livre.
  No ato 2, outro NPC (a definir) explica as raças e as espécies.
- **"Veja com seus olhos" e ataque** (25/11/2026): o passo é **encontrar o ninho** de que o Heitor fala (chegar perto
  de um ninho de morcegos; os ninhos serão realocados depois). As **torres de vigia** ficam nas muralhas, uma de cada
  lado do portão, em todas as comunidades (não fazem parte da missão; o relevo do mapa vem quando o cenário for
  refeito). Na noite do ataque, os vampiros **arrombam o portão** (fica arrombado até alguém consertar).
- **Começo no código (3.7a):** na criação escolhem-se só a origem e o gênero; o bilhete e o prólogo antigos saem. Sons
  da cutscene provisória gerados no código (o jogo ainda não tem áudio).
- **Depois do marco 3:** níveis de habilidade → teste de 3D → teste de rede (sala no host, EOS, Steam e código).
- **Dose única** (o Jajá mordido junto, uma dose para os dois): guardada como ideia de cena, se couber num formato
  que funcione com 1 a 10 jogadores.
- **Quem passa a infecção** (23/11/2026): só quem já se transformou. O humano infectado não infecta ninguém, nem
  bebendo sangue. O NPC mordido por um vampiro pega a infecção e vira em 24 h de jogo se não for curado; morto antes,
  não vira (em qualquer estágio). A comunidade trata o NPC infectado ou transformado pela mesma regra do jogador
  (quarentena, expulsão ou morte, conforme a afinidade). Detalhes no marco 4; a cela, no marco 6.

### Marco 3.5 — reação social (entrevista de 24/11/2026, Q60–Q71)
- **Portão sempre fechado, com guarda** (revezam por turno; sem guarda, o sucessor assume). Entrar e sair é falando
  com ele: ele faz o controle e abre por alguns segundos; na saída, devolve o que guardou. Ninguém pula o muro.
- **Controle pela reputação:** primeira vez ou de 0 a 50 — para, pergunta, examina e revista (recolhe armas de fogo,
  arco e flecha, lança e afins; faca, machado, picareta e outras ferramentas ficam). De 50 a 70 — pergunta (mordida,
  ferido, armado) e só olha; dizendo que está armado, deixa as armas com ele. Mentir que não está: descoberto se usar
  ou deixar a arma à vista de um morador lá dentro (recolhe, −10 e 3 dias de revista). De 70 a 100 — só pergunta se
  está ferido ou mordido e olha; se estiver, chama o médico na hora. Negativa: barrado.
- **Vistoria da infecção:** o guarda olha o pescoço e, da Sede em diante, os olhos. Mentir ("nenhuma mordida") passa
  com 85% com a mordida coberta e 25% descoberta; em alerta ele exige ver o pescoço (só os 25%; recusar fecha o
  portão naquele dia). Pego mentindo: −10 e quarentena. Contar: quarentena sem perda, e ele chama o médico.
- **Disfarce equipado:** três encaixes de acessório (pescoço, cabeça, olhos) no inventário, base do futuro sistema de
  roupas. Cachecol de couro (3 panos: cobre a mordida, −15% de chance de infectar), capuz (2 panos: esconde o rosto e,
  de noite, os olhos), óculos escuros (saque das cidades: escondem os olhos de dia). Só funcionam equipados.
- **Quarentena (social, sem cela):** entra, mas só o médico e o líder conversam; escambo, trabalhos, cama, barril e
  bancada fecham; acaba quando o médico confirma a cura; virando vampiro, é monstro. Vale para NPCs no marco 4.
- **Quem nota:** da Sede em diante, todo NPC com quem você conversa de rosto descoberto nota os olhos. Acoberta quem
  você ajudou ou com reputação "respeitado" ou mais; neutro conta com 50%; o guarda e o desconfiado da comunidade
  (Seu Valdir na Vila, Seu Bento no Santuário) contam sempre. Contado, a comunidade sabe em 1–2 h e vem a quarentena.
- **Alerta (72 h):** controle completo para todos, o guarda pede para ver o pescoço e quem nota conta sempre.
- **Transformado conhecido:** reconhecido a menos de 6 m (de capuz e de noite, 50%). O guarda ataca de dia e de noite
  e chama 2–3 moradores fortes; os outros fogem; reputação no mínimo (−40) e portão fechado.
