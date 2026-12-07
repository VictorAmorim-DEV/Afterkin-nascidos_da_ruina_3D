# Afterkin — Visão do jogo

Identidade, história e mundo. Valores e regras detalhadas: `DECISOES_DESIGN.md`. Estado de cada sistema: `SISTEMAS_EXISTENTES.md`.

## 1. Em uma frase
*"Um RPG de sobrevivência em que o mundo lembra do que você fez, e quer te transformar no monstro que você jurou combater."*
Experiência central: **humano à beira de virar monstro.** Você começa humano. O mundo tenta te transformar (mordida, tentação, ritual), e você decide se resiste ou aceita e o que faz com o que se tornou. A sobrevivência é a base. A transformação é o drama que atravessa o jogo.

## 2. Formato
**Objetivo central: "APENAS UMA RAÇA SOBREVIVERÁ."** (06/12/2026; substitui "apenas uma espécie". Uma raça pode ter várias espécies aliadas.)

Dois modos (decisão de 06/12/2026; detalhes em `DECISOES_DESIGN.md` A9):
- **Modo História:** a campanha, jogada **sozinho ou em cooperativo** no mesmo modo (de 1 a 10 jogadores, calibrado para 1–4). Quem cria é o anfitrião e hospeda o mundo, como em Green Hell e The Forest; amigos entram por convite (Steam ou plataforma compatível) ou código, ao criar ou com a campanha em andamento. Rede sujeita a validação técnica.
- **Multiplayer — MMORPG:** independente da campanha. Mundo online compartilhado, escolha inicial de raça e espécie, um personagem por servidor, narrativa livre com missões opcionais, comércio, construção, invasões e guerra entre raças. Fase futura independente, depois do núcleo e do co-op; formato dos servidores em estudo (preferência atual: **Eras**, que se encerram quando resta uma raça; nada de wipe aprovado). Infraestrutura e modelo comercial não definidos.
- 3D isométrico realista (ver `DIRECAO_ARTISTICA.md`).
- Dificuldade da sala: Novato, Intermediário e Expert. Morte permanente opcional (desligada por padrão).

## 3. As duas perguntas que filtram tudo
1. **"Forço mais um prédio ou volto?"** É a decisão repetida da incursão.
2. **"Quem eu vou me tornar?"** É o arco da transformação.

Um sistema novo precisa alimentar ou tensionar uma das duas. Se não alimenta nenhuma, vira 💭 (skill `afterkin-ideia`).

## 4. Loop principal: a incursão (30–60 min)
Preparar no abrigo ou na comunidade → sair com um objetivo (rumor, recurso, cura) → explorar e vasculhar com o risco subindo (barulho, peso, hora, sede, ferimentos, infecção) → **decidir quando voltar** → processar (fabricar, aprender, trocar, consertar) → o mundo responde (reputação, ataque, nova oportunidade).
Como vampiro o loop se inverte: sai à noite, volta antes do sol e caça sangue.

## 5. Por que o jogador continua
- A tentação concreta da infecção.
- O **diário** e a **progressão RPG** (nível, atributos, habilidades, árvores e especializações construídas na jornada; 07/12/2026, `DECISOES_DESIGN.md` A10).
- As relações: os NPCs lembram, cobram e se vingam.
- A guerra das raças e os quatro finais.
- Rejogar com outra origem, especialização ou natureza.

O que diferencia o Afterkin:
- **Contra DayZ e Zomboid:** a sobrevivência tem arco, e virar monstro abre um segundo jogo.
- **Sem raridade em cores nem classe fixa.** Há nível e hotbar (07/12/2026), mas o nível nunca torna o veterano invulnerável: poder é também o que você sabe, carrega, é e conhece, e como joga.
- **Contra o "escolha sua raça":** na campanha, a natureza é conquistada ou sofrida no mundo, nunca escolhida num menu. (No MMORPG a raça e a espécie se escolhem no início: conflito registrado em `DECISOES_DESIGN.md` A9.7.)

## 6. Identidade do personagem (três eixos)
- **Origem**, o que você era antes:
  - **Policial:** pistola provisória e 6 balas.
  - **Mecânico:** fabrica com −25% de sucata.
  - **Enfermeiro(a):** 3 bandagens e 1 antibiótico, e vê o estágio e o prazo das doenças.
  - **Mestre de Obras:** totem e abrigo −25%, e a estrutura resiste mais.

  Os kits nunca dão vantagem grande. A origem muda falas e opções de diálogo, sem bônus fixo de reputação.
- **Especializações**, o que você aprende jogando:
  - Medicina já existe.
  - Engenharia e Furtividade estão planejadas.
  - Árvores de habilidades obrigam escolhas; o custo (tempo, reputação, tarefas, pontos) limita. Híbridos são possíveis, sem superar o especialista puro.
  - O personagem tem **nível, XP, pontos de atributo e de habilidade**; cada habilidade também tem o seu grau de domínio, que melhora pela prática (os dois coexistem; A10.8). XP vem de atividades relevantes, não só de matar; o mundo não escala com o nível.
- **Natureza**, o que você se tornou: humano, ou uma espécie de outra raça.
- **Gênero** (Homem/Mulher): as falas se ajustam com `{filho/filha}` e `{cidadão/cidadã}`.

Exemplo: *"Enfermeira, Medicina + Furtividade, Vampira que serviu o Ancestral."*

## 7. Raças e espécies
| Raça | Espécies | Ameaça / tom | No MVP |
|---|---|---|---|
| **Humanos** | — | trancados atrás de muros; tecnologia, medicina, comunidades. Ficar humano é escolha válida | jogável |
| **Profanos** | vampiro, feiticeira/bruxo, necromante, banshee | magia, pactos, rituais; "os que bebem sangue" | vampiro jogável (via infecção) |
| **Necróticos** | zumbi, carniçal, esqueleto, múmia | os mortos que levantaram; força, horda | zumbi = ameaça, não jogável |
| **Bestiais** | lobisomem, homem-tigre (talvez "Bárbaro"), Ratman | gente que virou fera nas matas e esgotos | rato = ameaça, não jogável |

- A guerra é **entre raças**, e **apenas uma raça sobreviverá**. Espécies da mesma raça são aliadas. Nenhuma natureza é "a melhor": o equilíbrio vem da **troca de acesso**, não de números iguais.
- Os humanos chamam os vampiros de **"os da noite"**, nunca de "vampiro".
- Ao se transformar, as especializações humanas ficam adormecidas e surgem as da espécie. Elas podem dar um "eco" (ex.: Medicina → regenera mais rápido).
- Quem volta a ser humano recupera tudo e ganha um bônus contra a espécie que foi.
- **Infecções:**
  - Só a mordida de um **vampiro já transformado** transforma.
  - O zumbi causa a **febre da carniça** e o rato a **leptospirose**. As duas são curáveis e matam se ignoradas.
  - O humano infectado não passa a infecção.

## 8. História
**A queda.** Ninguém sabe dizer quando começou. Primeiro vieram as febres, depois os mortos levantaram (Necróticos). Nas matas e nos esgotos, gente virou fera (Bestiais). À noite vieram os que bebem sangue (Profanos). Os militares tentaram segurar as cidades, e os humanos se trancaram atrás de muros. Agora as raças estão em guerra, e cada uma quer ser a última. Pelas falas dos personagens, o jogo começa umas três semanas depois da queda.

**O começo** (todo personagem):
- O jogador estava na estrada quando o carro saiu da pista. "Fica comigo, cidadão. Fica comigo..."
- O **Toné**, guarda da Vila dos Pescadores, achou o carro capotado na estrada da costa com três vampiros rondando. Deu dois tiros para o alto e arrastou o jogador até a caminhonete.
- O jogador acorda na **enfermaria da Vila**. A primeira fala é "O que aconteceu? Onde estou?".
- A cutscene provisória cita as quatro raças. A completa (queda do mundo, espécies, militares, resgate de carro) vem quando houver arte. O resgate é **exclusivo da campanha**; o MMORPG terá cutscene própria, só com o contexto do mundo.
- Quem entra depois na sala também vê a cutscene. Dá para pular a partir de 5 s, segurando ESC por 2 s.

**Ato 1 (missão principal, do grupo):**
1. Acordar e achar o Toné (o resgate). A fala muda com a origem.
2. Dona Iracema: a Vila acolhe ("o portão abre às seis e fecha às seis"; quem trabalha divide comida e cama).
3. Dr. Heitor conta:
   - quem são "os da noite";
   - a expedição antiga ao ninho de morcegos "depois da curva do lago", onde dorme a **Mãe da Colônia**, de cujo sangue se faz o antídoto ("Voltamos dois. Eu não vou de novo");
   - o soro que segura a mordida;
   - um aviso de que surgiram outras espécies.

   Depois pede que você veja o ninho com seus olhos.
4. **Veja com seus olhos:** encontrar o ninho, sem entrar.
5. Voltar para dentro do muro antes de escurecer.
6. **A noite do ataque:** às 22h os vampiros **arrombam o portão** da Vila. Vêm 6 por portão + 3 por jogador. Os moradores armados lutam, e a mordida é possível.
7. Desfecho:
   - **mordido:** buscar a cura com o Heitor ou ceder;
   - **não mordido:** "Eles voltam. Prepare-se.", e o jogo fica livre.

No ato 2, outro NPC (a definir) explica as raças e as espécies.

**A guerra das raças (marcos futuros):**
- Cada espécie tem uma base com um boss que não renasce; os mini bosses renascem.
- A **base-mestra** da raça, protegida por um **totem**, só aparece quando caem os bosses de todas as espécies da raça. Ela tem boss próprio, e a destruição do totem mestre extingue a raça. Espécies da mesma raça cooperam e pedem reforços; bases de jogadores podem ser invadidas (A9).
- Profanos no MVP: o ninho do **Vampiro Ancestral**. Humanos: a fortaleza dos militares, com um comandante.

**Os quatro finais** (sem tela de fim: depois do epílogo o mundo continua):
1. Os humanos acham a **cura global**, que devolve todas as raças à forma humana. Ela pede peças de cada raça, como o sangue do Ancestral, e é lançada do laboratório como uma nuvem (cutscene). Sem Medicina no grupo, o Dr. Heitor faz a cura com reputação máxima.
2. Os humanos destroem as outras raças.
3. Quem se transformou destrói as outras raças, os humanos incluídos.
4. Quem se transformou obriga as outras raças a se renderem e virarem a sua.

- **Raça extinta:** quando cai a última base-mestra, os jogadores daquela raça se rendem e se transformam, ou morrem como os últimos.
- **Quando o amigo vira:** há **trégua de 2 dias de jogo** para salvá-lo (reversão cara), juntar-se a ele ou romper. Sem decisão, viram inimigos e o PvP liga.
- **O Ancestral** (decisão antiga, Q31, refeita pelos quatro finais): matar, servir ou substituir.

## 9. Mundo e geografia (referência, sem dimensões fixas)
**O mapa 3D será bem menor que o do 2D.** O tamanho definitivo ainda não foi aprovado: não fixe dimensões e não copie as distâncias antigas. O que se preserva é a geografia e os lugares da história.

- **A ilha:**
  - costa leste com praia e dunas;
  - lago ao norte com represa e cachoeira, e o rio que desce até o porto, com pontes;
  - delta pantanoso a sudoeste;
  - montanha nevada, semiárido e deserto com cânion ao sul e sudeste;
  - mata tropical;
  - rodovias e estradas de terra.
- **Lugares essenciais da história** (prioridade no mapa novo):
  - **Vila dos Pescadores:** vilarejo murado (paliçada) na costa leste, com dois portões de ferro nas pontas da rua, praça com fogueira e mural, enfermaria/casa do médico, roças fora do muro e torres de vigia dos dois lados de cada portão. É o começo do jogo.
  - **Estrada da costa:** onde foi o acidente.
  - **Ninho de morcegos** "depois da curva do lago": toca de pedra na mata fechada com a Mãe da Colônia. Os ninhos serão realocados; a quantidade e o lugar estão em aberto.
  - **Acampamento Santuário do Sol:** cercado na beira do lago; caçadores e catadores, sem médico.
  - **Porto Atlântico:** a cidade grande perigosa de exploração, com hospital, delegacia, mercado, farmácia e o prédio onde ficou a namorada do Jajá.
  - **Acampamento Mangue Vermelho:** o covil dos Assassinos (ameaça humana de dia), no delta.
  - **Base Militar Sentinela:** gancho da Rosa e da fortaleza humana.
- **Outros lugares do 2D:**
  - cidades: Baía Dourada, São Jorge, Cruz das Almas, Cruzeiro, Enseada do Sul, Poeira;
  - especiais: Aeroporto Costa Leste, Forte do Leste;
  - povoados: Vila do Lago, Recanto dos Ipês, Posto da Estrada, Mirante do Vale, Areal, Vila do Delta;
  - vilarejos: Vila das Roças, Vila Nova da Serra, Sítio da Serra, Fazenda Seca, Rancho do Cânion;
  - acampamento: Lago da Águia.

  Entram no mapa menor só se couberem.
- **As comunidades são o centro social.** Vilarejos têm comunidades maiores e acampamentos, menores. As **cidades são zona perigosa** com sobreviventes soltos (errantes). As comunidades conversam entre si: parcerias, acordos e conflitos mudam com os eventos.

## 10. Personagens aprovados (fichas completas em `dados_reaproveitaveis/comunidades/*.json`)
Tom: gente comum, desconfiada, fala curta, sem palavrão pesado.

**Vila dos Pescadores**, que vive da pesca e tem o único médico da região:
- **Dona Iracema (63), líder, katana.** Dona da peixaria. Chama o jogador de "meu filho/minha filha". *Segredo:* na primeira noite mandou fechar o portão com gente do lado de fora, entre eles o irmão do Caio. **É o conflito central.**
- **Toné (38), guarda do dia, espingarda.** Ex-segurança de banco, fala em jargão ("cidadão", "procedimento"), revista a mochila. *Segredo:* largou o posto e o colega quando a cidade caiu ("ninguém fica pra trás. Não mais").
- **Neide (29), guarda da noite, pistola.** Ex-salva-vidas; vê figuras paradas nas dunas olhando o muro. *Segredo:* usa um lenço no pescoço desde a segunda semana (gancho da infecção).
- **Seu Valdir (52), comerciante, facão.** Controla o estoque comum. É o desconfiado que sempre denuncia. *Segredo:* troca às escondidas com os Assassinos do Mangue Vermelho.
- **Dr. Heitor (67), médico e mestre de Medicina, luta de mãos nuas.** Clínico aposentado de Porto Atlântico. *Segredo:* as mãos tremem; ele precisa de aprendiz e não pode viajar.
- **Jajá (24), pescador, pistola.** Filho da Dona Marlene. Quer buscar a namorada em Porto Atlântico e planeja sair escondido pelo mar.
- **Dona Marlene (47), pescadora e remendeira.** Mãe do Jajá. *Segredo:* viu luzes se mexendo debaixo d'água perto do cais.

**Santuário do Sol**, de caçadores e catadores, sem ninguém que trate um ferido:
- **Caio (41), líder.** Professor de educação física, virou líder "por ter o apito". *Segredo:* culpa a Vila pela morte do irmão. O orgulho dele segura o pedido de ajuda.
- **Rosa (34), guarda.** Cabo do Exército, irmã do Guga, desconfia de todo estranho. *Segredo:* desertou da Base Sentinela e sabe o que houve lá.
- **Seu Bento (58), caçador.** Guia do lago há 30 anos, o desconfiado do Santuário. *Segredo:* sabe onde fica um ninho e não conta.
- **Tati (27), catadora e comerciante.** Ex-entregadora, conhece cada rua de Porto Atlântico e é a maior fonte de rumores. *Segredo:* tem um rádio que pega outra comunidade.
- **Guga (19), ferido.** Cortou a perna num vidro e o corte infeccionou (não foi mordida). Pode morrer se ninguém ajudar.

**A parceria em aberto**, primeira situação do ecossistema: Guga pede → Dr. Heitor explica as três saídas → Dona Iracema aceita ajudar se o Caio pedir → o Caio aceita por orgulho ferido ou pelo recado.

**Facções futuras:**
- **Assassinos** do Mangue Vermelho, na etapa 2b, que ainda não começou;
- **bandos de saqueadores**, que já existem, com toca e reputação própria;
- comunidades da 2b: Vila Nova da Serra, Rancho do Cânion e Lago da Águia.

## 11. Pilares de tom
- **Letal e evitável:** poucos golpes matam, o barulho atrai, as armas de fogo são raras e barulhentas.
- **O mundo lembra:** testemunhas, boatos, luto, vingança, sucessão.
- **Sem pop-ups:** só dicas curtas na primeira vez que algo acontece.
- **Dia e noite em 6 fases mudam o que é sensato fazer** (dia de ~40 min reais).
- **Realismo:** tudo deve fazer sentido no mundo (ex.: a cama de hóspede deveria ficar dentro de uma casa, não ao lado da fogueira).
