# Afterkin 3D — Roadmap

Os marcos oficiais são M3D-00 a M3D-07. Um marco pode ser dividido em subetapas internas (M3D-02.1, M3D-02.2...), que só organizam a implementação e os testes, sem mudar o escopo. Cada marco termina com algo jogável ou medível e um commit. Cada marco de design termina com playtest do Victor. As perguntas em aberto estão em `DECISOES_DESIGN.md` A6; pergunte antes da etapa que depender delas.

## M3D-00 — Preparação (sem gameplay)
- Criar o projeto Godot 4.7 (Forward+) na pasta nova, com Git novo.
- Colocar o `CLAUDE.md` na raiz, os documentos em `docs/`, `dados_reaproveitaveis/` em `data/` e `skills/` em `.claude/skills/`.
- Criar `docs/PENDENCIAS.md` a partir deste roadmap.
- Guardar as 4 imagens de referência em `docs/referencias/` (o Victor envia de novo).
- Sugerido no 2D, só com o ok do Victor: a tag `v2d-final` no commit `99125e4`, que é só leitura.

## M3D-01 — Esqueleto 3D  ✅ aprovado pelo Victor (28/11/2026) — `ab43604`, `36990e1`
Playtest: 13/13 critérios da base + todos os complementos aprovados. 94 testes automatizados headless passando.
Escopo pedido em 28/11/2026: projeto Forward+ sem efeitos pesados, chão de 100 × 100 m com obstáculos, jogador (andar, correr, agachar, gravidade, colisão, aceleração, relativo à câmera), controles remapeáveis, câmera em perspectiva (55°, FOV 32°, giro 45°, zoom, giro em passos de 90°), ponte em metros, sol com sombra, monitor de desempenho (F3) e testes headless.
Complementos depois do playtest: pular, deitar, subir degraus/escadas/meios-fios, não levantar sob obstáculo, velocidades configuráveis, novos controles no remapeamento.
Transferidos para o M3D-02 (decisão do Victor): relógio de 6 fases, ciclo e fases do sol, benchmark dos três renderers.

- Câmera isométrica (rig), cápsula do jogador com `CharacterBody3D` e movimento relativo à câmera.
- Posturas (correr, agachar, deitar, pular) e controles remapeáveis (copiar `Controles`).
- Adaptador `Plano` e lista `Jogadores` (por jogador desde o início).
- Cena de teste em blocos cinza.
- Rotação da câmera em passos de 45°/90° como opção, para testar (ficou 90°, teclas `,` e `.`).

## M3D-02 — Núcleo copiado (sem arte)
Subetapas internas (decididas pelo Victor em 30/11/2026; o escopo oficial do marco não muda):
- **02.1** Preparação gráfica ✅ aprovada, `c858ab5` (laboratório, perfis Baixo/Médio/Alto, benchmark padronizado). Forward+ segue como renderizador principal experimental.
- **02.2** ✅ aprovada (30/11/2026; 247 testes), `55588b5`, `PersonagemDados` e núcleo de gameplay, **com a lógica do relógio de 6 fases** (`core/mundo/relogio.gd`, sem visual). Ajuste de dependência: sede no calor da tarde, sono de 6–7 h, infecção de 48 h e as necessidades por hora contam o tempo de jogo, então o relógio vem antes da sobrevivência. Inclui o ajuste experimental de fôlego e do Shift por postura (`DECISOES_DESIGN.md` A8).
- **02.3** ✅ `ad57914` (aprovada em 02/12/2026, 325 verificações) Itens e inventário: catálogo, mochila, pilhas, peso, transferência, equipar/vestir, kit da origem e fabricar simples do 2D, com painel da receita. Usar itens vai para a 02.4; item no chão e ícones, para a 02.5.
- **02.4** ✅ `85bab31` (aprovada integralmente em 02/12/2026, 532 verificações; revisões 2 e 3 do playtest: fogueira persistente, combustível com limite de 24 h, ignição, lenha, receita da broca, aquecimento gradual e itens no chão básicos; valores de calor, combustível e ignição seguem experimentais) Sobrevivência: água, fogueira, cama, doenças e infecção (+ sangue), e **usar itens** (comer, beber, remédios...; beber água devolve a garrafa vazia, regra do 2D). Regras em `data/sobrevivencia/regras.json`; decisões abertas em `PENDENCIAS.md`.
- **02.5** Interfaces, HUD, salvamento e fluxo do personagem, em etapas aprovadas pelo Victor (02/12/2026), nesta ordem:
  - **02.5A** ✅ `d5a8907` (aprovada integralmente em 03/12/2026, 579 verificações; revisões do playtest: escala, margens de 32 px, legibilidade, escala da interface 80–150% com 100% como padrão e teclas DEV em Ctrl+F5…F10) Identidade visual e HUD: tema reutilizável, barras por espécie, condições, minimapa com bússola, relógio e temperatura, equipamento, atalhos 1–8 e habilidades F1–F4 (espaços).
  - **02.5B** ✅ `63f8ef0` (aprovada integralmente em 04/12/2026 após o playtest final: revisão visual, revisões 2 a 5 e a correção do alvo da tecla E; 794 verificações) Inventário e fabricação visuais (slots, ícones, arrastar, dividir, contêineres, atalhos ligados à mochila e arrastados direto na HUD, dica flutuante, armazenamento "chão + contêineres", mochilas provisórias de 15/20/27/40 espaços, I/Tab, posição exata, auto-organizar, vestir mochila do chão, desequipar direto para contêiner/chão, ícones de armazenamento como destino, soltar fora da janela, Shift + arrastar, fabricar em quantidade) e alvo único da tecla E (distância até a borda, direção, prioridade contextual).
  - **Revisão da HUD** ✅ `33f4023` (aprovada em 08/12/2026, 935 verificações): layout do alvo `AFTERKIN_VISUAL_TARGET_GAMEPLAY_01.png`, Barlow Semi Condensed, paleta viva e minimapa com Norte fixo. Substitui o layout da 02.5A como referência.
  - **02.5C** (dividida em 07/12/2026) **C1** menu principal e menu de pausa (✅ 08/12/2026, `006e797`) · **C2** configurações (✅ aprovada pelo Victor após o playtest em 10/12/2026, `cfdd5b3`, regressão 1016/1016: tela única com JOGO, GRÁFICOS, ÁUDIO e CONTROLES; sensibilidade do mouse e textos de dano ficam pendentes até existir uso real) · **C3** diário do sobrevivente (✅ aprovada pelo Victor após o playtest em 11/12/2026, `1406030`, regressão 1070/1070: direção artística aprovada de couro, metal e cartões de papel; atalhos J Missões > Principal, P Personagem > Status, K Habilidades, O Comunidades e L Conhecimento, remapeáveis, e botão da HUD; Missões e Personagem > Status funcionais; Atributos, Influências, efeitos candidatos e mapa corporal como estrutura preparada, sem valores; Habilidades, Comunidades e Conhecimento em branco até o M3D-03) · **C4** painel DEV e validação geral (✅ aprovada pelo Victor após o playtest em 11/12/2026, regressão 1175/1175: painel DEV no Ctrl+F5 com cinco páginas, sempre aberto na Visão geral; comandos DEV numa fonte só com `Dev.ativo()`; monitor e diagnóstico abertos pelo painel, sem atalhos próprios; travas de teste do personagem; condições de saúde modulares, com doenças e infecção coexistindo; sangue do vampiro recupera fome e sede; X de fechar das configurações centralizado). Escopo original: menu ESC, configurações, diário (caderno), painel DEV (F5), diagnósticos preservados. Requisitos vindos das decisões de 06/12/2026 (modos de jogo) em `PENDENCIAS.md` ("M3D-02.5C — requisitos"): ESC pausa só na campanha solo offline; configurações só com o que tem efeito real; **menu principal entra aqui** (opções sem sistema visíveis e desligadas; A10.1).
  - **02.5D** Criação do personagem (espécie, gênero, origem, kit).
  - **02.5E** Salvamento e carregamento (3 espaços, versionado, escrita segura, mundo × personagens, itens no chão e estruturas da partida). Versionado e com migração para receber depois a progressão RPG, sem campos fictícios (A10.9).
  - **02.5F** Morte e renascimento (regras do 2D, mochila no corpo, cama). Revisar aqui os fins simultâneos de condições (hoje, provisoriamente, na ordem de aplicação; C4) junto da morte infectada.
  - **02.5G** Integração e validação (regressão, resoluções, desempenho).
- **02.6** Ciclo solar: sol/lua e WorldEnvironment das 6 fases, ligados ao relógio da 02.2.
- **02.7** Benchmark com texturas CC0 e integração (comparação final Forward+/Mobile/Compatibility). Baixar as texturas CC0 pede o ok do Victor na hora.

Modelos, terrenos e vegetação definitivos continuam no M3D-04 e no M3D-05.

Escopo oficial do marco:
- Vindos do M3D-01: relógio de 6 fases (`core/mundo/relogio.gd`, lógica do `dia_noite`), ciclo e fases do sol (WorldEnvironment por fase) e benchmark Forward+/Mobile/Compatibility (Baixo/Médio) com texturas CC0 → `docs/DESEMPENHO.md`. **Medir fps no PC do Victor.**
- `PersonagemDados`: vitais, fome, sede, fôlego, cansaço, peso.
- Itens, inventário e UI da mochila, loot e fabricar.
- Água, fogueira, cama, doenças e infecção (+ sangue).
- HUD, diário (J), painel Missões, menu ESC, modo dev (F1) e save/load.
- Testes headless de cada sistema portado.

**Ferramenta paralela — Afterkin World Editor (AWE):** editor do mundo dentro da Godot, arquitetura e cronograma **aprovados** em 02/12/2026 (`ROADMAP_AWE.md`). AWE-00 depois do M3D-02; AWE-01 no começo do M3D-03, com marcadores básicos, para montar a Vila dos Pescadores e o ato 1 já no AWE desde os blocos cinza. Os módulos acompanham os marcos abaixo sem mudar o escopo deles.

## M3D-03 — Ato 1 inteiro em blocos cinza (o jogo de verdade, sem arte)
- **Progressão RPG, núcleo mínimo** (A10.9): níveis, XP, pontos de atributo e de habilidade, aprendizado pela prática, primeiras habilidades em F1–F4; testes de balanceamento desde já. Sem escala global dos inimigos.
- Vila dos Pescadores em blocos: muro, 2 portões, torres, casas, enfermaria, praça, fogueira, mural.
- O ninho, a estrada da costa e o Santuário do Sol.
- NPCs com navegação e rotina; comunidades, conversas, reputação, escambo, simulação, Medicina, vida na comunidade, portaria, vigilância, consequências.
- Inimigos (zumbi, rato, vampiro, Mãe da Colônia) com sentidos, caça e mordida.
- **Condições que provocam condições** (princípio de design de 11/12/2026, sem relação aprovada): planejar com a Medicina, o combate e os ferimentos. A lista modular de condições (C4, `Condicoes`) já recebe categorias novas (ferimentos, sintomas) e o campo de causa; sintomas novos, relações causais e tratamentos novos entram só aqui.
- **Ferimentos localizados, núcleo** (decisão de planejamento de 11/12/2026): integrado ao combate e à Medicina, mostrado no mapa corporal do diário (respeitando o Diagnóstico); expansão gradual depois.
- Combate com a **ação contextual** do botão direito, remapeável: mira (armas de disparo), guarda (punhos e armas brancas) ou erguer o escudo.
  - O corpo acompanha o cursor e WASD continua relativo à câmera.
  - O botão esquerdo ataca e depois volta à guarda.
  - Escudos direcionais por material e tipo de impacto.
  - Ver `DECISOES_DESIGN.md` A8.
- Cutscene, enfermaria, missão principal e a noite do ataque.
- **Playtest do ato 1 em 3D.** Ele substitui ou complementa o 3.8, conforme a resposta à A6.1.

## M3D-04 — Fatia visual (decide o visual e o orçamento)
- Animações e efeitos audiovisuais das primeiras habilidades (A10.9).
- A rua da Vila com arte final: muro, portões, torres, casas, carros, postes, mato.
- Um humano e um vampiro animados.
- Pipeline avançado de personagens no Blender: rig padrão e retarget, biblioteca de animações, roupas modulares, bake de texturas PBR (ver `PIPELINE_BLENDER.md` e `PENDENCIAS.md`).
- Rever a colisão do personagem deitado com o modelo definitivo (pendência do M3D-01).
- Área de equipamento do inventário: trocar a silhueta provisória pelo personagem 3D real com roupas, mochila e equipamentos visíveis (pré-visualização econômica; ver `DECISOES_DESIGN.md`, revisão 4 da 02.5B).
- Luz das 6 fases.
- **Teste de desempenho:** a noite do ataque com 15 vampiros e 7 NPCs, na meta de `PADRAO_TECNICO.md` §5.
- Presets Baixo, Médio e Alto no menu. Depois: Ultra e Personalizado, com ajuste individual de cada recurso (só o que tiver efeito real; `DECISOES_DESIGN.md` A9).
- Aprovação do Victor do estilo. A direção já é oficial desde 09/12/2026: realismo estilizado detalhado (`BIBLIA_DE_ARTE.md`). Os protótipos A/B/C validam a intensidade de estilização, a qualidade, a coerência e o desempenho dentro dela (`DECISOES_DESIGN.md` A11.2).

## M3D-05 — Mundo
- Mapa menor aprovado pelo Victor (tamanho e lista de lugares).
- Porto Atlântico (kit modular), estradas, lago, rio, mangue, semiárido.
- Vegetação com MultiMesh e LOD; streaming por área.
- Errantes e bandos; rumores com regiões em metros.
- Mapa do mundo (M), minimapa e descobertas.
- Calibrar as distâncias que dependiam do tamanho do mapa (A4).

## M3D-06 — Teste de rede
- Autoridade do anfitrião, sincronização e persistência da progressão RPG no co-op (A10.9).
- Cooperativo **integrado ao Modo História** (não é um modo separado): o anfitrião hospeda a campanha.
- Sala no host (ENet), 2 a 4 jogadores.
- Depois Epic Online Services (lobby, amigos, retransmissão), **código de convite** (mostrado e copiável no menu da sessão) e convite da Steam; entrar numa campanha já em andamento; "Entrar com código" no menu do Modo História.
- Menu ESC do co-op: não pausa; convidar amigos, informações da partida, código, copiar, anfitrião.
- Pendentes a decidir antes: limite definitivo, persistência dos convidados, entrada narrativa de quem chega depois, desconexões, transformação e alianças entre os participantes (A9.4).
- Configurações da sala; caído e reanimação.
- Medir 10 jogadores.

## M3D-07 — Marcos de design que faltam (no 3D)
1. **Níveis de habilidade** (hobbies e trabalhos dão nível; a missão do mestre dá o máximo). Trabalhos com algo para fazer (💭). **Aprovado em 07/12/2026: passa a "progressão RPG": árvores de habilidades, missões de especialização, especializações avançadas e híbridas; níveis do personagem e das habilidades coexistem** (`DECISOES_DESIGN.md` A10).
2. **Etapa 2b:** Mangue Vermelho (Assassinos), Vila Nova da Serra, Rancho do Cânion, Lago da Águia; skill `afterkin-npc`.
3. **Marco 4 — vida de vampiro:**
   - sangue, sol, território vampírico, Furtividade, ecos das especializações e bônus ao voltar a ser humano;
   - trégua de 2 dias com o amigo que virou, e cativo;
   - NPC mordido vira em 24 h;
   - habilidades biológicas e transformação × progressão RPG (A10.9).
4. **Marco 5 — guerra das raças:**
   - bases e bosses por espécie, base-mestra com totem, Ancestral e fortaleza humana;
   - ritual, os quatro finais e raça extinta ("apenas uma raça sobreviverá"; base mestra com boss próprio, totem mestre, reforços entre espécies aliadas);
   - o NPC do ato 2;
   - balanceamento aprofundado entre raças e espécies (A10.9).
5. **Marco 6 — base e cercos:** construção, Engenharia, cercos noturnos, cela de quarentena.
6. **Cutscene completa de abertura**, com arte.

## Progressão RPG (decisão de 07/12/2026; distribuição aprovada)
- Nível, XP, atributos, pontos de habilidade, habilidades em F1–F4, árvores e especializações (`DECISOES_DESIGN.md` A10). Nada se implementa antes do marco.
- Aprovado: núcleo mínimo e testes de balanceamento no **M3D-03**; animações no **M3D-04**; autoridade e sincronização no **M3D-06**; árvores e especializações no **M3D-07 item 1**; biologia e transformação no **marco 4**; balanceamento entre raças no **marco 5**; PvP e Eras na fase MMORPG.

## Multiplayer — MMORPG (fase futura independente; sem numeração)
- Modo independente da campanha, já aprovado como conceito (`DECISOES_DESIGN.md` A9): servidores com um personagem por jogador, seleção de personagem com o personagem 3D real e "Acordar", escolha de raça e espécie, comércio, invasões, guerra entre raças, morte com cadáver saqueável.
- **Fase futura independente** (07/12/2026), depois do núcleo e do co-op validados; roadmap próprio só então. Formato dos servidores em estudo (Eras preferidas; A10.5).
- **Não entra em nenhum marco atual.** Quando e como (infraestrutura, hospedagem, capacidade, modelo comercial) são decisões do Victor (A9.4, A9.7).
- Até lá, o desenvolvimento segue na fundação e na campanha, sem antecipar rede nem abstrações.

## Direções conceituais de 08/12/2026 (não mudam a sequência dos marcos)
- **ADS — Afterkin Development Suite** (`ADS.md`): o AWE passa a ser um de seus módulos, com o cronograma do `ROADMAP_AWE.md` intacto. Os outros módulos (AAW, ACE, AGE, ASE, AQ) entram só por necessidade de um marco, com aprovação.
- **Menu definitivo** (`ESPEC_FUNDO_MENU.md`): referência aprovada; o vídeo é um intermediário possível; o cenário 3D (ASE) vem depois dos assets do M3D-04.
- **Bíblia de Arte v1.0 ✅ (`BIBLIA_DE_ARTE.md`, 09/12/2026) · protótipos de arte A/B/C · skills de arte e áudio (criadas em 09/12/2026, `SKILLS_ARTE.md`)** (`DIRECAO_ARTISTICA.md` §10). Os protótipos vêm de fora e não têm data.

## Fora do escopo por enquanto
- Servidor dedicado 24 h (necessário para o MMORPG; ver acima).
- PvP fora dos casos da guerra das raças (o MMORPG terá guerra entre raças; ver acima).
- Bestiais e Necróticos jogáveis.
- Estações do ano.
- Sistemas novos de veículo.
