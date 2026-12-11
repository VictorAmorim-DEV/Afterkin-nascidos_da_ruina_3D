# Licenças dos assets

Todo arquivo de arte que entra no projeto é registrado aqui antes do commit. O `tools/blender/preparar_asset.py` acrescenta a linha sozinho quando recebe `--licenca` (ver `docs/PIPELINE_BLENDER.md`).

| Asset (pasta) | Fonte | Autor | Licença | Data |
|---|---|---|---|---|
| `assets/modelos/_teste/barril_teste` | gerado por tools/blender/teste_pipeline.py | Afterkin (teste) | própria (teste) | 2026-11-29 |
| `assets/ui/icones/icone_*.png` (23) | cópia dos ícones do Afterkin 2D (`assets/ui/icons`) | Afterkin (projeto 2D) | própria | 2026-12-02 |
| `assets/ui/fundos/menu_fundo_provisorio.png` | cópia de `docs/referencias/3d/01_mundo/arte_chave_vila_costeira.png` (biblioteca de referências do projeto) | referência artística do Victor | uso interno provisório (fundo do menu até o cenário 3D; trocar antes de qualquer distribuição) | 2026-12-07 |
| `assets/audio/musica/menu_trilha_provisoria.wav` | sintetizada do zero por `tools/menu/gerar_trilha_menu.py` (sem amostras de terceiros) | Afterkin (gerada pelo projeto) | própria | 2026-12-07 |
| `assets/fontes/barlow_semi_condensed/` (Regular, Medium, SemiBold) | repositório oficial do Google Fonts (`github.com/google/fonts`, pasta `ofl/barlowsemicondensed`); projeto original `github.com/jpt/barlow` | Jeremy Tribby (The Barlow Project Authors) | SIL Open Font License 1.1 (`OFL.txt` original na pasta; uso comercial e redistribuição permitidos, sem nome reservado) | 2026-12-08 |
| `assets/ui/diario/*.png` (17: couro, papel, cartão e etiqueta rasgados, molduras, placas, campo, medalhão, disco central, rebite, fita, faixa vermelha, bússola) | geradas do zero por `tools/ui/gerar_texturas_diario.gd` (ruído procedural da Godot, sementes fixas, sem imagens de terceiros) | Afterkin (gerada pelo projeto) | própria | 2026-12-11 |
