class_name BarraRapidaHud
extends Control
## Barra vertical de acesso rápido (revisão da HUD, 08/12/2026), no canto inferior esquerdo. De cima para baixo:
## Configurações (ESC), Inventário (I), Fabricação (B), Mapa (M) e Diário (J). A tecla mostrada é a configurada agora.
## O clique só chama o que já existe: configurações (menu de pausa), inventário e fabricação. Mapa (M3D-05) e diário
## (M3D-02.5C3) ficam indisponíveis, sem tela fictícia. "−" recolhe num botão pequeno; "×" esconde tudo (as teclas
## continuam valendo) e a barra volta pelas configurações. Ao entrar na partida ela começa expandida, salvo se o
## jogador desligou isso (PreferenciasJogo); minimizar ou fechar não mexe na preferência.

signal acionado(id: String)

enum Estado { EXPANDIDA, MINIMIZADA, FECHADA }

const LADO: float = 46.0
const LADO_CONTROLE: float = 20.0
const LADO_MINI: float = 30.0
const VAO: float = 8.0
## [id, ícone, ação de teclado, nome, motivo se indisponível]
const ITENS: Array = [
	["configuracoes", "engrenagem", "menu", "Configurações", ""],
	["inventario", "mochila", "inventory", "Inventário", ""],
	["fabricacao", "ferramentas", "fabricacao", "Fabricação", ""],
	["mapa", "mapa", "minimapa", "Mapa", "O mapa completo chega no M3D-05."],
	["diario", "diario", "diario", "Diário do sobrevivente", "O diário chega na M3D-02.5C3."]]

var estado: int = Estado.EXPANDIDA
var base_inferior: float = 0.0                ## offset da borda de baixo (a HUD põe a margem inferior)
var botoes: Dictionary = {}                   ## id -> BotaoRapido
var btn_minimizar: BotaoRapido
var btn_fechar: BotaoRapido
var btn_expandir: BotaoRapido
var _coluna: VBoxContainer


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coluna = VBoxContainer.new()
	_coluna.name = "Coluna"
	_coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coluna.add_theme_constant_override("separation", int(VAO))
	add_child(_coluna)
	var topo := HBoxContainer.new()
	topo.name = "Controles"
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	topo.alignment = BoxContainer.ALIGNMENT_CENTER
	topo.add_theme_constant_override("separation", 6)
	btn_minimizar = BotaoRapido.novo("minimizar", "menos", LADO_CONTROLE, "Recolher a barra")
	btn_fechar = BotaoRapido.novo("fechar", "fechar", LADO_CONTROLE, "Esconder a barra (volta pelas configurações)")
	btn_minimizar.pressed.connect(minimizar)
	btn_fechar.pressed.connect(fechar)
	topo.add_child(btn_minimizar)
	topo.add_child(btn_fechar)
	_coluna.add_child(topo)
	for it in ITENS:
		var b: BotaoRapido = BotaoRapido.novo(str(it[0]), str(it[1]), LADO, str(it[3]))
		b.acao = str(it[2])
		b.motivo = str(it[4])
		b.disponivel = b.motivo == ""
		b.pressed.connect(_clicou.bind(str(it[0])))
		_coluna.add_child(b)
		botoes[str(it[0])] = b
	btn_expandir = BotaoRapido.novo("expandir", "expandir", LADO_MINI, "Mostrar a barra de acesso rápido")
	btn_expandir.pressed.connect(expandir)
	add_child(btn_expandir)
	atualizar_teclas()
	_aplicar()


func _clicou(id: String) -> void:
	var b: BotaoRapido = botoes[id]
	if b.disponivel:
		acionado.emit(id)


func expandir() -> void:
	estado = Estado.EXPANDIDA
	_aplicar()


func minimizar() -> void:
	estado = Estado.MINIMIZADA
	_aplicar()


func fechar() -> void:
	estado = Estado.FECHADA
	_aplicar()


## Tamanho conforme o estado: minimizada não deixa painel vazio (só o botão pequeno); fechada não ocupa nada.
func _aplicar() -> void:
	_coluna.visible = estado == Estado.EXPANDIDA
	btn_expandir.visible = estado == Estado.MINIMIZADA
	visible = estado != Estado.FECHADA
	var t: Vector2 = tamanho_expandida() if estado == Estado.EXPANDIDA else Vector2(LADO_MINI, LADO_MINI)
	custom_minimum_size = t
	_coluna.position = Vector2.ZERO
	_coluna.size = t
	btn_expandir.position = Vector2.ZERO
	offset_bottom = base_inferior                 # ancorada embaixo à esquerda: cresce para cima a partir da base
	offset_top = base_inferior - t.y
	offset_right = offset_left + t.x


## Medida fixa (não depende de o tema já estar carregado): controles − × em cima e os cinco botões.
static func tamanho_expandida() -> Vector2:
	return Vector2(LADO, LADO_CONTROLE + VAO + ITENS.size() * LADO + (ITENS.size() - 1) * VAO)


func atualizar_teclas() -> void:
	for id in botoes:
		var b: BotaoRapido = botoes[id]
		b.tecla = Controles.nome(b.acao)


## Destaque dourado no que está aberto agora (inventário, fabricação, configurações).
func marcar(id_aberto: String) -> void:
	for id in botoes:
		(botoes[id] as BotaoRapido).selecionado = id == id_aberto
