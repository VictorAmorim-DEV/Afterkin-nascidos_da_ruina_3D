---
name: afterkin-auditor-de-arte
description: Audita a qualidade e a coerência artística de imagens, renders, capturas de tela, modelos, personagens, equipamentos e ambientes do Afterkin 3D com os critérios oficiais da Bíblia de Arte (§13), classificando problemas por gravidade e sem alterar arquivos por padrão. Use quando pedirem para avaliar, revisar, criticar ou aprovar o visual de algo que já existe. Para a parte técnica de modelos use afterkin-auditor-3d; para interfaces, afterkin-auditor-ui.
---

# Auditor de arte do Afterkin

Regras comuns, gravidade, modos (A, B, C) e formato do relatório estão em `docs/SKILLS_ARTE.md` (ler primeiro). O **modo padrão é A, Auditoria**: relata sem modificar nada.

## Leitura seletiva
- `docs/BIBLIA_DE_ARTE.md`, capítulo 13 (critérios §13.2, problemas §13.3, gravidade §13.4).
- **Mais o capítulo do tipo de recurso:**
  - personagem ou espécie: 03;
  - roupa ou arma: 04;
  - construção: 05;
  - natureza: 06;
  - luz: 07;
  - animação ou VFX: 08;
  - cinematic ou menu: 10.
- **Referências oficiais, só quando a comparação for pertinente:** `docs/referencias/3d/11_interface/AFTERKIN_VISUAL_TARGET_GAMEPLAY_01.png` e `..._MENU_01.png`.

## Como auditar
1. **Identifique** o recurso, para que serve e em que contexto aparece.
2. **Escolha** só os critérios aplicáveis da §13.2 (são 20) e diga quais usou.
3. **Observe** o recurso isolado e, quando houver captura ou cena, integrado ao cenário real, na câmera de gameplay. Se só houver uma das duas vistas, registre como limitação.
4. **Para cada problema**, dê: o que se vê, onde (região da imagem, parte do modelo), o impacto, a correção recomendada e a gravidade. Problemas típicos:
   - colagem;
   - perspectivas ou escalas incompatíveis;
   - anatomia;
   - materiais ou luz incoerentes;
   - objetos flutuando ou sem integração com o terreno;
   - repetição artificial;
   - desgaste sem lógica;
   - estilização incompatível: cartunesco demais ou fotorrealismo destoante;
   - silhueta ilegível;
   - VFX excessivo;
   - falta de identidade.
5. **Separe** o defeito objetivo da preferência subjetiva, que entra como "Sugestão". Estilização intencional e coerente não é defeito. Não invente problemas: se não houver nenhum relevante, diga isso.
6. **Imagem conceitual** é avaliada como direção, não como asset de jogo. Elementos de gameplay que aparecem na imagem (mecânicas, espécies, itens) não ficam aprovados por isso.
7. **Proveniência e licença:** se for asset externo, confira `assets/LICENCAS.md`. Sem licença clara, a situação é **Bloqueado**.

## Modos B e C
- **B:** liste as correções em ordem de prioridade, das bloqueantes para as leves.
- **C:** faça só o que foi expressamente autorizado. Nunca de forma destrutiva, nunca sobre arquivos-fonte, e com os comandos e resultados no relatório.

## Saída
O relatório compacto de `docs/SKILLS_ARTE.md`, com uma das situações finais. "Elegível para aprovação humana" é o máximo que esta skill concede.
