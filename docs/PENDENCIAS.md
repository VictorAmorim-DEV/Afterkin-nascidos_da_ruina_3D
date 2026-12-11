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

## M3D-01 — Esqueleto 3D  ✅ aprovado pelo Victor (28/11/2026)
Commit da base: `ab43604`. Complementos: `36990e1`.
- ✅ Testes automatizados: 94 verificações headless passando (`_teste_ponte` 15, `_teste_controles` 16, `_teste_camera` 21, `_teste_jogador` 42).
- ✅ `ponte/`: `Plano` (metros, XZ, conversão do 2D), `Jogadores` (lista por jogador) e `Controles` (copiado do 2D, teclas originais + câmera e monitor). Testes `_teste_ponte`, `_teste_controles`.
- ✅ `entidades/jogador/`: cápsula `CharacterBody3D`; andar 1,58, correr 2,59 e agachado 0,85 m/s (valores do 2D); aceleração/frenagem; gravidade; agachar alterna e não levanta embaixo de teto. O corpo só recebe intenções; o `ControladorLocal` lê teclas e câmera. Teste `_teste_jogador`.
- ✅ `mundo3d/camera/`: rig em perspectiva, 55°, FOV 32°, giro inicial 45°, zoom 10–40 m na rodinha, segue suave (interpolação de física), giro em passos de 90° (opção `giro_ativo`, passo ajustável para 45°). Teste `_teste_camera`.
- ✅ `mundo3d/ambiente/`: sol com sombra (2 cascatas, 60 m) e céu procedural; SSAO, SSR, SDFGI, glow e neblina desligados.
- ✅ Cena `mundo3d/lugares/teste_cinza/` (100 × 100 m, gerada por `tools/gerar_teste_cinza.gd`): muros, caixas, pilares, túnel baixo (1,3 m), rampas de 20° e 55°, plataforma.
- ✅ Monitor de desempenho (F3): FPS, tempo de frame (média e pior), objetos, draw calls, primitivas, RAM, VRAM e posição do jogador.
- ✅ Tela provisória de controles (ESC) para remapear e restaurar; pausa o jogo.
- ✅ Playtest do Victor: 13/13 critérios da base e todos os complementos, sem erros nem travamentos.
- ✅ Teclas de girar a câmera mantidas: `,` e `.`.
- ✅ Complementos (aprovados no playtest):
  - Pular (Espaço, 0,55 m no ápice); agachado ou deitado, o pulo primeiro levanta (como no 2D).
  - Deitar (Z, alterna): 0,38 m/s (19 u/s do 2D), colisão de 0,7 m; Ctrl deitado → agachado.
  - Subir degraus até 0,35 m andando (meio-fio, escada); 0,45 m só pulando; rampa íngreme continua barrada.
  - Não levanta (nem agacha a partir de deitado, nem pula) com obstáculo acima.
  - Velocidades, alturas, pulo e degrau como `@export` no Inspetor do `jogador.tscn` (grupos Velocidades, Corpo, Pulo e degraus).
  - Pular e Deitar na tela de controles (ESC).
  - Cena: meio-fio, escada de 5 degraus, degrau alto de 0,45 m e fresta de 0,9 m. `_teste_jogador`: 42 verificações.
- 💭 Velocidade de andar do 2D (1,58 m/s): avaliar em playtests futuros.

## M3D-02.4 — Sobrevivência (✅ `85bab31`, aprovada integralmente em 02/12/2026 após o playtest final, 532 verificações)
- ✅ Regras e balanceamento centralizados em `data/sobrevivencia/regras.json` (valores do 2D, sem mudança), lidos por `RegrasSobrevivencia`.
- ✅ **Usar itens** (`core/sobrevivencia/uso_itens.gd`): avalia requisitos e efeito sem mexer em nada, só então consome.
  - Comida (+35 fome, +8 vida, menos com a infecção), água limpa/suja (+60 sede, devolve a garrafa; suja incuba disenteria em 35%), soro, bandagem (15/35), antibiótico, antídoto, soro de contenção, kit cirúrgico (1 h no relógio do mundo), fogueira e cama (montadas pelo mundo).
  - O item sai do slot escolhido; o recipiente só volta se couber, conferido **antes** (`Inventario.cabe_ao_trocar`): sem perda nem duplicação.
- ✅ **Água** (`core/sobrevivencia/agua.gd` + `PontoAgua`): poça (50%), rio (15%), mar (não serve); E enche as garrafas com água suja e bebe um gole (+50).
- ✅ **Fogueira** (`FogueiraDados` + `Fogueira3D`): ver a revisão 2 abaixo (persistente, combustível, ignição). Ferve uma garrafa a cada 6 s ao lado, acesa. Luz quente sem sombra.
- ✅ **Sono e descanso** (`core/sobrevivencia/sono.gd` + `Cama3D`): menu da cama (descansar, dormir, recolher, cancelar). Descansar: +14/h, mexer-se ou E levanta. Dormir: 6–7 h pelo relógio único, fome/sede a 60%, doença sem se resolver, acorda com descanso 100 e fôlego cheio. Sem sono acima de 90; perigo a 14 m bloqueia.
- ✅ **Doenças** (`core/sobrevivencia/doencas.gd`): Leptospirose, Febre da carniça e Disenteria do 2D, com estágios, sintomas (fôlego, velocidade, fome, vida/s, sede), avisos, incubação de 2–5 h, contágio por mordida e fim (morte/resistência).
- ✅ **Infecção vampírica** (`core/sobrevivencia/infeccao.gd`): 4 estágios em 48 h, soro de contenção, antídoto em camadas, sequela, chance da mordida (postura, costas, cachecol), comida, sol e diagnóstico do médico.
- ✅ **Sangue** (`core/sobrevivencia/sangue.gd`): só a regra de beber (bicho, corpo, pessoa), com força, velocidade, duração e o avanço da infecção.
- ✅ **Espécies:** vampiro sem sede e sem água, sol inteiro; zumbi 15% mais lento e imune ao rato; rato com 60 de vida e 25% mais rápido. Sol em segundos reais acima de 60 s, protegido à noite (`Relogio.eh_noite`) e embaixo de uma `Cobertura`.
- ✅ Ponte `Interacoes` (interativos por grupo, menu, cobertura, perigo, usar item) e `MontadorEstruturas`. Os interativos são @export + `para_dict()`, prontos para o AWE.
- ✅ Interface provisória: botão Usar e o efeito antes de usar (I); avisos e "E — ..." na tela (`ui/hud/interacao_teste.gd`); F4 com doença, sintomas, sol, sangue, habilidades e botões de doença, mordida, infecção +12 h, curar, sangue, espécie, meio-dia/noite e habilidades.
- ✅ Cena de teste: poça, rio, mar, fogueira da comunidade, tenda (cobertura) e cama.
- ✅ Testes da primeira versão: `_teste_sobrevivencia` 119 e `_teste_interativos` 26 (470 no total).
- ✅ Decidido no playtest (02/12/2026): fim da infecção fica no Limiar até o marco de transformação; sono no multiplayer, no marco do multiplayer; comer com a fome cheia continua permitido (máx. 100).
- ✅ **Revisão 2 (playtest de 02/12/2026; `DECISOES_DESIGN.md` A8):**
  - Mochila cheia não impede consumir: a garrafa (e a água fervida) vai para o chão. Itens no chão básicos antecipados da 02.5 (`ItemNoChao3D`: largar, recolher, visual provisório; botões Largar na tela I).
  - Fogueira persistente: estrutura (`Fogueira3D`) separada do fogo (`FogueiraDados`: aceso, combustível, tarefa). Abastecer, acender (isqueiro/broca), apagar guardando o combustível, reacender, apagar sozinha sem combustível, ferver acesa, aquecer a 2,5 m. Comunidade: sempre acesa.
  - Itens novos: folhas secas, galho, lenha, isqueiro, broca manual (`Fogo` + `regras.json`). Madeira = tronco; rachar com o machado na mão = 2 lenhas (E provisório).
  - Origem `mapa` × `partida` em todo interativo e item no chão; `para_dict()` com o estado do fogo. Cena de teste com fogueira do mapa sem combustível e 2 troncos.
  - Testes: `_teste_sobrevivencia` 143 e `_teste_interativos` 44 (as checagens da fogueira que sumia viraram as da regra nova). Total de **512 na Godot**, todos passando.
- ✅ Aprovados experimentalmente (02/12/2026): folhas 15 min, galho 45 min, lenha 2 h, isqueiro 2 s / 30 cargas, broca 10 s / 20 usos, fogueira montada com 3 h.
- ✅ **Revisão 3 (ajustes finais de 02/12/2026):**
  - Aquecimento gradual: ambiente, alvo e atual separados; +10 °C até 0,5 m, zero aos 2,5 m; sobe 0,5 °C/s e desce 0,25 °C/s (tempo real, pausa respeitada); a fogueira mais forte vale, sem somar. Valores em `regras.json` ("fogueira"); F4 mostra os quatro números.
  - Capacidade de 24 h na fogueira comum: o excesso é recusado sem perder o item. A da comunidade não muda.
  - Receita da broca manual (2 madeiras + 1 pano). Isqueiro no saque (cômoda, armário da cozinha, gaveta da mesa), no fim das listas para não mudar os sorteios do 2D.
  - Testes: `_teste_sobrevivencia` 159 e `_teste_interativos` 48. Total de **532 na Godot**, todos passando.
- 💭 Avaliar no futuro: hipotermia, hipertermia, doenças ligadas ao frio e um sistema de temperatura corporal (o calor acumulado da fogueira já existe para isso).
- ⬜ Revisar a velocidade do zumbi (achada rápida no playtest) quando os personagens e as animações estiverem prontos (M3D-04). Não mudou agora.
- ⬜ M3D-03: rachar com o golpe do machado (botão esquerdo), animação e desgaste; folhas e galhos no mundo (coleta); isqueiro e broca nas tabelas de saque.
- ⬜ 02.5: save dos itens no chão e das estruturas da partida (pela `origem`); juntar pilhas iguais no chão, se precisar.
- ⬜ 02.5: tela escura do sono e da cirurgia; renascer na cama (Respawn).
- ⬜ M3D-03: alvos do sangue (corpos, NPCs, rapto, arrastar, faro, crime), inimigos de verdade (`perigo_perto` já procura o grupo "inimigo"), barril de água limpa da comunidade, ruído da fervura (`Fogueira3D.ruido()`), visão no escuro (`Infeccao.visao_escuro`), olhos mudados e NPCs que notam.
- ⬜ Rádio (rumores, M3D-03) e totem (território): o uso recusa sem gastar.
- ⬜ Habilidades: `PersonagemDados.habilidades` (salvas) e `tem_habilidade()`; o aprendizado com o mestre vem com a Medicina (M3D-03).
- ⬜ Rato alternar a forma (Q) é transformação: fica para depois.

## M3D-02.3 — Itens e inventário (✅ `ad57914`, aprovada em 02/12/2026, 325 verificações)
- ✅ Catálogo do 2D em `data/itens/itens.json` (28 itens, valores iguais) e `data/itens/receitas.json` (receitas, custo do totem, recipientes).
  - `core/sobrevivencia/itens.gd` traz as funções do 2D, mais: definição × instância, `uid` nos não empilháveis e recursos visuais opcionais (`modelo`, `material`, `icone`).
  - Também prepara a compatibilidade por corpo (`corpos`, `especies`), sem nenhuma restrição ainda.
- ✅ `core/sobrevivencia/inventario.gd`, portado do 2D:
  - 20 slots, 35 kg, pilhas, adicionar (tudo ou nada / parcial), remover, retirar e mover;
  - ferramenta equipada na mão e três encaixes de acessório (pescoço, cabeça, olhos);
  - kit inicial e kit da origem.
  - Novo: dividir pilha, transferir entre inventários (sem perder nem duplicar, com o estado individual junto) e pilhas que só se juntam com o mesmo estado.
  - O que não cabe sai pelo sinal `sobrou`.
  - `para_dict`/`de_dict` com as chaves do save do 2D; lê também o formato antigo do acessório.
- ✅ `PersonagemDados.inventario`: o peso vira `carga` (sobrecarga do 2D) e entra na velocidade, no gasto de fôlego e no pulo pelas fórmulas do 2D, sobre o fôlego experimental aprovado. `definir_raca`/`definir_origem` dão os kits, como no 2D.
- ✅ Tela provisória `ui/telas/inventario_teste/` (tecla I): mochila + baú de teste, adicionar, remover, dividir, mover, transferir, equipar, vestir/tirar, novo personagem com kit, peso, capacidade e efeitos.
- ✅ Testes: `_teste_inventario` 76 (18 de fabricar e do painel da receita) e `_teste_personagem` 55 (+2: o peso no corpo). Regressão: relogio 28, jogador 47, câmera 21, controles 16, ponte 15, gráficos 41, pipeline_glb 26. Total de 325 na Godot.
- ✅ **Fabricar simples do 2D** (decisão de 02/12/2026): `Inventario.fabricar()`.
  - Regras do 2D: receitas de Medicina pedem a habilidade, um totem por jogador (`tier` 0), descontos do Mecânico, do Mestre de Obras e da bancada, e a garrafa volta quando a receita gasta água limpa.
  - Simula numa cópia antes de mexer: sem perder nem duplicar.
  - A tela I fabrica, com caixas de teste para a habilidade e a bancada.
  - Painel da receita (playtest de 02/12/2026): produto e quantidade, materiais com o que tem e o que precisa (verde/vermelho, quanto falta), custo efetivo com desconto, habilidade e demais requisitos, motivo e "Fabricar" desabilitado. Todas as receitas aparecem, mesmo as indisponíveis.
    - Vem de `Inventario.analisar_receita()`, a mesma conferência que `fabricar()` usa: o custo exibido é o gasto.
- ✅ **02.4:** beber água (e qualquer item em recipiente) devolve o recipiente vazio, conferido antes de consumir.
- ✅ Decidido em 02/12/2026: usar itens → 02.4; itens no chão e ícones provisórios → 02.5. Os 20 slots, os 35 kg e os modificadores de peso continuam por enquanto.
- ✅ Equipamento modular decidido e registrado (`DECISOES_DESIGN.md` A8): camadas, 12 encaixes, mão principal e secundária, armas de duas mãos, escudo, mochilas com conteúdo próprio, peso total sem dupla contagem e compatibilidade por corpo. Implementação e valores nos marcos correspondentes (roupas e modelos no M3D-04).
- ⬜ Habilidades (Medicina etc.): `PersonagemDados.habilidades` existe desde a 02.4, mas `fabricar` ainda recebe a lista de quem chama. Ligar quando as especializações forem portadas.
- ⬜ Totem colocado no mundo (território) ainda não existe: `fabricar` recebe `totem_ativo` de quem chama.
- ⬜ M3D-03: o +80 de ruído andando com sobrecarga (2D) entra com os sentidos dos inimigos.
- ⬜ Vasculhar recipientes (`Itens.saque` já portado, com as tabelas do 2D) entra com os lugares e móveis do M3D-03.

## AWE — Afterkin World Editor (decisão de 02/12/2026; `ROADMAP_AWE.md`)
- ✅ Arquitetura e cronograma aprovados (02/12/2026; `DECISOES_DESIGN.md` A8).
- ⬜ AWE-00 depois do M3D-02 (antes do M3D-03): catálogo, formato do bloco (JSON com `uid`), carregador em jogo, esqueleto do `EditorPlugin`, validador headless e exclusão do addon na exportação, versão do formato e a nova convenção de mapas no `ARQUITETURA.md`.
- ⬜ AWE-01 no começo do M3D-03, com **marcadores básicos** (loot, spawn, NPC, cama), aprovado: a Vila dos Pescadores e o ato 1 já nascem no AWE.
- 💭 Terreno do AWE-03: Terrain3D (MIT) × sistema próprio, pendente de avaliação técnica e benchmark. Não instalar antes.
- ⬜ Antes do AWE-00: o tamanho do mapa (A6.4) define o tamanho do bloco. Pode começar configurável.

## M3D-03 — combate contextual (decisão de 30/11/2026, `DECISOES_DESIGN.md` A8)
- ⬜ **Ação contextual** no botão direito, remapeável (substitui o `guard` do 2D; sem Alt):
  - mira com arma de disparo, guarda com punhos ou arma branca, erguer o escudo com escudo compatível.
  - Enquanto pressionada, o corpo gira para o cursor (só no plano horizontal) e WASD continua relativo à câmera, em qualquer giro.
  - Ponto de entrada: `ControladorLocal` (intenção) + `Jogador._virar_para`.
- ⬜ **Guarda e ataque:**
  - a guarda sem escudo não reduz dano;
  - o botão esquerdo ataca conforme o equipamento e sai da guarda durante o ataque;
  - depois da recuperação, volta à guarda se o botão direito seguir pressionado.
- ⬜ **Escudos:**
  - frontais e direcionais, só com impacto efetivo; redução por material, condição, resistência e tipo de ataque (físico, corpo a corpo, projétil);
  - o impacto gasta fôlego e durabilidade e pode desequilibrar; projéteis fortes podem atravessar ou destruir;
  - tipos improvisado, reforçado e balístico; a proteção cai enquanto um ataque tira o escudo da posição.
- 💭 Proposta experimental: um tiro de calibre .50 destrói escudos convencionais.
- ⬜ Definir e balancear ângulos, reduções, resistências, durabilidade, fôlego e desequilíbrio no M3D-03.
- ⬜ Animações (M3D-04): clipe pela direção do deslocamento em relação ao corpo; o estado de postura/velocidade já existe (`Jogador.EstadoMov`).

## M3D-04 — itens vindos do M3D-01
- ⬜ Rever a colisão do personagem deitado com o modelo definitivo: hoje é a cápsula mínima (0,7 m) no lugar do corpo, e as pernas do visual podem entrar em paredes.

## M3D-02.1 — Preparação gráfica ✅ aprovada pelo Victor após playtest (30/11/2026) — `c858ab5`
- ✅ Laboratório `mundo3d/lugares/benchmark/benchmark.tscn`: terreno de 100 × 100 m e 260 blocos de carga, determinístico; reaproveita jogador, câmera, controles e monitor. A cena do M3D-01 ficou intacta.
- ✅ `ponte/graficos.gd` + `data/graficos/perfis.json`: perfis Baixo/Médio/Alto e opções de sombras, escala, AA, distância, SSAO, brilho, neblina simples e V-Sync. Nada automático; avisos por renderizador. Tela F2 (`ui/telas/graficos/`). Ação "graficos" nos Controles.
- ✅ Benchmark padronizado (`data/graficos/benchmark.json`, coletor com média, mínimo e 1% low); pela tela ou pela linha de comando, nos três renderizadores. Resultados em `docs/DESEMPENHO.md`.
- ✅ Pasta de dados própria (`afterkin_3d`): o 3D usava a mesma pasta `user://` do 2D, e o `configuracoes.cfg` tinha o mesmo nome. O arquivo do 2D não foi alterado.
- ✅ `_teste_graficos`: 41 verificações. Regressão: 161 na Godot + 15 no Blender.
- ✅ Conflito de escopo decidido: vale o escopo oficial. Subetapas reorganizadas no `ROADMAP.md` (02.2 núcleo + lógica do relógio, 02.3 itens, 02.4 sobrevivência, 02.5 HUD/diário/save, 02.6 ciclo solar, 02.7 benchmark CC0 e integração). Arte definitiva fica no M3D-04/05.
- ✅ Forward+ mantido como renderizador principal experimental; perfis seguem configuráveis. Os números do benchmark são referência inicial, não o desempenho do jogo final.
- 💭 Revisar os valores dos perfis no benchmark final (02.7), com carga representativa.

## Modos de jogo, cooperativo e MMORPG (decisões do Victor de 06/12/2026; só documentadas — `DECISOES_DESIGN.md` A9)
- ✅ Documentado: dois modos (Modo História com cooperativo integrado; Multiplayer — MMORPG), "apenas uma raça sobreviverá", menu principal e submenus, fluxos e tela de seleção do MMORPG, bases/bosses/totem mestre, comércio, morte no MMORPG, ESC e pausa, gráficos futuros, arquitetura futura.
- ✅ **Conflitos da A9.7 resolvidos pelo Victor (07/12/2026, A10.1)** — histórico: escolha de raça no MMORPG × "contra o escolha sua raça"; humano sem espécie; naturezas jogáveis no MMORPG; em que marco entra o MMORPG (servidor 24 h e PvP estão fora do escopo); "sem nível/hotbar" no MMORPG; cutscene de quem entra depois; campanha sem o anfitrião; raça extinta no MMORPG; onde fica o menu principal (02.5C ou 02.5E).
- ⬜ **Co-op da campanha (antes do M3D-06):** limite definitivo (10 como objetivo); conexão, descoberta de sessões e retransmissão; persistência dos convidados; entrada narrativa em campanha em andamento; desconexões; transformação e alianças entre participantes.
- ⬜ **MMORPG (sem marco):** infraestrutura, hospedagem, capacidade, modelo comercial; renascimento de bosses, janelas de invasão, proteção offline, extinção e destino dos extintos, fim/reinício de servidores, temporadas, equilíbrio de população; mercados negros (segurança, neutralidade, economia, taxas, NPCs, lugares); morte (saque entre aliados, habilidades, respawn, duração dos cadáveres); especializações na seleção de personagem.
- ⬜ **Adaptar depois** o que conflitar com "apenas uma raça sobreviverá" e com os dois modos, sistema a sistema, quando cada um for implementado (sem reescrever o histórico).
- ⬜ **Arquitetura futura (marcos apropriados, sem antecipar):** separar campanha local, co-op hospedado e MMORPG; autoridade do anfitrião/servidor; sincronização (entidades, combate, inventários, equipamentos, estruturas); IDs persistentes (personagens, servidores, itens, estruturas); persistência; validação de ações; anti-trapaça e anti-duplicação; testes de desempenho e escala.
- ⬜ **Gráficos (M3D-04 em diante):** presets aprovados em 09/12/2026, Ultra, Alto, Médio, Baixo e Personalizado. Ajuste individual por recurso, com níveis de qualidade e "Desativado" quando aplicável; só opções com efeito real (`PADRAO_TECNICO.md`).

## M3D-02.5C — requisitos (06/12/2026) e etapas (07/12/2026: C1 menus, C2 configurações, C3 diário, C4 painel DEV e validação)
- ✅ **C1 — menu principal e menu de pausa** concluída e aprovada pelo Victor em 08/12/2026 (commit `006e797`) (`DECISOES_DESIGN.md`, "Menu principal e menu de pausa"; `tests/_teste_menus.gd`, 78 verificações; capturas `tests/util/captura_menus.gd`).
- ✅ **C1 — refinamento rev. 4** (07/12/2026): cenário vivo sem criaturas (vento coerente na vegetação e nos panos, papéis na rua, chama, fumaça, brasas, mar, neblina, sombras de nuvens, câmera lenta); presenças improvisadas retiradas; trilha rev. 2 e logo mantidos. Vegetação e capim do chão com vento mais forte (08/12/2026). Aprovado como fundo **provisório** (não é a referência audiovisual definitiva).
- ⬜ **Trilha definitiva do menu (decisão do Victor):** a provisória é própria. Opções de fonte legal, sempre conferindo a licença na página da faixa no dia do download e guardando cópia dela:
  - CC0 / domínio público, sem crédito obrigatório: FreePD.com; OpenGameArt.org filtrando só CC0.
  - CC BY 4.0, com crédito: incompetech.com (Kevin MacLeod). Crédito: "“Título” Kevin MacLeod (incompetech.com) — Licensed under Creative Commons: By Attribution 4.0".
  - Pixabay Music (licença própria do Pixabay, sem crédito obrigatório): conferir as restrições e o risco de Content ID antes.
  - Encomendar uma trilha original (direitos cedidos por contrato).
- ⬜ **Fundo do menu: caminhos (08/12/2026, direção do Victor; detalhes em `docs/ESPEC_FUNDO_MENU.md`):**
  - ✅ atual e provisório: rev. 4 (cenário vivo por shader), que também é o fallback; sem novos personagens nem truques;
  - ⬜ **possível intermediário (B):** vídeo cinematográfico em loop, produzido fora do projeto. A integração está avaliada:
    `VideoStreamPlayer` com Ogg Theora (`.ogv`), loop, sem áudio e fallback estático. **Não implementar antes de o vídeo existir**;
  - ⬜ **preferencial de longo prazo (C):** cenário 3D real do Afterkin na composição da referência aprovada `AFTERKIN_VISUAL_TARGET_MENU_01.png` (08/12/2026), depois dos assets dos marcos de arte;
  - 💭 vários cenários cinematográficos no menu (regiões e espécies); não definir agora;
  - 💭 alternativa opcional: arte 2D em camadas (especificação guardada).
- ⬜ Logo desenhado definitivo (troca só o nó do logo). Alvo aprovado em 08/12/2026: o logo de `AFTERKIN_VISUAL_TARGET_MENU_01.png` (K avermelhado, subtítulo, desgaste), mantendo a animação. A frase "Apenas uma raça sobreviverá" é opcional. Não implementar agora.
- ✅ **C2 aprovada pelo Victor após o playtest (10/12/2026)**, `cfdd5b3`, regressão 1016/1016.
- ✅ **C3 aprovada pelo Victor após o playtest (11/12/2026)**, commit `1406030` (`feat: conclui M3D-02.5C3 diario do sobrevivente`), regressão 1070/1070 (51 do `_teste_diario.gd`).
- ✅ **C4 aprovada pelo Victor após o playtest (11/12/2026).** Regressão 1175/1175 (+59 do `_teste_painel_dev.gd`, +45 do `_teste_condicoes.gd` e +1 do X das configurações). Os pequenos refinamentos restantes ficam como melhorias futuras.
  - ✅ X de fechar das configurações igual ao do Diário: área 40×40, quadrado 30×30 no meio e X centrado (`PainelConfiguracoes._botao_fechar`). 💭 O X do inventário já é centrado, mas o destaque do mouse ainda ocupa a área inteira: igualar quando o Victor quiser.
  - **Painel DEV** (`ui/telas/dev/painel_dev.gd`, Ctrl+F5 remapeável, só na build de depuração): janela técnica escura à direita, com cinco páginas (Visão geral, Personagem, Inventário, Mundo, Desempenho), cada uma com LEITURA (azul, não muda nada) e AÇÕES (âmbar, mudam o estado). O rodapé mostra o resultado da última ação, ou o motivo da recusa.
  - **Comandos numa fonte só** (`ui/telas/dev/acoes_dev.gd`): o painel e o diagnóstico chamam o mesmo `AcoesDev`. Cada comando confere `Dev.ativo()` (fora da build de depuração não faz nada, mesmo chamado direto) e usa só funções do core, com valores nas faixas válidas. "Novo personagem (kit)" pede um segundo clique.
  - **Consolidado:** ferramentas do inventário (02.5B, absorvidas), botões do diagnóstico (relógio, necessidades, doenças, infecção, sangue, espécie por lista, habilidades simuladas), leitura do monitor e do relógio, perfil gráfico e escala (só leitura), lista dos atalhos DEV configurados, liga/desliga do monitor e do diagnóstico, captura de tela sem o painel (`user://capturas/dev_*.png`).
  - **Revisão do playtest (Victor, 11/12/2026):** o Ctrl+F5 virou o acesso às ferramentas DEV. Monitor e diagnóstico saíram dos controles (antes Ctrl+F7/Ctrl+F8), ligam por botões acesos no painel e continuam na tela depois de fechá-lo (sem rodar nada por frame quando escondidos; removidos fora da build de depuração). O diagnóstico de áudio do menu principal ficou no Ctrl+F8 fixo, só no menu. Ctrl+F6 só no laboratório de benchmark, que ganhou o painel. Ctrl+F9/F10 continuam reservados para a 02.5E. O painel abre sempre na Visão geral. A escala da interface saiu do diagnóstico (desde a C2 fica nas Configurações).
  - **Travas de teste** na página Personagem: invencível, necessidades congeladas e fôlego infinito. Começam desligadas, ficam só na memória do personagem (fora do `para_dict`) e, ligadas, mostram um selo no alto da tela mesmo com o painel fechado. Ganchos pequenos no `PersonagemDados` (dano, morte, horas e fôlego); sem elas ligadas, as regras não mudam.
  - **Condições de saúde modulares (autorizado pelo Victor, 11/12/2026):** causa da substituição: o core guardava UMA condição no campo `doenca` (doença comum OU infecção, herança do 2D), e o comando DEV, `Infeccao.morder` e `Doencas.infectar` o sobrescreviam. Agora `PersonagemDados.condicoes` é uma lista (fonte única, uma entrada por tipo) com as regras em `core/sobrevivencia/condicoes.gd`. Várias doenças comuns e a infecção vampírica coexistem, cada uma com o seu prazo e estágio. Reaplicar não duplica nem reinicia, e incompatível só por regra explícita (hoje: vampiro não pega a infecção vampírica). Os remédios agem na condição certa sem tirar as outras. Os efeitos se combinam pelo pior de cada tipo (igual a antes com uma só). Os fins são processados na ordem de aplicação, sem disparo duplo, e o fim da infecção avisa uma vez só. O save grava `condicoes` e lê o `doenca` antigo. HUD, Diário, diagnóstico e painel DEV listam todas. Testes: `_teste_condicoes.gd` (37).
  - **Decisões do Victor sobre as condições (11/12/2026, após o playtest):**
    - ✅ **aprovado:** reaplicar a mesma doença não duplica nem reinicia o prazo (no 2D, o campo único fazia a mordida nova zerar o relógio);
    - ✅ **aprovado:** água suja pode incubar disenteria mesmo com outras condições compatíveis ativas;
    - ⬜ **provisório até a revisão de Medicina (M3D-03):** o antibiótico age numa condição por dose, a doença comum mais perto do fim; a infecção, só sem doença comum (`UsoItens.alvo_antibiotico`);
    - ⬜ **provisório até o balanceamento (M3D-03):** com várias condições, a vida perdida por segundo é a maior, não a soma (`Condicoes.COMBINACAO`);
    - ⬜ **só provisório, NÃO é regra de design:** fins no mesmo passo resolvidos na ordem de aplicação; depois de uma morte nada mais dispara. Revisar na **02.5F** com morte, renascimento e morte infectada.
  - **Sangue do vampiro (playtest, 11/12/2026):** o sangue recuperava a fome e não a sede. Agora o vampiro recupera as duas, +10 × fonte (bicho +5, corpo +10, pessoa +20), até 100. A fome e os demais efeitos não mudaram; o sol não é tocado.
    - ⬜ **Provisório, decidido pelo Victor (11/12/2026), revisar no desenvolvimento e balanceamento das espécies (M3D-03):** manter fome e sede +10 × fonte (a sede sem valor aprovado, igual à fome: `regras.json`, `sangue.sede`); a sede do vampiro continua sem cair com o tempo; o humano infectado continua recuperando só a fome com sangue.
  - ✅ Do modo dev do 2D entraram invencível, necessidades congeladas e fôlego infinito (travas acima). ⬜ Invisível e voar dependem de inimigos e de colisão (M3D-03 em diante); sem decisão.
  - Recursos que sobraram das versões visuais anteriores (mantidos, compartilhados): `PapelDiario` não é mais desenhado como folha, mas guarda as funções de texto e traço que o diário usa; `assets/ui/diario/papel.png` é a base dos cartões no gerador (não é usada em tempo de jogo). Nenhum arquivo removido.
  - Diário (`TelaDiario`, J remapeável, botão da barra rápida da HUD): categorias à esquerda e a folha da categoria à direita, numa capa de couro envelhecido com moldura de metal (refinamento artístico de 11/12/2026 sobre a nova referência aprovada: `CapaDiario`, `PainelDiario`, `CartaoDiario`, `TexturasDiario`), com texturas rasterizadas geradas pelo projeto (`tools/ui/gerar_texturas_diario.gd` → `assets/ui/diario/`, licença própria), sem download. Não pausa o mundo (contrato das telas da partida); ESC e J fecham; a rodinha nunca vira zoom; pular, interagir, postura, atalhos, habilidades e câmera ficam retidos; o andar continua, como no inventário. Uma tela por vez com o inventário.
  - Funcionais: **Missões** (objetivo atual lido da HUD por inteiro, caixas vazias até existir progresso real, estado do painel e "Ativar painel de missões") e **Personagem** (dia e hora do mundo, temperatura sentida e "O que está acontecendo comigo?" com as condições da HUD, respeitando incubação e Diagnóstico).
  - ⬜ (M3D-03) Em branco, marcadas "em breve": **Habilidades**, **Comunidades** (pessoas e rumores) e **Conhecimento** (descobertas, locais, raças e espécies). Também do M3D-03: inimigos derrotados por tipo e progresso das tarefas. Tempo sobrevivido: com o salvamento (02.5E).
  - ✅ (C3C, 11/12/2026) Abas internas: Missões (Principal | Secundária, lista com grupos recolhíveis, cartão da missão) e Personagem (Status | Atributos | Influências). Atributos e Influências são **estrutura preparada** (`data/ui/diario_personagem.json`), sem valores nem regras.
  - ✅ (refinamento artístico, 11/12/2026; **direção artística aprovada**) Alvo visual: a imagem completa do diário aprovada pelo Victor. O papel saiu do fundo de tudo e ficou nos cartões. Atributos ganhou o quadro **Efeitos dos atributos** (vida máxima, fôlego máximo, capacidade de carga, precisão, resistência à infecção): indicadores **candidatos**, sem valor ("—"). Status ganhou o **mapa corporal** (10 regiões) neutro, só interface.
  - ✅ (ajustes finais, 11/12/2026) X de fechar menor (placa visível 30x30, área clicável 40x40, X centrado) e **atalhos individuais do diário** (versão 6 das teclas, remapeáveis no grupo "Diário" dos controles): J Missões > Principal, P Personagem > Status, K Habilidades, O Comunidades, L Conhecimento. O atalho abre direto na categoria e na aba inicial; com o diário aberto, o de outra categoria navega e o da atual fecha; o botão da HUD abre em Missões > Principal. Quem já usava uma dessas teclas em outra ação continua com ela (a ação nova fica sem tecla). Cada categoria mostra a sua tecla, discreta.
  - ⬜ (M3D-03, decisão de planejamento de 11/12/2026) **Núcleo de ferimentos localizados**, integrado ao combate e à Medicina, com expansão gradual depois. Liga o mapa corporal (`MapaCorporal.definir_estado`), respeitando o Diagnóstico. Hoje nenhuma região tem estado. Não implementar antes do M3D-03.
  - Melhorias não bloqueantes do diário (sem marco fixo; entram quando houver recurso ou sistema):
    - ⬜ Ícones personalizados e preenchidos (atributos, efeitos, influências e categorias), no lugar dos de traço provisórios.
    - ⬜ Retrato real do personagem (depende dos modelos reais).
    - ⬜ Fotografias dos locais e das missões (imagens reais do jogo; também a foto decorativa da coluna de categorias). Nada gerado nem baixado.
    - ⬜ Refinamento da textura de couro (mais marcas e desgaste, como na referência).
    - ⬜ Botões de distribuição de atributos (−/+) maiores e mais legíveis quando o RPG estiver funcional (M3D-03).
    - ⬜ Refinamento anatômico do mapa corporal.
  - ⬜ (M3D-03) Ligar Atributos e Influências ao sistema RPG: atributos definitivos (hoje a proposta A10.5), pontos, efeitos na prévia, relações das influências (hoje vazias) e as áreas definitivas (hoje as da referência, provisórias). Missões secundárias, concluídas, descrições e fotos das missões chegam com o Ato 1. Redefinir desfaz só a distribuição pendente (não é redistribuição de pontos confirmados).
  - 💭 **Anotações** do jogador (citadas no planejamento da C3): não estão nas decisões oficiais do diário; não criadas. Decidir antes (inclui persistência, que depende do salvamento).
  - 💭 "Ativar painel de missões" ficou nos dois lugares (configurações da C2 e diário). Tirar das configurações só se o Victor quiser.
- ✅ (C2) **Categoria "JOGO": escala da interface, barra ao iniciar, orientação do minimapa, "Mostrar agora" e "Ativar painel de missões" (só na partida) e animações do menu.
- ⬜ (C2 → futuro) Preferências sem uso real ainda, registradas e **sem controle na tela**: **sensibilidade do mouse** (hoje nenhum controle usa o movimento do mouse: a câmera gira por vírgula/ponto e o zoom é a rodinha; entra quando houver mira ou câmera pelo mouse), **textos flutuantes de dano** (quando houver dano), outras opções de apresentação da HUD, acessibilidade (ex.: tamanho mínimo de texto, contraste, daltonismo) e preferências de combate e de informações na tela.
- ⬜ (futuro) **G — arremessáveis**: a ação ainda não existe em `Controles`; entra com o sistema (a tela de controles não cria ação sem efeito). Quando for Ctrl+G, a correção do Ctrl combinado já cobre.
- ⬜ (M3D-04) Opções gráficas individuais conforme os sistemas existirem: sombras (já há), texturas, vegetação, água, reflexos, iluminação, partículas, neblina (já há a simples), pós-processamento, distância de renderização (já há) e antialiasing (já há); perfis Ultra e Personalizado completo.
- ⬜ (futuro) Volumes de Ambiente, Efeitos sonoros, Interface e Vozes: já listados em `AudioJogo.CATEGORIAS` (disponivel = false); ligar quando houver som roteado para cada barramento.
- 🔄 (C3) Diário de missões (J): opção "Ativar painel de missões", chamando `HudJogo.ativar_painel_missoes()`. Feito; aguarda o playtest.
- ⬜ (M3D-04) Retrato real do personagem na HUD (aparência, gênero, espécie, transformações, equipamento visível); hoje é um busto provisório (`RetratoHud`).
- ✅ (C2) Volume geral (Master) e da música (barramento "Musica", a trilha do menu) com 0–100%, 0% silencia.
- ✅ (C2) Animações do menu Ativadas/Desativadas (o shader congela, as brasas e o brilho do logo param; o vídeo futuro deve cair para a imagem estática).
- ✅ (C1) Menu ESC: na campanha **solo offline** pausa o mundo (é o único modo que existe hoje). Deixar a estrutura pronta para, no co-op e no MMORPG, abrir sem pausar, sem criar botões falsos agora.
- ✅ (C1) Co-op: "Convidar amigos" (pausa) e "Entrar com código" (Modo História) visíveis e bloqueados, como o Victor pediu em 07/12/2026; funcionam no M3D-06.
- ✅ (C2) Configurações: só o que já tem efeito real. Gráficos: modo de exibição e resolução com confirmação de 15 s, V-Sync, limite de FPS, perfis Baixo/Médio/Alto e as opções existentes. Ultra e Personalizado completo ficam para o M3D-04.
- ✅ Diário (caderno): C3 aprovada em 11/12/2026 (`1406030`). ✅ Painel DEV (Ctrl+F5) e diagnósticos preservados: C4 aprovada em 11/12/2026 (ver "C4" acima).
- ✅ (C1) Menu principal (Modo História · Multiplayer · Configurações · Créditos · Sair, com submenus da A9.1): **entra na 02.5C** (A10.1). O que depende de criação de personagem, salvamento, co-op ou MMORPG fica visível e desligado. Nada fictício.
- ⬜ Nada da progressão RPG na 02.5C.

## Progressão RPG (decisões do Victor de 07/12/2026; só documentadas — `DECISOES_DESIGN.md` A10)
- ✅ Documentado: progressão híbrida compartilhada entre os modos, atributos propostos (FOR, DES, CON, AGI, INT, PER), especializações, habilidades em F1–F4, balanceamento assimétrico, transformação × progressão, Eras em estudo, Novo Jogo+ em estudo.
- ✅ Conflitos da A10.8 resolvidos e distribuição nos marcos aprovada (07/12/2026, A10.9).
- ⬜ **02.5E:** salvamento versionado e com migração para a progressão futura, sem campos fictícios.
- ⬜ **M3D-03:** núcleo mínimo da progressão + testes de balanceamento; decidir lá: valores e curvas de XP, fontes específicas, pontos iniciais (livres, da origem ou só por evolução), fórmula do status efetivo, níveis/dificuldade das regiões do Ato 1, antiexploração básica.
- ⬜ **M3D-06:** progressão no co-op (autoridade, sincronização, persistência); ajuste de bosses/eventos pelo número de participantes.
- ⬜ **M3D-07:** redistribuição de pontos e troca de especialização (item 1); transformação × progressão (marco 4); balanceamento entre raças (marco 5).
- ⬜ Pendentes de design: fórmulas, pontos, limites, efeitos, nível máximo, lista de habilidades e árvores, conversão na transformação, proteção por diferença de nível, espécies jogáveis uma a uma, formato do MMORPG (A10.7).

## M3D-02 — próximas subetapas
- ✅ 02.2 aprovada (ver a seção abaixo).
- ✅ 02.3 aprovada (`ad57914`).
- ✅ 02.4 aprovada (`85bab31`, 532 verificações; ver a seção acima). Próxima: 02.5, só quando o Victor mandar.
- ✅ 02.5A aprovada (`d5a8907`, 579 verificações). ✅ 02.5B aprovada (`63f8ef0`, 04/12/2026, 794 verificações; ver a seção abaixo). Próxima: 02.5C, só quando o Victor mandar; depois 02.5D a 02.5G (`ROADMAP.md`).

## M3D-02.5B — Inventário visual e fabricação (✅ `63f8ef0`, aprovada integralmente em 04/12/2026 após o playtest final, 794 verificações)
- ✅ `ui/telas/inventario/tela_inventario.gd` (I) substitui a tela provisória da 02.3/02.4 (apagada). Aba **Inventário**:
  - personagem com silhueta provisória (`Silhueta`) e os 14 encaixes do A8; ativos a mão e os três do 2D, os outros apagados como "futuro";
  - mochila 5×4 (20 slots, 35 kg), peso e sobrecarga, atalhos 1–8 e detalhes (nome, quantidade, peso unitário e total, cargas do acendedor, descrição, efeito de uso e o motivo de não poder usar agora);
  - contêiner aberto e itens no chão a até 2,5 m.

  Aba **Fabricação**:
  - busca, categorias (campo `categoria` só de exibição em `receitas.json`) e lista com ícone;
  - produz, devolve, requisitos (habilidade do personagem, nome em `nomes_habilidades`), descontos de origem e de bancada, materiais tem/precisa com o que falta;
  - o botão Fabricar fica desabilitado quando não pode. Usa só `analisar_receita()`/`fabricar()`.
- ✅ Interações:
  - arrastar e soltar (`SlotItem`, `AreaSoltar`): mover, trocar, empilhar, transferir mochila ↔ contêiner (no slot de destino: `Inventario.transferir(..., j)`), equipar na mão, vestir, tirar, largar no painel do chão, pegar do chão, vincular e reordenar atalhos;
  - botão direito: menu só com as ações possíveis (usar com o motivo quando não pode, equipar, vestir, guardar, dividir com controle deslizante, pôr no atalho, largar 1/tudo); duplo clique usa, equipa ou veste.
  - Regras do core intactas: tudo pela ponte (`Interacoes.usar_item`/`largar_do_slot`) e pelo `Inventario`.
- ✅ Atalhos (`core/sobrevivencia/atalhos.gd`, em `PersonagemDados.atalhos` e no `para_dict`):
  - vínculos sem cópia: o individual pelo uid, o empilhável pelo id, com a soma das pilhas; indisponível quando acaba; o individual que sai da mochila solta o vínculo;
  - um vínculo por item; arremessáveis recusados.
  - Tecla 1–8 (`Interacoes.usar_atalho`) equipa ou desequipa, veste ou usa. Bloqueada com um menu de interação aberto (as teclas escolhem a opção) e com o inventário aberto (mouse sobre o item + tecla = vincular). A HUD mostra o ícone, a quantidade e o apagado quando falta.
- ✅ `Conteiner3D` (interativo do mundo, qualquer jogador abre; conteúdo no `para_dict` para a 02.5E e o AWE); um "Baú de teste" na cena cinza.
- ✅ Ferramentas artificiais (adicionar item, gerar kit, simular habilidade e bancada) só no DEV. Desde a C4 ficam na página Inventário do painel DEV (`PainelDev`, Ctrl+F5); `FerramentasDevInventario` foi absorvida e removida.
- ✅ A janela fica entre a margem de cima e os atalhos da HUD (que continuam à vista) e segue a escala da interface. Em tela pequena com escala alta, só a janela reduz até caber; a HUD não muda.
- ✅ Testes: `_teste_inventario_visual` 53 (atalhos, arrastar em todas as combinações, menus, chão, fabricação, nada some nem duplica, 3 resoluções × 5 escalas sem cobrir os atalhos). Total de **632 na Godot**, todos passando, sem vazamento ao sair. Capturas: `tests/util/captura_inventario.gd`.
- ✅ Revisão visual (playtest do Victor, 03/12/2026: funcional, mas com cara de painel técnico):
  - componentes novos `Moldura` (faixa de cabeçalho, cantoneiras, grão de desgaste gerado em código) e `IconeInterface` (glifos de traço provisórios dos encaixes, seções e categorias); `SlotItem` desenhado em código (vazio, ocupado, selecionado, equipado, indisponível, futuro tracejado, condição em barra fina, quantidade no canto inferior direito);
  - arraste: prévia no tamanho do slot com o cursor no centro do ícone, origem esmaecida até soltar, destino destacado em ferrugem (válido) ou vermelho apagado (inválido); cancelar deixa o item onde estava;
  - equipamento: encaixes à altura da parte do corpo, ligados à silhueta por linhas finas, glifo próprio, nome ao passar o mouse, futuros tracejados ("em breve"); textos de desenvolvimento retirados (as teclas foram para o rodapé);
  - detalhes compactos (tipo e origem do item, quantidade, peso unitário e total, condição, descrição, efeito de uso); seção do contêiner só aparece com um aberto; chão com "Nada por perto.";
  - fabricação: categorias com ícone, lista com ícone, estado ("pode fabricar", "faltam materiais", "falta habilidade") e marca, detalhe com materiais em slots (tem / precisa), requisitos, descontos e devolve, botão Fabricar no tema;
  - menu do botão direito com o nome do item no topo e destaque ferrugem; abas sublinhadas; números com vírgula.
  - Corrigido: "mouse sobre o item + tecla 1–8" não vinculava (a condição comparava uma chave que a origem não tem).
  - Testes: +4 (prévia centrada, destino válido/inválido, encaixes, tecla com o mouse sobre o item): `_teste_inventario_visual` 57, total **636**. Capturas: 6 (inventário, arrastando válido e inválido, menu, fabricação pode e falta).
- ✅ **Revisão 2 (playtest do Victor, 03/12/2026): inventário compacto, dica flutuante, atalhos na HUD, armazenamento estilo "chão + contêineres", rodinha, mochilas e fabricação compacta:**
  - Inventário em três áreas (Equipamento | Mochila | armazenamento externo); saíram o painel fixo de detalhes e a barra de atalhos repetida. Janela justa no conteúdo (926 px a 1920×1080, 100%).
  - Dica flutuante depois de 1 s parado sobre o item (nome, ícone, tipo e onde está, quantidade, peso unitário e total, condição, capacidade da mochila, descrição, efeito de uso); some ao sair, ao clicar, no arraste e com o menu.
  - Atalhos: alvos invisíveis exatamente sobre os 1–8 da HUD (só leem a posição dela) recebem arrastar, reordenar, menu e dica; mouse + 1–8 continua vinculando.
  - Armazenamento: coluna de ícones com o chão (padrão) e cada contêiner ou mochila no chão ao alcance (`Interacoes.armazens_perto`, alcance de antes); nome ao passar o mouse, destaque do escolhido, atualização 4×/s, volta ao chão ao se afastar. Menu do item no chão: "Abrir" para mochila.
  - Rodinha: consumida pela tela aberta (janela, véu e `_unhandled_input`), inclusive no fim da rolagem das listas.
  - Mochilas (`Inventario`: `SLOTS_BASE` 15, `SLOTS_MAX` 40, `CAPACIDADE_BASE_KG` 30, `capacidade_kg()`, `pessoal`, `tirar_mochila()`, `aceita()`, conteúdo em `"conteudo"` na instância): `mochila_1`/`_2`/`_3` provisórias em `itens.json` (20/45, 27/70, 40/100; pesos 0,6/1,0/1,6 kg) com ícones provisórios gerados (`tests/util/gerar_icones_mochila.gd`). Grade de 40 com cadeado nos que faltam; encaixe Costas ativo; "Tirar (guardar nos bolsos)" e "Largar no chão (com o que tem dentro)"; mochila no chão vira armazenamento (`ItemNoChao3D.inventario_mochila()`). Sem modelo 3D, roupa ou receita.
  - Fabricação: categorias | pesquisa e lista | detalhe estreito (materiais em uma coluna com tem/precisa, requisitos, descontos, devolve, estado e Fabricar em largura total); sem a mochila e sem os cabeçalhos "Receitas"/"Detalhes da receita".
  - Cena cinza: "Armário" (16 espaços) ao lado do baú e as três mochilas no chão perto do início, para o playtest.
  - Corrigido: a tela citava a classe `Conteiner3D` e o Godot vazava scripts ao sair (mesmo caso do `HudJogo`); agora confere pelo método.
  - Testes: `_teste_inventario` 95 (mochilas: capacidades, troca, conteúdo que sai e volta, peso sem contar duas vezes, mochila cheia fora de baú e de outra mochila, tirar sem espaço, sobrecarga pela capacidade, save) e `_teste_inventario_visual` 88 (dica, atalhos na HUD, chão e vários contêineres, distância, rodinha, cadeados, vestir e largar mochila com conteúdo). Total de **685 na Godot**, todos passando, sem vazamento. Capturas (9): inventário com o chão, dica, arrastando para a HUD, armário escolhido, menu, mochila de 40, sem mochila, fabricação pode e falta.
- ✅ **Revisão 3 (playtest do Victor, 03/12/2026, usabilidade):**
  - Dica em 0,75 s. I = Inventário, Tab = Fabricação (ação `fabricacao` em `Controles`, remapeável; rodapé mostra as teclas atuais); a tecla da aba atual fecha; ignoradas digitando na pesquisa.
  - Posição exata: `Inventario.colocar(j, ...)`, `trocar_com(i, destino, j)`, `tirar(enc, j)`, `tirar_mochila(..., j)`, `ItemNoChao3D.pegar(d, j)`; a mão solta no slot escolhido.
  - Auto-organizar: `Inventario.organizar()` + botão com ícone e dica "Auto-organizar" no cabeçalho da mochila.
  - Sem a mensagem "X no atalho N." (erros continuam).
  - Slots 55/53 px (eram 48/46), número de quantidade maior; grade contínua de 40 sem o texto da mochila.
  - Vestir mochila do chão e de contêineres: `Inventario.vestir_de_fora()`, `ItemNoChao3D.retirar_tudo()`, arrastar para Costas e "Vestir (costas)" no menu.
  - Testes: `_teste_inventario` 107 (+12), `_teste_inventario_visual` 104 (+16). Total de **713 na Godot**, todos passando, sem vazamento. Capturas refeitas (9).
- ✅ **Revisão 4 (playtest do Victor, 03/12/2026, refinamentos):**
  - Separação discreta "Mochila: [nome]" / "Sem mochila equipada" entre os 15 do corpo e os da mochila (slots no mesmo tamanho).
  - Desequipar direto para contêiner, chão e fora da janela: `Inventario.cabe_inteiro()`, `peca_do_encaixe()`, `tirar_para()`, `retirar_encaixe()`; mochila com conteúdo nunca vai para baú.
  - Ícones da coluna de armazenamento recebem o arraste (`AreaSoltar` no botão, sem bloquear o clique): primeiro lugar compatível; chão = largar; tudo ou nada.
  - Soltar fora da janela larga no chão (área no véu, sem destaque); atalhos da HUD continuam vinculando.
  - Shift + arrastar = 1 unidade (`qtd_do_arraste`, quantidade no dado do arraste e na prévia); `ItemNoChao3D.guardar_em(inv, j, qtd)`.
  - Fabricar em quantidade: `analisar_receita/fabricar(..., qtd)` (1–99, tudo ou nada, totem 1 por jogador) e seletor [−][n][+].
  - Testes: `_teste_inventario` 118 (+11), `_teste_inventario_visual` 147 (+43). Total de **767 na Godot**, todos passando, sem vazamento. Capturas refeitas (9).
- ✅ **Revisão 5 (playtest do Victor, 03/12/2026, ajustes finais):** (inventário e fabricação aprovados pelo Victor)
  - Corrigido: soltar sobre os ícones laterais de armazenamento (e fora da janela) não fazia nada. Causa: a `AreaSoltar` usava `set_anchors_preset(FULL_RECT)`, que muda as âncoras mas não os offsets; dentro de um `Button` (que não é contêiner) ela ficava 0×0, o mouse caía no botão (que bloqueia) e o soltar era recusado. Agora `set_anchors_and_offsets_preset`. O mesmo valia para a área de soltar fora da janela (no véu).
  - Os testes anteriores chamavam `soltar()` direto; agora há arraste real (eventos de mouse no viewport) para os ícones, com destaque, Shift, contêiner já escolhido, encaixe, inválido, chão, clique e fora da janela. Corrigida também a sujeira de dois testes antigos da rodinha (mandavam "pressionado" sem "solto" e prendiam o foco do mouse).
  - Dica em 0,5 s. Rodapé removido nas duas abas; confirmações removidas; erros num aviso temporário sobre a borda da janela.
  - Testes: `_teste_inventario_visual` 159 (+12). Total de **779 na Godot**, todos passando, sem vazamento. Capturas refeitas (9).
- ✅ **Correção do alvo da tecla E (playtest do Victor, 03/12/2026; aprovada em 04/12/2026):** encostado no baú, a fogueira ao lado tomava o E.
  - Causa: `Interacoes.melhor` escolhia primeiro pela prioridade (fogueira 6 > baú 1) e só depois pela distância, e media até o centro; o alcance da fogueira é o raio de calor (2,5 m).
  - Solução: distância até a borda (`Interativo.meia_base`, `ponto_interacao`) > alinhamento com a frente do personagem > prioridade contextual (`PRIORIDADE_PRINCIPAL`/`PRIORIDADE_SUPORTE`), obstáculo por raio (`Interacoes.acessivel`), pequena histerese. O E e a dica usam a mesma escolha.
  - Cena cinza: o "Armário" estava dentro da `Caixa_Girada` (bloqueado); foi para o lado do baú (-3,8; 7,5).
  - Testes: `_teste_interativos` 63 (+15), inclusive o E real na cena. Total de **794 na Godot**, todos passando, sem vazamento.
- ⬜ **Marco de personagens e equipamentos definitivos (M3D-04):** trocar a silhueta cinza da área de equipamento pelo personagem 3D real (espécie, corpo-base, aparência, roupas, armaduras, acessórios, mochila, equipamentos visíveis), reaproveitando o modelo do jogo; avaliar pré-visualização 3D que só redesenha quando algo muda (GTX 1650).
- ⬜ Isqueiro e broca não vão para atalho (não são "ferramenta" nem "de usar" nos dados); decidir quando o acender sair do menu da fogueira.
- 💭 Comparar equipamentos. (Shift + arrastar e auto-organizar já feitos nas revisões 3 e 4.)

## M3D-02.5A — Identidade visual e HUD (✅ `d5a8907`, aprovada integralmente em 03/12/2026 após o playtest em janela própria, 579 verificações)
- ✅ **Revisão completa da HUD:** aprovada pelo Victor em 08/12/2026, com 935 verificações (`33f4023`). Alvo: `AFTERKIN_VISUAL_TARGET_GAMEPLAY_01.png`. Passa a ser a referência funcional e visual da HUD, no lugar do layout da 02.5A.
  - **Aprovados:** retrato circular, nível integrado, cinco barras, paleta, gradientes e metal, Barlow Semi Condensed, condições e Diagnóstico, minimapa circular com Norte fixo (padrão) e acompanhar câmera, hora e temperatura, aviso do dia, painel de missões, barra de acesso rápido (minimizar, fechar, restaurar, preferência ao iniciar), atalhos I, B, M, J e ESC (I e B invertidos em 09/12/2026), hotbar 1–8, F1–F4 em 2x2, equipamento e arremessável G, integração com inventário e fabricação, escalas e resoluções.
  - **Ajuste final:** +1 ponto nos objetivos, nas teclas da barra rápida, nos números e quantidades dos slots e nos rumos do minimapa; painel de missões 12 px mais baixo.
  - **Painel de missões (08/12/2026, aprovado pelo Victor):**
    - Desceu mais 40 px (62 px abaixo da temperatura).
    - "-" recolhe e deixa só o título, encolhendo para a direita; o botão vira "+" para abrir de novo.
    - "x" fecha, e o painel continua fechado mesmo quando o objetivo muda.
    - Fechado, volta por **"Ativar painel de missões"**: hoje nas configurações (ESC), na mesma linha de "Mostrar a barra de acesso rápido agora"; no diário de missões (J), quando a C3 chegar.
  - **Controles conferidos:** girar a câmera é **vírgula e ponto**; E interage e Q transforma. O "Q/E" do checklist anterior foi erro de descrição; nada mudou.
  - **Pendências futuras:** nível e XP reais (M3D-03), habilidades reais (roadmap), retrato real (M3D-04), ícones artísticos definitivos, mapa completo (M3D-05), diário (C3), categoria JOGO (C2) e padronização pela Bíblia de Arte.
  - **Personagem (rev. 2):**
    - retrato circular **provisório** (busto na cor da espécie), por cima da ponta de uma placa escura chanfrada, de onde saem as cinco barras;
    - barras chanfradas e sem números, com o ícone sólido de cada necessidade na frente da barra;
    - embaixo do retrato, o nível ("Nv. —" só em DEV, até o M3D-03);
    - as cinco barras, com o sol no lugar da sede no vampiro, e o espaço reservado da barra de XP. Nível e XP ficam vazios até o M3D-03 (`definir_progressao` pronto, sem chamador).
  - **Condições:** ao lado das barras, com o mesmo texto de `EstadoHud` (as regras do Diagnóstico não mudaram).
  - **Direita:** minimapa no canto superior direito, no estilo da referência (aro grosso de metal, selo do "N" girando com a câmera, seta amarela). Encostada embaixo, a cápsula com a fase e a hora, e a temperatura logo abaixo; depois, o objetivo, compacto, como a referência: título em dourado e uma caixinha por item, marcada só quando houver o sistema de missões (M3D-07). O texto do objetivo de teste foi dividido em três itens: "Experimente a água / a fogueira / a cama".
  - **Dia:** "— DIA N —" aparece no alto, no centro, ao entrar na partida e quando o dia vira. Entra em 2 s, fica 11 s e some em 2,5 s (Victor, 08/12/2026).
  - **Barra de acesso rápido** no canto inferior esquerdo: engrenagem (ESC) abre as configurações; mochila (I) e ferramentas (B) abrem as telas. O mapa (M3D-05) e o diário (C3) ficam indisponíveis. O "−" minimiza e o "×" fecha; a barra volta pelas configurações e as teclas continuam valendo.
  - **Atalhos e habilidades:** placa central com o item na mão em dourado; F1–F4 em 2×2, aprovados; equipamento e arremessável à esquerda das habilidades.
  - **Acabamento:** moldura de metal gasto única em slots, placas, barras, retrato, bússola e botões.
  - **Teclas (versão 5, 09/12/2026):** Inventário **I**, Fabricação **B** (invertidas a pedido do Victor; migração v4→v5 troca as duas só se ainda estiverem no padrão e a tecla nova estiver livre). Na versão 4 eram Inventário B, Fabricação I; Tab livre, Beber sangue V (o B era dele; a ação ainda não tem efeito). A migração só mexe em quem estava no padrão antigo e nunca toma uma tecla já usada.
  - **Acabamento final (08/12/2026):**
    - **Paleta:** vida `d23a33`, fome `e0873a`, sede `38a4d8`, fôlego `e3c63f`, fadiga `a187d9`; o sol do vampiro continua `c9a046`.
    - **Barras:** gradiente discreto, reflexo suave e aresta clara na ponta chanfrada.
    - **Tipografia da HUD:** Barlow Semi Condensed (ver abaixo).
    - **Nível:** integrado ao retrato, numa aba escura que sai de baixo do aro e some em transparência, com o número em destaque.
- **Fonte da HUD:** **Barlow Semi Condensed** (aprovada em 08/12/2026), com origem e licença em `assets/LICENCAS.md`. Usa três pesos: Regular para o texto comum, Medium para temperatura, condições e equipamento, e SemiBold para nível, hora, dia, título da missão e munição. Os números são tabulares. Só a HUD usa essa fonte; as outras telas ficam para a Bíblia de Arte.
- **Orientação do minimapa (08/12/2026):**
  - **Norte fixo** é o padrão: N às 12 h, mapa geográfico (Norte = -Z, Leste = +X) e só a seta gira.
  - **Acompanhar câmera** é a opção rotativa anterior.
  - A preferência fica salva em `jogo/minimapa_norte_fixo` e aparece provisoriamente em Configurações; a organização definitiva vai para a categoria JOGO da C2.
  - **"Jogo" provisório** no painel de configurações: mostrar a barra ao iniciar (Sim/Não, salvo em `jogo/barra_rapida_ao_iniciar`) e "Mostrar a barra agora".
- ✅ Preservados: layout, tamanhos, proporções, cores e margens (32 px). Escala da interface padrão 100% para jogadores novos; a preferência já salva é respeitada. Escala e teclas continuam configuráveis.
- ✅ Tema (`ui/tema/tema_afterkin.gd`) e componentes leves (`ui/componentes/`: `BarraHud`, `IconeHud`, `SlotHud`), sem shader e sem recriar nós (atualiza 10×/s; minimapa redesenha até 30×/s).
- ✅ `HudJogo` + `EstadoHud` (o que mostrar, separado do desenho) + `MinimapaHud`. Layout de `DECISOES_DESIGN.md` A8 ("Interface do 3D").
- ✅ Teclas: F1–F4 habilidades, 1–8 atalhos; DEV e salvar/carregar com Ctrl (ver rev. 2); migração do arquivo antigo. `Dev.ativo()` esconde o DEV fora da build de depuração.
- ✅ Dica e avisos da interação foram para cima das barras de atalhos. Stretch `canvas_items` (1366×768, 1920×1080, 2560×1440 testados).
- ✅ Ícones do 2D copiados para `assets/ui/icones` (provisórios). Capturas: `tests/util/captura_hud.gd`.
- ✅ Testes: `_teste_hud` 37, `_teste_controles` 18, `_teste_inventario` 77. Total de **572 na Godot**, todos passando.
- ✅ **Rev. 2 (playtest de 03/12/2026):**
  - Margem de segurança de 32 px nos quatro lados; tamanhos maiores (barras +30%, ícones +40%, relógio +25%, atalhos +25%, equipamento +40%); contorno fino + sombra no texto; fundo sutil no objetivo e nas condições.
  - Escala da interface 80/100/115/130/150% (`ponte/escala_interface.gd`, salva nas configurações; botões no diagnóstico DEV até o menu da 02.5C). Dica e avisos numa coluna que acompanha a escala, sempre acima dos atalhos.
  - F5–F12 do editor da Godot (F8 parava o jogo, F9 pausava) → Ctrl+F5 painel DEV, Ctrl+F6 gráficos, Ctrl+F7 monitor, Ctrl+F8 diagnóstico, Ctrl+F9/Ctrl+F10 salvar/carregar. Conferido com a lista de atalhos do editor 4.7. Controles com modificador; arquivo antigo migra (versão 3).
  - Testes: `_teste_hud` 40 (3 resoluções × 5 escalas sem cortes nem sobreposição, margem de 32 px), `_teste_controles` 21. Total de **578 na Godot**, todos passando. Capturas: claro, escuro, vampiro, 150% e 80%.
- ✅ **Rev. 3 e 4 (ajuste fino, 03/12/2026):** margem inferior de 48 px testada e revertida para 32 px (o corte era do jogo integrado ao editor); bloco do relógio na proporção de 80% como novo 100%, objetivo −10%. `_teste_hud` 41. Total de **579 na Godot**, todos passando.
- ✅ **Ctrl combinado com outra tecla também acionava o agachar**: corrigido na C2 (`ControladorLocal`): se o Ctrl era o começo de uma combinação configurada, a postura volta; o Ctrl sozinho e o Ctrl com teclas sem combinação continuam iguais (C2, aprovado em 10/12/2026).
- ✅ 02.5B: atalhos 1–8 ligados à mochila (ver a seção da 02.5B). ✅ 02.5C: escala da interface no menu (C2). ✅ Painel DEV no Ctrl+F5 (C4).
- 💭 Ocultar as barras sozinho quando cheias (opção futura). Sangramento como condição quando existir no 3D. Ícones originais no novo estilo. Fonte OFL própria.
- ⬜ Arremessáveis (Ctrl+G / G / botão esquerdo), no marco do combate; ver `DECISOES_DESIGN.md` A8.
- ⬜ 02.6 Ciclo e fases do sol (sol/lua e WorldEnvironment das 6 fases), vindo do M3D-01.
- 🔄 02.7 Benchmark Forward+/Mobile/Compatibility com texturas CC0 → `docs/DESEMPENHO.md`: metodologia e ferramenta prontas (02.1). Baixar as texturas pede o ok do Victor.

## M3D-02.2 — PersonagemDados, núcleo e lógica temporal ✅ aprovada pelo Victor após playtest (30/11/2026) — `55588b5`
- ✅ `core/mundo/relogio.gd` (do `dia_noite.gd` do 2D, só a lógica): 6 fases e horários, dia de 40 min (0,6 min/s), 08:00 no dia 1, temperatura e calor.
  - É a única contagem de tempo de jogo: `tempo_passou(horas, pulado)`, `hora_mudou`, `fase_mudou` e `dia_mudou`.
  - Avanço controlado com `avancar()`, que vale mesmo pausado; pausa e escala para playtest; `para_dict()`.
  - Quem faz o relógio andar é `mundo3d/ambiente/tempo_mundo.gd` (um por mundo; só o dono avança).
- ✅ `core/personagem/personagem_dados.gd` (do `player.gd` do 2D):
  - identidade (gênero, origem, local de início), raça e forma;
  - vida, fôlego/exaustão, fome, sede, descanso e as faixas de cansaço;
  - os campos de doença, incubação, sol, sangue e sequela, só como dados;
  - morte e renascer, `para_dict()`/`de_dict()` com as chaves do save do 2D;
  - valores de balanceamento iguais aos do 2D.
- ✅ `core/sobrevivencia/origens.gd` copiado do 2D sem mudanças.
- ✅ `entidades/jogador/vitais_jogador.gd` liga os dados ao corpo.
  - O corpo só ganhou fatores (`pode_correr`, `pode_pular`, `fator_velocidade`) e o sinal `pulou`.
  - Os dados de cada jogador ficam em `Jogadores.dados_de(corpo)`.
- ✅ Painel provisório de diagnóstico (F4, `ui/hud/diagnostico_personagem.gd`) com relógio, eventos, vitais e botões de playtest. Ação "diagnostico" nos Controles.
- ✅ Testes: `_teste_relogio` 28, `_teste_personagem` 53, `_teste_jogador` 47 (o teste do corpo desliga os vitais; agora com as posturas rápidas e o túnel no modo rápido). Regressão: câmera 21, controles 16, ponte 15, gráficos 41, pipeline_glb 26. Total de **247 na Godot, todos passando** e aprovados com o playtest.
- ✅ 02.4: doenças, incubação, infecção, sangue do vampiro, sol, cama/sono e o tempo dormindo (60%).
- ⬜ 02.3: mochila (`carga` já existe, fica em 0) e o kit da origem.
- ⬜ 02.5: fluxo da morte (mochila no corpo, tela de respawn, morte infectada), diário, HUD, save da posição e escolha de origem/gênero/raça; modo dev (o 2D tem sem necessidades, invencível e fôlego infinito; ✅ entraram como travas do painel DEV na C4; invisível e voar continuam pendentes).
- ⬜ 02.6: cor da luz por hora (tabela `AMBIENTE` do 2D), sol e lua.
- ⬜ M3D-03: escuridão, alcance de visão, neblina do amanhecer e propagação do som (funções do `dia_noite` que dependem da luz e dos inimigos).
- ✅ Ajuste do Victor antes da aprovação (30/11/2026; experimental, `DECISOES_DESIGN.md` A8):
  - Shift = modo rápido da postura atual, sem levantar;
  - velocidades 1,8/4,5, 0,9/1,8 e 0,38/0,75 m/s;
  - fôlego de ~30 s correndo, recarga de ~15 s parado e ~30 s andando, saída da exaustão com 20%;
  - gasto 100/75/50% por postura, só no deslocamento rápido efetivo;
  - estados de movimento para as animações (`Jogador.EstadoMov`, sinal `estado_movimento_mudou`);
  - F4 mostra estado, velocidade e variação do fôlego por segundo.
  - Substitui a pendência "correr levanta do agachado" do 2D.
- ✅ Movimento sem mira conferido (30/11/2026), sem mudar o código:
  - o `ControladorLocal` lê só WASD + giro da câmera, e nenhum script do jogo lê o mouse;
  - o corpo só gira para a direção em que anda (`_virar_para`, só quando há movimento);
  - coberto pelo `_teste_jogador` (W/S e diagonal relativos à câmera, também depois de girar).
- 💭 Revisar no playtest: as velocidades e o fôlego experimentais; a recarga maior agachado/deitado herdada do 2D (agachado andando recarrega mais que parado em pé); o pulo (10) agora vale 3 s de corrida.

## Referências artísticas 3D (28/11/2026)
- ✅ Biblioteca (folhas 00 a 44 e folhas conjuntas) organizada em `docs/referencias/3d/` (12 categorias, 45 imagens) com `INDICE_REFERENCIAS.md`; imagens no Git LFS. Aprovada pelo Victor (`20535ac`).
- ✅ Duplicata exata dos sobreviventes removida com autorização; a Ref. 20 Rev. 01 fica como referência secundária; a Rev. 02 (principal) foi conferida visualmente.

## Pipeline Blender (29–30/11/2026)
- ✅ Blender 5.3.0 verificado (headless + bpy). `tools/blender/`:
  - `preparar_asset` com padrão **preservar** (partes, hierarquia, origens, vazios, esqueletos, pesos, shape keys, animações);
  - `--juntar` e `--reduzir` opcionais, nunca em malha com esqueleto;
  - teto de triângulos por categoria em `orcamento_tris.json`;
  - fonte nunca sobrescrita (hash conferido);
  - licença registrada automaticamente.
  - Testes: `teste_pipeline` (prop), `teste_preservacao` (15 verificações) e `_teste_pipeline_glb` na Godot (26). Doc: `docs/PIPELINE_BLENDER.md`. Aprovado pelo Victor (`f537e08`).

## M3D-04 — itens do pipeline de arte (personagens, rig, animação, texturas)
- ⬜ Rig humanoide padrão e retarget no `SkeletonProfileHumanoid`; o mesmo esqueleto para humano e vampiro (corpo-base independente).
- ⬜ Animações por rig (biblioteca em `assets/animacoes/<rig>/`): parado, andar, correr, agachar, deitar e pular, as posturas do M3D-01.
- ⬜ Roupas e equipamentos modulares no mesmo esqueleto (pesos transferidos), trocáveis em jogo.
- ⬜ Texturização PBR: bake alta → baixa, mapas `_albedo/_normal/_orm`, tamanhos de `ARQUITETURA.md` §4, atlas e trim sheets.
- ⬜ Troca automática dos materiais do GLB pelos `.tres` compartilhados (script de importação da Godot).
- ⬜ Trocar a cápsula pelo modelo do jogador: o visual atual olha para -Z, e os modelos chegam olhando para +Z (MODEL_FRONT). Girar o nó `Visual` 180°.
- ⬜ Revisar os tetos provisórios de `orcamento_tris.json` (construções, veículos, vegetação) com o teste de desempenho da fatia.

## M3D-05 — itens do pipeline de arte
- ⬜ Vegetação: kits em MultiMesh, LOD agressivo e impostores; texturas de terreno.

## M3D-07 — itens do pipeline de arte
- ⬜ Rigs próprios das espécies Bestiais (lobisomem, homem-rato) e animações de transformação (marcos 4 e 5).

## Decisões em aberto
Ver `docs/DECISOES_DESIGN.md` A6 (1, 2 parcial, 4, 5, 6).

## Direção audiovisual e ADS (Victor, 08/12/2026; só documentado; `DECISOES_DESIGN.md` A11)
- ⬜ **Protótipos de arte A/B/C:** o Victor produz e envia. Dentro da direção oficial (realismo estilizado detalhado, 09/12/2026), comparam a intensidade de estilização, a qualidade gráfica, a coerência e o desempenho, para a aprovação de estilo do M3D-04.
- ✅ **Bíblia de Arte** v1.0: `BIBLIA_DE_ARTE.md` (aprovada em 09/12/2026, consolidada com o complemento de realismo estilizado). Divergências em aberto listadas no fim do documento.
- ⬜ **Centralizar as skills do Afterkin no repositório** (`.claude/skills/`, compartilháveis entre desenvolvedores), avaliando a migração de `afterkin-ideia` e `afterkin-playtest`, que hoje estão na pasta de usuário. Antes, verificar instruções pessoais e caminhos locais que não devem ser compartilhados. Não migrar, criar nem modificar agora.
- ✅ **Skills de arte (aprovadas em 09/12/2026):** `afterkin-diretor-de-arte`, `-auditor-de-arte`, `-auditor-3d`, `-auditor-ui` e `-diretor-de-audio` em `.claude/skills/`; regras comuns, relatório e quando acionar em `docs/SKILLS_ARTE.md`. O Claude Code 2.1.340 já as reconhece.
  - **Validação prática:** só leitura, nenhum arquivo do jogo alterado.
    - **Diretor de arte:** especificação de coqueiro e amendoeira-da-praia para a Vila dos Pescadores.
    - **Auditor de arte:** a referência `AFTERKIN_VISUAL_TARGET_GAMEPLAY_01.png`. Achados leves: garrafa no barco fora de escala, câmera mais oblíqua que a do jogo e itens da hotbar não aprovados como gameplay.
    - **Auditor 3D:** `barril_teste`, 26/26 em `_teste_pipeline_glb`, licença registrada; só análise estática e importação, sem benchmark.
    - **Auditor de UI:** a captura aprovada da HUD; achados leves de legibilidade nos rumos secundários do minimapa e nas teclas da barra rápida sobre fundo claro.
    - **Diretor de áudio:** a trilha do menu, mono, 22.050 Hz, 16 bits, 96 s, pico −4,1 dBFS, RMS −18 dBFS, sem clipping, loop inteiro ligado; a escuta continua humana.
  - `afterkin-ideia` e `afterkin-playtest` já estão em `.claude/skills/` e versionadas: não há migração pendente.
  - As demonstrações **não aprovam** espécies vegetais, orçamentos de geometria, assets novos nem mudanças de gameplay.
- ⬜ **Refinamento futuro da HUD (legibilidade, achados leves da auditoria de UI de 09/12/2026; não corrigir sem pedido):**
  - letras dos rumos secundários do minimapa (NE, SE, SO, NO) muito apagadas sobre fundo claro;
  - teclas da barra de acesso rápido com pouco contraste sobre fundo claro.
- ✅ **Pipelines documentadas** (`docs/PIPELINES.md`, 09/12/2026): desenvolvimento, assets, personagens, animação, mundo, audiovisual, QA e build/CI/release. O índice central aponta para os documentos donos. CI/CD só como planejamento, sem workflows.
- 💭 **ADS** (`ADS.md`): AAW, ACE, AGE, ASE e AQ só por necessidade concreta de um marco; o AWE segue o `ROADMAP_AWE.md`.
- 💭 **Operações reutilizáveis do Claude** (`place_asset`, `scatter_vegetation`, `validate_world`, `capture_scene`, `benchmark_scene`...): contratos definidos junto da primeira necessidade (provavelmente no AWE-00/01).
- ⬜ **Integração ambiental:** avaliar as ferramentas de transição no AWE-03.
