class_name TelaGraficos
extends CanvasLayer
## Tela provisória de gráficos (ação "graficos", Ctrl+F6). Perfis Baixo/Médio/Alto e cada opção à mão.
## Muda só quando o jogador clica; mostra o que o renderizador atual não suporta. No laboratório, roda o benchmark.
## Desde a 02.5C1 também abre pelas Configurações (embutida: sem o atalho próprio, ESC é do menu que abriu).

signal fechou

const ROTULOS: Dictionary = {
	"sombras": "Sombras", "escala_render": "Escala de renderização", "modo_escala": "Modo de escala",
	"antialiasing": "Antialiasing", "distancia_render": "Distância de renderização (m)",
	"oclusao_ambiental": "Oclusão ambiental (SSAO)", "brilho": "Brilho (glow)", "neblina": "Neblina simples", "vsync": "V-Sync",
}

var _seletores: Dictionary = {}     ## chave -> OptionButton
var _perfil: Label
var _avisos: Label
var _botao_bench: Button


func _ready() -> void:
	layer = 92
	process_mode = Node.PROCESS_MODE_ALWAYS
	Controles.iniciar()
	if Graficos.atual.is_empty():
		Graficos.carregar()
	_montar()
	visible = false


func abrir() -> void:
	visible = true
	_atualizar()


func fechar() -> void:
	visible = false
	fechou.emit()


func _unhandled_input(evento: InputEvent) -> void:
	if has_meta("embutida"):
		return
	if evento.is_action_pressed("graficos"):
		visible = not visible
		if visible:
			_atualizar()
		get_viewport().set_input_as_handled()


func _montar() -> void:
	var painel := PanelContainer.new()
	painel.position = Vector2(1440, 60)
	add_child(painel)
	var caixa := VBoxContainer.new()
	painel.add_child(caixa)
	var titulo := Label.new()
	titulo.text = "Gráficos (experimental) — %s" % Graficos.metodo_render()
	titulo.add_theme_font_size_override("font_size", 18)
	caixa.add_child(titulo)
	var linha := HBoxContainer.new()
	caixa.add_child(linha)
	for p in Graficos.perfis():
		var b := Button.new()
		b.text = {"baixo": "Baixo", "medio": "Médio", "alto": "Alto"}.get(p, p)
		b.pressed.connect(_escolher_perfil.bind(p))
		linha.add_child(b)
	_perfil = Label.new()
	caixa.add_child(_perfil)
	var grade := GridContainer.new()
	grade.columns = 2
	caixa.add_child(grade)
	for chave in ROTULOS.keys():
		var r := Label.new()
		r.text = ROTULOS[chave]
		grade.add_child(r)
		var ob := OptionButton.new()
		for v in Graficos.opcoes(chave):
			ob.add_item(_texto(v))
		ob.item_selected.connect(_escolher.bind(chave))
		grade.add_child(ob)
		_seletores[chave] = ob
	_avisos = Label.new()
	_avisos.add_theme_color_override("font_color", Color(1.0, 0.8, 0.4))
	caixa.add_child(_avisos)
	_botao_bench = Button.new()
	_botao_bench.text = "Rodar benchmark padronizado"
	_botao_bench.pressed.connect(_rodar_benchmark)
	caixa.add_child(_botao_bench)
	var voltar := Button.new()
	voltar.name = "Voltar"
	voltar.text = "Voltar (ESC)"
	voltar.visible = has_meta("embutida")
	voltar.pressed.connect(fechar)
	caixa.add_child(voltar)


func _texto(v: Variant) -> String:
	if v is bool:
		return "Ligado" if v else "Desligado"
	if v is float and float(v) <= 1.0:
		return "%d%%" % roundi(float(v) * 100.0)
	return str(v).capitalize() if v is String else str(v)


func _escolher_perfil(p: String) -> void:
	Graficos.aplicar_perfil(p)
	Graficos.aplicar(get_viewport())
	_atualizar()


func _escolher(indice: int, chave: String) -> void:
	Graficos.definir(chave, Graficos.opcoes(chave)[indice])
	Graficos.aplicar(get_viewport())
	_atualizar()


func _atualizar() -> void:
	_perfil.text = "Perfil: %s" % (Graficos.perfil_atual.capitalize() if Graficos.perfil_atual != "" else "Personalizado")
	var avisos: PackedStringArray = []
	for chave in _seletores.keys():
		var lista: Array = Graficos.opcoes(chave)
		var idx: int = lista.find(Graficos.atual[chave])
		(_seletores[chave] as OptionButton).select(idx)
		var a: String = Graficos.efeito_nao_suportado(chave)
		if a != "":
			avisos.append(a)
	_avisos.text = "\n".join(avisos)
	var lab: Node = get_parent()
	_botao_bench.visible = lab != null and lab.has_method("rodar_benchmark")


func _rodar_benchmark() -> void:
	visible = false
	get_parent().call("rodar_benchmark")
