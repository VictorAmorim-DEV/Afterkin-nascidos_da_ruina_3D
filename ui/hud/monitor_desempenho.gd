class_name MonitorDesempenho
extends CanvasLayer
## Monitor de desempenho (Ctrl+F7 por padrão, ação "monitor_desempenho", só DEV). Atualiza 4 vezes por segundo para pesar pouco.
## Mostra FPS, tempo por frame (média e pior), objetos e draw calls do frame, primitivas, RAM, VRAM e a posição do jogador local.

const INTERVALO: float = 0.25

@export var visivel_ao_iniciar: bool = false

var _rotulo: Label
var _acumulado: float = 0.0
var _frames: int = 0
var _soma_ms: float = 0.0
var _pior_ms: float = 0.0
var _texto: String = ""


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	Controles.iniciar()
	var fundo := PanelContainer.new()
	fundo.position = Vector2(8, 8)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0, 0, 0, 0.6)
	estilo.set_content_margin_all(8)
	fundo.add_theme_stylebox_override("panel", estilo)
	_rotulo = Label.new()
	_rotulo.add_theme_font_size_override("font_size", 14)
	_rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.add_child(_rotulo)
	add_child(fundo)
	visible = visivel_ao_iniciar
	_atualizar()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("monitor_desempenho") and Dev.ativo():
		alternar()
		get_viewport().set_input_as_handled()


func alternar() -> void:
	visible = not visible
	if visible:
		_atualizar()


func texto() -> String:
	return _texto


func _process(delta: float) -> void:
	var ms: float = delta * 1000.0
	_frames += 1
	_soma_ms += ms
	_pior_ms = maxf(_pior_ms, ms)
	_acumulado += delta
	if _acumulado >= INTERVALO:
		if visible:
			_atualizar()
		_acumulado = 0.0
		_frames = 0
		_soma_ms = 0.0
		_pior_ms = 0.0


func _atualizar() -> void:
	var media_ms: float = _soma_ms / float(_frames) if _frames > 0 else 0.0
	var objetos: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	var chamadas: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var primitivas: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var ram_mb: float = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	var vram_mb: float = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0
	var linhas: PackedStringArray = []
	linhas.append("FPS: %d" % int(Performance.get_monitor(Performance.TIME_FPS)))
	linhas.append("Frame: %.2f ms (pior %.2f ms)" % [media_ms, _pior_ms])
	linhas.append("Objetos: %d · Draw calls: %d · Primitivas: %d" % [objetos, chamadas, primitivas])
	linhas.append("RAM: %.0f MB" % ram_mb)
	linhas.append("VRAM: %s" % ("%.0f MB" % vram_mb if vram_mb > 0.0 else "indisponível"))
	var j: Node3D = Jogadores.local()
	if j != null:
		var p: Vector3 = j.global_position
		linhas.append("Jogador: x %.2f · y %.2f · z %.2f m" % [p.x, p.y, p.z])
	else:
		linhas.append("Jogador: —")
	linhas.append("%s · %s" % [ProjectSettings.get_setting("rendering/renderer/rendering_method", ""), RenderingServer.get_video_adapter_name()])
	_texto = "\n".join(linhas)
	_rotulo.text = _texto
