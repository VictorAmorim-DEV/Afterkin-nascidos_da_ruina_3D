class_name Conteiner3D
extends Interativo
## Contêiner do mundo (baú, armário, caixa) com inventário próprio (M3D-02.5B). E abre a mochila ao lado dele
## (Interacoes.abrir_conteiner). É do mundo: qualquer jogador abre (regra do co-op). Visual PROVISÓRIO.
## O conteúdo vai no para_dict() para o save (02.5E) e para o AWE (configurar o que nasce dentro).

@export var nome: String = "Baú"
@export var slots: int = 10
## Itens com que nasce, posto no mapa: [[id, qtd], ...].
@export var itens_iniciais: Array = []

var inventario: Inventario


func _ready() -> void:
	super()
	alcance_m = maxf(alcance_m, 1.8)
	prioridade = PRIORIDADE_PRINCIPAL
	meia_base = Vector2(0.45, 0.275)
	inventario = Inventario.new(slots)
	for x in itens_iniciais:
		if x is Array and (x as Array).size() >= 2 and Itens.existe(str(x[0])):
			inventario.adicionar_parcial(str(x[0]), int(x[1]))
	add_to_group("conteiner")
	malha(_caixa(), Color(0.36, 0.27, 0.18), Vector3(0, 0.3, 0))


func _caixa() -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(0.9, 0.6, 0.55)
	return b


func texto(corpo: Node3D) -> String:
	var d: PersonagemDados = _dados(corpo)
	return "" if d == null or d.morto else "E — abrir %s" % nome.to_lower()


func opcoes(corpo: Node3D) -> Array:
	return [opcao("Abrir %s" % nome.to_lower(), func() -> void: abrir(corpo))]


func abrir(corpo: Node3D) -> void:
	if Interacoes.abrir_conteiner.is_valid():
		Interacoes.abrir_conteiner.call(corpo, self)


func para_dict() -> Dictionary:
	return super().merged({"nome": nome, "slots": slots, "inventario": inventario.para_dict()})
