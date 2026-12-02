class_name TelaInventarioTeste
extends CanvasLayer
## Tela PROVISÓRIA do M3D-02.3/02.4 (ação "inventory", I): mochila do personagem local e um baú de teste, para o
## playtest de adicionar, remover, dividir, mover, transferir, equipar, vestir e usar (com o efeito antes de usar).
## Não é a UI definitiva da mochila.
## Lê e chama só o core (Inventario, Itens, PersonagemDados) pela ponte (Jogadores.dados_de).

const SLOTS_BAU: int = 10
const NOMES_HAB: Dictionary = {"preparar_remedios": "Preparar remédios"}

var bau: Inventario = Inventario.new(SLOTS_BAU)
var _sel_inv: Inventario = null            ## inventário do slot selecionado
var _sel: int = -1
var _movendo: bool = false
var _grade_mochila: GridContainer
var _grade_bau: GridContainer
var _info: Label
var _aviso: Label
var _itens: OptionButton
var _qtd: SpinBox
var _origens: OptionButton
var _encaixes: HBoxContainer
var _receitas: OptionButton
var _hab: CheckBox
var _bancada: CheckBox
var _btn_fabricar: Button
var _receita_info: RichTextLabel
var _ligado: Inventario = null


func _ready() -> void:
	layer = 92
	Controles.iniciar()
	_montar()
	bau.mudou.connect(_atualizar)
	visible = false


func _dados() -> PersonagemDados:
	var j: Node3D = Jogadores.local()
	return Jogadores.dados_de(j) if j != null else null


func _inv() -> Inventario:
	var d: PersonagemDados = _dados()
	return d.inventario if d != null else null


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("inventory"):
		visible = not visible
		_sel = -1
		_movendo = false
		_atualizar()
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	var inv: Inventario = _inv()
	if inv != _ligado and inv != null:
		_ligado = inv
		inv.mudou.connect(_atualizar)
		inv.sobrou.connect(func(id: String, q: int, _e: Dictionary) -> void:
			_aviso.text = "Não coube: %d %s (ficou no chão)." % [q, Itens.nome(id)])
	if visible:
		_info.text = _texto_info()
		_atualizar_receita()   # inventário, origem, habilidade e bancada mudam a qualquer momento


# --- montagem ---

func _montar() -> void:
	var fundo := PanelContainer.new()
	fundo.position = Vector2(8, 120)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0, 0, 0, 0.75)
	estilo.set_content_margin_all(8)
	fundo.add_theme_stylebox_override("panel", estilo)
	add_child(fundo)
	var caixa := VBoxContainer.new()
	fundo.add_child(caixa)
	var t := Label.new()
	t.text = "Inventário (provisório) — I fecha"
	caixa.add_child(t)
	var colunas := HBoxContainer.new()
	colunas.add_theme_constant_override("separation", 16)
	caixa.add_child(colunas)
	_grade_mochila = _grade(colunas, "Mochila (20)", 4)
	_grade_bau = _grade(colunas, "Baú de teste (%d)" % SLOTS_BAU, 2)
	_encaixes = HBoxContainer.new()
	caixa.add_child(_encaixes)
	var l1 := HBoxContainer.new()
	caixa.add_child(l1)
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
	_botao(l1, "Adicionar", _adicionar)
	var l2 := HBoxContainer.new()
	caixa.add_child(l2)
	_botao(l2, "Remover 1", _remover1)
	_botao(l2, "Dividir ao meio", _dividir)
	_botao(l2, "Mover para…", _comecar_mover)
	_botao(l2, "Transferir 1", _transferir.bind(1))
	_botao(l2, "Transferir tudo", _transferir.bind(0))
	var l3 := HBoxContainer.new()
	caixa.add_child(l3)
	_botao(l3, "Equipar / desequipar", _equipar)
	_botao(l3, "Vestir", _vestir)
	_botao(l3, "Usar", _usar)
	_botao(l3, "Largar 1", _largar.bind(1))
	_botao(l3, "Largar tudo", _largar.bind(0))
	_origens = OptionButton.new()
	_origens.focus_mode = Control.FOCUS_NONE
	_origens.add_item("sem origem")
	_origens.set_item_metadata(0, "")
	for o in Origens.IDS:
		_origens.add_item(Origens.nome(o))
		_origens.set_item_metadata(_origens.item_count - 1, o)
	l3.add_child(_origens)
	_botao(l3, "Novo personagem (kit)", _novo)
	var l4 := HBoxContainer.new()
	caixa.add_child(l4)
	_receitas = OptionButton.new()
	_receitas.focus_mode = Control.FOCUS_NONE
	_receitas.add_item(Itens.nome("totem"))
	_receitas.set_item_metadata(0, "totem")
	for r in Itens.receitas()["receitas"]:
		if str(r["id"]) != "totem":
			_receitas.add_item(Itens.nome(str(r["id"])))
			_receitas.set_item_metadata(_receitas.item_count - 1, str(r["id"]))
	l4.add_child(_receitas)
	_btn_fabricar = _botao(l4, "Fabricar", _fabricar)
	_hab = CheckBox.new()
	_hab.text = "tem \"Preparar remédios\" (teste)"
	_hab.focus_mode = Control.FOCUS_NONE
	l4.add_child(_hab)
	_bancada = CheckBox.new()
	_bancada.text = "na bancada (teste)"
	_bancada.focus_mode = Control.FOCUS_NONE
	_bancada.toggled.connect(func(lig: bool) -> void:
		Itens.bancada_ate = Time.get_ticks_msec() + 3600000 if lig else 0)
	l4.add_child(_bancada)
	_receita_info = RichTextLabel.new()
	_receita_info.bbcode_enabled = true
	_receita_info.fit_content = true
	_receita_info.custom_minimum_size = Vector2(620, 0)
	_receita_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_child(_receita_info)
	_info = Label.new()
	caixa.add_child(_info)
	_aviso = Label.new()
	_aviso.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	caixa.add_child(_aviso)


func _grade(pai: Node, titulo: String, colunas: int) -> GridContainer:
	var v := VBoxContainer.new()
	pai.add_child(v)
	var l := Label.new()
	l.text = titulo
	v.add_child(l)
	var g := GridContainer.new()
	g.columns = colunas
	v.add_child(g)
	return g


func _botao(pai: Node, texto: String, f: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(f)
	pai.add_child(b)
	return b


# --- atualização ---

func _atualizar() -> void:
	if not visible:
		return
	_preencher(_grade_mochila, _inv())
	_preencher(_grade_bau, bau)
	for c in _encaixes.get_children():
		c.queue_free()
	var inv: Inventario = _inv()
	if inv == null:
		return
	for e in Inventario.ENCAIXES:
		var peca: Dictionary = inv.acessorios[e]
		var b := _botao(_encaixes, "%s: %s" % [Inventario.NOMES_ENCAIXE[e], "—" if peca.is_empty() else Itens.nome(str(peca["id"]))], inv.tirar.bind(e))
		b.tooltip_text = "Clique para tirar"


func _preencher(g: GridContainer, inv: Inventario) -> void:
	for c in g.get_children():
		c.queue_free()
	if inv == null:
		return
	for i in inv.tamanho:
		var x: Variant = inv.slots[i]
		var txt: String = "·"
		if x != null:
			txt = "%s ×%d" % [Itens.nome(str(x["id"])), int(x["quantidade"])]
			if inv.equipado == i:
				txt += " [mão]"
		if inv == _sel_inv and i == _sel:
			txt = "> " + txt
		var b := _botao(g, txt, _clicar.bind(inv, i))
		b.custom_minimum_size = Vector2(150, 0)


func _texto_info() -> String:
	var d: PersonagemDados = _dados()
	if d == null:
		return "sem personagem"
	var inv: Inventario = d.inventario
	var s: String = "Peso %.2f / %.0f kg · sobrecarga %d%% · %d slots vazios · mão: %s\n" % [inv.peso_total(),
		Inventario.CAPACIDADE_KG, roundi(inv.sobrecarga() * 100.0), inv.vazios(), Itens.nome(inv.id_equipado()) if inv.id_equipado() != "" else "livre"]
	s += "Velocidade ×%.2f · gasto de fôlego no modo rápido ×%.2f · baú %.2f kg" % [d.fator_velocidade(), 1.0 + d.carga, bau.peso_total()]
	if _sel_inv != null and _sel >= 0 and _sel_inv.slots[_sel] != null:
		var x: Dictionary = _sel_inv.slots[_sel]
		s += "\nSelecionado: %s · %s" % [Itens.nome(str(x["id"])), str(Itens.extras(x)) if not Itens.extras(x).is_empty() else "sem estado individual"]
		if _sel_inv == inv and Itens.tem_uso(str(x["id"])):
			var av: Dictionary = Interacoes.avaliar_item(Jogadores.local(), _sel)
			s += "\nUsar: %s%s" % [str(av["efeito"]), "" if bool(av["pode"]) else "  [não dá: %s]" % str(av["motivo"])]
	return s


# --- ações ---

func _clicar(inv: Inventario, i: int) -> void:
	if _movendo and _sel_inv != null and _sel >= 0:
		_movendo = false
		if inv == _sel_inv:
			inv.mover(_sel, i)
		else:
			_sel_inv.transferir(_sel, inv)
		_sel = -1
		_aviso.text = ""
	else:
		_sel_inv = inv
		_sel = i
	_atualizar()


func _comecar_mover() -> void:
	_movendo = _sel >= 0
	_aviso.text = "Clique no slot de destino (na mochila ou no baú)." if _movendo else "Selecione um slot primeiro."


func _adicionar() -> void:
	var inv: Inventario = _inv()
	if inv == null:
		return
	var id: String = str(_itens.get_item_metadata(_itens.selected))
	var resto: int = inv.adicionar_parcial(id, int(_qtd.value))
	_aviso.text = "Sem espaço para %d." % resto if resto > 0 else ""


func _remover1() -> void:
	if _sel_inv != null and _sel >= 0:
		_sel_inv.retirar(_sel, 1)


func _dividir() -> void:
	if _sel_inv != null and _sel >= 0 and _sel_inv.slots[_sel] != null:
		var q: int = int(_sel_inv.slots[_sel]["quantidade"])
		if _sel_inv.dividir(_sel, q / 2) < 0:
			_aviso.text = "Não dá para dividir (pilha de 1 ou sem slot vazio)."


func _transferir(qtd: int) -> void:
	if _sel_inv == null or _sel < 0:
		return
	var destino: Inventario = bau if _sel_inv != bau else _inv()
	if _sel_inv.transferir(_sel, destino, qtd) == 0:
		_aviso.text = "Não coube no destino."


func _equipar() -> void:
	if _sel_inv != null and _sel >= 0 and not _sel_inv.alternar_equipado(_sel):
		_aviso.text = "Só ferramentas se equipam na mão."


func _vestir() -> void:
	var d: PersonagemDados = _dados()
	if d != null and _sel_inv == d.inventario and _sel >= 0 and not d.inventario.vestir(_sel, d.raca, d.forma):
		_aviso.text = "Esse item não se veste."


func _usar() -> void:
	if _sel_inv != _inv() or _sel < 0:
		_aviso.text = "Selecione um item da mochila."
		return
	var r: Dictionary = Interacoes.usar_item(Jogadores.local(), _sel)
	_aviso.text = str(r["msg"])
	if _inv().slots[_sel] == null:
		_sel = -1
	_atualizar()


func _largar(qtd: int) -> void:
	if _sel_inv != _inv() or _sel < 0 or _inv().slots[_sel] == null:
		_aviso.text = "Selecione um item da mochila."
		return
	if not Interacoes.largar_do_slot(Jogadores.local(), _sel, qtd):
		_aviso.text = "Não há onde largar aqui."
	if _inv().slots[_sel] == null:
		_sel = -1
	_atualizar()


func _habilidades() -> Array:
	return ["preparar_remedios"] if _hab.button_pressed else []


## Painel da receita: tudo vem de Inventario.analisar_receita(), a mesma conferência de fabricar().
func _atualizar_receita() -> void:
	var d: PersonagemDados = _dados()
	if d == null:
		_btn_fabricar.disabled = true
		return
	for k in _receitas.item_count:
		var rid: String = str(_receitas.get_item_metadata(k))
		var ok: bool = bool(d.inventario.analisar_receita(rid, d.origem, _habilidades())["pode"])
		_receitas.set_item_text(k, Itens.nome(rid) + ("" if ok else "  (indisponível)"))
	var id: String = str(_receitas.get_item_metadata(_receitas.selected))
	var a: Dictionary = d.inventario.analisar_receita(id, d.origem, _habilidades())
	var t: String = "[b]Produz:[/b] %d × %s" % [int(a["produz"]), Itens.nome(id)]
	if not (a["devolve"] as Array).is_empty():
		t += "  ·  [b]devolve:[/b] %s" % Itens.texto_lista(a["devolve"])
	t += "\n[b]Materiais[/b] (tem / precisa):"
	var base: Dictionary = {}
	for c in a["custo_base"]:
		base[str(c[0])] = int(c[1])
	for m in a["materiais"]:
		var cor: String = "#7fe07f" if int(m["falta"]) == 0 else "#ff6b6b"
		var linha: String = "\n  [color=%s]%s: %d / %d" % [cor, Itens.nome(str(m["id"])), int(m["tem"]), int(m["exigido"])]
		if int(m["falta"]) > 0:
			linha += " — faltam %d" % int(m["falta"])
		linha += "[/color]"
		var b: int = int(base.get(str(m["id"]), int(m["exigido"])))
		if b != int(m["exigido"]):
			linha += "  [color=#9ecbff](com desconto; sem desconto: %d)[/color]" % b
		t += linha
	var req: Array = []
	if str(a["hab"]) != "":
		var tem_hab: bool = _habilidades().has(str(a["hab"]))
		req.append("[color=%s]habilidade %s[/color]" % ["#7fe07f" if tem_hab else "#ff6b6b", NOMES_HAB.get(str(a["hab"]), str(a["hab"]))])
	if id == "totem":
		req.append("um totem por jogador")
	req.append("1 slot livre para o resultado")
	t += "\n[b]Requisitos:[/b] " + ", ".join(req)
	t += "\n[b]Estado:[/b] " + ("[color=#7fe07f]pode fabricar[/color]" if bool(a["pode"]) else "[color=#ff6b6b]%s[/color]" % str(a["motivo"]))
	if t != _receita_info.text:
		_receita_info.text = t
	_btn_fabricar.disabled = not bool(a["pode"])


func _fabricar() -> void:
	var d: PersonagemDados = _dados()
	if d == null:
		return
	var id: String = str(_receitas.get_item_metadata(_receitas.selected))
	var custo: Array = d.inventario.analisar_receita(id, d.origem, _habilidades())["custo"]
	var r: String = d.inventario.fabricar(id, d.origem, _habilidades())
	_aviso.text = r if r != "" else "%s fabricado. Custo: %s." % [Itens.nome(id), Itens.texto_lista(custo)]


func _novo() -> void:
	var d: PersonagemDados = _dados()
	if d == null:
		return
	d.definir_raca(d.raca, true)
	d.definir_origem(str(_origens.get_item_metadata(_origens.selected)))
	_sel = -1
	_aviso.text = "Kit inicial + kit da origem."
