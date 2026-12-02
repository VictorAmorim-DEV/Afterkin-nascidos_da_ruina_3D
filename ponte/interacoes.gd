class_name Interacoes
extends RefCounted
## Ponte entre os corpos, os interativos do mundo (água, fogueira, cama...) e a UI, sem que um importe o outro.
## Um interativo é qualquer Node3D do grupo "interativo" com:
##   prioridade: int · alcance_m: float · opcoes(corpo: Node3D) -> Array de {texto: String, acao: Callable}
##   texto(corpo: Node3D) -> String   (o que aparece perto dele; "" = nada a fazer agora)
## Uma cobertura é um nó do grupo "cobertura" com cobre(p: Vector3) -> bool (telhado: protege do sol, aceita cama).

## A UI registra aqui como abrir um menu de opções (ex.: a cama). Sem UI, vale a primeira opção.
static var abrir_menu: Callable = Callable()
## O mundo registra aqui como montar uma estrutura (fogueira, cama) para um corpo: (corpo, estrutura) -> String.
static var montar: Callable = Callable()
## O mundo registra aqui como largar um item no chão perto de um corpo: (corpo, id, qtd, extra) -> void.
static var largar: Callable = Callable()


## O interativo ao alcance com mais prioridade (e, empatando, o mais perto) que tem algo a fazer. null = nenhum.
static func melhor(corpo: Node3D) -> Node3D:
	if corpo == null or not corpo.is_inside_tree():
		return null
	var achado: Node3D = null
	var melhor_p: int = -999
	var melhor_d: float = INF
	for n in corpo.get_tree().get_nodes_in_group("interativo"):
		var it: Node3D = n as Node3D
		if it == null or not it.is_inside_tree():
			continue
		var dist: float = Plano.dist_nos(it, corpo)
		if dist > float(it.get("alcance_m")) or str(it.call("texto", corpo)) == "":
			continue
		var p: int = int(it.get("prioridade"))
		if p > melhor_p or (p == melhor_p and dist < melhor_d):
			achado = it
			melhor_p = p
			melhor_d = dist
	return achado


static func texto(corpo: Node3D) -> String:
	var it: Node3D = melhor(corpo)
	return str(it.call("texto", corpo)) if it != null else ""


## E: faz a única opção ou abre o menu. Devolve true se havia algo.
static func interagir(corpo: Node3D) -> bool:
	var it: Node3D = melhor(corpo)
	if it == null:
		return false
	var ops: Array = it.call("opcoes", corpo)
	if ops.is_empty():
		return false
	if ops.size() == 1 or not abrir_menu.is_valid():
		((ops[0] as Dictionary)["acao"] as Callable).call()
	else:
		abrir_menu.call(ops)
	return true


## Embaixo de alguma cobertura (casa, tenda, abrigo)?
static func coberto(corpo: Node3D) -> bool:
	if corpo == null or not corpo.is_inside_tree():
		return false
	for n in corpo.get_tree().get_nodes_in_group("cobertura"):
		if n.has_method("cobre") and bool(n.call("cobre", corpo.global_position)):
			return true
	return false


## Algum inimigo acordado a menos de 14 m (2D: _perigo_perto)? Os do grupo "inimigo" com perigoso() == false
## (dormindo) não contam. Ainda não há inimigos no 3D (M3D-03).
static func perigo_perto(corpo: Node3D) -> bool:
	if corpo == null or not corpo.is_inside_tree():
		return false
	var lim: float = RegrasSobrevivencia.num("sono", "perigo_m")
	for e in corpo.get_tree().get_nodes_in_group("inimigo"):
		var n: Node3D = e as Node3D
		if n == null or (n.has_method("perigoso") and not bool(n.call("perigoso"))):
			continue
		if Plano.dist_nos(n, corpo) < lim:
			return true
	return false


## Usa o item do slot 'i' da mochila do personagem deste corpo, com o contexto do mundo. Se o uso pedir horas
## (cirurgia), o relógio do mundo avança por Sono.avancar_tempo.
static func usar_item(corpo: Node3D, i: int) -> Dictionary:
	var d: PersonagemDados = Jogadores.dados_de(corpo)
	if d == null:
		return {"ok": false, "msg": "sem personagem", "horas": 0.0}
	var res: Dictionary = UsoItens.usar(d, i, contexto(corpo))
	if float(res.get("horas", 0.0)) > 0.0:
		Sono.avancar_tempo(Relogio.do_mundo, float(res["horas"]))
	return res


static func avaliar_item(corpo: Node3D, i: int) -> Dictionary:
	var d: PersonagemDados = Jogadores.dados_de(corpo)
	if d == null:
		return {"pode": false, "motivo": "sem personagem", "efeito": "", "id": ""}
	return UsoItens.avaliar(d, i, contexto(corpo))


static func contexto(corpo: Node3D) -> Dictionary:
	var ctx: Dictionary = {"perigo": perigo_perto(corpo)}
	if montar.is_valid():
		ctx["colocar"] = func(estrutura: String) -> String: return str(montar.call(corpo, estrutura))
	if largar.is_valid():
		ctx["largar"] = func(id: String, q: int, e: Dictionary) -> void: largar_item(corpo, id, q, e)
	return ctx


## Põe 'qtd' de 'id' no chão perto do corpo. Sem mundo para largar, devolve false (quem chama não pode ter tirado).
static func largar_item(corpo: Node3D, id: String, qtd: int, extra: Dictionary = {}) -> bool:
	if not largar.is_valid() or qtd <= 0:
		return false
	largar.call(corpo, id, qtd, extra)
	return true


## Larga do slot 'i' da mochila (qtd 0 = tudo). Tira só se houver onde largar: nada some.
static func largar_do_slot(corpo: Node3D, i: int, qtd: int = 0) -> bool:
	var d: PersonagemDados = Jogadores.dados_de(corpo)
	if d == null or not largar.is_valid() or d.inventario.slots[i] == null:
		return false
	var x: Dictionary = d.inventario.retirar(i, qtd)
	largar_item(corpo, str(x["id"]), int(x["quantidade"]), x["extra"] as Dictionary)
	d.avisar("Você largou %d %s." % [int(x["quantidade"]), Itens.nome(str(x["id"])).to_lower()])
	return true


## °C que as fogueiras dão no corpo: a MAIOR influência (várias fogueiras não somam). Nós do grupo "fogueira"
## com influencia_termica(p: Vector3) -> float.
static func influencia_termica(corpo: Node3D) -> float:
	if corpo == null or not corpo.is_inside_tree():
		return 0.0
	var m: float = 0.0
	for n in corpo.get_tree().get_nodes_in_group("fogueira"):
		if n.has_method("influencia_termica"):
			m = maxf(m, float(n.call("influencia_termica", corpo.global_position)))
	return m


## Perto de uma fogueira acesa (nós do grupo "fogueira" com aquece(p))?
static func aquecido(corpo: Node3D) -> bool:
	if corpo == null or not corpo.is_inside_tree():
		return false
	for n in corpo.get_tree().get_nodes_in_group("fogueira"):
		if n.has_method("aquece") and bool(n.call("aquece", corpo.global_position)):
			return true
	return false
