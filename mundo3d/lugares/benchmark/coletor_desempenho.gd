class_name ColetorDesempenho
extends RefCounted
## Junta amostras por frame e resume o benchmark. Pura (sem nós), para os testes.
## 1% low = FPS equivalente à média do 1% de frames mais lentos (padrão de mercado).

var tempos_ms: PackedFloat32Array = []
var draw_calls: PackedInt32Array = []
var primitivas: PackedInt32Array = []
var objetos: PackedInt32Array = []
var ram_max_mb: float = 0.0
var vram_max_mb: float = 0.0


func adicionar(tempo_ms: float, chamadas: int, prims: int, objs: int, ram_mb: float, vram_mb: float) -> void:
	tempos_ms.append(tempo_ms)
	draw_calls.append(chamadas)
	primitivas.append(prims)
	objetos.append(objs)
	ram_max_mb = maxf(ram_max_mb, ram_mb)
	vram_max_mb = maxf(vram_max_mb, vram_mb)


## Amostra do frame atual a partir dos monitores da Godot.
func amostrar(delta: float) -> void:
	adicionar(delta * 1000.0,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)


func quantidade() -> int:
	return tempos_ms.size()


func resumo() -> Dictionary:
	var n: int = tempos_ms.size()
	if n == 0:
		return {"frames": 0}
	var ordenados: Array = Array(tempos_ms)
	ordenados.sort()
	var soma: float = 0.0
	for t in tempos_ms:
		soma += t
	var media_ms: float = soma / float(n)
	var n1: int = maxi(1, int(ceil(n * 0.01)))
	var soma_pior: float = 0.0
	for i in range(n - n1, n):
		soma_pior += float(ordenados[i])
	var pior1_ms: float = soma_pior / float(n1)
	return {
		"frames": n,
		"duracao_s": snappedf(soma / 1000.0, 0.01),
		"fps_medio": snappedf(1000.0 / media_ms, 0.1),
		"fps_minimo": snappedf(1000.0 / float(ordenados[n - 1]), 0.1),
		"fps_1pct_low": snappedf(1000.0 / pior1_ms, 0.1),
		"frame_ms_medio": snappedf(media_ms, 0.01),
		"frame_ms_p99": snappedf(float(ordenados[mini(n - 1, int(n * 0.99))]), 0.01),
		"frame_ms_pior": snappedf(float(ordenados[n - 1]), 0.01),
		"draw_calls_medio": _media_i(draw_calls), "draw_calls_max": _max_i(draw_calls),
		"triangulos_medio": _media_i(primitivas), "triangulos_max": _max_i(primitivas),
		"objetos_medio": _media_i(objetos),
		"ram_max_mb": snappedf(ram_max_mb, 1.0),
		"vram_max_mb": snappedf(vram_max_mb, 1.0) if vram_max_mb > 0.0 else -1.0,
	}


static func _media_i(a: PackedInt32Array) -> int:
	if a.is_empty():
		return 0
	var s: int = 0
	for v in a:
		s += v
	return int(round(float(s) / float(a.size())))


static func _max_i(a: PackedInt32Array) -> int:
	var m: int = 0
	for v in a:
		m = maxi(m, v)
	return m
