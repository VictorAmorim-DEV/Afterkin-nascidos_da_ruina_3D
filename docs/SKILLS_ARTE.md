# Skills de arte, áudio e auditoria (regras compartilhadas)

Cinco skills do Claude Code ficam em `.claude/skills/` e são versionadas no repositório, para os dois desenvolvedores usarem os mesmos padrões. Este arquivo guarda o que é **comum** às cinco; cada `SKILL.md` traz só a própria especialidade. A fonte da direção é `docs/BIBLIA_DE_ARTE.md`, lida **só no capítulo da tarefa**. Em gameplay prevalece `docs/DECISOES_DESIGN.md`; em contratos técnicos, `docs/PADRAO_TECNICO.md` e `docs/PIPELINE_BLENDER.md`.

| Skill | Quando acionar | Bíblia |
|---|---|---|
| `afterkin-diretor-de-arte` | Criar ou orientar: conceito, especificação ou prompt de personagem, espécie, roupa, equipamento, construção, vegetação, cenário, material, luz, VFX ou cinematic | cap. 01–08, 10 |
| `afterkin-auditor-de-arte` | Avaliar o visual de uma imagem, render, captura ou asset já existente (coerência, integração, estilo) | cap. 13 + o capítulo do tipo de recurso |
| `afterkin-auditor-3d` | Validar tecnicamente um modelo, GLB, rig, material, colisão ou LOD, ou a importação na Godot | cap. 02, 12 + `PIPELINE_BLENDER.md` |
| `afterkin-auditor-ui` | Avaliar HUD, inventário, menus, diário, configurações, ícones, tipografia ou responsividade | cap. 09 + `DIRECAO_ARTISTICA.md` §10 |
| `afterkin-diretor-de-audio` | Orientar ou avaliar trilha, efeitos, ambiente, vozes, mixagem ou licença de áudio | cap. 11 (e 10 para cinematics) |

Uma tarefa aciona **só** as especialidades necessárias. Exemplo: um modelo novo passa pelo auditor 3D e depois pelo de arte, mas não pelo de UI. Não há orquestração automática entre as skills.

## Regras comuns
- **Seguem sempre:** a Bíblia de Arte, as referências oficiais (`AFTERKIN_VISUAL_TARGET_MENU_01.png` e `AFTERKIN_VISUAL_TARGET_GAMEPLAY_01.png`), o realismo estilizado detalhado, o V Rising como referência gráfica (sem reproduzi-lo), a identidade pós-apocalíptica brasileira, o roadmap, as metas experimentais de desempenho, o pipeline Blender/Godot, as licenças e a aprovação humana.
- **Arte não cria regra:** nenhuma mecânica, espécie, raça, habilidade, slot, valor ou funcionalidade nasce de um conceito ou de uma imagem. Raças e espécies seguem `VISAO_DO_JOGO.md` §7.
- **Não inventar:** medições, capturas, testes ou resultados. Capacidade indisponível (ouvir áudio, rodar benchmark, abrir um formato) é registrada como limitação.
- **Auditar não é alterar:** em tarefa de auditoria, nenhum arquivo é criado ou modificado. Correção só com autorização expressa, nunca destrutiva, e preservando arquivos-fonte.
- **Fora do escopo:** nenhum commit ou push por iniciativa própria; nenhum download, instalação ou envio de arquivo do projeto a serviço externo sem autorização; nenhum sistema antecipado fora do marco; o projeto 2D nunca é alterado.
- **Economia:** ler só o necessário, reutilizar as ferramentas existentes (testes, `tools/blender/`, `tests/util/captura_hud.gd`) e fazer relatórios proporcionais à tarefa.

## Níveis de evidência (rotular no relatório)
**Verificado** (conferido em arquivo, código ou ferramenta) · **Observado** (visto numa imagem ou captura) · **Medido** (número saído de uma ferramenta, com a fonte) · **Inferência** · **Sugestão** · **Não avaliado** (com o motivo) · **Depende de aprovação**.

## Gravidade (Bíblia §13.4)
**Bloqueante** · **Grave** · **Moderado** · **Leve** · **Sugestão**. Separar o defeito objetivo da preferência subjetiva. Nunca usar "cara de IA" como justificativa: apontar o problema observável, onde está, o impacto e a correção.

## Modos das auditorias
- **A. Auditoria:** padrão; só relata.
- **B. Proposta de correção:** soluções específicas e priorizadas.
- **C. Correção autorizada:** só o que o usuário autorizou expressamente, com as ferramentas disponíveis.

## Relatório compacto (usar só os campos aplicáveis)
```
Recurso: <arquivo/descrição>   Modo: A|B|C   Skill: <nome>
Referências: <capítulos da Bíblia, docs, imagens consultadas>
Evidências: <o que havia: arquivo, captura, relatório da ferramenta…>
Critérios: <números da Bíblia §13.2 ou os itens técnicos aplicados>
Positivos: <curto>
Problemas:
  - [Gravidade] <problema> — onde: <local> — impacto: <…> — correção: <…> — (evidência: Verificado/Observado/…)
Verificações técnicas: <comando/ferramenta → resultado>   (se houver)
Limitações: <o que não pôde ser avaliado e por quê>
Situação: Elegível para aprovação humana | Necessita refinamentos | Necessita revisão significativa | Bloqueado | Avaliação inconclusiva
```
Não há pontuação numérica obrigatória. Licença inadequada ou problema bloqueante decide a situação, seja qual for a qualidade artística. Nenhuma skill aprova um recurso em definitivo: a aprovação é do Victor e da equipe.

## Relação com o ADS
As skills são instruções, não ferramentas. Não são módulos do ADS (`ADS.md`) nem uma engine. Quando o AQ (Quality Tools) existir, as verificações automáticas dele passam a ser a evidência "Medido" das auditorias.

## Validação inicial (09/12/2026)
A demonstração prática de cada skill está registrada em `PENDENCIAS.md` (seção "Skills de arte").
