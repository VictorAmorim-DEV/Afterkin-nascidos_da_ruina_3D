class_name FerramentasDevInventario
extends CanvasLayer
## Ferramentas artificiais do inventário, SÓ DEV (Dev.ativo(); ação "painel_dev", Ctrl+F5) — M3D-02.5B. Tiradas da
## tela provisória da 02.3/02.4 para não aparecerem no inventário normal. Ficam aqui até o painel DEV da 02.5C,
## que as absorve. Adicionar item, gerar kit (novo personagem com origem), simular habilidade e bancada.

const HABILIDADES_TESTE: Array = [["preparar_remedios", "Preparar remédios"], ["diagnostico", "Diagnóstico"]]

var _itens: OptionButton
var _qtd: SpinBox
var _origens: OptionButton
var _aviso: Label
var _caixas_hab: Array[CheckBox] = []
var _bancada: CheckBox
var _painel: PanelContainer


func _ready() -> void:
	layer = 95
	visible = false
	if not Dev.ativo():
		set_process_unhandled_input(false)
		return
	_montar()


func _dados() -> PersonagemDados:
	var j: Node3D = Jogadores.local()
	return Jogadores.dados_de(j) if j != null else null


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("painel_dev") and Dev.ativo():
		visible = not visible
		if visible:
			_sincronizar()
		get_viewport().set_input_as_handled()


func _montar() -> void:
	_painel = PanelContainer.new()
	_painel.theme = TemaAfterkin.tema()
	_painel.add_theme_stylebox_override("panel", TemaAfterkin.painel(TemaAfterkin.FUNDO_FORTE, TemaAfterkin.ALERTA, 12.0))
	_painel.position = Vector2(TemaAfterkin.MARGEM, 120)
	add_child(_painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_painel.add_child(v)
	v.add_child(TemaAfterkin.rotulo("DEV — ferramentas do inventário (Ctrl+F5)", TemaAfterkin.FONTE, TemaAfterkin.ALERTA.lightened(0.3)))
	var l1 := HBoxContainer.new()
	v.add_child(l1)
	_itens = OptionButton.new()
	_itens.focus_mode = Control.FOCUS_NONE
	var lista: Array = Itens.ids()
	lista.sort()
	for id in lista:
		_itens.add_item(Itens.nome(str(id)))
		_itens.set_item_metadata(_itens.item_count - 1, str(id))
	l1.add_child(_itens)
	_qtd = SpinBox.new()
	_qtd.min_value = 1
	_qtd.max_value = 99
	_qtd.value = 1
	l1.add_child(_qtd)
	_botao(l1, "Adicionar", adicionar)
	var l2 := HBoxContainer.new()
	v.add_child(l2)
	_origens = OptionButton.new()
	_origens.focus_mode = Control.FOCUS_NONE
	_origens.add_item("sem origem")
	_origens.set_item_metadata(0, "")
	for o in Origens.IDS:
		_origens.add_item(Origens.nome(o))
		_origens.set_item_metadata(_origens.item_count - 1, o)
	l2.add_child(_origens)
	_botao(l2, "Novo personagem (kit)", gerar_kit)
	for h in HABILIDADES_TESTE:
		var c := CheckBox.new()
		c.text = "simular: %s" % str(h[1])
		c.focus_mode = Control.FOCUS_NONE
		c.toggled.connect(simular_habilidade.bind(str(h[0])))
		_caixas_hab.append(c)
		v.add_child(c)
	_bancada = CheckBox.new()
	_bancada.text = "simular: na bancada da comunidade"
	_bancada.focus_mode = Control.FOCUS_NONE
	_bancada.toggled.connect(simular_bancada)
	v.add_child(_bancada)
	_aviso = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA, TemaAfterkin.TEXTO_FRACO)
	v.add_child(_aviso)


func _botao(pai: Node, t: String, f: Callable) -> void:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(f)
	pai.add_child(b)


func _sincronizar() -> void:
	var d: PersonagemDados = _dados()
	for k in _caixas_hab.size():
		_caixas_hab[k].set_pressed_no_signal(d != null and d.habilidades.has(str(HABILIDADES_TESTE[k][0])))
	_bancada.set_pressed_no_signal(Time.get_ticks_msec() < Itens.bancada_ate)


func adicionar() -> void:
	var d: PersonagemDados = _dados()
	if d == null:
		return
	var resto: int = d.inventario.adicionar_parcial(str(_itens.get_item_metadata(_itens.selected)), int(_qtd.value))
	_aviso.text = "Sem espaço para %d." % resto if resto > 0 else "Adicionado."


func gerar_kit() -> void:
	var d: PersonagemDados = _dados()
	if d == null:
		return
	d.definir_raca(d.raca, true)
	d.definir_origem(str(_origens.get_item_metadata(_origens.selected)))
	_aviso.text = "Kit inicial + kit da origem."


func simular_habilidade(lig: bool, h: String) -> void:
	var d: PersonagemDados = _dados()
	if d == null:
		return
	if lig and not d.habilidades.has(h):
		d.habilidades.append(h)
	elif not lig:
		d.habilidades.erase(h)


func simular_bancada(lig: bool) -> void:
	Itens.bancada_ate = Time.get_ticks_msec() + 3600000 if lig else 0
