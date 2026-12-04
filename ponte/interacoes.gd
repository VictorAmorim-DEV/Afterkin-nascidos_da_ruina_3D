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
## A UI registra aqui como abrir um contêiner (baú, armário) junto da mochila: (corpo, conteiner: Node3D) -> void.
static var abrir_conteiner: Callable = Callable()
## Algum menu ou tela que usa as teclas numéricas está aberto: as teclas 1–8 não acionam atalhos.
static var menu_aberto: bool = false


## Seleção do alvo de E (correção da 02.5B, 03/12/2026): UM alvo por vez, o mesmo para a dica da HUD e para o E.
## Antes a prioridade vinha antes da distância (a fogueira, 6, vencia o baú, 1, encostado nele, porque o alcance dela é
## o raio de calor de 2,5 m). Agora, entre os que estão ao alcance, têm algo a fazer e não estão atrás de obstáculo:
##   1) o mais PERTO da borda do objeto (Interativo.ponto_interacao), não do centro;
##   2) empatados (diferença <= EMPATE_M): o mais alinhado com a frente do personagem;
##   3) ainda empatados: a prioridade contextual (Interativo.PRIORIDADE_*); nunca faz um longe vencer um perto;
## e o alvo atual leva uma pequena vantagem (HISTERESE_M) para não piscar entre dois vizinhos.
## Portas, NPCs, veículos, cadáveres, bancadas e estruturas entram só sendo Interativo (grupo "interativo").
const EMPATE_M: float = 0.25
const EMPATE_ALINHAMENTO: float = 0.25
const HISTERESE_M: float = 0.1
static var _atual: Dictionary = {}           ## id do corpo -> id do alvo escolhido da última vez


static func melhor(corpo: Node3D) -> Node3D:
	if corpo == null or not corpo.is_inside_tree():
		return null
	var cid: int = corpo.get_instance_id()
	var atual: int = int(_atual.get(cid, 0))
	var pc: Vector2 = Plano.de(corpo)
	var frente: Vector2 = frente_de(corpo)
	var cands: Array = []
	for n in corpo.get_tree().get_nodes_in_group("interativo"):
		var it: Node3D = n as Node3D
		if it == null or not it.is_inside_tree() or it.is_queued_for_deletion():
			continue
		if Plano.dist_nos(it, corpo) > float(it.get("alcance_m")) or str(it.call("texto", corpo)) == "":
			continue
		var p: Vector2 = it.call("ponto_interacao", corpo) if it.has_method("ponto_interacao") else Plano.de(it)
		if not acessivel(corpo, it, p):
			continue
		var v: Vector2 = p - pc
		var c: Dictionary = {"no": it, "d": v.length(), "alin": frente.dot(v.normalized()) if v.length() > 0.05 else 1.0,
			"p": int(it.get("prioridade"))}
		if it.get_instance_id() == atual:
			c["d"] = float(c["d"]) - HISTERESE_M
			c["alin"] = float(c["alin"]) + 0.1
		cands.append(c)
	cands.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["d"]) < float(y["d"]))
	var achado: Dictionary = {}
	for c in cands:
		if achado.is_empty() or _vence(c, achado):
			achado = c
	if achado.is_empty():
		_atual.erase(cid)
		return null
	_atual[cid] = (achado["no"] as Node3D).get_instance_id()
	return achado["no"]


static func _vence(a: Dictionary, b: Dictionary) -> bool:
	if absf(float(a["d"]) - float(b["d"])) > EMPATE_M:
		return float(a["d"]) < float(b["d"])
	if absf(float(a["alin"]) - float(b["alin"])) > EMPATE_ALINHAMENTO:
		return float(a["alin"]) > float(b["alin"])
	if int(a["p"]) != int(b["p"]):
		return int(a["p"]) > int(b["p"])
	return float(a["d"]) < float(b["d"])


## Para onde o personagem está voltado, no plano (Vector2.ZERO se o corpo não diz). Não segue o mouse.
static func frente_de(corpo: Node3D) -> Vector2:
	var f: Variant = corpo.get("face")
	return Vector2.ZERO if f == null else Vector2(-sin(float(f)), -cos(float(f)))   # inverso de Jogador.angulo_da_direcao


## Nada sólido entre o peito do personagem e o ponto de interação (paredes, outro objeto). O próprio alvo não conta.
static func acessivel(corpo: Node3D, it: Node3D, p: Vector2) -> bool:
	var w: World3D = corpo.get_world_3d()
	if w == null:
		return true
	var de3: Vector3 = corpo.global_position + Vector3.UP * 0.9
	var ate3: Vector3 = Vector3(p.x, it.global_position.y + 0.35, p.y)
	if de3.distance_to(ate3) < 0.3:
		return true
	var q := PhysicsRayQueryParameters3D.create(de3, ate3)
	if corpo is CollisionObject3D:
		q.exclude = [(corpo as CollisionObject3D).get_rid()]
	var r: Dictionary = w.direct_space_state.intersect_ray(q)
	if r.is_empty():
		return true
	var col: Object = r.get("collider")
	return col == it or (col is Node and it.is_ancestor_of(col as Node))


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
## Tecla de atalho 'n' (0–7, M3D-02.5B): faz com o item vinculado o que ele faz pela mochila. Ferramenta: equipa ou
## desequipa; vestível: veste; de usar: usa (com as mesmas regras e o mesmo contexto do mundo). Devolve o aviso.
static func usar_atalho(corpo: Node3D, n: int) -> String:
	var d: PersonagemDados = Jogadores.dados_de(corpo)
	if d == null or d.morto:
		return ""
	d.atalhos.limpar_invalidos(d.inventario)
	var e: Dictionary = d.atalhos.estado(n, d.inventario)
	if e.is_empty():
		return ""
	var nome: String = Itens.nome(str(e["id"]))
	if not bool(e["disponivel"]):
		d.avisar("Sem %s na mochila." % nome.to_lower())
		return "indisponivel"
	var i: int = int(e["slot"])
	var id: String = str(e["id"])
	if Itens.eh_ferramenta(id):
		d.inventario.alternar_equipado(i)
		return "equipou" if d.inventario.equipado == i else "desequipou"
	if Itens.encaixe(id) != "":
		if d.inventario.vestir(i, d.raca, d.forma):
			d.avisar("Você vestiu %s." % nome.to_lower())
			return "vestiu"
		d.avisar("%s não serve agora." % nome)
		return "nao_veste"
	var r: Dictionary = usar_item(corpo, i)
	d.avisar(str(r["msg"]))
	return "usou" if bool(r["ok"]) else "recusou"


## Itens no chão a até 'raio' m do corpo, do mais perto ao mais longe (painel "Chão" do inventário).
static func itens_perto(corpo: Node3D, raio: float) -> Array:
	var lista: Array = []
	if corpo == null or not corpo.is_inside_tree():
		return lista
	for n in corpo.get_tree().get_nodes_in_group("item_no_chao"):
		var d2: float = (n as Node3D).global_position.distance_to(corpo.global_position)
		if d2 <= raio and is_instance_valid(n) and int(n.call("quantidade")) > 0:
			lista.append([d2, n])
	lista.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	return lista.map(func(a: Array) -> Node3D: return a[1])


## Armazenamentos acessíveis (02.5B, painel da direita do inventário): contêineres do mundo ao alcance (o mesmo
## alcance do E + 1 m de folga, a regra com que a tela já fechava o contêiner) e mochilas no chão a até 'raio_chao' m.
## Do mais perto ao mais longe.
static func armazens_perto(corpo: Node3D, raio_chao: float) -> Array:
	var lista: Array = []
	if corpo == null or not corpo.is_inside_tree():
		return lista
	for n in corpo.get_tree().get_nodes_in_group("conteiner"):
		var d1: float = (n as Node3D).global_position.distance_to(corpo.global_position)
		if d1 <= alcance_armazem(n):
			lista.append([d1, n])
	for n in itens_perto(corpo, raio_chao):
		if n.call("inventario_mochila") != null:
			lista.append([(n as Node3D).global_position.distance_to(corpo.global_position), n])
	lista.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	return lista.map(func(a: Array) -> Node3D: return a[1])


static func alcance_armazem(n: Node) -> float:
	return float(n.get("alcance_m")) + 1.0


## Larga no chão a mochila vestida, com o conteúdo dentro (vira armazenamento no chão). Só tira se houver onde largar.
static func largar_mochila_vestida(corpo: Node3D) -> bool:
	var d: PersonagemDados = Jogadores.dados_de(corpo)
	if d == null or not largar.is_valid():
		return false
	var inst: Dictionary = d.inventario.tirar_mochila(true)
	if inst.is_empty():
		return false
	largar_item(corpo, str(inst["id"]), 1, Itens.extras(inst))
	d.avisar("Você largou %s com o que tinha dentro." % Itens.nome(str(inst["id"])).to_lower())
	return true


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
