# Afterkin 3D — Padrão técnico

## 1. Motor
- **Godot 4.7** (executável 4.7.2 em `C:\Users\victo\OneDrive\Área de Trabalho\Godot\`).
- Renderer **Forward+** (Vulkan), porque a GTX 1650 aguenta. Mobile e Compatibility são medidos no benchmark do M3D-01 e ficam como plano B, se o Forward+ não fechar a meta no preset Médio.
- GDScript com tabs e tipos explícitos (ver `CLAUDE.md`). C# não.

## 2. Unidades e coordenadas
- **1 unidade = 1 metro.** O chão é o plano **XZ**; Y aponta para cima.
- **Ponte com o 2D:**
  - a lógica do 2D trabalha no plano "mundo" (x, y), em u, com 1 m = 49,48 u; a projeção isométrica só existe no desenho;
  - no 3D, o ponto lógico vira `Vector2(x, z)` em metros;
  - o adaptador `Plano` centraliza a conversão: `Plano.de(no) -> Vector2` (posição no chão), `Plano.para_3d(p: Vector2, y := 0.0) -> Vector3` e `Plano.dist(a, b)`;
  - ao portar, `IsoMath.tela_para_mundo(no.global_position)` vira `Plano.de(no)`, e constantes `X * IsoMath.METRO` viram `X`.
- Horas de jogo, reputação, chances e valores de item são iguais aos do 2D.

## 3. Estrutura de pastas
Ver `docs/ARQUITETURA.md` (árvore de referência, convenções e "onde fica").

## 4. Arquitetura
- **Lógica separada do visual.** Os sistemas de `core/` não conhecem nós 3D. Recebem `Vector2` do plano, ids e dicionários.
- **Corpo e dados:** o personagem é `PersonagemDados` (vitais, fome, sede, fôlego, cansaço, doença, diário, origem, gênero, mochila, reputação por NPC) mais um corpo `CharacterBody3D`. Um jogador da rede = um `PersonagemDados`.
- **Sistemas estáticos** como no 2D (`zerar()`, `dados_para_salvar()`, `restaurar()`). Todos se registram no save e são zerados ao começar uma partida nova. A lista do 2D está em `SelecaoRaca._levar_ao_inicio`.
- **Do mundo × do personagem** (regra do co-op):
  - do mundo, salvo no host: missão principal, comunidades, rumores, ninhos, construções, noite do ataque;
  - do personagem, salvo por mundo: infecção, diário, habilidades, inventário, reputação.
- **Nunca** use `get_first_node_in_group("player")` em código novo. Use `Jogadores.todos()` e `Jogadores.mais_perto(p)`.
- **Dados em JSON, data-driven.** Novo NPC, diálogo ou rumor não pede código.
- NPCs e inimigos usam **NavigationAgent3D** sobre NavigationRegion3D por lugar. Longe do jogador, tudo é abstrato, como no 2D: "abstrato longe, real perto".
- Visão e testemunha por distância + fase do dia + raycast de linha de visão (o 2D usava "mesmo ambiente").

## 5. Orçamento de desempenho (GTX 1650 4 GB, Ryzen 7 4800, 16 GB)
Meta (Victor, 28/11/2026): **1080p, 40 fps estáveis no preset Médio**, buscando 50–60 fps conforme a qualidade e a complexidade da cena. 30 fps é o piso no Baixo, no pior caso. A noite do ataque é esse pior caso: 15+ vampiros, 7 NPCs lutando e fogo.

| Item | Médio (alvo) |
|---|---|
| VRAM total | ≤ 3 GB |
| RAM do jogo | ≤ 6 GB |
| Draw calls na tela | ≤ 1500 |
| Triângulos visíveis | ≤ 1,5 milhão |
| Personagem principal / NPC com nome | 15–25 mil / 8–15 mil tris, com 2–3 LODs |
| Criatura de horda | 4–8 mil tris, LOD agressivo |
| Prop comum | 0,5–3 mil tris |
| Luzes com sombra simultâneas | sol + 2–4 (lanterna, faróis, fogueira perto) |
| Sombra do sol | 2 cascatas, 2048 |
| Texturas | 512 miúdos, 1K padrão, 2K seletivo (heróis), compressão VRAM, mipmaps |

- **Desligados no Médio**, como opções do menu e nunca automáticos:
  - SDFGI, VoxelGI e GI em tempo real;
  - neblina volumétrica;
  - SSR;
  - SSAO alto;
  - sombras macias de luzes locais.
- **Ligados:**
  - LightmapGI nos interiores feitos à mão, se compensar;
  - ReflectionProbes poucas;
  - SSAO baixo ou desligado;
  - occlusion culling, visibility ranges (HLOD), MultiMesh na vegetação;
  - streaming de lugares (cena por área).
- Presets **aprovados (09/12/2026): Ultra, Alto, Médio, Baixo e Personalizado.** Hoje existem Baixo, Médio e Alto no menu Vídeo, ajustáveis à mão. Ultra e Personalizado entram gradualmente, conforme o roadmap (M3D-04 em diante), quando houver recursos reais para ajustar. Cada opção individual poderá ter níveis de qualidade e "Desativado", quando tecnicamente aplicável. Nada muda sozinho.
- Medir sempre com o benchmark padronizado do laboratório (`docs/DESEMPENHO.md`, metodologia em `data/graficos/benchmark.json`) no PC do Victor, com a janela em foco. Perfis gráficos em `data/graficos/perfis.json` (`ponte/graficos.gd`).

## 6. Rede (depois do esqueleto e do núcleo; validação técnica)
> 06/12/2026: três formas de jogar no futuro (`DECISOES_DESIGN.md` A9): **campanha local** (solo, ESC pausa), **co-op da campanha hospedado pelo anfitrião** (autoridade no host; é o que esta seção descreve) e **MMORPG** (autoridade no servidor; sem marco nem infraestrutura definidos). Não antecipar rede nem abstrações: o que já vale é estado serializável em `core/`, intenção separada do corpo e IDs que poderão virar persistentes.
- **Sala no PC do host, até 10 jogadores.** Autoridade no host; os clientes mandam intenção (andar, atacar, usar).
- **Godot MultiplayerAPI:** ENet para LAN/teste; Epic Online Services para lobby, amigos e retransmissão. Conferir custos e limites antes.
- A camada `rede/` fica separada da loja (Steam, Epic, launcher).
- O estado tem de ser serializável e centralizado desde já. Os sistemas estáticos atuais são o ponto de sincronização do host.
- **Configurações da sala:** dificuldade (Novato, Intermediário, Expert) e morte permanente. Pressão dos inimigos +25% por jogador além do primeiro (provisório).
- Caído e reanimação (60 s, kit de reanimação) só no co-op.

## 7. Testes
- Rodar sem janela antes de todo commit: `<exe> --headless --path . --quit-after 300`. Ler os erros.
- Testes headless em `tests/_teste_<sistema>.gd`, que **ficam no repositório**. No 2D eram apagados; aqui viram a regressão.
- Padrão: instanciar a cena principal, desligar a tela inicial, montar o estado e checar com `checa(cond, texto)`. Rodar com `timeout 250 <exe> --headless --path . --script tests/x.gd`.
- **Sistemas portados:** primeiro portar o teste do 2D do mesmo sistema (se existir), depois o código.
- Bash com heredoc de Python falha às vezes no Windows. Escreva o script num arquivo e rode o arquivo.

## 8. Git
- Repositório novo. Commits em português (`feat:`, `fix:`, `docs:`), terminando com `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- `.uid` e `.import` vão junto. `.godot/` fica fora. Git LFS ativo (`.gitattributes`): `.glb/.gltf/.bin/.fbx/.obj/.blend/.exr/.hdr/.psd/.kra`, `.spp/.sbs/.sbsar/.ztl/.tif`, áudio e imagens dentro de `assets/` e `art_source/`. Fontes de arte ficam em `art_source/` (com `.gdignore`); `assets/` só tem arquivos prontos para a Godot. As 4 imagens iniciais de `docs/referencias/` ficam no Git normal; a biblioteca `docs/referencias/3d/` (~126 MB) vai para o LFS.
- Remoto: `origin` → GitHub `VictorAmorim-DEV/Afterkin-nascidos_da_ruina_3D`, branch `main`. Commit + push ao fechar cada marco aprovado e testado; sem force push.

## 9. Economia de tokens
- Leia `CLAUDE.md` e só o documento da tarefa.
- Portar: copie o arquivo inteiro do 2D, rode o headless e corrija o que o compilador apontar. Não leia o arquivo antes.
- Trocas repetidas (o idiom do `IsoMath`, `Vector2` → `Plano`) se fazem por script.
- Consulte o 2D com `grep -n` e `sed -n 'A,Bp'`.
- Respostas e documentos curtos.
