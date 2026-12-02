# Portado de: scripts/systems/itens.gd (2D v2d-final). As tabelas DB, RECEITAS e CONTEM viraram dados em
# data/itens/ (regra: itens ficam em arquivos); as funções e a tabela de saque são as do 2D.
class_name Itens
extends RefCounted
## Definições dos itens (o que um item É: nome, pilha, peso, uso, ferramenta, acessório) e criação de instâncias
## (o que um item TEM: quantidade e, nos não empilháveis, identidade própria e estado individual).
## Recursos visuais (modelo, material, ícone) são opcionais: a lógica funciona sem eles.

const ARQ_ITENS: String = "res://data/itens/itens.json"
const ARQ_RECEITAS: String = "res://data/itens/receitas.json"
const ICONE_PADRAO: String = "res://assets/ui/icones/icone_%s.png"   ## ainda não há ícones no 3D (null = sem ícone)
## Chaves de uma instância que não são "estado individual" (as outras impedem juntar pilhas).
const CHAVES_BASE: Array[String] = ["id", "quantidade", "maximo"]

static var _db: Dictionary = {}
static var _receitas: Dictionary = {}
static var _proximo_uid: int = 1
static var bancada_ate: int = 0         ## ms (Time) até quando o jogador está numa bancada de comunidade (2D)


static func db() -> Dictionary:
	if _db.is_empty():
		_db = (JSON.parse_string(FileAccess.get_file_as_string(ARQ_ITENS)) as Dictionary)["itens"]
	return _db


static func receitas() -> Dictionary:
	if _receitas.is_empty():
		_receitas = JSON.parse_string(FileAccess.get_file_as_string(ARQ_RECEITAS)) as Dictionary
	return _receitas


static func ids() -> Array:
	return db().keys()


static func existe(id: String) -> bool:
	return db().has(id)


static func dados(id: String) -> Dictionary:
	return db().get(id, {}) as Dictionary


static func nome(id: String) -> String:
	return str(dados(id).get("nome", id))


static func stack_max(id: String) -> int:
	return int(dados(id).get("stack", 1))


## Peso de uma unidade, em kg.
static func peso(id: String) -> float:
	return float(dados(id).get("peso", 0.5))


static func eh_ferramenta(id: String) -> bool:
	return bool(dados(id).get("ferramenta", false))


static func tem_uso(id: String) -> bool:
	return bool(dados(id).get("uso", false))


## Encaixe de acessório do item ("" = não se veste).
static func encaixe(id: String) -> String:
	return str(dados(id).get("acessorio", ""))


## Não empilhável = pilha de 1: cada unidade é um objeto próprio (uid, e no futuro durabilidade, conservação, modificações).
static func individual(id: String) -> bool:
	return stack_max(id) <= 1


## Instância nova de um item, no formato do slot do 2D ({id, quantidade, maximo} + extras).
static func instancia(id: String, qtd: int, extra: Dictionary = {}) -> Dictionary:
	var x: Dictionary = {"id": id, "quantidade": qtd, "maximo": stack_max(id)}
	x.merge(extra, true)
	if individual(id) and not x.has("uid"):
		x["uid"] = novo_uid()
	return x


static func novo_uid() -> String:
	var u: String = "i%d_%d" % [Time.get_ticks_usec(), _proximo_uid]
	_proximo_uid += 1
	return u


## Estado individual da instância (tudo menos id, quantidade e máximo).
static func extras(x: Dictionary) -> Dictionary:
	var e: Dictionary = {}
	for k in x:
		if not CHAVES_BASE.has(str(k)):
			e[k] = x[k]
	return e


## Recurso visual opcional do item ("modelo", "material", "icone"). "" = não tem; a lógica não depende disso.
static func recurso(id: String, tipo: String) -> String:
	return str(dados(id).get(tipo, ""))


static func icone(id: String) -> Texture2D:
	var c: String = recurso(id, "icone")
	if c == "":
		c = ICONE_PADRAO % id
	return load(c) as Texture2D if ResourceLoader.exists(c) else null


## Pode ser usado por este corpo? Sem lista no item = serve em todos. Prepara roupas por corpo-base, espécie e
## transformação (campos "corpos" e "especies" no item); nenhum item do 2D restringe nada ainda.
static func compativel(id: String, raca: String, forma: String) -> bool:
	var esp: Array = dados(id).get("especies", []) as Array
	if not esp.is_empty() and not esp.has(raca):
		return false
	var corpos: Array = dados(id).get("corpos", []) as Array
	return corpos.is_empty() or corpos.has(forma)


## Custo da receita (2D). Não depende de nível nem de raça; o Mecânico gasta 25% menos sucata e o Mestre de Obras
## paga 25% menos pelo totem e pela cama; na bancada, 25% menos madeira, pedra, sucata e pano.
## É o custo efetivo que Inventario.fabricar() gasta e a tela mostra.
static func custo_receita(id: String, origem: String = "") -> Array:
	var out: Array = []
	for c in custo_base(id):
		var qtd: int = int(c[1])
		if (origem == "mecanico" and c[0] == "sucata") or (origem == "mestre_obras" and id in ["totem", "cama"]):
			qtd = Origens.desconto(qtd)
		if Time.get_ticks_msec() < bancada_ate and c[0] in ["madeira", "pedra", "sucata", "pano"]:
			qtd = Origens.desconto(qtd)
		out.append([str(c[0]), qtd])
	return out


## Custo da receita sem descontos (dados).
static func custo_base(id: String) -> Array:
	if id == "totem":
		return (receitas()["custo_totem"] as Array).duplicate(true)
	for r in receitas()["receitas"]:
		if str(r["id"]) == id:
			return (r["custo"] as Array).duplicate(true)
	return []


## Tabela de saque (V13: SAQUE). Devolve [[id, qtd], ...] já sorteado, sem as quantidades 0.
static func saque(tipo: String, rng: RandomNumberGenerator) -> Array:
	var l: Array = []
	match tipo:
		"geladeira":
			l = [["comida", rng.randi_range(0, 2)], ["agua_limpa", 1 if rng.randf() < 0.2 else 0]]
		"armario":
			l = [["sucata", rng.randi_range(0, 2)], ["antibiotico", 1 if rng.randf() < 0.06 else 0],
				["agua_limpa", 1 if rng.randf() < 0.06 else 0], ["pano", rng.randi_range(0, 2)]]
		"comoda":
			l = [["antibiotico", 1 if rng.randf() < 0.12 else 0], ["sucata", rng.randi_range(0, 1)],
				["oculos_escuros", 1 if rng.randf() < 0.05 else 0],
				["municao", rng.randi_range(1, 3) if rng.randf() < 0.05 else 0], ["pano", rng.randi_range(0, 1)],
				["radio", 1 if rng.randf() < 0.03 else 0], ["isqueiro", 1 if rng.randf() < 0.05 else 0]]   # isqueiro: 3D, experimental
		"estante":
			l = [["madeira", rng.randi_range(0, 2)], ["sucata", rng.randi_range(0, 1)], ["radio", 1 if rng.randf() < 0.02 else 0]]
		"balcao":
			l = [["comida", rng.randi_range(0, 1)], ["sucata", rng.randi_range(0, 1)],
				["agua_limpa", 1 if rng.randf() < 0.1 else 0], ["garrafa", 1 if rng.randf() < 0.25 else 0],
				["isqueiro", 1 if rng.randf() < 0.08 else 0]]
		"armario_med":
			l = [["antibiotico", rng.randi_range(1, 2) if rng.randf() < 0.4 else 0],
				["bandagem", rng.randi_range(1, 2) if rng.randf() < 0.5 else 0],
				["manual_medico", 1 if rng.randf() < 0.08 else 0]]
		"prateleira":
			l = [["comida", rng.randi_range(0, 2)], ["sucata", rng.randi_range(0, 1)]]
		"arquivo":
			l = [["sucata", rng.randi_range(0, 2)], ["manual_medico", 1 if rng.randf() < 0.03 else 0]]
		"caixa":
			l = [["madeira", rng.randi_range(1, 3)], ["sucata", rng.randi_range(0, 2)],
				["garrafa", 1 if rng.randf() < 0.2 else 0]]
		"mesa_esc":
			l = [["sucata", rng.randi_range(0, 1)], ["antibiotico", 1 if rng.randf() < 0.04 else 0],
				["manual_medico", 1 if rng.randf() < 0.03 else 0], ["isqueiro", 1 if rng.randf() < 0.04 else 0]]
		"scrap":
			l = [["sucata", rng.randi_range(1, 3)], ["garrafa", 1 if rng.randf() < 0.15 else 0]]
		"esgoto":
			l = [["sucata", 2]]
		"ninho":
			l = [["pano", 1 if rng.randf() < 0.3 else 0]]
	return l.filter(func(x: Array) -> bool: return int(x[1]) > 0)


static func texto_lista(lista: Array) -> String:
	var partes: PackedStringArray = []
	for x in lista:
		partes.append("%d %s" % [x[1], nome(x[0]).to_lower()])
	return ", ".join(partes)
