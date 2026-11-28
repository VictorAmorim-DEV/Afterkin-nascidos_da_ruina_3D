# art_source/ — arquivos-fonte de arte

Aqui ficam os arquivos de trabalho que **não** vão para o jogo: `.blend`, `.spp` (Substance Painter),
`.psd`, `.kra`, texturas em alta antes do bake/redução, esculturas, referências de modelagem.

- A Godot **não** enxerga esta pasta (tem `.gdignore`), então nada daqui é importado.
- Tudo que é binário aqui vai para o **Git LFS** (regras no `.gitattributes`).
- A estrutura espelha `assets/modelos/`: `art_source/<categoria>/<asset>/` →
  exporta para `assets/modelos/<categoria>/<asset>/<asset>.glb` + texturas prontas.
- Em `assets/` fica **só** o que a Godot usa: `.glb`, texturas finais, `.tres`, `.gdshader`, áudio.
