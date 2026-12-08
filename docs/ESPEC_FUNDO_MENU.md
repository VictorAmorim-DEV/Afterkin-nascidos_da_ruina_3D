# Fundo do menu principal: caminhos e especificações

Direção do Victor (08/12/2026): a produção audiovisual do fundo fica separada da implementação do menu. Nada de simular
personagens ou movimentos complexos sobre a imagem estática.

| Papel | Solução | Estado |
|---|---|---|
| **Atual (provisório)** | Rev. 4: cenário vivo por shader sobre `assets/ui/fundos/menu_fundo_provisorio.png` | ✅ em uso; também é o fallback |
| **Intermediário preferencial** | Vídeo cinematográfico em loop, produzido fora do projeto | ⬜ aguarda o vídeo |
| **Definitivo (longo prazo)** | Cenário 3D real do Afterkin | ⬜ depende dos assets dos marcos de arte |
| Alternativa | Arte 2D em camadas (abaixo) | 💭 opcional, não obrigatória |

## 1. Fundo atual (rev. 4, provisório)
O vento da brisa do mar move a vegetação (copas, palmeiras, mato e capim do chão), o pano da torre, a lona e os papéis. Há
também fogo com a luz no entorno, fumaça, brasas, mar ondulando com brilho, duas camadas de névoa, sombras de nuvem,
câmera lenta e parallax. Não recebe mais personagens nem truques: fica como referência visual e como imagem de fallback.

## 2. Vídeo cinematográfico em loop (intermediário preferencial)
**Conteúdo:**
- vila costeira pós-apocalíptica, vista elevada, no enquadramento da arte atual, com os 35% da esquerda mais escuros para o menu;
- mar com ondas naturais;
- vento na vegetação: galhos, folhas e capim;
- tecidos e lonas balançando, papéis e folhas secas levados pelo vento;
- fogo, fumaça, brasas e neblina em movimento;
- luz e sombras coerentes;
- humano na torre com respiração, postura, roupa e cabelo naturais;
- zumbis distantes andando devagar perto da costa.

O vídeo não precisa ter todas as raças e **não deve ter** logo, texto, HUD nem botões.

**Formato de entrega:**
- 1920×1080, 24 ou 30 quadros/s, de 20 a 40 s;
- sem áudio (a trilha é a do jogo);
- **o último quadro deve emendar no primeiro**: loop feito na produção, com movimentos cíclicos ou um cross-dissolve
  no fim;
- master em alta qualidade (ProRes ou H.264 de alto bitrate), para a conversão.

**Integração na Godot 4.7.2 (verificado nesta versão):**
- Nó `VideoStreamPlayer`, com `loop = true`, `expand = true` e `autoplay`. O único formato nativo é **Ogg Theora (`.ogv`,
  `VideoStreamTheora`)**; MP4/WebM não tocam sem extensão GDExtension externa (não usar sem autorização).
- Conversão do master para `.ogv` (ex.: ffmpeg com `-c:v libtheora -q:v 7 -an`, de 1920×1080 a 30 fps): é ferramenta
  externa; só com o arquivo e a autorização do Victor.
- **Escala:** o nó em tela cheia com cobertura proporcional (cortar as bordas, sem distorcer), a mesma conta do shader atual.
- **Legibilidade:** o escurecimento da esquerda, a vinheta e a névoa continuam por cima do vídeo, num `ColorRect` com
  shader leve. O logo e o menu ficam iguais.
- **Áudio:** o vídeo sai sem faixa de áudio (`-an`), e o player fica no barramento sem som. A trilha aprovada continua no
  player dela.
- **Emenda:** o `loop` do Theora pode dar um soluço de 1 quadro na volta. Se aparecer, há duas saídas: um player com
  `finished` reiniciando e uma imagem do primeiro quadro cobrindo a troca, ou um cross-dissolve já gravado no vídeo
  (preferível).
- **Animação desligada (C2):** para o vídeo e mostra a imagem estática; o mesmo vale se o arquivo faltar ou falhar
  (fallback = rev. 4 parada).
- **Ao entrar no jogo:** `stop()` antes da troca de cena, junto do fade da música, com teste igual ao da música (nenhum
  player sobrando).
- **Desempenho:**
  - o Theora decodifica na CPU, cerca de 1 núcleo do Ryzen 7 4800 em 1080p30;
  - na GPU é só uma textura de 1080p, mais leve que o shader atual (~3 ms), e cabe com folga na GTX 1650 de 4 GB;
  - em memória, alguns quadros em buffer (~10–30 MB), e o vídeo é lido do disco em streaming;
  - em disco, cerca de 30–80 MB por 30 s, dentro do LFS (adicionar a regra `*.ogv` antes do primeiro commit).
- **Nada é implementado antes do vídeo existir:** sem player fictício nem vídeo de teste.

## 3. Cenário 3D real (definitivo, longo prazo)
O menu vira uma cena 3D do próprio jogo: a vila costeira modelada, com câmera cinematográfica. Pode reutilizar:
- modelos oficiais, personagens com rig e animações;
- vegetação com o vento do jogo, construções, materiais PBR;
- iluminação, água, partículas e efeitos ambientais.

O humano na torre e os zumbis passam a ser os personagens reais do jogo. Depende da produção dos assets nos marcos
correspondentes. O orçamento de desempenho é o do preset Médio.

## 4. Alternativa: arte 2D em camadas (opcional)
A especificação abaixo fica como referência, caso se opte por camadas em vez do vídeo.

### Regras gerais (valem para todas as camadas)
- **Tela:** 2560 × 1440 px (16:9), PNG RGBA de 8 bits. Todas as camadas no mesmo enquadramento e na mesma perspectiva:
  sobrepostas, recompõem a cena inteira.
- **Mesma luz em todas:** fim de tarde, sol baixo à direita, vindo do mar. Paleta da arte atual (verdes úmidos, ferrugem, asfalto
  frio, céu cinza-alaranjado).
- **Sem efeitos pintados:** nada de fogo, fumaça, brilho do fogo, neblina ou brilho no mar na arte. O jogo desenha esses efeitos
  ao vivo; pintados, eles ficariam duplicados e parados.
- **Fundo completo atrás de cada recorte:** onde uma camada da frente cobre a de trás, a de trás continua pintada (casa inteira
  atrás da árvore, rua inteira atrás do zumbi). A câmera se move e mostraria buracos.
- **Margem:** 4% de sobra pintada em cada borda (a câmera desliza e aproxima).
- **Esquerda livre:** os 35% da esquerda mais escuros e sem detalhe forte (área do menu e do logo).
- Sem texto, logo, marca d'água ou assinatura.

### Camadas (de trás para a frente)
| # | Arquivo | Conteúdo | Profundidade (parallax) |
|---|---|---|---|
| 1 | `01_ceu.png` | céu e nuvens altas (opaco) | 0,05 |
| 2 | `02_mar.png` | mar até a linha da praia, **liso, sem espuma nem brilho** (o shader faz ondas e reflexo) | 0,10 |
| 3 | `03_costa.png` | estrada costeira, praia, ruínas distantes (onde os zumbis andam) | 0,15 |
| 4 | `04_vila.png` | casas, rua principal, carro, postes, fios | 0,35 |
| 5 | `05_torre.png` | torre de vigia **vazia** (sem pessoa, sem o pano vermelho) | 0,45 |
| 6 | `06_pano_torre.png` | só o pano/bandeira da torre, recortado | 0,45 |
| 7 | `07_tambor.png` | tambor **apagado** e o entorno imediato | 0,55 |
| 8 | `08_arvore_*.png` | **cada árvore, palmeira ou moita em um arquivo**, com a base na mesma posição da cena | 0,35–0,80 |
| 9 | `09_lona.png` | lona/barraca recortada | 0,60 |
| 10 | `10_frente.png` | cerca, sacos de areia, mato da frente | 0,90 |

Além disso, uma **máscara** `mascara_mar.png` (branco = água, preto = resto) na tela inteira.

### Personagens
**Humano na torre** (`humano_torre_parado.png`):
- folha de quadros 6 × 4 = 24 quadros, cada um com 256 × 384 px, fundo transparente;
- tocado a 8 quadros/s, em laço sem emenda: respira, apoia o peso na outra perna e vira a cabeça devagar para o mar e de volta;
- roupa de sobrevivente (casaco gasto, mochila, arma apoiada), mesma luz e mesma escala da torre;
- um ponto de referência: os pés na posição do piso da torre na camada 5.

**Zumbis distantes** (`zumbi_andando_a.png`, `zumbi_andando_b.png`, opcional `_c`):
- caminhada lenta de perfil, 12 quadros em linha, com 128 × 192 px cada;
- dois ou três corpos diferentes (roupa, altura, manqueira);
- na escala da estrada costeira (cerca de 40 a 60 px de altura na tela final);
- o jogo os move devagar pela estrada, entra por um lado e sai pelo outro, com pausas.

### O que fica com o código (já existe ou é pequeno)
- vento único (brisa do mar) curvando as árvores pela base e ondulando pano e lona;
- fogo, luz do fogo, fumaça e brasas;
- mar com ondulação e brilho; névoa baixa; sombras de nuvem; papéis na rua;
- câmera lenta e parallax por camada.

Quando as peças chegarem: o fundo atual troca por um nó de camadas lido de um arquivo de dados (lista das camadas, profundidade,
pivô de cada árvore e posição dos personagens). Nada de posição escrita no código.
