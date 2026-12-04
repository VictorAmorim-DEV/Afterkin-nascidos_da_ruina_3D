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

## Capacidade (Victor, playtest da 02.5B, 03/12/2026; valores EXPERIMENTAIS): sem mochila, 15 slots do corpo e
## 30 kg tolerados; a mochila vestida (encaixe "costas") soma os slots DELA (dados: "mochila": {"slots", "kg"},
## total 20/27/40) e troca o peso tolerado (45/70/100 kg). Os slots 0..14 são do corpo; do 15 em diante, da mochila:
## ao tirar, trocar ou largar, esse conteúdo vai junto dentro dela (instância, chave "conteudo"). Mochila com
## conteúdo só fica nos slots do corpo ou no chão (não dentro de outra mochila nem de baú).
const SLOTS_BASE: int = 15
const SLOTS_MAX: int = 40
const QTD_FABRICAR_MAX: int = 99           ## fabricar em quantidade (revisão 4 da 02.5B)
const CAPACIDADE_BASE_KG: float = 30.0     ## acima do tolerado fica lento, cansa mais e faz mais barulho (DECISOES_DESIGN)
const TAMANHO: int = SLOTS_BASE
## Encaixes de acessório (2D, marco 3.5) + costas (mochila, 02.5B): base do futuro sistema de roupas.
const ENCAIXES: Array[String] = ["pescoco", "cabeca", "olhos", "costas"]
const NOMES_ENCAIXE: Dictionary = {"pescoco": "Pescoço", "cabeca": "Cabeça", "olhos": "Olhos", "costas": "Costas"}
## Kit de começo de partida (V13: resetInventory). O kit da origem vem por cima (Origens).
const INICIAL: Array = [["madeira", 5], ["sucata", 3], ["comida", 2], ["agua_limpa", 1], ["garrafa", 1]]

var tamanho: int = TAMANHO
var slots: Array = []
var equipado: int = -1                     ## slot da ferramenta equipada na mão (-1 = mãos livres)
var acessorios: Dictionary = {}            ## encaixe -> instância vestida ({} = vazio)
var pessoal: bool = false                  ## inventário de personagem (veste mochila; aceita mochila cheia no corpo)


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

## Peso total carregado, em kg: o que está nos slots (mochila fechada conta com o conteúdo) + o que está vestido
## (DECISOES_DESIGN: roupas + equipamentos + mochila + conteúdo, sem contar nada duas vezes; o conteúdo da mochila
## vestida está nos slots, então a mochila vestida conta só o peso dela).
func peso_total() -> float:
	var t: float = 0.0
	for x in slots:
		t += peso_instancia(x)
	if pessoal:
		for e in ENCAIXES:
			t += peso_instancia(acessorios[e])
	return t


## Peso de uma instância (pilha inteira), com o conteúdo, se for uma mochila com itens dentro.
static func peso_instancia(x: Variant) -> float:
	if x == null or (x as Dictionary).is_empty():
		return 0.0
	var t: float = Itens.peso(str(x["id"])) * int(x["quantidade"])
	for y in (x as Dictionary).get("conteudo", []):
		t += peso_instancia(y)
	return t


## Peso tolerado: o da mochila vestida ou o do corpo (30 kg).
func capacidade_kg() -> float:
	var m: Dictionary = mochila(str((acessorios.get("costas", {}) as Dictionary).get("id", ""))) if pessoal else {}
	return float(m.get("kg", CAPACIDADE_BASE_KG))


## Excesso de carga de 0 (dentro do tolerado) a 1 (o dobro do tolerado ou mais). Os modificadores de movimento e
## fôlego (2D) continuam os mesmos; só a referência passou a ser a capacidade atual.
func sobrecarga() -> float:
	var cap: float = capacidade_kg()
	return clampf((peso_total() - cap) / cap, 0.0, 1.0)


# --- mochilas ---

## Dados de mochila do item ({slots, kg}; {} = não é mochila).
static func mochila(id: String) -> Dictionary:
	return Itens.dados(id).get("mochila", {}) as Dictionary if id != "" else {}


static func eh_mochila(id: String) -> bool:
	return not mochila(id).is_empty()


## Mochila com algum item dentro.
static func mochila_cheia(x: Variant) -> bool:
	if x == null:
		return false
	for y in (x as Dictionary).get("conteudo", []):
		if y != null:
			return true
	return false


## O slot 'j' aceita a instância 'x'? (existe; mochila cheia só nos slots do corpo de um personagem)
func aceita(j: int, x: Variant) -> bool:
	return j >= 0 and j < tamanho and (not mochila_cheia(x) or (pessoal and j < SLOTS_BASE))


func _livre_no_corpo(preferido: int = -1) -> int:
	if preferido >= 0 and preferido < mini(SLOTS_BASE, tamanho) and slots[preferido] == null:
		return preferido
	for i in mini(SLOTS_BASE, tamanho):
		if slots[i] == null:
			return i
	return -1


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
	if mochila_cheia(extra):
		var k: int = _livre_no_corpo() if pessoal else -1
		if k < 0 or qtd <= 0:
			return qtd
		slots[k] = Itens.instancia(id, 1, extra.duplicate(true))
		mudou.emit()
		return qtd - 1
	var resto: int = empilhar(slots, id, qtd, extra)
	if resto != qtd:
		mudou.emit()
	return resto


## Põe 'qtd' de 'id' exatamente no slot 'j' (revisão 3 da 02.5B: arrastar para um slot respeita a escolha).
## Vazio: ocupa; mesma pilha compatível: completa. Só o que não couber ali segue a regra de sempre
## (adicionar_parcial). j fora da grade ou recusado (cadeado, mochila cheia fora do corpo) = regra de sempre.
## Devolve o que sobrou.
func colocar(j: int, id: String, qtd: int, extra: Dictionary = {}) -> int:
	if qtd <= 0:
		return 0
	var inst: Dictionary = Itens.instancia(id, 1, extra.duplicate(true))
	if j >= 0 and j < tamanho and aceita(j, inst):
		var alvo: Variant = slots[j]
		if alvo == null:
			var n: int = mini(qtd, Itens.stack_max(id))
			var e: Dictionary = extra
			if Itens.individual(id) and qtd > n:
				e = extra.duplicate()
				e.erase("uid")
			slots[j] = Itens.instancia(id, n, e.duplicate(true))
			qtd -= n
		elif str(alvo["id"]) == id and not Itens.individual(id) and Itens.extras(alvo) == extra:
			var n2: int = mini(qtd, int(alvo["maximo"]) - int(alvo["quantidade"]))
			alvo["quantidade"] = int(alvo["quantidade"]) + maxi(0, n2)
			qtd -= maxi(0, n2)
	var resto: int = adicionar_parcial(id, qtd, extra) if qtd > 0 else 0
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
	if A == null or a == b or not aceita(b, A) or (B != null and not aceita(a, B)):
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
## 'j' (02.5B, arrastar para um slot): tenta primeiro o slot j do destino (vazio, ou a mesma pilha); o que não
## couber ali segue a regra de sempre (empilhar no primeiro lugar possível).
func transferir(i: int, destino: Inventario, qtd: int = 0, j: int = -1) -> int:
	var x: Variant = slots[i]
	if x == null or destino == null or destino == self:
		return 0
	if mochila_cheia(x):                        # mochila com conteúdo: inteira, só num slot do corpo de quem recebe
		var k: int = destino._livre_no_corpo(j) if destino.pessoal else -1
		if k < 0:
			return 0
		destino.slots[k] = (x as Dictionary).duplicate(true)
		slots[i] = null
		_conferir_equipado()
		mudou.emit()
		destino.mudou.emit()
		return 1
	var n: int = int(x["quantidade"]) if qtd <= 0 else mini(qtd, int(x["quantidade"]))
	var resto: int = n
	if j >= 0 and j < destino.tamanho:
		var alvo: Variant = destino.slots[j]
		if alvo == null:
			destino.slots[j] = Itens.instancia(str(x["id"]), n, Itens.extras(x).duplicate(true))
			resto = 0
		elif str(alvo["id"]) == str(x["id"]) and not Itens.individual(str(x["id"])):
			var cabe: int = mini(resto, int(alvo["maximo"]) - int(alvo["quantidade"]))
			alvo["quantidade"] = int(alvo["quantidade"]) + maxi(0, cabe)
			resto -= maxi(0, cabe)
	if resto > 0:
		resto = Inventario.empilhar(destino.slots, str(x["id"]), resto, Itens.extras(x).duplicate(true))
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


## Troca o item do slot 'i' daqui com o do slot 'j' de 'destino' (arrastar sobre outro item de outro inventário).
## Cada um precisa caber no lugar do outro (cadeado, mochila cheia fora do corpo). Devolve se trocou.
func trocar_com(i: int, destino: Inventario, j: int) -> bool:
	if destino == null or destino == self or i < 0 or i >= tamanho or j < 0 or j >= destino.tamanho:
		return false
	var A: Variant = slots[i]
	var B: Variant = destino.slots[j]
	if A == null or B == null or not destino.aceita(j, A) or not aceita(i, B):
		return false
	slots[i] = B
	destino.slots[j] = A
	_conferir_equipado()
	destino._conferir_equipado()
	mudou.emit()
	destino.mudou.emit()
	return true


## Auto-organizar (só pelo botão): agrupa por categoria, junta pilhas compatíveis (mesmo id e mesmo estado, até o
## máximo) e tira os buracos. Os 15 do corpo e os da mochila vestida se organizam cada um no seu lugar (nada passa
## de um para o outro), então mochila cheia continua no corpo e nada vai para slot com cadeado. As instâncias são as
## mesmas (uid, condição, conteúdo); a ferramenta na mão continua equipada; os atalhos acham pelo uid/id.
func organizar() -> void:
	var eq: Variant = slots[equipado] if equipado >= 0 else null
	_organizar_faixa(0, mini(SLOTS_BASE, tamanho), eq)
	if tamanho > SLOTS_BASE:
		_organizar_faixa(SLOTS_BASE, tamanho, eq)
	equipado = -1
	if eq != null:
		for k in tamanho:
			if is_same(slots[k], eq):
				equipado = k
	mudou.emit()


func _organizar_faixa(de: int, ate: int, eq: Variant) -> void:
	var lista: Array = []
	for k in range(de, ate):
		var x: Variant = slots[k]
		if x == null:
			continue
		var id: String = str(x["id"])
		if not Itens.individual(id) and not is_same(x, eq):
			for y in lista:
				if int(x["quantidade"]) <= 0:
					break
				if not is_same(y, eq) and str(y["id"]) == id and Itens.extras(y) == Itens.extras(x) and int(y["quantidade"]) < int(y["maximo"]):
					var n: int = mini(int(x["quantidade"]), int(y["maximo"]) - int(y["quantidade"]))
					y["quantidade"] = int(y["quantidade"]) + n
					x["quantidade"] = int(x["quantidade"]) - n
			if int(x["quantidade"]) <= 0:
				continue
		lista.append(x)
	lista.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _chave_ordem(a) < _chave_ordem(b))
	for k in range(de, ate):
		slots[k] = lista[k - de] if k - de < lista.size() else null


## Categoria (ferramentas, vestíveis, consumíveis, materiais), nome e pilhas maiores primeiro.
static func _chave_ordem(x: Dictionary) -> String:
	var id: String = str(x["id"])
	var cat: int = 3
	if Itens.eh_ferramenta(id):
		cat = 0
	elif Itens.encaixe(id) != "":
		cat = 1
	elif Itens.tem_uso(id):
		cat = 2
	return "%d|%s|%05d" % [cat, Itens.nome(id), 99999 - int(x["quantidade"])]


# =====================================================================
# Equipar (ferramenta na mão) e vestir (acessórios)
# =====================================================================

func _conferir_equipado() -> void:
	if equipado >= tamanho:
		equipado = -1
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
	if enc == "costas":
		return _vestir_mochila(i) if pessoal and eh_mochila(id) else false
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
## 'j' (arrastar para um slot): o acessório vai para esse slot, se couber ali.
func tirar(enc: String, j: int = -1) -> bool:
	if enc == "costas":
		return not tirar_mochila(false, j).is_empty()
	var peca: Dictionary = acessorios.get(enc, {})
	if peca.is_empty():
		return false
	acessorios[enc] = {}
	_devolver(peca, j)
	mudou.emit()
	return true


## A instância 'x' (inteira) cabe aqui? No slot 'j' (vazio, ou a mesma pilha com folga) ou, j = -1, em algum lugar
## (empilhando numa cópia). Mochila com conteúdo só num slot livre do corpo de um personagem. Não mexe em nada.
func cabe_inteiro(x: Variant, j: int = -1) -> bool:
	if x == null or (x as Dictionary).is_empty():
		return false
	var id: String = str(x["id"])
	var q: int = int(x.get("quantidade", 1))
	if mochila_cheia(x):
		return pessoal and (_livre_no_corpo(j) == j if j >= 0 else _livre_no_corpo() >= 0)
	if j >= 0:
		if not aceita(j, x):
			return false
		var alvo: Variant = slots[j]
		if alvo == null:
			return q <= Itens.stack_max(id)
		return str(alvo["id"]) == id and not Itens.individual(id) and Itens.extras(alvo) == Itens.extras(x) 			and int(alvo["maximo"]) - int(alvo["quantidade"]) >= q
	return empilhar(_copia(), id, q, Itens.extras(x)) == 0


## Põe a instância 'x' inteira (conferida antes com cabe_inteiro): no slot 'j' ou no primeiro lugar compatível.
func _por_inteiro(x: Dictionary, j: int = -1) -> void:
	if mochila_cheia(x):
		slots[j if j >= 0 else _livre_no_corpo()] = x
	elif j >= 0:
		colocar(j, str(x["id"]), int(x["quantidade"]), Itens.extras(x))
	else:
		empilhar(slots, str(x["id"]), int(x["quantidade"]), Itens.extras(x))
	mudou.emit()


## A peça que sairia do encaixe 'enc', como ficaria fora do corpo (a mochila com o "conteudo"). {} = vazio.
func peca_do_encaixe(enc: String) -> Dictionary:
	if enc == "mao":
		return {} if equipado < 0 else (slots[equipado] as Dictionary).duplicate(true)
	var peca: Dictionary = acessorios.get(enc, {})
	if peca.is_empty():
		return {}
	var inst: Dictionary = peca.duplicate(true)
	if enc == "costas":
		var c: Array = []
		for k in range(SLOTS_BASE, tamanho):
			c.append(null if slots[k] == null else (slots[k] as Dictionary).duplicate(true))
		inst["conteudo"] = c
	return inst


## Desequipa direto para outro inventário (contêiner, mochila no chão), sem passar pela mochila (revisão 4 da
## 02.5B): no slot 'j' ou, j = -1, no primeiro lugar compatível. Sem lugar para a peça inteira (inclusive mochila
## com conteúdo num baú), nada muda. Devolve se tirou.
func tirar_para(enc: String, destino: Inventario, j: int = -1) -> bool:
	if destino == null or destino == self:
		return false
	var inst: Dictionary = peca_do_encaixe(enc)
	if inst.is_empty() or not destino.cabe_inteiro(inst, j):
		return false
	if enc == "mao":
		return transferir(equipado, destino, 0, j) > 0
	destino._por_inteiro(retirar_encaixe(enc), j)
	return true


## Tira a peça do encaixe e a devolve (a mochila fecha com o conteúdo dentro). Quem chama decide onde ela vai.
func retirar_encaixe(enc: String) -> Dictionary:
	var inst: Dictionary
	if enc == "mao":
		inst = {} if equipado < 0 else (slots[equipado] as Dictionary).duplicate(true)
		if not inst.is_empty():
			slots[equipado] = null
	elif enc == "costas":
		inst = _guardar_mochila()
	else:
		inst = acessorios.get(enc, {})
		acessorios[enc] = {}
	_conferir_equipado()
	mudou.emit()
	return inst


## Veste a mochila do slot 'i': os slots dela (conteúdo guardado na instância) entram depois dos 15 do corpo.
## A que estava vestida sai com o conteúdo dela: para o slot de onde a nova saiu (se for do corpo), para outro slot
## livre do corpo ou, sem espaço, para o chão ('sobrou'). Nada se perde nem se duplica.
func _vestir_mochila(i: int) -> bool:
	var peca: Dictionary = (slots[i] as Dictionary).duplicate(true)
	slots[i] = null
	var antiga: Dictionary = _abrir_mochila(peca)
	if not antiga.is_empty():
		var k2: int = _livre_no_corpo(i)
		if k2 >= 0:
			slots[k2] = antiga
		else:
			sobrou.emit(str(antiga["id"]), 1, Itens.extras(antiga))
	_conferir_equipado()
	mudou.emit()
	return true


## Veste uma peça que vem de FORA do inventário (chão ou contêiner), sem precisar de um espaço livre no meio.
## Hoje só a mochila (costas); as outras roupas entram por aqui quando existirem. 'antiga_fora' = a peça que estava
## vestida volta para quem chamou (que a põe onde a nova estava); senão vai para um espaço livre do corpo e, sem
## espaço, NADA muda. Devolve {"ok": bool, "antiga": Dictionary (a que saiu, com o conteúdo, se antiga_fora)}.
func vestir_de_fora(inst: Dictionary, raca: String = "human", forma: String = "human", antiga_fora: bool = true) -> Dictionary:
	var id: String = str(inst.get("id", ""))
	var enc: String = Itens.encaixe(id)
	if not pessoal or enc != "costas" or not eh_mochila(id) or not Itens.compativel(id, raca, forma):
		return {"ok": false, "antiga": {}}
	var tem_antiga: bool = not (acessorios.get("costas", {}) as Dictionary).is_empty()
	if tem_antiga and not antiga_fora and _livre_no_corpo() < 0:
		return {"ok": false, "antiga": {}}
	var peca: Dictionary = inst.duplicate(true)
	peca["quantidade"] = 1
	var antiga: Dictionary = _abrir_mochila(peca)
	if not antiga.is_empty() and not antiga_fora:
		slots[_livre_no_corpo()] = antiga
		antiga = {}
	_conferir_equipado()
	mudou.emit()
	return {"ok": true, "antiga": antiga}


## Põe a mochila 'peca' nas costas: fecha a que estava (devolvida com o conteúdo) e abre os slots da nova.
func _abrir_mochila(peca: Dictionary) -> Dictionary:
	var antiga: Dictionary = _guardar_mochila()
	var c: Array = peca.get("conteudo", []) as Array
	peca.erase("conteudo")
	tamanho = clampi(int(mochila(str(peca["id"])).get("slots", SLOTS_BASE)), SLOTS_BASE, SLOTS_MAX)
	slots.resize(tamanho)
	for k in range(SLOTS_BASE, tamanho):
		var y: Variant = c[k - SLOTS_BASE] if k - SLOTS_BASE < c.size() else null
		slots[k] = (y as Dictionary).duplicate(true) if y != null else null
	acessorios["costas"] = peca
	return antiga


## Fecha a mochila vestida: tira o conteúdo dos slots dela e devolve a instância com o "conteudo" ({} = nenhuma).
func _guardar_mochila() -> Dictionary:
	var peca: Dictionary = acessorios.get("costas", {})
	if peca.is_empty():
		return {}
	var inst: Dictionary = peca.duplicate(true)
	var c: Array = []
	for k in range(SLOTS_BASE, tamanho):
		c.append(slots[k])
	inst["conteudo"] = c
	acessorios["costas"] = {}
	tamanho = SLOTS_BASE
	slots.resize(tamanho)
	_conferir_equipado()
	return inst


## Tira a mochila vestida com o conteúdo dentro. para_chao = false: vai para um slot livre do corpo (sem espaço,
## não tira e devolve {}); true: devolve a instância para quem tem o corpo largar no chão. Devolve a instância.
func tirar_mochila(para_chao: bool, j: int = -1) -> Dictionary:
	if (acessorios.get("costas", {}) as Dictionary).is_empty():
		return {}
	var k: int = _livre_no_corpo(j)
	if not para_chao and k < 0:
		return {}
	var inst: Dictionary = _guardar_mochila()
	if not para_chao:
		slots[k] = inst
	mudou.emit()
	return inst


func _devolver(peca: Dictionary, j: int = -1) -> void:
	var id: String = str(peca["id"])
	var resto: int = colocar(j, id, 1, Itens.extras(peca)) if j >= 0 else Inventario.empilhar(slots, id, 1, Itens.extras(peca))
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
## 'qtd' (revisão 4 da 02.5B: fabricar em quantidade, 1..99): custo, devolução e espaço multiplicados; tudo ou nada.
func analisar_receita(id: String, origem: String = "", habilidades: Array = [], totem_ativo: bool = false, qtd: int = 1) -> Dictionary:
	qtd = clampi(qtd, 1, QTD_FABRICAR_MAX)
	var hab: String = ""
	var achou: bool = id == "totem"
	for r in Itens.receitas()["receitas"]:
		if str(r["id"]) == id:
			achou = true
			hab = str(r.get("hab", ""))
	var custo_un: Array = Itens.custo_receita(id, origem)
	var custo: Array = custo_un if qtd == 1 else custo_un.map(func(c: Array) -> Array: return [str(c[0]), int(c[1]) * qtd])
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
	elif id == "totem" and qtd > 1:
		motivo = "Só é possível ter um totem por jogador."
	elif hab != "" and not habilidades.has(hab):
		motivo = "Você ainda não sabe fazer isso."
	elif falta_algo:
		motivo = "Materiais insuficientes."
	else:
		var sim: Array = _copia()
		for c in custo:
			remover(str(c[0]), int(c[1]), sim)
		if empilhar(sim, id, qtd) > 0:
			motivo = "Inventário cheio! Libere um slot para fabricar." if qtd == 1 else "Sem espaço para %d unidades." % qtd
	var base: Array = Itens.custo_base(id) if qtd == 1 else Itens.custo_base(id).map(func(c: Array) -> Array: return [str(c[0]), int(c[1]) * qtd])
	return {"id": id, "qtd": qtd, "produz": qtd, "hab": hab, "custo_base": base, "custo": custo, "custo_unitario": custo_un,
		"espacos": ceili(float(qtd) / float(maxi(1, Itens.stack_max(id)))) if Itens.existe(id) else 1,
		"materiais": materiais, "devolve": devolve, "motivo": motivo, "pode": motivo == ""}


## Fabrica 'id' (2D): confere com analisar_receita() e, se pode, gasta o custo efetivo, põe o item (o totem com
## tier 0) e devolve os recipientes (garrafa vazia quando a receita gasta água limpa).
## Devolve "" se fabricou ou o aviso do 2D.
## 'qtd': fabrica tudo ou nada (a análise confere a quantidade inteira antes de gastar qualquer coisa).
func fabricar(id: String, origem: String = "", habilidades: Array = [], totem_ativo: bool = false, qtd: int = 1) -> String:
	var a: Dictionary = analisar_receita(id, origem, habilidades, totem_ativo, qtd)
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
	if pessoal:
		tamanho = SLOTS_BASE
		slots.resize(tamanho)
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
	var costas: Variant = (d.get("acessorios", {}) as Dictionary).get("costas", {})
	if pessoal:
		var idm: String = str((costas as Dictionary).get("id", "")) if costas is Dictionary else ""
		tamanho = clampi(int(mochila(idm).get("slots", SLOTS_BASE)), SLOTS_BASE, SLOTS_MAX) if Itens.existe(idm) else SLOTS_BASE
		slots.resize(tamanho)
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
