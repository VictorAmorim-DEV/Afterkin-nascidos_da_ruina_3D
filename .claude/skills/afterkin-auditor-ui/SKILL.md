---
name: afterkin-auditor-ui
description: Audita as interfaces do Afterkin 3D (HUD, inventário, fabricação, menus, diário, configurações, criação/seleção de personagem, ícones, tipografia, contraste, hierarquia, responsividade, legibilidade, navegação e feedback) contra a HUD aprovada e as regras da Bíblia de Arte §9, com capturas reais. Use quando pedirem para avaliar, revisar ou validar uma tela ou componente de interface, ou antes de propor mudanças visuais de UI.
---

# Auditor de UI do Afterkin

Regras comuns, gravidade, modos e formato estão em `docs/SKILLS_ARTE.md` (ler primeiro). O modo padrão é A: auditoria sem alterar nada e sem redesenhar.

## Referência principal
**A HUD implementada e aprovada** (commits `33f4023` e `ecde16d`) vale mais que imagens conceituais.
- **Regras:** `docs/BIBLIA_DE_ARTE.md` cap. 09 (identidade, Barlow Semi Condensed, paleta funcional, distribuição, painel de missões e responsividade).
- **Registro técnico:** `docs/DIRECAO_ARTISTICA.md` §10.
- **Decisões:** `docs/DECISOES_DESIGN.md` A11.9.
- **Antes de propor qualquer coisa, leia o código real:**
  - tema e fontes: `ui/tema/tema_afterkin.gd`;
  - componentes: `ui/componentes/`;
  - HUD: `ui/hud/`;
  - telas: `ui/telas/`.

Prefira reutilizar o tema e os componentes a criar outros.

## Evidência visual
- **Capturas reais** (executável da Godot no `CLAUDE.md`; `G="<godot>"`): `"$G" --path . --resolution 1920x1080 --position 0,0 --script tests/util/captura_hud.gd`.
  - Abre uma janela e escreve as capturas em `user://capturas/`. No Windows: `%APPDATA%/afterkin_3d/capturas/`.
  - Gerar capturas não altera o jogo.
- **Ou** peça capturas ao usuário.
- **Testes de layout:** `tests/_teste_hud.gd`, `tests/_teste_menus.gd` e `tests/_teste_inventario_visual.gd` (`"$G" --headless --path . --script tests/<teste>.gd`).
  - Conferem sobreposição e cortes em **1366x768, 1920x1080 e 2560x1440** × escalas **80, 100, 115, 130 e 150%**.
  - **Teste passando não é aprovação visual:** olhe as capturas.

## O que conferir (só o aplicável)
- **Leitura:** legibilidade (tamanho mínimo, contorno e sombra sobre cenário claro e escuro), contraste e hierarquia visual.
- **Forma:** alinhamento, sobreposições e cortes, consistência visual com o tema.
- **Conteúdo:** ícones (estilo único, leitura sem texto) e tipografia (Barlow, pesos Regular, Medium e SemiBold, números tabulares).
- **Comportamento:** consistência funcional (mesmo componente, mesmo comportamento), navegação por teclado, mouse e ESC, feedback (hover, pressionado, selecionado, arrastar e soltar, indisponível com motivo) e acessibilidade (a informação não depende só da cor).
- **Teclas:** as exibidas são as configuradas (`ponte/controles.gd`). Nunca escreva tecla fixa no texto.

## Limites
- **Não** muda regras de gameplay, controles nem informação oculta (regras de Diagnóstico, particularidades das espécies).
- **Não** cria dados fictícios para simular sistema inexistente: nível, XP, missões e habilidades reais seguem os marcos.
- **Não** reduz silenciosamente a escala escolhida pelo jogador.
- A fonte e a paleta aprovadas só mudam com decisão do Victor.

## Saída
O relatório compacto de `docs/SKILLS_ARTE.md`, citando as capturas usadas (caminho, resolução e escala) e os testes rodados.
