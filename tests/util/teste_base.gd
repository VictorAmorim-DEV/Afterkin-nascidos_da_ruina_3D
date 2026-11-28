extends SceneTree
## Base dos testes headless. O teste estende este arquivo e escreve rodar() (pode usar await).
## Rodar: <godot> --headless --path . --script tests/_teste_<sistema>.gd   (sai com código 1 se algo falhar)

var _falhas: int = 0
var _total: int = 0


func _initialize() -> void:
	_executar.call_deferred()


func _executar() -> void:
	print("== ", (get_script() as Script).resource_path.get_file())
	await rodar()
	print("== %d/%d ok%s" % [_total - _falhas, _total, "" if _falhas == 0 else " — %d FALHA(S)" % _falhas])
	quit(1 if _falhas > 0 else 0)


func rodar() -> void:
	pass


func checa(cond: bool, texto: String) -> void:
	_total += 1
	if cond:
		print("  ok  ", texto)
	else:
		_falhas += 1
		printerr("  FALHOU  ", texto)


func perto(a: float, b: float, tol: float) -> bool:
	return absf(a - b) <= tol


## Espera n frames de física.
func fisica(n: int) -> void:
	for i in n:
		await physics_frame


func frames(n: int) -> void:
	for i in n:
		await process_frame
