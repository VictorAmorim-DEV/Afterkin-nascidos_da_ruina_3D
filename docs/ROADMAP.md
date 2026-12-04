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
  - **02.5C** Menu ESC, configurações, diário (caderno), painel DEV (F5), diagnósticos preservados.
  - **02.5D** Criação do personagem (espécie, gênero, origem, kit).
  - **02.5E** Salvamento e carregamento (3 espaços, versionado, escrita segura, mundo × personagens, itens no chão e estruturas da partida).
  - **02.5F** Morte e renascimento (regras do 2D, mochila no corpo, cama).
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
- Vila dos Pescadores em blocos: muro, 2 portões, torres, casas, enfermaria, praça, fogueira, mural.
- O ninho, a estrada da costa e o Santuário do Sol.
- NPCs com navegação e rotina; comunidades, conversas, reputação, escambo, simulação, Medicina, vida na comunidade, portaria, vigilância, consequências.
- Inimigos (zumbi, rato, vampiro, Mãe da Colônia) com sentidos, caça e mordida.
- Combate com a **ação contextual** do botão direito, remapeável: mira (armas de disparo), guarda (punhos e armas brancas) ou erguer o escudo.
  - O corpo acompanha o cursor e WASD continua relativo à câmera.
  - O botão esquerdo ataca e depois volta à guarda.
  - Escudos direcionais por material e tipo de impacto.
  - Ver `DECISOES_DESIGN.md` A8.
- Cutscene, enfermaria, missão principal e a noite do ataque.
- **Playtest do ato 1 em 3D.** Ele substitui ou complementa o 3.8, conforme a resposta à A6.1.

## M3D-04 — Fatia visual (decide o visual e o orçamento)
- A rua da Vila com arte final: muro, portões, torres, casas, carros, postes, mato.
- Um humano e um vampiro animados.
- Pipeline avançado de personagens no Blender: rig padrão e retarget, biblioteca de animações, roupas modulares, bake de texturas PBR (ver `PIPELINE_BLENDER.md` e `PENDENCIAS.md`).
- Rever a colisão do personagem deitado com o modelo definitivo (pendência do M3D-01).
- Área de equipamento do inventário: trocar a silhueta provisória pelo personagem 3D real com roupas, mochila e equipamentos visíveis (pré-visualização econômica; ver `DECISOES_DESIGN.md`, revisão 4 da 02.5B).
- Luz das 6 fases.
- **Teste de desempenho:** a noite do ataque com 15 vampiros e 7 NPCs, na meta de `PADRAO_TECNICO.md` §5.
- Presets Baixo, Médio e Alto no menu.
- Aprovação do Victor do estilo realista mid-poly.

## M3D-05 — Mundo
- Mapa menor aprovado pelo Victor (tamanho e lista de lugares).
- Porto Atlântico (kit modular), estradas, lago, rio, mangue, semiárido.
- Vegetação com MultiMesh e LOD; streaming por área.
- Errantes e bandos; rumores com regiões em metros.
- Mapa do mundo (M), minimapa e descobertas.
- Calibrar as distâncias que dependiam do tamanho do mapa (A4).

## M3D-06 — Teste de rede
- Sala no host (ENet), 2 a 4 jogadores.
- Depois Epic Online Services (lobby, amigos, retransmissão), código da sala e convite da Steam.
- Configurações da sala; caído e reanimação.
- Medir 10 jogadores.

## M3D-07 — Marcos de design que faltam (no 3D)
1. **Níveis de habilidade** (hobbies e trabalhos dão nível; a missão do mestre dá o máximo). Trabalhos com algo para fazer (💭).
2. **Etapa 2b:** Mangue Vermelho (Assassinos), Vila Nova da Serra, Rancho do Cânion, Lago da Águia; skill `afterkin-npc`.
3. **Marco 4 — vida de vampiro:**
   - sangue, sol, território vampírico, Furtividade, ecos das especializações e bônus ao voltar a ser humano;
   - trégua de 2 dias com o amigo que virou, e cativo;
   - NPC mordido vira em 24 h.
4. **Marco 5 — guerra das raças:**
   - bases e bosses por espécie, base-mestra com totem, Ancestral e fortaleza humana;
   - ritual, os quatro finais e raça extinta;
   - o NPC do ato 2.
5. **Marco 6 — base e cercos:** construção, Engenharia, cercos noturnos, cela de quarentena.
6. **Cutscene completa de abertura**, com arte.

## Fora do escopo por enquanto
- Servidor dedicado 24 h.
- PvP fora dos casos da guerra das raças.
- Bestiais e Necróticos jogáveis.
- Estações do ano.
- Sistemas novos de veículo.
