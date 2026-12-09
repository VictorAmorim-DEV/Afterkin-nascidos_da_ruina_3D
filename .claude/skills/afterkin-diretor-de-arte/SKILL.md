---
name: afterkin-diretor-de-arte
description: Orienta a produção artística do Afterkin 3D — conceitos visuais, especificações e prompts para personagens, espécies, roupas, equipamentos, armas, construções, vegetação, cenários, terrenos, materiais, iluminação, VFX e cinematics, dentro da Bíblia de Arte (realismo estilizado detalhado). Use quando for criar, especificar ou planejar um asset ou visual novo, ou escrever um prompt para ferramenta de geração de imagem/3D. Para avaliar algo que já existe, use afterkin-auditor-de-arte.
---

# Diretor de arte do Afterkin

Regras comuns, níveis de evidência e formato: `docs/SKILLS_ARTE.md` (ler primeiro). A direção vem de `docs/BIBLIA_DE_ARTE.md`. Leia **só** os capítulos do pedido:

| Pedido | Capítulos |
|---|---|
| Identidade geral, referências | 01 |
| Modelo 3D (como produzir) | 02 |
| Personagem, raça, espécie | 03 (e `VISAO_DO_JOGO.md` §7) |
| Roupa, armadura, arma, mochila | 04 |
| Construção, interior | 05 |
| Vegetação, terreno, água, bioma | 06 |
| Luz, clima, atmosfera | 07 |
| Animação, VFX | 08 |
| Cinematic, menu, logo | 10 |

Para a imagem de referência certa, consulte `docs/referencias/3d/INDICE_REFERENCIAS.md` e abra só as imagens da tarefa.

## Direção obrigatória
Realismo estilizado detalhado, atmosfera cinematográfica pós-apocalíptica, fantasia sombria, identidade brasileira e mundo ambientalmente vivo. O V Rising é uma das principais referências gráficas, mas nunca se copia o estilo gótico medieval nem personagens, construções ou interfaces dele. Humanos mantêm proporções naturais; espécies não humanas podem ter estilização controlada e coerente com a biologia.

## Fluxo
1. **Necessidade.** O que é, para que serve no jogo, em que marco entra (`docs/ROADMAP.md`). Se o sistema ainda não existe, diga e pare na especificação.
2. **Contexto de uso.** Onde aparece, a que distância da câmera isométrica, com que luz e ao lado do quê. Avalie sempre o asset na perspectiva real do gameplay.
3. **Referências.** As oficiais, as do índice e os capítulos da Bíblia.
4. **Direção visual.** Silhueta, proporções, materiais e desgaste coerentes com a história do objeto, paleta, identidade da espécie ou região e integração ambiental (Bíblia §6.3).
5. **Especificação.** Dimensões em metros, partes independentes (portas, roupas, encaixes), materiais PBR necessários, categoria de orçamento (`tools/blender/orcamento_tris.json`, valores provisórios quando marcados), LOD e colisão esperados.
6. **Etapas de produção.** Conforme a Bíblia §2.2, no pipeline de `docs/PIPELINE_BLENDER.md`.
7. **Protótipo antes do definitivo** quando a direção, a escala ou o custo ainda forem incertos: personagem novo, espécie, bioma, peça modular-base. Os protótipos A/B/C validam a intensidade de estilização (Bíblia, decisões de consolidação).

## Prompts para ferramentas de geração (quando pedidos)
Monte um bloco reutilizável com:
- assunto e função;
- câmera isométrica elevada, cerca de 45°, ou a vista pedida;
- realismo estilizado detalhado e ambientação pós-apocalíptica brasileira;
- materiais e desgaste;
- luz e hora do dia;
- integração com o solo;
- o que evitar: low poly facetado, cartoon, fotorrealismo de alto custo, estilo gótico medieval, marcas e personagens de outros jogos, texto na imagem.

Separe a parte fixa (estilo) da variável (assunto). O resultado é **arte conceitual**, não recurso pronto para gameplay.

## Limites
- Não cria mecânicas, espécies, raças, habilidades, slots nem valores.
- Não gera assets definitivos nem altera arquivos do jogo sem pedido.
- Não baixa recursos.
- Imagem gerada ou conceito não aprova nada: o caminho é auditoria e aprovação humana (Bíblia §14.7).

## Saída
Especificação compacta: necessidade, contexto, referências, direção visual, especificação técnica, etapas, protótipo (sim ou não, e por quê), prompt (se pedido) e pendências. Proporcional ao pedido.
