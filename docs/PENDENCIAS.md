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

## M3D-02 — próximas subetapas
- ✅ 02.2 aprovada (ver a seção abaixo).
- ✅ 02.3 aprovada (`ad57914`).
- ✅ 02.4 aprovada (`85bab31`, 532 verificações; ver a seção acima). Próxima: 02.5, só quando o Victor mandar.
- ✅ 02.5A aprovada (`d5a8907`, 579 verificações; ver a seção abaixo). Próxima: 02.5B, só quando o Victor mandar; depois 02.5C a 02.5G (`ROADMAP.md`).

## M3D-02.5A — Identidade visual e HUD (✅ `d5a8907`, aprovada integralmente em 03/12/2026 após o playtest em janela própria, 579 verificações)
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
- ⬜ **Ctrl combinado com outra tecla também aciona o agachar** (o Ctrl sozinho alterna a postura): Ctrl+F5…F10 e o futuro Ctrl+G agacham o personagem. Corrigir no marco correspondente (02.5E, com o salvar rápido, ou no combate, com o Ctrl+G), sem mudar o agachar.
- ⬜ 02.5B: atalhos 1–8 ligados à mochila (arrastar; sem arremessáveis). 02.5C: painel DEV no Ctrl+F5 (hoje a tecla está reservada e não abre nada) e a escala da interface no menu.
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
- ⬜ 02.5: fluxo da morte (mochila no corpo, tela de respawn, morte infectada), diário, HUD, save da posição e escolha de origem/gênero/raça; modo dev (o 2D tem sem necessidades, invencível e fôlego infinito).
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
