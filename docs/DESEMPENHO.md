# Afterkin 3D — Desempenho

Meta (`PADRAO_TECNICO.md` §5): 1080p, **40 fps estáveis no Médio**, buscando 50–60, com margem de VRAM para personagens, NPCs, criaturas e gameplay. **Cena de laboratório não prova o desempenho do jogo**: os números abaixo só servem de comparação entre perfis e renderizadores, e de base para medir o que entrar depois.

## Laboratório gráfico (M3D-02.1, aprovado em 30/11/2026)
**Forward+** é o renderizador principal experimental. Os perfis continuam configuráveis pelo jogador.
- **Cena:** `mundo3d/lugares/benchmark/benchmark.tscn`. Terreno ondulado de 100 × 100 m (20 mil tris, colisão por heightmap) e 260 blocos de carga (casas, muros e postes), com o jogador, a câmera, os controles e o monitor do M3D-01. Gerada sempre igual (semente 2026).
- **Teclas (02.5A rev. 2):** Ctrl+F6 gráficos (perfis, opções, "Rodar benchmark"), Ctrl+F7 monitor (só DEV), Ctrl+F8 diagnóstico (só DEV), ESC controles. F1–F4 ficam para as habilidades; F5–F12 sozinhas são do editor da Godot.
- **Perfis e opções:** `data/graficos/perfis.json`; o código está em `ponte/graficos.gd`. A escolha fica em `user://configuracoes.cfg`, seção `graficos`. **Nada muda sozinho.** O que o renderizador não suporta aparece como aviso, e a escolha salva continua a mesma.

### Perfis experimentais
| Opção | Baixo | Médio | Alto |
|---|---|---|---|
| Sombras (atlas, cascatas, distância) | 1024, 1, 40 m | 2048, 2, 60 m | 4096, 4, 100 m |
| Escala de renderização | 75% FSR1 | 100% | 100% |
| Antialiasing | FXAA | MSAA 2× | TAA |
| Distância de renderização | 120 m | 180 m | 250 m |
| Oclusão ambiental (SSAO) | desligada | desligada | baixa |
| Brilho (glow) / neblina simples | não / não | sim / não | sim / sim |

Nunca em perfil nenhum: SDFGI, VoxelGI, SSIL, SSR e neblina volumétrica.

Sem suporte, por renderizador: **Mobile** não tem TAA nem SSAO; **Compatibility** não tem TAA, FXAA, FSR1 nem SSAO.

## Metodologia (versão 1, `data/graficos/benchmark.json`)
- **Resolução:** 1920 × 1080 em janela. A escala 3D do perfil vale, e o resultado registra a escala.
- **Câmera e percurso:** câmera do jogo (55°, FOV 32°, giro 45°) seguindo um guia a 6 m/s por um percurso fixo de ~310 m, com zoom de 22, 30 e 40 m. O jogador fica parado.
- **Tempo:** 5 s de aquecimento e 60 s de medição.
- **V-Sync:** desligado só durante a medição; no fim, câmera, controle e V-Sync voltam como o jogador deixou.
- **Foco da janela:** o benchmark traz a janela para a frente e registra `frames_sem_foco`. **Medição com frames sem foco não vale**, porque o Windows limita a janela em segundo plano (deu exatamente 30 fps na primeira tentativa).
- **Registra:** FPS médio, mínimo e 1% low; frame médio, p99 e pior; draw calls; triângulos; objetos; RAM e VRAM máximas; renderizador, driver, GPU, perfil, configuração, Hz do monitor, `max_fps` e V-Sync efetivo.
- **Saída:** `user://benchmarks/<data>_<renderizador>_<perfil>.json` + `resumo.csv` (em `%APPDATA%\afterkin_3d\benchmarks\`).
- **Comandos (da raiz):**
```
<godot> --path . mundo3d/lugares/benchmark/benchmark.tscn -- --benchmark --perfil=medio --sair
<godot> --path . --rendering-method mobile mundo3d/lugares/benchmark/benchmark.tscn -- --benchmark --perfil=medio --sair
<godot> --path . --rendering-method gl_compatibility mundo3d/lugares/benchmark/benchmark.tscn -- --benchmark --perfil=medio --sair
```
Opções: `--duracao=N` (s). Sem `--perfil`, usa a escolha salva do jogador.

## Resultados (referência inicial)
Valem como **ponto de partida** para comparar o que entrar depois; não representam o desempenho do jogo final.

GTX 1650 4 GB (driver Vulkan / OpenGL), Ryzen 7 4800, 16 GB, monitor de 144 Hz, Godot 4.7.2. Medido em 30/11/2026, metodologia v1, laboratório sem arte (cena leve: os valores são **teto**, não previsão).

| Renderizador | Perfil | FPS médio | 1% low | Mínimo | Frame médio / p99 (ms) | Draw calls | Triângulos | RAM | VRAM |
|---|---|---|---|---|---|---|---|---|---|
| Forward+ | Baixo | 433,7 | 382,4 | 206,9 | 2,31 / 2,53 | 82 | 41,6 mil | 98 MB | 124 MB |
| Forward+ | Médio | 258,2 | 240,7 | 156,7 | 3,87 / 4,10 | 118 | 61,6 mil | 98 MB | 216 MB |
| Forward+ | Alto | 186,9 | 165,0 | 135,9 | 5,35 / 5,93 | 259 | 106,5 mil | 100 MB | 252 MB |
| Mobile | Médio (15 s, sanidade) | 603,4 | 334,5 | 176,6 | 1,66 / 2,69 | 93 | 60,5 mil | 84 MB | 126 MB |
| Compatibility | Médio (15 s, sanidade) | 312,0 | 161,6 | 138,9 | 3,20 / 5,87 | 96 | 60,5 mil | 77 MB | 92 MB |

**Leitura:**
- O laboratório tem ~1% do orçamento de draw calls e ~4% do de triângulos do Médio. Sobra muito espaço, mas o custo real (personagens com skin, vegetação, luzes locais, IA) ainda não existe.
- Mobile e Compatibility rodam e medem sem erros. A comparação de verdade, com 60 s e a mesma carga, fica para o benchmark final (M3D-02.7, com texturas CC0 e a carga do núcleo integrada).
