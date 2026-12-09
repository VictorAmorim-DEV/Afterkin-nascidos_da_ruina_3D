# Afterkin — Direção artística (3D)

## 1. Alvo
**3D isométrico realista, mid-poly otimizado, materiais PBR, iluminação equilibrada.** O realismo vem do material, da luz e da sujeira, não da contagem de polígonos.
- **Não:** low poly facetado (flat shading, cor chapada), cartoon, fotorrealismo de alto custo (Nanite, Megascans em tudo, GI em tempo real pesada).
- **Sim:** silhuetas lidas de longe, superfícies desgastadas, ferrugem, mato tomando tudo, luz quente de fim de tarde e noite escura de verdade.

## 2. Referências (4 imagens que o Victor enviou; guardar em `docs/referencias/`)
1. Rua estilizada ao pôr do sol, com neblina e mato avermelhado. **Usar:** a atmosfera e a luz de cinema. **Não usar:** o low poly.
2. Horda de zumbis vista de cima, realismo médio. **Usar:** câmera alta e densidade de horda legível.
3. Subúrbio fotorrealista tomado pelo mato. **Usar:** a vegetação invadindo casas e ruas como meta de clima, com custo menor.
4. Cidade arruinada em arte conceitual: posto "GAS", viatura e torre de vigia. **Usar:** o nível de detalhe dos props e a leitura dos pontos de interesse.

Em comum, e é o que se quer:
- câmera alta em perspectiva;
- luz quente de fim de tarde;
- mato denso;
- carros enferrujados;
- postes, cercas e casas de tábua.

## 3. Câmera
- Perspectiva com FOV baixo (~30–35°) e inclinação de ~50–60°. Ortográfica só se a perspectiva atrapalhar a leitura.
- Segue o jogador com suavização; zoom na rodinha dentro de limites.
- Rotação em passos de 45° ou 90° fica como opção, a decidir no esqueleto.
- Paredes e telhados entre a câmera e o jogador ficam transparentes ou recortados: telhado some ao entrar, parede da frente esmaece.
- Teto de zoom pensado para o orçamento de desempenho: afastar demais não pode multiplicar o que se desenha.

## 4. Escala e mundo
- **1 unidade = 1 metro.** Pé-direito ~2,8 m, porta 0,9 × 2,1 m, rua com calçada ~8–10 m.
- Mapa menor e mais denso que o do 2D (`VISAO_DO_JOGO.md` §9). Prioridade a **lugares feitos à mão**: Vila dos Pescadores, estrada da costa, ninho, Santuário do Sol, um pedaço de Porto Atlântico.
- Kit modular para cidades (paredes, janelas, portas, telhados, calçadas) e para muros e cercas (madeira, arame, paliçada, alambrado, muro).
- Vegetação com MultiMesh e LOD. O mato que invade ruas e casas é a assinatura visual.

## 5. Ambientes e lugares-chave
- **Vila dos Pescadores:**
  - casas de tábua e alvenaria simples, barcos e redes;
  - paliçada com dois portões de ferro e **torres de vigia com escada dos dois lados de cada portão**;
  - praça com fogueira e mural, enfermaria na casa do médico, roças fora do muro.
- **Santuário do Sol:** barracas, cerca, sacos de areia e caixotes na beira do lago.
- **Ninho de morcegos:** toca de pedra na mata fechada com guano escorrendo e morcegos. O interior é feito à mão e tem a sala da Mãe da Colônia.
- **Cidade (Porto Atlântico):**
  - prédios de 1 a 4 andares, com hospital, mercado, farmácia, delegacia, posto, igreja com cemitério e oficina;
  - carros abandonados (parte queimada), postes (só ~20% acendem à noite, piscando), bueiros, lixo, pichação, hera.
- Os interiores precisam de **cômodos que façam sentido**, com móveis vasculháveis: estante, guarda-roupa, cômoda, geladeira, armário de remédios, arquivo, gaveta.

## 6. Luz e clima (6 fases, dia de 40 min)
Um **DirectionalLight3D** faz o sol e a lua, girando com a hora. O `WorldEnvironment` muda céu, ambiente e neblina por fase:

| Fase | Visual |
|---|---|
| Madrugada | quase escuro, azul frio; lanterna e fogueira dominam |
| Amanhecer | neblina baixa, luz rosada, visão curta |
| Manhã/Tarde | luz clara; a tarde, mais dura e quente |
| Tardezinha | luz baixa e laranja, sombras longas (a "hora de ouro" das referências) |
| Noite | escuro com luar fraco; lanterna em cone (SpotLight3D) que denuncia o jogador |

- **Luzes locais:**
  - fogueira com OmniLight3D tremendo;
  - faróis com SpotLight3D;
  - postes raros.

  O número de luzes com sombra é limitado (`PADRAO_TECNICO.md`).
- **Biomas** (tropical, semiárido, deserto, mangue) mudam a cor do ambiente e a poeira no ar.
- **Efeitos ligados ao jogo:**
  - infectado: vê melhor no escuro (pós-efeito leve);
  - sol queimando o vampiro: vinheta.

## 7. Personagens
- Humanos mid-poly com rig humanoide padrão, para trocar animações (Mixamo ou equivalente) e peças de roupa.
- **Roupas e acessórios separados:** os três encaixes já existem no jogo (pescoço = cachecol, cabeça = capuz, olhos = óculos escuros) e são a base do futuro sistema de roupas.
- **Marcas da infecção por estágio:**
  - mordida visível no pescoço, que o cachecol cobre;
  - da Sede em diante, olhos que mudam, que os NPCs notam e o capuz ou os óculos escondem.
- NPCs com nome têm visual próprio, coerente com a ficha (`VISAO_DO_JOGO.md` §10): o lenço da Neide, a katana da Dona Iracema, a espingarda velha do Toné, o tremor do Heitor.
- **Criaturas:**
  - **vampiro:** magro, pálido, olhos brilhando no escuro;
  - **Mãe da Colônia:** velha e inchada, cercada de morcegos;
  - **zumbi:** carniça;
  - **rato gigante**;
  - **morcegos** em revoada.
- **Animações mínimas por personagem:**
  - parado, andar, correr, agachar, deitar;
  - golpe, tiro, ferido, morrer;
  - dormir, vasculhar, arrastar;
  - morder (vampiro).

## 8. Interface
- A UI 2D do Afterkin (HUD, mochila, diário, mapa, escambo, conversa embaixo sem pausar) continua como Control sobre o 3D.
- Texto em português, curto. Ícones de item em `assets/ui/icons` do 2D podem servir de provisório.
- Sem pop-ups: dicas curtas só na primeira vez.

## 9. Produção de assets (decisão em aberto: comprar, gratuito ou produzir)
- Preferir pacotes de kit modular com licença clara para uso comercial. **Conferir a licença antes de usar** (Fab/Megascans, MetaHuman e similares têm restrições fora da Unreal).
- **Texturas:** atlas e trim sheets; 2K só para heróis (personagens principais, props grandes), 1K como padrão e 512 para miúdos. Compressão VRAM sempre.
- Conjunto **PBR**: albedo, normal e ORM (oclusão, rugosidade, metal) num só mapa.
- Origem dos modelos registrada em `assets/LICENCAS.md` (fonte, autor, licença).
- **Arte de referência do 2D** (só para estudo de clima e paleta; não é asset 3D):
  - `assets/new_assets/*.png` do repositório 2D;
  - `../imagens/` ao lado dele: cidades, acampamentos, cachoeira, construções.

## 10. Direção audiovisual em estudo (Victor, 08/12/2026)
**Estado:** direção em estudo. O alvo oficial (§1, `DECISOES_DESIGN.md` A2) continua valendo até a aprovação dos protótipos.
- **Direção preferencial em estudo:** realismo estilizado em 3D, com atmosfera cinematográfica pós-apocalíptica, materiais PBR,
  proporções realistas e geometria otimizada para a perspectiva isométrica.
- **Realismo estilizado × mid-poly:** não são conflitantes. O primeiro é a direção artística e o segundo, a complexidade da
  geometria; combinam-se com PBR, proporções realistas e otimização. A direção definitiva sai dos protótipos e é validada
  tecnicamente nos marcos.
- **Três protótipos personalizados**, produzidos fora do projeto e enviados pelo Victor, com a mesma composição para comparar
  só a direção: **A** realismo cinematográfico · **B** realismo estilizado · **C** estilizado sombrio. O Claude não gera
  protótipos improvisados. A escolha alimenta a "Aprovação do estilo" do M3D-04.
- **Referência aprovada do menu principal:** `referencias/3d/11_interface/AFTERKIN_VISUAL_TARGET_MENU_01.png`
  (`ESPEC_FUNDO_MENU.md`). Vale **só para o menu** (composição, luz, logo, tipografia, acabamento, integração entre
  personagens e ambiente), e não como padrão de todo o gameplay.
- **Objetivo:** evitar estilos misturados, escalas e proporções diferentes, luz incoerente, cara de montagem, modelos
  genéricos, retrabalho e inconsistência entre personagens, cenários e interface.

- **Referência aprovada do gameplay e da HUD:** `referencias/3d/11_interface/AFTERKIN_VISUAL_TARGET_GAMEPLAY_01.png`.
  - Vale para acabamento, realismo, materiais, luz, vegetação, integração ambiental e estética da HUD.
  - Não vale para a câmera (fica a isométrica aprovada), nem para mecânicas, valores, missões, equipamentos ou atalhos da
    imagem.
- **Direção de produção** (a detalhar na Bíblia):
  - modelo-fonte high poly quando preciso;
  - modelo final mid/high poly otimizado por categoria;
  - PBR, retopologia, bake dos detalhes, LOD e colisão simplificada;
  - validação técnica e de desempenho no jogo.
- **HUD** (revisão de 08/12/2026): uma linguagem só para tudo:
  - grafite translúcido e moldura de metal gasto (traço escuro, luz fina em cima, cantos marcados);
  - aro de metal no retrato, na bússola e nos botões;
  - dourado envelhecido só para a seleção e o título da missão;
  - ícones de traço desenhados em código (provisórios, sem textura externa);
  - cores das necessidades vivas, sem neon: vida `d23a33`, fome `e0873a`, sede `38a4d8`, fôlego `e3c63f`, fadiga
    `a187d9`, com gradiente discreto e reflexo suave;
  - tipografia da HUD: **Barlow Semi Condensed** (OFL), números tabulares, Regular, Medium e SemiBold, com contorno e
    sombra macios para ler no claro e no escuro. As outras interfaces seguem a definição da Bíblia de Arte.
  - **Aprovado em 08/12/2026, para a Bíblia de Arte:**
    - paleta de status: vida `#D23A33`, fome `#E0873A`, sede `#38A4D8`, fôlego `#E3C63F`, fadiga `#A187D9`, sol
      `#C9A046`, título dourado `#F0C53D`, metal `#8D8678`/`#2A2723`, ouro envelhecido `#C9A24E`;
    - tipografia: Barlow Semi Condensed, com Regular (texto), Medium (secundário em destaque) e SemiBold (nível, hora,
      títulos e números).

### Bíblia de Arte (futura; depois dos protótipos)
Documento oficial a criar **depois da aprovação dos protótipos**. Vai cobrir:
- identidade artística, paletas, proporções e escalas;
- personagens e espécies, roupas e equipamentos;
- construções, materiais PBR, vegetação, terrenos e biomas, integração ambiental;
- iluminação e clima;
- HUD e interfaces;
- animações, efeitos visuais e cinematics;
- trilha sonora e efeitos sonoros;
- requisitos técnicos, otimização e desempenho;
- critérios de aprovação artística;
- proveniência e licenças.

As skills de arte e áudio (`ADS.md`) seguem a Bíblia.

### Integração ambiental (princípio aprovado)
Nenhum objeto fica "pousado" no mundo: todos se ligam ao chão e ao entorno.
- árvores com raízes, folhas caídas e transição orgânica do solo;
- construções com musgo, sujeira e entulho na base;
- estradas com rachaduras, mato e desgaste;
- rios com margens úmidas, lama, pedras e vegetação;
- praias com a transição entre areia seca e molhada;
- veículos abandonados tomados pelo mato e assentados no terreno;
- fogueiras com cinzas e solo escurecido;
- trilhas com desgaste natural.

Ferramentas para isso (materiais de transição, decals, pintura de terreno, distribuição procedural) ficam para avaliação no
AWE-03 (`ROADMAP_AWE.md`).

### Validação
- A qualidade visual só se aprova com **testes reais na Godot**, no hardware de referência (GTX 1650 4 GB, Ryzen 7 4800,
  16 GB) e nas metas do `PADRAO_TECNICO.md`.
- Imagem conceitual não prova desempenho nem viabilidade.
