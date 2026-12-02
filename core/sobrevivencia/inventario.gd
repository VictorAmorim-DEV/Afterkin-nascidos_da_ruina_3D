# Portado de: scripts/systems/inventario.gd (2D v2d-final). Mesmas regras (20 slots, pilhas, 35 kg, ferramenta
# equipada, três encaixes de acessório, kit inicial). O que mudou: virou RefCounted (core, sem nó); "usar" e
# "fabricar" ficam para as subetapas que têm esses sistemas; o que não cabe sai pelo sinal 'sobrou'
# (o 2D largava no chão direto); e ganhou dividir, transferir e instâncias com estado individual.
class_name Inventario
extends RefCounted
## Inventário (mochila) de um personagem ou de um recipiente. Cada slot é null ou uma instância
## {id, quantidade, maximo, ...extras} (Itens.instancia). Pilhas só se juntam com o mesmo id e o mesmo estado.

signal mudou
## Algo que precisou sair e não coube (ao trocar um acessório, ao receber o kit): quem tem o corpo larga no chão.
signal sobrou(id: String, quantidade: int, extra: Dictionary)

const TAMANHO: int = 20
const CAPACIDADE_KG: float = 35.0          ## acima disso fica lento, cansa mais e faz mais barulho (DECISOES_DESIGN)
## Encaixes de acessório (2D, marco 3.5): base do futuro sistema de roupas.
const ENCAIXES: Array[String] = ["pescoco", "cabeca", "olhos"]
const NOMES_ENCAIXE: Dictionary = {"pescoco": "Pescoço", "cabeca": "Cabeça", "olhos": "Olhos"}
## Kit de começo de partida (V13: resetInventory). O kit da origem vem por cima (Origens).
const INICIAL: Array = [["madeira", 5], ["sucata", 3], ["comida", 2], ["agua_limpa", 1], ["garrafa", 1]]

var tamanho: int = TAMANHO
var slots: Array = []
var equipado: int = -1                     ## slot da ferramenta equipada na mão (-1 = mãos livres)
var acessorios: Dictionary = {}            ## encaixe -> instância vestida ({} = vazio)


func _init(n_slots: int = TAMANHO) -> void:
	tamanho = n_slots
	slots.resize(tamanho)
	slots.fill(null)
	_limpar_acessorios()


func _limpar_acessorios() -> void:
	acessorios = {}
	for e in ENCAIXES:
		acessorios[e] = {}


# =====================================================================
# Peso e capacidade
# =====================================================================

## Peso total da mochila, em kg (como no 2D, o que está vestido não conta).
func peso_total() -> float:
	var t: float = 0.0
	for x in slots:
		if x != null:
			t += Itens.peso(str(x["id"])) * int(x["quantidade"])
	return t


## Excesso de carga de 0 (dentro da capacidade) a 1 (o dobro da capacidade ou mais).
func sobrecarga() -> float:
	return clampf((peso_total() - CAPACIDADE_KG) / CAPACIDADE_KG, 0.0, 1.0)


func vazios() -> int:
	return slots.count(null)


func contar(id: String) -> int:
	var t: int = 0
	for x in slots:
		if x != null and str(x["id"]) == id:
			t += int(x["quantidade"])
	return t


# =====================================================================
# Adicionar e remover
# =====================================================================

## Coloca 'qtd' de 'id' em 'alvo' (a lista de slots). Devolve o que NÃO coube. Só junta com pilhas do mesmo estado.
static func empilhar(alvo: Array, id: String, qtd: int, extra: Dictionary = {}) -> int:
	if not Itens.individual(id):
		for x in alvo:
			if qtd <= 0:
				break
			if x != null and str(x["id"]) == id and int(x["quantidade"]) < int(x["maximo"]) and Itens.extras(x) == extra:
				var n: int = mini(qtd, int(x["maximo"]) - int(x["quantidade"]))
				x["quantidade"] = int(x["quantidade"]) + n
				qtd -= n
	for i in alvo.size():
		if qtd <= 0:
			break
		if alvo[i] == null:
			var n2: int = mini(qtd, Itens.stack_max(id))
			var e: Dictionary = extra
			if Itens.individual(id) and n2 > 0 and qtd > n2:
				e = extra.duplicate()
				e.erase("uid")                     # cada unidade não empilhável é um objeto próprio
			alvo[i] = Itens.instancia(id, n2, e.duplicate(true))
			qtd -= n2
	return qtd


func _copia() -> Array:
	return slots.map(func(x: Variant) -> Variant: return null if x == null else (x as Dictionary).duplicate(true))


func pode_adicionar(lista: Array) -> bool:
	var c: Array = _copia()
	for x in lista:
		if empilhar(c, str(x[0]), int(x[1])) > 0:
			return false
	return true


## Tudo ou nada, como na V13 (addItems).
func adicionar_itens(lista: Array) -> bool:
	lista = lista.filter(func(x: Array) -> bool: return int(x[1]) > 0)
	if not pode_adicionar(lista):
		return false
	for x in lista:
		empilhar(slots, str(x[0]), int(x[1]))
	mudou.emit()
	return true


## Adiciona o que couber e devolve o que sobrou (usado ao pegar do chão).
func adicionar_parcial(id: String, qtd: int, extra: Dictionary = {}) -> int:
	var resto: int = empilhar(slots, id, qtd, extra)
	if resto != qtd:
		mudou.emit()
	return resto


## Remove 'qtd' de 'id' (dos últimos slots para os primeiros, como no 2D). 'alvo' = simular numa cópia.
func remover(id: String, qtd: int, alvo: Array = []) -> void:
	var real: bool = alvo.is_empty()
	var lista: Array = slots if real else alvo
	var i: int = lista.size() - 1
	while i >= 0 and qtd > 0:
		var x: Variant = lista[i]
		if x != null and str(x["id"]) == id:
			var n: int = mini(qtd, int(x["quantidade"]))
			x["quantidade"] = int(x["quantidade"]) - n
			qtd -= n
			if int(x["quantidade"]) <= 0:
				lista[i] = null
		i -= 1
	if real:
		_conferir_equipado()
		mudou.emit()


## Simula tirar 'qtd' do slot 'i' e guardar 'n' de 'id_novo' (ex.: beber a água e guardar a garrafa vazia).
## true = cabe tudo; nada muda aqui.
func cabe_ao_trocar(i: int, qtd: int, id_novo: String, n: int) -> bool:
	var copia: Array = _copia()
	var x: Variant = copia[i]
	if x == null or int(x["quantidade"]) < qtd:
		return false
	x["quantidade"] = int(x["quantidade"]) - qtd
	if int(x["quantidade"]) <= 0:
		copia[i] = null
	return empilhar(copia, id_novo, n) == 0


## Tira 'qtd' do slot (0 = tudo) e devolve {id, quantidade, extra} para quem for largar ou transferir.
func retirar(i: int, qtd: int = 0) -> Dictionary:
	var x: Variant = slots[i]
	if x == null:
		return {}
	var n: int = int(x["quantidade"]) if qtd <= 0 else mini(qtd, int(x["quantidade"]))
	var out: Dictionary = {"id": str(x["id"]), "quantidade": n, "extra": Itens.extras(x).duplicate(true)}
	x["quantidade"] = int(x["quantidade"]) - n
	if int(x["quantidade"]) <= 0:
		slots[i] = null
	_conferir_equipado()
	mudou.emit()
	return out


# =====================================================================
# Organizar: mover, dividir, transferir
# =====================================================================

## Arrastar o slot 'a' para o 'b': junta pilhas iguais ou troca de lugar (2D).
func mover(a: int, b: int) -> void:
	var A: Variant = slots[a]
	var B: Variant = slots[b]
	if A == null or a == b:
		return
	if B != null and str(A["id"]) == str(B["id"]) and int(B["quantidade"]) < int(B["maximo"]) and Itens.extras(A) == Itens.extras(B):
		var n: int = mini(int(A["quantidade"]), int(B["maximo"]) - int(B["quantidade"]))
		B["quantidade"] = int(B["quantidade"]) + n
		A["quantidade"] = int(A["quantidade"]) - n
		if int(A["quantidade"]) <= 0:
			slots[a] = null
	else:
		slots[a] = B
		slots[b] = A
		if equipado == a:
			equipado = b
		elif equipado == b:
			equipado = a
	mudou.emit()


## Divide a pilha do slot 'i': 'qtd' vai para o primeiro slot vazio. Devolve o slot novo (-1 = não deu).
func dividir(i: int, qtd: int) -> int:
	var x: Variant = slots[i]
	if x == null or qtd <= 0 or qtd >= int(x["quantidade"]):
		return -1
	var j: int = slots.find(null)
	if j < 0:
		return -1
	x["quantidade"] = int(x["quantidade"]) - qtd
	slots[j] = Itens.instancia(str(x["id"]), qtd, Itens.extras(x).duplicate(true))
	mudou.emit()
	return j


## Passa 'qtd' (0 = tudo) do slot 'i' deste inventário para 'destino'. Leva o estado individual junto.
## O que não cabe fica aqui: nada se perde nem se duplica. Devolve quanto passou.
func transferir(i: int, destino: Inventario, qtd: int = 0) -> int:
	var x: Variant = slots[i]
	if x == null or destino == null or destino == self:
		return 0
	var n: int = int(x["quantidade"]) if qtd <= 0 else mini(qtd, int(x["quantidade"]))
	var resto: int = Inventario.empilhar(destino.slots, str(x["id"]), n, Itens.extras(x).duplicate(true))
	var passou: int = n - resto
	if passou <= 0:
		return 0
	x["quantidade"] = int(x["quantidade"]) - passou
	if int(x["quantidade"]) <= 0:
		slots[i] = null
	_conferir_equipado()
	mudou.emit()
	destino.mudou.emit()
	return passou


# =====================================================================
# Equipar (ferramenta na mão) e vestir (acessórios)
# =====================================================================

func _conferir_equipado() -> void:
	if equipado >= 0:
		var x: Variant = slots[equipado]
		if x == null or not Itens.eh_ferramenta(str(x["id"])):
			equipado = -1


func id_equipado() -> String:
	_conferir_equipado()
	return "" if equipado < 0 else str(slots[equipado]["id"])


## Equipa ou desequipa a ferramenta do slot 'i' (fica na mochila, como no 2D). Devolve se mudou.
func alternar_equipado(i: int) -> bool:
	var x: Variant = slots[i]
	if x == null or not Itens.eh_ferramenta(str(x["id"])):
		return false
	equipado = -1 if equipado == i else i
	mudou.emit()
	return true


## Está vestindo este item?
func veste(id: String) -> bool:
	for e in ENCAIXES:
		if str((acessorios[e] as Dictionary).get("id", "")) == id:
			return true
	return false


## Veste o acessório do slot 'i'. O que estava no encaixe volta para a mochila (ou sai por 'sobrou').
## 'raca'/'forma' conferem a compatibilidade com o corpo (Itens.compativel). Devolve se vestiu.
func vestir(i: int, raca: String = "human", forma: String = "human") -> bool:
	var x: Variant = slots[i]
	if x == null:
		return false
	var id: String = str(x["id"])
	var enc: String = Itens.encaixe(id)
	if enc == "" or not Itens.compativel(id, raca, forma):
		return false
	var peca: Dictionary = (x as Dictionary).duplicate(true)
	peca["quantidade"] = 1
	x["quantidade"] = int(x["quantidade"]) - 1
	if int(x["quantidade"]) <= 0:
		slots[i] = null
	var antigo: Dictionary = acessorios[enc]
	acessorios[enc] = peca
	if not antigo.is_empty():
		_devolver(antigo)
	_conferir_equipado()
	mudou.emit()
	return true


## Tira o acessório do encaixe e devolve à mochila (ou sai por 'sobrou', se não couber).
func tirar(enc: String) -> bool:
	var peca: Dictionary = acessorios.get(enc, {})
	if peca.is_empty():
		return false
	acessorios[enc] = {}
	_devolver(peca)
	mudou.emit()
	return true


func _devolver(peca: Dictionary) -> void:
	var id: String = str(peca["id"])
	var resto: int = Inventario.empilhar(slots, id, 1, Itens.extras(peca))
	if resto > 0:
		sobrou.emit(id, resto, Itens.extras(peca))


# =====================================================================
# Fabricar (2D: Inventario.fabricar). Tudo ou nada: simula numa cópia antes de mexer na mochila.
# =====================================================================

## Analisa a receita 'id' com as regras do 2D, sem mexer em nada. É a MESMA conferência que fabricar() usa,
## e a tela mostra o que vem daqui (custo exibido = custo gasto). Devolve:
## {id, produz, hab ("" se nenhuma), custo_base [[id,q]], custo [[id,q]] (efetivo, com descontos),
##  materiais [{id, exigido, tem, falta}], devolve [[id,q]] (recipientes que voltam), motivo ("" = pode), pode}.
## 'totem_ativo' = o jogador já tem um totem colocado no mundo.
func analisar_receita(id: String, origem: String = "", habilidades: Array = [], totem_ativo: bool = false) -> Dictionary:
	var hab: String = ""
	var achou: bool = id == "totem"
	for r in Itens.receitas()["receitas"]:
		if str(r["id"]) == id:
			achou = true
			hab = str(r.get("hab", ""))
	var custo: Array = Itens.custo_receita(id, origem)
	var materiais: Array = []
	var falta_algo: bool = false
	var devolve: Array = []
	for c in custo:
		var tem: int = contar(str(c[0]))
		var falta: int = maxi(0, int(c[1]) - tem)
		falta_algo = falta_algo or falta > 0
		materiais.append({"id": str(c[0]), "exigido": int(c[1]), "tem": tem, "falta": falta})
		if str(c[0]) == "agua_limpa":
			devolve.append(["garrafa", int(c[1])])   # a garrafa volta vazia (2D)
	var motivo: String = ""
	if not achou:
		motivo = "Receita desconhecida."
	elif id == "totem" and (totem_ativo or contar("totem") > 0):
		motivo = "Você já possui um totem (ativo ou no inventário)."
	elif hab != "" and not habilidades.has(hab):
		motivo = "Você ainda não sabe fazer isso."
	elif falta_algo:
		motivo = "Materiais insuficientes."
	else:
		var sim: Array = _copia()
		for c in custo:
			remover(str(c[0]), int(c[1]), sim)
		if empilhar(sim, id, 1) > 0:
			motivo = "Inventário cheio! Libere um slot para fabricar."
	return {"id": id, "produz": 1, "hab": hab, "custo_base": Itens.custo_base(id), "custo": custo,
		"materiais": materiais, "devolve": devolve, "motivo": motivo, "pode": motivo == ""}


## Fabrica 'id' (2D): confere com analisar_receita() e, se pode, gasta o custo efetivo, põe o item (o totem com
## tier 0) e devolve os recipientes (garrafa vazia quando a receita gasta água limpa).
## Devolve "" se fabricou ou o aviso do 2D.
func fabricar(id: String, origem: String = "", habilidades: Array = [], totem_ativo: bool = false) -> String:
	var a: Dictionary = analisar_receita(id, origem, habilidades, totem_ativo)
	if not bool(a["pode"]):
		return str(a["motivo"])
	for c in a["custo"]:
		remover(str(c[0]), int(c[1]))
	empilhar(slots, id, int(a["produz"]), {"tier": 0} if id == "totem" else {})   # melhorar o totem fica para depois (2D)
	for d in a["devolve"]:
		var resto: int = empilhar(slots, str(d[0]), int(d[1]))
		if resto > 0:
			sobrou.emit(str(d[0]), resto, {})
	mudou.emit()
	return ""


# =====================================================================
# Começo de partida e serialização
# =====================================================================

## Itens iniciais da V13 (resetInventory) e, por cima, o kit da origem (Origens). O que não couber sai por 'sobrou'.
func inicial(origem: String = "") -> void:
	slots.fill(null)
	_limpar_acessorios()
	equipado = -1
	for k in INICIAL:
		empilhar(slots, str(k[0]), int(k[1]))
	receber_kit(origem)
	mudou.emit()


## Kit da origem (2D: definir_origem). O que não couber sai por 'sobrou'.
func receber_kit(origem: String) -> void:
	for k in Origens.kit(origem):
		var resto: int = empilhar(slots, str(k[0]), int(k[1]))
		if resto > 0:
			sobrou.emit(str(k[0]), resto, {})
	mudou.emit()


## Mesmo formato do save do 2D ("slots", "equipado", "acessorios"); o acessório guarda a instância inteira.
func para_dict() -> Dictionary:
	var ac: Dictionary = {}
	for e in ENCAIXES:
		ac[e] = (acessorios[e] as Dictionary).duplicate(true)
	return {"slots": _copia(), "equipado": equipado, "acessorios": ac}


func de_dict(d: Dictionary) -> void:
	slots.fill(null)
	var lista: Array = d.get("slots", []) as Array
	for i in mini(lista.size(), tamanho):
		var x: Variant = lista[i]
		if x is Dictionary and Itens.existe(str(x.get("id", ""))) and int(x.get("quantidade", 0)) > 0:
			var id: String = str(x["id"])
			var inst: Dictionary = Itens.instancia(id, mini(int(x["quantidade"]), Itens.stack_max(id)), Itens.extras(x))
			slots[i] = inst
	equipado = int(d.get("equipado", -1))
	if equipado >= tamanho:
		equipado = -1
	_conferir_equipado()
	_limpar_acessorios()
	var ac: Dictionary = d.get("acessorios", {}) as Dictionary
	for e in ENCAIXES:
		var v: Variant = ac.get(e, {})
		if v is String and str(v) != "" and Itens.existe(str(v)):      # save do 2D: só o id
			acessorios[e] = Itens.instancia(str(v), 1)
		elif v is Dictionary and Itens.existe(str((v as Dictionary).get("id", ""))):
			acessorios[e] = (v as Dictionary).duplicate(true)
	mudou.emit()
