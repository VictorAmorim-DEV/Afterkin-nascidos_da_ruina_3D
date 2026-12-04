extends SceneTree
## Ferramenta (não é teste): gera os ícones PROVISÓRIOS das mochilas de teste (02.5B) em assets/ui/icones/.
## Uso: <godot> --headless --path . --script tests/util/gerar_icones_mochila.gd


func _initialize() -> void:
	var cores: Array = [Color("6b5a3e"), Color("4f5a3a"), Color("3d4a52")]
	for k in 3:
		var img := Image.create(96, 96, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		var c: Color = cores[k]
		_ret(img, 30, 14, 36, 10, c.darkened(0.3))          # alça de cima
		_ret(img, 34, 18, 28, 4, Color(0, 0, 0, 0))
		_ret(img, 20, 24, 56, 62, c.darkened(0.45))         # contorno
		_ret(img, 22, 26, 52, 58, c)                        # corpo
		_ret(img, 22, 26, 52, 14, c.lightened(0.12))        # tampa
		_ret(img, 30, 56, 36, 22, c.darkened(0.2))          # bolso
		_ret(img, 44, 38, 8, 6, Color("b5a37a"))            # fivela
		for n in k + 1:                                     # categoria: 1 a 3 marcas
			_ret(img, 34 + n * 10, 64, 6, 6, Color("d9d2c3"))
		img.save_png(ProjectSettings.globalize_path("res://assets/ui/icones/icone_mochila_%d.png" % (k + 1)))
	print("ícones das mochilas gerados")
	quit()


func _ret(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h), c)
