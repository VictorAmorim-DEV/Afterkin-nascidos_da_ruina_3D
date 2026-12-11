class_name ListaControles
extends VBoxContainer
## Lista de teclas remapeáveis por grupo (M3D-02.5C2). Serve à categoria CONTROLES das configurações e à tela
## avulsa de controles (cena de benchmark). Clique numa tecla e aperte a nova (tecla, combinação com Ctrl/Shift/Alt
## ou botão do mouse); ESC cancela. Tecla já usada por outra ação: se quem usa a lista deu 'perguntar', abre a
## pergunta "substituir?" (Sim troca e a outra fica sem tecla, destacada até o próximo clique ou tecla; Não deixa tudo
## como estava). Sem 'perguntar' (tela avulsa do benchmark), troca direto. Ações que ainda não têm efeito aparecem com "em breve" (a tecla fica reservada); o ESC do
## menu é fixo (sem ele não há como abrir o menu de volta). Os atalhos DEV só aparecem no build de desenvolvimento.

signal avisou(texto: String, alerta: bool)

const GRUPOS: Array = [
	["Movimento", ["move_up", "move_down", "move_left", "move_right", "run", "crouch", "prone", "jump"]],
	["Câmera", ["camera_girar_esq", "camera_girar_dir", "camera_zoom_mais", "camera_zoom_menos"]],
	["Ações", ["interact", "attack", "morder", "transform", "flashlight"]],
	["Interface", ["inventory", "fabricacao", "minimapa", "menu"]],
	["Diário", ["diario", "diario_personagem", "diario_habilidades", "diario_comunidades", "diario_conhecimento"]],
	["Atalhos de itens", ["atalho_1", "atalho_2", "atalho_3", "atalho_4", "atalho_5", "atalho_6", "atalho_7", "atalho_8"]],
	["Habilidades", ["habilidade_1", "habilidade_2", "habilidade_3", "habilidade_4"]],
	["Partida", ["salvar_rapido", "carregar_rapido"]],
]
const GRUPO_DEV: Array = ["Desenvolvimento (DEV)", ["painel_dev", "graficos", "monitor_desempenho", "diagnostico"]]
## Ação sem efeito ainda -> quando chega (o rótulo "em breve" mostra isto na dica).
const FUTURAS: Dictionary = {
	"attack": "Chega com o combate.", "morder": "Provisório: a ação ainda não tem efeito (infectados).",
	"transform": "Chega com a forma de rato.", "flashlight": "Chega com a lanterna.",
	"minimapa": "O mapa completo chega no M3D-05.",
	"habilidade_1": "Chega com as habilidades.", "habilidade_2": "Chega com as habilidades.",
	"habilidade_3": "Chega com as habilidades.", "habilidade_4": "Chega com as habilidades.",
	"salvar_rapido": "Chega com o salvamento (M3D-02.5E).", "carregar_rapido": "Chega com o salvamento (M3D-02.5E).",
}
const FIXAS: Array[String] = ["menu"]

var botoes: Dictionary = {}          ## ação -> Button
var esperando: String = ""           ## ação que espera a tecla nova
var com_dev: bool = false
var destacada: String = ""          ## ação que perdeu a tecla na última substituição (destaque até a próxima ação)
## func(titulo, texto, ao_confirmar: Callable): abre a confirmação de quem usa a lista (Sim/Não).
var perguntar: Callable = Callable()


func _init(dev: bool = false) -> void:
	com_dev = dev
	name = "ListaControles"
	add_theme_constant_override("separation", 4)


func _ready() -> void:
	Controles.iniciar()
	var grupos: Array = GRUPOS.duplicate()
	if com_dev:
		grupos.append(GRUPO_DEV)
	for g in grupos:
		var tit: Label = TemaAfterkin.titulo(str(g[0]), TemaAfterkin.FONTE_PEQUENA, Color(TemaAfterkin.OURO, 0.85))
		tit.name = "Grupo_" + str(g[0])
		if get_child_count() > 0:
			var vao := Control.new()
			vao.custom_minimum_size = Vector2(0, 8)
			add_child(vao)
		add_child(tit)
		for acao in g[1]:
			_linha(str(acao))
	atualizar()


func _linha(acao: String) -> void:
	var h := HBoxContainer.new()
	h.name = "Linha_" + acao
	h.add_theme_constant_override("separation", 10)
	add_child(h)
	var r: Label = TemaAfterkin.rotulo(Controles.rotulo(acao), TemaAfterkin.FONTE, TemaAfterkin.TEXTO)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.clip_text = true
	h.add_child(r)
	if FUTURAS.has(acao) or FIXAS.has(acao):
		var t: Label = TemaAfterkin.rotulo("fixa" if FIXAS.has(acao) else "em breve", TemaAfterkin.FONTE_PEQUENA - 1, TemaAfterkin.TEXTO_FRACO)
		t.name = "Marca"
		t.mouse_filter = Control.MOUSE_FILTER_PASS
		t.tooltip_text = "Abre e fecha o menu; não pode ser trocada." if FIXAS.has(acao) else str(FUTURAS[acao])
		h.add_child(t)
	var b := Button.new()
	b.name = "Tecla"
	b.custom_minimum_size = Vector2(170, 34)
	b.focus_mode = Control.FOCUS_ALL
	b.disabled = FIXAS.has(acao)
	b.pressed.connect(pedir_tecla.bind(acao))
	h.add_child(b)
	botoes[acao] = b


func pedir_tecla(acao: String) -> void:
	if FIXAS.has(acao):
		return
	_tirar_destaque()
	if esperando != "":
		atualizar()
	esperando = acao
	(botoes[acao] as Button).text = "aperte a tecla…"
	avisou.emit("Aperte a nova tecla para \"%s\" (ESC cancela)." % Controles.rotulo(acao), false)


func cancelar() -> void:
	if esperando != "":
		esperando = ""
		atualizar()
		avisou.emit("Troca cancelada.", false)


func _input(evento: InputEvent) -> void:
	if destacada != "" and esperando == "" and ((evento is InputEventMouseButton and (evento as InputEventMouseButton).pressed)
			or (evento is InputEventKey and (evento as InputEventKey).pressed)):
		_tirar_destaque()                          # qualquer clique ou tecla depois da troca apaga o destaque
	if esperando == "" or not is_visible_in_tree():
		return
	var tecla: bool = evento is InputEventKey and (evento as InputEventKey).pressed and not (evento as InputEventKey).echo
	if evento is InputEventKey and Controles._eh_modificador((evento as InputEventKey).physical_keycode):
		# modificador: espera a outra tecla da combinação; se soltar sozinho, ele mesmo é a tecla (o Ctrl do agachar)
		tecla = not (evento as InputEventKey).pressed
		if not tecla:
			get_viewport().set_input_as_handled()
			return
	var mouse: bool = evento is InputEventMouseButton and (evento as InputEventMouseButton).pressed
	if not (tecla or mouse):
		if evento is InputEventKey:
			get_viewport().set_input_as_handled()      # soltar teclas durante a espera também não vaza para o jogo
		return
	get_viewport().set_input_as_handled()
	if tecla and (evento as InputEventKey).physical_keycode == KEY_ESCAPE:
		cancelar()
		return
	var ev_limpo: InputEvent = Controles._limpar(evento)
	if Controles._igual(ev_limpo, Controles.evento("menu")):
		esperando = ""
		atualizar()
		avisou.emit("Essa tecla é do menu e não pode ser usada.", true)
		return
	var acao: String = esperando
	esperando = ""
	var outra: String = _dona(acao, ev_limpo)
	if outra == "" or not perguntar.is_valid():
		trocar(acao, evento)
		return
	atualizar()
	var tecla_nome: String = Controles.nome_evento(ev_limpo)
	avisou.emit("%s já está em uso em \"%s\"." % [tecla_nome, Controles.rotulo(outra)], true)
	perguntar.call("Tecla em uso", "A tecla \"%s\" já está em uso para \"%s\". Deseja substituir o atalho? \"%s\" ficará sem tecla." %
		[tecla_nome, Controles.rotulo(outra), Controles.rotulo(outra)], trocar.bind(acao, ev_limpo))


## Ação (outra que não 'acao') que já usa a tecla; "" = livre.
func _dona(acao: String, ev: InputEvent) -> String:
	for a in Controles.ACOES:
		var o: String = a[0]
		if o != acao and Controles._igual(Controles.evento(o), ev):
			return o
	return ""


## Troca de fato; a ação que perdeu a tecla fica destacada até o próximo clique ou tecla.
func trocar(acao: String, evento: InputEvent) -> void:
	var outra: String = _dona(acao, Controles._limpar(evento))
	var tirada: String = Controles.trocar(acao, evento)
	destacada = outra if tirada != "" else ""
	atualizar()
	if tirada == "":
		avisou.emit("\"%s\" agora usa %s." % [Controles.rotulo(acao), Controles.nome(acao)], false)
	else:
		avisou.emit("\"%s\" agora usa %s; \"%s\" ficou sem tecla: escolha outra para ela." % [Controles.rotulo(acao), Controles.nome(acao), tirada], true)


func _tirar_destaque() -> void:
	if destacada != "":
		destacada = ""
		atualizar()


func restaurar() -> void:
	esperando = ""
	destacada = ""
	Controles.restaurar()
	atualizar()


## Texto das teclas. A ação que acabou de perder a tecla fica destacada (texto vermelho e borda); sem tecla, "—".
func atualizar() -> void:
	for acao in botoes:
		var b: Button = botoes[acao]
		b.text = Controles.nome(acao)
		if acao == destacada:
			b.add_theme_color_override("font_color", TemaAfterkin.ALERTA.lightened(0.25))
			var s := StyleBoxFlat.new()
			s.bg_color = Color(TemaAfterkin.ALERTA, 0.14)
			s.border_color = TemaAfterkin.ALERTA
			s.set_border_width_all(1)
			b.add_theme_stylebox_override("normal", s)
		else:
			b.remove_theme_color_override("font_color")
			b.remove_theme_stylebox_override("normal")
