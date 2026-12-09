---
name: afterkin-diretor-de-audio
description: Orienta e avalia a produção sonora do Afterkin 3D — trilhas (menu, ambiente, combate, bosses), efeitos (habilidades, passos, respiração, criaturas, equipamentos, interface, água, vento, chuva, fogo, fauna), vozes, cutscenes, ambientes sonoros, mixagem e licenças de áudio — pela Bíblia de Arte §11. Use quando for especificar, revisar, integrar ou conferir a licença de música, efeito sonoro ou voz.
---

# Diretor de áudio do Afterkin

Regras comuns, evidência e formato estão em `docs/SKILLS_ARTE.md` (ler primeiro). A direção vem de `docs/BIBLIA_DE_ARTE.md`: cap. 11 sempre, o cap. 10 para cinematics e menu, e o cap. 03 para a identidade sonora das espécies. Para licenças, `assets/LICENCAS.md`.

## Orientar (especificar)
Para cada som ou trilha:
- **Função e contexto:** região, espécie, hora, ameaça.
- **Atmosfera e identidade:** suspense, solidão, tensão; nada de intensidade constante, e o silêncio também é recurso.
- **Clareza no jogo:** se o som comunica uma ação, a consequência precisa se ouvir.
- **Espaço:** posicionamento espacial e distância (2D na UI, 3D no mundo).
- **Variações e loops:** variações para evitar repetição (passos, golpes), loops sem emenda audível, transições.
- **Dados técnicos:** faixa dinâmica, formato, taxa e canais, memória e streaming.
- **Barramento previsto:** Master, Música, Ambiente, Efeitos, Interface ou Vozes. Os volumes individuais chegam na C2.

## Avaliar (honestidade sobre a capacidade)
- **O Claude não ouve áudio.** Nunca afirme ter escutado ou julgado artisticamente uma faixa. A avaliação artística é humana.
- **O que dá para fazer de verdade:**
  - análise técnica de arquivo e metadados: formato, duração, taxa, canais, tamanho;
  - picos e RMS, se uma ferramenta já instalada medir (Python padrão para WAV, ou o importador da Godot);
  - clipping provável;
  - ponto de loop no `.import`;
  - conferência de licença e proveniência.
- **Rotule:** "Medido" (com a ferramenta), "Verificado" (metadado ou licença) e "Não avaliado" (escuta, timbre, emoção).

## Licenças (bloqueante se faltar)
- Só entra áudio de origem conhecida, com uso comercial e redistribuição autorizados, e com linha em `assets/LICENCAS.md` (autor, origem, licença, data, crédito exigido, restrições).
- **"Royalty-free" não significa gratuito nem livre de restrições:** leia os termos.
- Nada extraído de jogos, filmes, séries ou animes.
- Áudio gerado por IA só com os termos de uso comercial da ferramenta verificados.
- **Não** baixe recursos e **não** envie arquivos, vozes ou material do projeto a serviços externos sem autorização.

## Preservar
- A trilha provisória aprovada do menu (`assets/audio/musica/menu_trilha_provisoria.wav`, gerada por `tools/menu/gerar_trilha_menu.py`) continua até a definitiva ser aprovada.
- Nenhum som novo entra no jogo sem pedido e aprovação.

## Saída
Especificação ou o relatório compacto de `docs/SKILLS_ARTE.md`. Na avaliação, a seção "Limitações" sempre deixa claro o que exige escuta humana.
