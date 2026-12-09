# AFTERKIN — NASCIDOS DA RUÍNA
## Bíblia de Arte e Direção Audiovisual

**Versão:** 1.0 — **APROVADA** pelo Victor em 09/12/2026 (Bíblia original e complemento de realismo estilizado, consolidados). Documento vivo e versionado: refinamentos só com aprovação.
**Aplicação:** Afterkin 3D.
**Classificação:** documento interno de produção artística e técnica.

**Como usar.** Este é o documento oficial de direção de arte e áudio. Os valores e registros técnicos já implementados continuam nos documentos próprios:
- `DIRECAO_ARTISTICA.md`: câmera, luz, materiais e o registro da HUD;
- `PADRAO_TECNICO.md`: unidades, orçamento e rede;
- `PIPELINE_BLENDER.md`: pipeline de assets;
- `ADS.md` e `ROADMAP_AWE.md`: ferramentas.

Em caso de conflito com uma decisão de gameplay (`DECISOES_DESIGN.md`) ou com o roadmap, vale a decisão de gameplay. A arte nunca muda regra (§14.8).

---

## CAPÍTULO 01 — IDENTIDADE ARTÍSTICA

### 1.1. Visão geral
Afterkin — Nascidos da Ruína é um jogo de sobrevivência e RPG. Ambienta-se num mundo pós-apocalíptico, em perspectiva isométrica 3D, com transformação biológica, diferentes raças e espécies e conflitos pela sobrevivência.

**Direção artística principal: realismo estilizado detalhado.** Combina sobrevivência pós-apocalíptica, fantasia sombria, RPG e elementos de MMORPG. A identidade deve combinar:
- realismo estilizado detalhado;
- atmosfera cinematográfica;
- proporções naturais nos humanos;
- materiais fisicamente convincentes;
- desgaste ambiental;
- natureza retomando regiões abandonadas;
- contraste entre beleza natural e destruição;
- identidade brasileira na arquitetura e na geografia;
- suspense, horror e fantasia sombria coerentes com a narrativa.

A direção deve continuar reconhecível em qualquer bioma, espécie ou modo de jogo.

### 1.2. Realismo estilizado (complemento)
O objetivo **não** é o fotorrealismo absoluto. A direção equilibra:
- anatomia e proporções convincentes;
- materiais fisicamente coerentes;
- iluminação natural e cinematográfica;
- estilização controlada de formas e silhuetas;
- identidade visual marcante;
- cores expressivas e harmoniosas;
- fantasia sombria;
- efeitos de habilidades de impacto;
- clareza visual na exploração e no combate;
- desempenho adequado.

O mundo deve parecer convincente sem perder a identidade de um jogo de fantasia.

Realismo estilizado e mid-poly não conflitam: o primeiro é a direção artística, o segundo é a complexidade da geometria (`DECISOES_DESIGN.md` A11).

### 1.3. Princípio de coerência
Todos os recursos devem parecer do mesmo universo. Personagens, construções, equipamentos, vegetação, terrenos, interfaces, animações e efeitos compartilham padrões compatíveis de:
- realismo e estilização;
- escala e proporções;
- materiais e resolução visual;
- iluminação, desgaste e acabamento;
- linguagem artística.

Não usar recursos visualmente incompatíveis só porque estão disponíveis ou são gratuitos.

### 1.4. Referências oficiais
- `referencias/3d/11_interface/AFTERKIN_VISUAL_TARGET_MENU_01.png`: direção cinematográfica desejada.
- `referencias/3d/11_interface/AFTERKIN_VISUAL_TARGET_GAMEPLAY_01.png`: acabamento gráfico, integração ambiental e inspiração da HUD.

As referências não substituem as decisões funcionais. Câmera, mecânicas, itens, missões, espécies e informações que aparecem em imagens conceituais não ficam aprovados como funcionalidades. A HUD implementada e aprovada em playtest prevalece sobre os layouts ilustrativos.

### 1.5. Referências externas
Servem só de inspiração. Nenhuma autoriza reproduzir personagens, marcas, interfaces, modelos ou outros recursos protegidos.

**V Rising, uma das principais referências gráficas.** Inspira:
- o equilíbrio entre realismo e estilização;
- a perspectiva elevada em 3D;
- a coerência entre personagens e cenários;
- a identidade das criaturas e as silhuetas reconhecíveis;
- a direção de equipamentos;
- a atmosfera de fantasia sombria e a iluminação expressiva;
- as animações de combate e os VFX de habilidades;
- a apresentação de bosses;
- a legibilidade em confrontos;
- a integração entre construções e natureza.

Não reproduzir o estilo gótico medieval, nem personagens, construções, habilidades ou interfaces do V Rising. O Afterkin tem identidade própria: um mundo pós-apocalíptico com características brasileiras.

**Demais referências:**
- **HumanitZ:** perspectiva e leitura de ambientes de sobrevivência.
- **Project Zomboid:** organização do mundo, interação e legibilidade.
- **DayZ:** sobrevivência e ambientação.
- **The Last of Us:** deterioração e integração da natureza.
- **Days Gone:** integração ambiental e regiões abandonadas.
- **The Walking Dead:** atmosfera de sobrevivência e tensão.

### 1.6. Uso de inteligência artificial
A IA é ferramenta de apoio. Não substitui critério artístico, teste técnico nem aprovação humana. A avaliação considera problemas concretos de qualidade, seja o recurso feito por uma pessoa, proceduralmente ou com IA.

---

## CAPÍTULO 02 — PRODUÇÃO DE MODELOS 3D

### 2.1. Padrão de geometria
A produção é híbrida:
- **high poly** como fonte, quando necessário;
- **mid poly**, ou high poly otimizado, nos modelos finais relevantes;
- **low poly** em objetos simples, distantes ou pouco importantes;
- **LOD** conforme a distância e o tamanho aparente.

A contagem de polígonos sozinha não mede qualidade.

### 2.2. Pipeline de produção
1. Referências oficiais.
2. Conceito.
3. Modelo-fonte, produzido ou obtido.
4. Geometria detalhada, se necessária.
5. Retopologia ou otimização.
6. UVs.
7. Baking.
8. Materiais e texturas PBR.
9. Rig e animações, quando houver.
10. Colisões.
11. LOD.
12. Exportação pelo pipeline oficial (`PIPELINE_BLENDER.md`).
13. Importação na Godot.
14. Validação visual.
15. Testes técnicos.
16. Aprovação.
17. Registro na biblioteca de assets e em `assets/LICENCAS.md`.

### 2.3. Materiais PBR
Usar o que o modelo precisar:
- base color;
- normal;
- roughness;
- metallic;
- AO;
- emission;
- height, só quando houver justificativa técnica.

Nem todo modelo precisa de todos os mapas.

Não incorporar luz direcional à textura de objetos que reagem à luz dinâmica. Metal, madeira, tecido, pele, vidro, plástico, pedra e água respondem à luz de forma coerente.

### 2.4. Escala e dimensões
Medidas reais, ou coerentes com o universo, com o **metro** como unidade entre o Blender e a Godot (`PADRAO_TECNICO.md`). Verificar:
- dimensões e orientação;
- pivô e transformações;
- normais e hierarquia;
- colisões;
- compatibilidade com objetos relacionados.

### 2.5. Arquivos-fonte
- Preservar os originais editáveis em `art_source/`.
- Não substituir destrutivamente o high poly pela versão simplificada.
- Seguir o pipeline Blender e os contratos técnicos do repositório.
- Exportar em GLB/glTF.

### 2.6. Orçamentos técnicos
Não há limite único de polígonos. Os orçamentos são definidos por categoria e validados em cenas representativas do gameplay (`PADRAO_TECNICO.md`, `DESEMPENHO.md`).

### 2.7. Estilização e geometria (complemento)
Estilizar não significa usar low poly. A qualidade gráfica vem da soma de:
- geometria adequada e silhueta;
- materiais e texturas;
- animações e iluminação;
- efeitos;
- integração ambiental.

Priorizar o detalhe perceptível na distância real da câmera de gameplay. Qualidade e desempenho se validam nos protótipos artísticos e nos benchmarks do roadmap.

---

## CAPÍTULO 03 — PERSONAGENS, RAÇAS E ESPÉCIES

### 3.1. Identidade
Os personagens têm anatomia, peso visual e proporções coerentes. Evitar:
- anatomia deformada sem intenção;
- proporções cartunescas;
- expressões artificiais;
- pele plástica;
- movimento sem peso;
- equipamento atravessando o corpo;
- diferenças de escala sem justificativa.

### 3.2. Humanos
Sobreviventes de um mundo deteriorado. Considerar:
- diversidade de rostos e variações corporais;
- os gêneros previstos no projeto;
- traços físicos naturais, cabelos e barbas;
- marcas de sobrevivência;
- sujeira e desgaste coerentes com a situação.

A aparência reflete a trajetória do personagem, sem torná-lo obrigatoriamente soldado ou guerreiro.

### 3.3. Criaturas e transformações
Cada espécie não humana tem identidade anatômica própria, consequência da sua biologia, história e comportamento. Raças e espécies seguem rigorosamente a classificação oficial (`VISAO_DO_JOGO.md` §7), sem misturar os dois conceitos:
- **Humanos**;
- **raça Profanos:** vampiro, feiticeira/bruxo, necromante e banshee;
- **raça Necróticos:** zumbi, carniçal, esqueleto e múmia;
- **raça Bestiais:** lobisomem, homem-tigre (talvez "Bárbaro") e Ratman.

Zumbi e rato são ameaças, não jogáveis.

A arte não cria raças nem espécies, e imagem conceitual não autoriza torná-las jogáveis. O que é jogável segue o GDD (hoje: humano e vampiro, este via infecção).

### 3.4. Identidade visual das espécies
Diferenciar as espécies por:
- silhueta, anatomia e postura;
- movimento;
- textura de pele e olhos;
- características biológicas;
- vocalizações;
- equipamentos compatíveis.

Não depender só de cores ou de efeitos luminosos.

### 3.5. Modelos modulares
- Corpo-base com roupas e equipamentos independentes.
- Rigs compatíveis quando fizer sentido; anatomias incompatíveis podem ter rig próprio.
- Roupas, armaduras e equipamentos respeitam as regras reais de compatibilidade.

### 3.6. Representação nas interfaces
No futuro, o personagem real aparece:
- no inventário;
- no retrato da HUD (M3D-04);
- na criação de personagem;
- na seleção de personagem do multiplayer;
- nas cinematics pertinentes.

Retrato genérico só até haver a aparência real.

### 3.7. Estilização controlada (complemento)
Pode haver estilização intencional de:
- anatomia das criaturas, silhuetas e proporções características das espécies;
- posturas;
- armaduras e equipamentos;
- transformações, animações e expressões.

Os humanos mantêm proporções naturais. As espécies não humanas têm mais liberdade, desde que coerente com a biologia e a narrativa. Evitar tanto o cartunesco quanto um fotorrealismo que apague a identidade fantástica.

---

## CAPÍTULO 04 — ROUPAS, ARMADURAS E EQUIPAMENTOS

### 4.1. Modularidade
Roupas e equipamentos são peças independentes quando precisam ser equipados, removidos, trocados ou destruídos. Respeitar os slots e camadas oficiais. Nenhum slot novo por iniciativa artística.

### 4.2. Materiais
Representar corretamente:
- algodão, lona e couro;
- plástico, metal e borracha;
- materiais improvisados e de proteção.

Dobras, costuras, fechos e tiras contribuem para o realismo.

### 4.3. Desgaste
Variações coerentes de:
- poeira e lama;
- rasgos e arranhões;
- ferrugem e desbotamento;
- remendos e umidade.

A intensidade segue o material e o uso. Sujeira aleatória indiscriminada, não.

### 4.4. Armas e ferramentas
Dimensões e silhuetas reconhecíveis, acabamento coerente e pontos de encaixe apropriados. Validar as posições nas mãos, costas, cintura e demais encaixes aprovados. Nenhuma funcionalidade de combate nasce só porque o modelo existe.

### 4.5. Mochilas
Diferenças visuais perceptíveis entre categorias, com tamanho coerente com a capacidade. As regras de inventário e capacidade aprovadas não mudam por causa do modelo.

### 4.6. Equipamento visível
Sempre que viável, o equipamento usado aparece no personagem. Ocultação de partes do corpo, ou solução equivalente, evita atravessamento de geometria.

---

## CAPÍTULO 05 — ARQUITETURA E CONSTRUÇÕES

### 5.1. Identidade brasileira
Arquitetura compatível com as regiões representadas:
- casas de alvenaria, telhados cerâmicos e varandas;
- muros;
- construções rurais e vilas costeiras;
- edificações comerciais e estruturas industriais;
- postes e infraestrutura urbana.

Evitar arquitetura estrangeira incompatível com a ambientação.

### 5.2. Construção modular
Conjuntos reutilizáveis de:
- pisos, paredes e colunas;
- telhados;
- portas, janelas e escadas;
- cercas e muros;
- elementos estruturais e detalhes.

As dimensões seguem o padrão técnico a validar com o AWE (`ROADMAP_AWE.md`).

### 5.3. Interatividade
Elementos interativos têm:
- geometria independente, quando necessário;
- pivôs corretos e colisões apropriadas;
- espaço para movimentação;
- compatibilidade com animações;
- estados visuais coerentes com as funcionalidades.

Respeitar os sistemas implementados.

### 5.4. Destruição ambiental
O desgaste deve ser plausível:
- reboco descascado e concreto rachado;
- tijolos expostos e infiltração;
- ferrugem e vidros quebrados;
- madeira deteriorada;
- desabamentos;
- vegetação invasora.

Danos sem coerência estrutural, não.

### 5.5. Interiores
Organização funcional e narrativa ambiental, considerando a perspectiva isométrica e a futura ocultação de telhados e paredes.

---

## CAPÍTULO 06 — NATUREZA, TERRENOS E INTEGRAÇÃO AMBIENTAL

### 6.1. Biomas
Cada bioma tem identidade própria dentro do padrão geral. Considerar:
- espécies vegetais;
- clima, solo e relevo;
- umidade e água;
- fauna;
- sazonalidade, quando prevista;
- geografia.

Bioma novo depende do planejamento oficial.

### 6.2. Vegetação
Proporções coerentes com cada espécie e ambiente. Variar altura, rotação, escala, formato, densidade, idade, coloração e inclinação. Evitar repetição evidente e distribuição uniforme.

### 6.3. Integração com o terreno
Nada parece simplesmente apoiado na superfície.
- **Árvores:** raízes aparentes, folhas caídas, alteração do solo, sombra de contato e vegetação complementar.
- **Construções:** entulho, sujeira na base, umidade, musgo e vegetação junto às paredes.
- **Veículos:** marcas no terreno, vegetação ao redor e embaixo, ferrugem, poeira e sombra de contato.
- **Fogueiras:** cinzas, carvão, solo escurecido e material queimado.
- **Estradas:** rachaduras, vegetação nas bordas, desgaste, buracos e detritos.

### 6.4. Transições ambientais
Sem mudanças abruptas entre materiais naturais. Técnicas:
- mistura de materiais e decals;
- pintura de terreno e máscaras;
- variação procedural;
- pequenos objetos;
- geometria complementar.

Podem ir para o AWE no futuro.

### 6.5. Água
Rios, lagos, cachoeiras e mar, conforme o ambiente:
- movimento, reflexos e transparência;
- profundidade;
- espuma, correnteza e ondas;
- margens úmidas;
- interação visual com obstáculos.

Equilibrar realismo, estabilidade e desempenho. Shader ou animação basta quando o resultado é equivalente para o jogador; não exigir simulação física complexa.

---

## CAPÍTULO 07 — ILUMINAÇÃO, CLIMA E ATMOSFERA

### 7.1. Iluminação geral
A luz é natural, cinematográfica e legível. Atmosfera sombria não é falta de visibilidade. Personagens, inimigos, objetos interativos, caminhos, obstáculos e ameaças continuam identificáveis.

### 7.2. Ciclo temporal
A apresentação acompanha o relógio aprovado. As fases do dia mudam aos poucos em:
- intensidade e temperatura de cor;
- direção da luz e sombras;
- atmosfera e reflexos.

A duração do dia e as regras biológicas não mudam por motivo artístico.

### 7.3. Clima
Chuva, neblina, vento e tempestades seguem uma linguagem visual coerente. A intensidade visual não deve sugerir efeitos mecânicos ainda não implementados.

### 7.4. Fontes de luz
Fogueiras, lanternas, lâmpadas e faróis iluminam de forma coerente. Quando adequado, usar:
- variação de intensidade;
- sombras e reflexos;
- partículas e emissão;
- fumaça.

### 7.5. Pós-processamento
Com moderação:
- tonemapping, bloom e AO;
- color grading;
- neblina e reflexos;
- efeitos atmosféricos.

Evitar filtros excessivos, saturação artificial e efeitos que prejudiquem a leitura isométrica. Efeito pesado fica atrás de uma opção do menu, e os gráficos nunca mudam sozinhos.

### 7.6. Expressividade (complemento)
Mais liberdade de luz e cor em:
- territórios de espécies e regiões perigosas;
- bosses, habilidades e transformações;
- eventos especiais;
- ambientes de fantasia sombria.

A paleta do mundo não se limita a cinza e marrom. Preservar a beleza da natureza e o contraste com as regiões destruídas, evitando saturação indiscriminada e luz que prejudique a leitura.

---

## CAPÍTULO 08 — ANIMAÇÕES, MOVIMENTAÇÃO, FÍSICA E VFX

### 8.1. Princípio
O mundo transmite movimento natural, peso e presença física.

### 8.2. Animações dos personagens
As animações acompanham os estados existentes e os previstos no roadmap, por exemplo:
- parado e respiração;
- caminhada e corrida;
- agachado e corrida agachada;
- rastejando e rastejamento rápido;
- salto e queda;
- mira e guarda;
- ataques e interações;
- uso de equipamentos;
- morte e transformações.

A lista definitiva sai dos estados e contratos reais do projeto (`DECISOES_DESIGN.md`, `SISTEMAS_EXISTENTES.md`).

### 8.3. Movimento natural
Avaliar:
- peso corporal, apoio dos pés e transferência de peso;
- centro de gravidade;
- aceleração visual e transições;
- movimento dos braços e da cabeça;
- deslizamento dos pés.

A lógica de movimentação aprovada não muda para acomodar uma animação inadequada.

### 8.4. Combate
A animação comunica preparação, execução e recuperação. Respeita os tempos e as regras do combate. Nada de vantagem mecânica ou mudança de área de acerto por iniciativa artística.

### 8.5. Física secundária
Quando viável, dar movimento a:
- cabelos, roupas e tecidos;
- bandeiras, lonas e tiras;
- vegetação, objetos suspensos e detritos;
- partículas.

Usar ossos auxiliares, animação, shader, partículas ou simulação, conforme custo e necessidade.

### 8.6. Vento ambiental
Uma direção de vento compartilhada faz vegetação, tecidos, fumaça, cabelos e detritos responderem juntos. Nem todo objeto precisa de simulação individual.

### 8.7. Efeitos visuais de habilidades — VFX (complemento)
Cada habilidade tem linguagem visual própria, coerente com a espécie, a especialização e a natureza da ação. Recursos, quando aplicáveis aos sistemas aprovados:
- partículas, rastros e ondas de impacto;
- sombras e fumaça;
- energia, sangue e fogo;
- efeitos biológicos e tecnológicos;
- distorções;
- luz temporária;
- indicadores de área.

Os efeitos comunicam preparação, execução, alcance e consequência, quando isso fizer parte da regra. A prioridade é a clareza em combate com vários personagens, sobretudo no futuro MMORPG. Evitar excesso de partículas e explosões luminosas que escondam personagens, ameaças ou informação. A direção dos VFX não autoriza criar habilidades nem mudar o balanceamento.

---

## CAPÍTULO 09 — HUD E INTERFACES

### 9.1. Identidade visual
- Molduras metálicas envelhecidas.
- Tons escuros e bordas discretas.
- Tipografia legível e contraste adequado.
- Ícones reconhecíveis.
- Destaques moderados.
- Acabamento coerente com o universo.

Evitar ornamento excessivo e informação duplicada.

### 9.2. Tipografia
- **Fonte aprovada para a HUD:** Barlow Semi Condensed.
- **Pesos e uso:** Regular no texto comum; Medium no secundário em destaque; SemiBold em nível, hora, títulos e números importantes.
- **Números:** tabulares.
- **Arquivos:** locais, em `assets/fontes/barlow_semi_condensed/`; licença SIL OFL 1.1 registrada em `assets/LICENCAS.md`.
- **Outras interfaces:** a aplicação definitiva será avaliada depois.

### 9.3. Paleta funcional aprovada
| Uso | Cor |
|---|---|
| Vida | `#D23A33` |
| Fome | `#E0873A` |
| Sede | `#38A4D8` |
| Fôlego | `#E3C63F` |
| Fadiga | `#A187D9` |
| Indicador solar | `#C9A046` |
| Título dourado | `#F0C53D` |
| Ouro envelhecido | `#C9A24E` |
| Metal claro | `#8D8678` |
| Metal escuro | `#2A2723` |

Preservar o contraste entre preenchimento, fundo e moldura. Informação importante nunca depende só da cor (as barras têm ícone).

### 9.4. Distribuição oficial da HUD
Aprovada em playtest em 08/12/2026 (`33f4023`, `ecde16d`):
- **Superior esquerdo:** retrato circular com o nível integrado, as cinco barras de sobrevivência e as condições. O espaço da experiência fica reservado até o M3D-03.
- **Superior central:** aviso temporário do dia. Fica livre quando não há informação relevante.
- **Superior direito:**
  - minimapa circular com bússola, Norte fixo por padrão e opção de acompanhar a câmera;
  - horário e temperatura;
  - painel de missões.
- **Inferior esquerdo:** barra de acesso rápido com configurações, inventário, fabricação, mapa e diário, mais minimizar e fechar.
- **Inferior central:** hotbar de oito slots.
- **Inferior direito:** habilidades F1–F4 em 2x2, equipamento ativo, munição quando aplicável e arremessável G.

### 9.5. Painel de missões
Layout compacto aprovado. Pode minimizar, expandir e fechar. Ao minimizar, mantém o alinhamento com a borda direita. A reativação vai para o diário (J) na C3; até lá fica nas configurações.

### 9.6. Inventário e fabricação
A organização, as funcionalidades e as regras aprovadas ficam como estão. Direção visual:
- painéis escuros e slots coerentes;
- ícones legíveis;
- separação entre equipamento, armazenamento pessoal e armazenamento externo;
- tooltips discretos;
- indicadores de capacidade;
- feedback claro no arrastar e soltar.

### 9.7. Ícones
Os ícones de itens formam uma biblioteca consistente. Todos compartilham:
- perspectiva e enquadramento;
- escala aparente;
- iluminação e acabamento;
- fundo transparente, quando apropriado.

Os ícones de habilidade comunicam a função sem depender de texto.

### 9.8. Responsividade
- **Resoluções:** 1366x768, 1920x1080 e 2560x1440.
- **Escalas:** 80%, 100%, 115%, 130% e 150%.
- **Sempre:** sem sobreposições nem cortes, e sem reduzir silenciosamente a preferência do jogador.

### 9.9. Informações de gameplay
Nada fictício apresentado como sistema existente. Respeitar:
- as regras de Diagnóstico e as informações ocultas;
- o estado real dos itens e das habilidades;
- o nível e a experiência reais;
- os controles configurados;
- as particularidades das espécies.

---

## CAPÍTULO 10 — CINEMATICS E MENU PRINCIPAL

### 10.1. Identidade cinematográfica
As cenas vivem no mesmo universo visual do gameplay. Composição, luz, câmera e som transmitem suspense, abandono, conflito, sobrevivência, transformação, esperança e ameaça.

### 10.2. Menu principal
Referência: `AFTERKIN_VISUAL_TARGET_MENU_01.png`. Objetivo definitivo:
- vila costeira ao pôr do sol;
- humano na torre de vigia;
- personagens distantes em movimento natural;
- mar em movimento;
- vegetação ao vento, bandeiras e tecidos animados;
- fogo, fumaça e brasas;
- luz dinâmica e atmosfera viva;
- câmera lenta e cinematográfica.

Caminho:
- **definitivo:** cenário 3D com os recursos reais do jogo, quando houver assets;
- **intermediário:** vídeo cinematográfico em loop (`ESPEC_FUNDO_MENU.md`);
- **até lá:** o menu provisório aprovado continua.

### 10.3. Logo
Direção:
- tipografia marcante com textura de desgaste;
- destaque avermelhado no K;
- subtítulo "Nascidos da Ruína";
- animação elegante e discreta.

A versão definitiva tem aprovação própria.

### 10.4. Cutscenes
- Coerência com o gameplay. Modelos mais detalhados só com justificativa técnica.
- Preservar a distinção narrativa entre a campanha e o futuro MMORPG.
- Nenhuma cena ou acontecimento sem aprovação narrativa.

### 10.5. Ferramentas
Animação, câmeras e sequências nativas da Godot. O futuro ASE pode integrá-las num fluxo próprio do Afterkin.

---

## CAPÍTULO 11 — DIREÇÃO SONORA E AUDIOVISUAL

### 11.1. Identidade musical
A trilha transmite suspense, solidão, tensão, sobrevivência, mistério, conflito e momentos de esperança. Nada de música intensa o tempo todo: o silêncio e o ambiente também narram.

### 11.2. Menu
A trilha provisória aprovada continua. A definitiva acompanha a atmosfera cinematográfica do menu, sem repetição perceptível nem transição abrupta.

### 11.3. Sons ambientais
Cada ambiente tem uma assinatura sonora coerente. Considerar:
- vento, folhas e chuva;
- mar, rios e cachoeiras;
- fogo;
- animais e insetos;
- estruturas rangendo;
- sons distantes e criaturas.

### 11.4. Personagens
Sons para:
- passos e movimento de roupas;
- respiração, esforço e ferimentos;
- equipamentos;
- vocalizações e transformações.

Cada espécie tem identidade sonora própria.

### 11.5. Materiais e superfícies
Quando implementado, os passos e as interações variam por terra, areia, grama, madeira, concreto, metal, lama e água.

### 11.6. Combate e habilidades
O som comunica claramente a ação e a consequência, coerente com distância, ambiente, intensidade e natureza do efeito.

### 11.7. Mixagem
Categorias, conforme a necessidade: Master, Música, Ambiente, Efeitos, Interface e Vozes. Cada uma terá ajuste próprio nas configurações (C2). Evitar volume excessivo, clipping e saltos abruptos de intensidade.

### 11.8. Licenças
Só recursos de origem conhecida e com autorização para distribuição comercial. Registrar em `assets/LICENCAS.md`:
- autor e origem;
- licença;
- data de aquisição;
- obrigações de crédito e restrições.

Nada extraído de jogos, filmes ou animes sem autorização. Recursos gerados com IA têm as condições de uso comercial verificadas.

---

## CAPÍTULO 12 — OTIMIZAÇÃO E DESEMPENHO

### 12.1. Hardware de referência
GTX 1650 4 GB, Ryzen 7 4800 e 16 GB de RAM.

### 12.2. Meta inicial
1920x1080, com **40 FPS** no mínimo e **50–60 FPS** como ideal. São metas experimentais, não desempenho garantido. Detalhe em `PADRAO_TECNICO.md`: a meta vale no preset Médio, com 30 FPS de piso no Baixo, no pior caso.

### 12.3. Técnicas
Avaliar e aplicar:
- LOD, instanciamento e MultiMesh;
- occlusion culling e descarte por visibilidade;
- colisões simplificadas;
- compartilhamento de materiais;
- compressão de texturas e mipmaps;
- carregamento por regiões;
- otimização de animações;
- controle de partículas;
- limite de luzes simultâneas;
- transparências otimizadas;
- menos draw calls.

### 12.4. Modelos detalhados
A geometria vai para o que conta em silhueta, proporção, deformação, interação e leitura. O resto vai para baking e mapas.

### 12.5. Configurações gráficas
Presets aprovados (09/12/2026): **Ultra, Alto, Médio, Baixo e Personalizado**. A implementação é gradual, conforme o roadmap: hoje existem Baixo, Médio e Alto (`PADRAO_TECNICO.md`). As configurações individuais poderão oferecer níveis de qualidade e a opção "Desativado", quando tecnicamente aplicável.

Haverá ajustes individuais, quando implementados. A qualidade escolhida nunca muda automaticamente.

### 12.6. Benchmarks
As cenas representativas incluem:
- personagens animados e equipamentos;
- construções e vegetação;
- luz, sombras e água;
- efeitos e inimigos;
- HUD.

Registrar, quando disponível:
- FPS médio, 1% low e tempo de quadro;
- CPU, GPU, RAM e VRAM;
- draw calls e geometria.

Imagem conceitual não comprova desempenho (`DESEMPENHO.md`).

---

## CAPÍTULO 13 — AUDITORIA ARTÍSTICA E CONTROLE DE QUALIDADE

### 13.1. Objetivo
Garantir qualidade, coerência visual e compatibilidade técnica antes da aprovação.

### 13.2. Critérios
Usar só os aplicáveis ao recurso:
1. Fidelidade às referências oficiais.
2. Coerência artística.
3. Escala e proporções.
4. Materiais.
5. Iluminação.
6. Integração ambiental.
7. Silhueta e legibilidade.
8. Animação e peso visual.
9. Qualidade técnica.
10. Desempenho.
11. Compatibilidade com os sistemas existentes.
12. Proveniência e licenças.
13. Equilíbrio entre realismo e estilização.
14. Preservação da identidade de fantasia sombria.
15. Coerência entre o natural e o sobrenatural.
16. Identidade visual das espécies.
17. Legibilidade dos efeitos de habilidades.
18. Qualidade na perspectiva real de gameplay.
19. Ausência de estilização cartunesca.
20. Ausência de fotorrealismo incompatível com os demais recursos.

Estilização intencional não é penalizada. Avalia-se se ela é coerente com a identidade do Afterkin.

### 13.3. Problemas a identificar
- **Integração e escala:** aparência de colagem, escala sem justificativa, objetos flutuando, falta de integração ambiental, repetição evidente.
- **Luz e materiais:** iluminação incompatível, texturas esticadas, materiais brilhantes demais, sombras incompatíveis.
- **Geometria e personagens:** geometria desnecessária, anatomia incoerente, roupas atravessando o corpo, animações artificiais.
- **Interface:** interfaces desconexas, ícones ilegíveis.
- **Técnica:** problemas de desempenho.

### 13.4. Classificação
- **Bloqueante:** impede o uso seguro ou adequado.
- **Grave:** compromete muito a qualidade.
- **Moderado:** precisa de correção, mas permite avaliação provisória.
- **Leve:** refinamento para depois.
- **Sugestão:** melhoria subjetiva ou alternativa de direção.

### 13.5. Estados de aprovação
Conceito → Em produção → Aguardando auditoria → Aguardando revisão → Aguardando aprovação humana → Aprovado. Fora da sequência ficam Provisório e Arquivado. Conceito não é recurso pronto para gameplay.

### 13.6. Aprovação humana
O Claude identifica problemas e propõe correções, mas não aprova sozinho alterações artísticas definitivas. A decisão final é dos desenvolvedores.

---

## CAPÍTULO 14 — PIPELINE, EQUIPE E FERRAMENTAS

### 14.1. Organização da equipe
Divisão inicial, ajustável entre os desenvolvedores:
- **Direção do projeto e gameplay:**
  - visão, mecânicas e narrativa;
  - progressão e balanceamento;
  - aprovações e roadmap.
- **Produção audiovisual:**
  - personagens, espécies, roupas e equipamentos;
  - modelagem, materiais e animações;
  - cinematics, trilha e efeitos sonoros.
- **Integração técnica compartilhada:**
  - Blender e Godot;
  - pipeline de importação, Git e testes;
  - desempenho e ferramentas do ADS.

### 14.2. ADS — Afterkin Development Suite
Conjunto progressivo de ferramentas especializadas que não substitui a Godot nem o Blender. Módulos:
- AWE (World Editor);
- AAW (Asset Workshop);
- ACE (Character Editor);
- AGE (Gameplay Editor);
- ASE (Scene Editor);
- AQ (Quality Tools).

Cada módulo surge conforme a necessidade concreta e as dependências do roadmap (`ADS.md`).

### 14.3. AWE
Construção e organização do mundo. Vai facilitar:
- posicionamento, rotação e escala de assets;
- terreno, construções e vegetação;
- estradas e água;
- transições ambientais;
- colisões;
- pontos de interesse.

O planejamento AWE-00 a AWE-05 está preservado (`ROADMAP_AWE.md`).

### 14.4. Skills personalizadas (futuras)
- `afterkin-diretor-de-arte`: orienta a produção artística e as referências.
- `afterkin-auditor-de-arte`: avalia coerência e qualidade visual.
- `afterkin-auditor-3d`: avalia modelos, materiais, rigs, LOD, colisões e desempenho.
- `afterkin-auditor-ui`: avalia interfaces, legibilidade, identidade e funcionalidade.
- `afterkin-diretor-de-audio`: orienta trilhas, efeitos, ambientes, mixagem e licenças.

Todas ficam em `.claude/skills/`, consultam esta Bíblia e a documentação oficial, e não a duplicam inteira.

### 14.5. Colaboração
O repositório oficial do 3D é a fonte compartilhada. Antes de alterar um recurso:
1. sincronizar o repositório;
2. verificar a tarefa;
3. conferir se outra pessoa mexe no mesmo arquivo;
4. preservar as fontes;
5. usar branch de trabalho quando apropriado;
6. revisar;
7. validar;
8. submeter à aprovação.

Regras:
- evitar edições simultâneas em binários;
- Git LFS conforme o `.gitattributes`;
- nunca force push;
- nunca modificar o projeto 2D arquivado.

### 14.6. Economia de tokens
Ferramentas e skills facilitam reutilizar operações. Consultar só a documentação da tarefa. Priorizar:
- instruções curtas;
- referências identificadas;
- operações reutilizáveis;
- validação automatizada;
- relatórios objetivos;
- prevenção de retrabalho.

Nenhuma ferramenta complexa sem necessidade demonstrada.

### 14.7. Fluxo de aprovação de assets
1. Necessidade.
2. Referências.
3. Produção.
4. Preparação técnica.
5. Auditoria.
6. Importação de teste.
7. Avaliação na Godot.
8. Benchmark, quando pertinente.
9. Aprovação humana.
10. Registro no repositório.

### 14.8. Documento vivo
Esta Bíblia é versionada. Cada alteração futura distingue:
- regras aprovadas;
- direções conceituais;
- propostas;
- exceções autorizadas;
- valores experimentais;
- implementações existentes;
- pendências.

A documentação artística não substitui silenciosamente decisões de gameplay nem altera o roadmap.

---

## DISPOSIÇÕES FINAIS
A qualidade artística do Afterkin vem da coerência entre todos os elementos, não só do detalhe de cada modelo. Um recurso bonito sozinho pode não servir no jogo. A avaliação definitiva acontece no gameplay real, com câmera, luz, interação, animações e desempenho. O objetivo é um universo consistente, vivo, imersivo, reconhecível e tecnicamente viável.

O complemento de realismo estilizado não substitui nada da Bíblia original. Ficam preservados:
- os 14 capítulos e as referências do menu e do gameplay;
- a HUD aprovada, a paleta funcional e a tipografia;
- a câmera;
- o pipeline Blender e Godot;
- o planejamento ADS e AWE;
- as metas de desempenho e o roadmap;
- as mecânicas e as decisões narrativas.

O V Rising orienta a produção sem transformar o Afterkin em reprodução de outro jogo.

**A aprovação deste documento não autoriza a implementação antecipada de sistemas, ferramentas, assets ou funcionalidades fora dos marcos oficiais.**

---

## Decisões de consolidação (Victor, 09/12/2026)
1. **Direção oficial:** realismo estilizado detalhado, com o V Rising entre as principais referências e a identidade pós-apocalíptica brasileira. Os protótipos A/B/C validam intensidades de estilização, qualidade, coerência e desempenho dentro dela.
2. **Presets gráficos:** Ultra, Alto, Médio, Baixo e Personalizado, implementados gradualmente (§12.5).
3. **Raças e espécies:** a redação segue a classificação oficial (§3.3).

## Histórico
| Versão | Data | Mudança |
|---|---|---|
| 1.0 | 09/12/2026 | Bíblia original (14 capítulos) e complemento de realismo estilizado, consolidados; três divergências resolvidas pelo Victor. |
