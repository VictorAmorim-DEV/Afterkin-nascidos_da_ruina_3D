# Portado de: scripts/world/fogueira.gd (2D v2d-final): ferver água e "ao lado". Revisão 2 da 02.4 (pedido do
# Victor): combustível, ignição, apagar/reacender e aquecer, com valores experimentais (Fogo, regras.json).
class_name FogueiraDados
extends RefCounted
## Estado do FOGO de uma fogueira: aceso ou não, combustível guardado e a tarefa em andamento (acender, ferver).
## A ESTRUTURA (lugar, origem mapa/partida, ser da comunidade) fica no nó Fogueira3D e não some quando apaga.
## O combustível só é gasto aceso, no relógio do mundo. É do mundo (regra do co-op): qualquer um usa.
## 'infinita' = fogueira da comunidade: sempre acesa, sem gastar, não se apaga na mão.

signal acendeu
signal apagou

var acesa: bool = false
var combustivel_h: float = 0.0
var infinita: bool = false
var tarefa: String = ""                      ## "", "acender" ou "ferver" (segundos reais com alguém ao lado)
var t_tarefa: float = 0.0
var quem: PersonagemDados = null             ## quem está acendendo ou fervendo (a mochila é a dele)
var acendedor: String = ""                   ## id do acendedor em uso


static func da_comunidade() -> FogueiraDados:
	var f := FogueiraDados.new()
	f.infinita = true
	f.acesa = true
	return f


## Recém-montada pelo jogador (item "fogueira"): apagada, com a lenha que vem nela (proposta: 3 h, o que o 2D durava).
static func montada() -> FogueiraDados:
	var f := FogueiraDados.new()
	f.combustivel_h = float(Fogo.r()["combustivel_inicial_h"])
	return f


# --- relógio do mundo ---

func passar_horas(h: float) -> void:
	if not acesa or infinita:
		return
	combustivel_h -= h
	if combustivel_h <= 0.0:
		combustivel_h = 0.0
		_apagar()


func intensidade() -> float:
	if not acesa:
		return 0.0
	return 1.0 if infinita else clampf(combustivel_h / 0.5, 0.3, 1.0)


func aquece() -> bool:
	return acesa


## °C que esta fogueira soma a quem está a 'dist' m: máximo até 0,5 m, caindo em linha reta até 0 aos 2,5 m.
func influencia_termica(dist: float) -> float:
	if not acesa:
		return 0.0
	var r: Dictionary = Fogo.r()
	var r0: float = float(r["raio_calor_maximo_m"])
	var r1: float = float(r["raio_aquecer_m"])
	return float(r["aquecer_max_c"]) * clampf((r1 - dist) / (r1 - r0), 0.0, 1.0)


# --- ações ---

## Põe 1 do combustível do slot 'i' de 'd' (acesa ou apagada). Devolve o aviso.
func abastecer(d: PersonagemDados, i: int) -> String:
	if infinita:
		return "Esta fogueira é cuidada pela comunidade."
	var x: Variant = d.inventario.slots[i] if i >= 0 and i < d.inventario.tamanho else null
	if x == null or Fogo.horas_combustivel(str(x["id"])) <= 0.0:
		return "Isso não serve de combustível."
	var id: String = str(x["id"])
	var h: float = Fogo.horas_combustivel(id)
	var cap: float = float(Fogo.r()["capacidade_h"])
	if combustivel_h + h > cap + 0.0001:
		return "A fogueira já está cheia (%s de %s): não cabe %s." % [Fogo.texto_horas(combustivel_h), Fogo.texto_horas(cap), Itens.nome(id).to_lower()]
	d.inventario.retirar(i, 1)
	combustivel_h += h
	return "Você pôs %s na fogueira (+%s). Combustível: %s." % [Itens.nome(id).to_lower(), Fogo.texto_horas(h), Fogo.texto_horas(combustivel_h)]


## Por que não dá para acender com 'id_acendedor' ("" = dá).
func motivo_nao_acender(d: PersonagemDados, id_acendedor: String) -> String:
	if acesa:
		return "A fogueira já está acesa."
	if tarefa != "":
		return "Alguém já está mexendo na fogueira."
	if combustivel_h <= 0.0:
		return "Sem combustível: ponha folhas, galhos ou lenha antes de acender."
	if Fogo.acendedor(id_acendedor).is_empty() or Fogo.slot_acendedor(d.inventario, id_acendedor) < 0:
		return "Você precisa de um isqueiro ou de uma broca manual."
	return ""


func comecar_acender(d: PersonagemDados, id_acendedor: String) -> String:
	var m: String = motivo_nao_acender(d, id_acendedor)
	if m != "":
		return m
	_comecar("acender", d)
	acendedor = id_acendedor
	return "Você tenta acender com %s. Fique perto." % Itens.nome(id_acendedor).to_lower() if float(Fogo.acendedor(id_acendedor)["tempo_s"]) > 3.0 \
		else "Você acende o isqueiro..."


## Apaga na mão: o combustível que resta fica guardado.
func apagar() -> String:
	if infinita:
		return "Esta fogueira é cuidada pela comunidade."
	if not acesa:
		return "A fogueira já está apagada."
	_apagar()
	return "Você apagou a fogueira. Sobrou %s de combustível." % Fogo.texto_horas(combustivel_h)


func comecar_ferver(d: PersonagemDados) -> String:
	if not acesa or tarefa != "" or d.inventario.contar("agua_suja") <= 0:
		return ""
	_comecar("ferver", d)
	return "Você pôs a água para ferver. Fique perto: o fogo e a panela fazem barulho."


## Segundos reais com 'perto' = quem faz a tarefa está ao lado. 'largar' (id, qtd, extra) põe no chão o que
## não couber; sem ele, a fervura para (nada se perde). Devolve o aviso.
func passo(delta: float, perto: bool, largar: Callable = Callable()) -> String:
	if tarefa == "" or quem == null:
		return ""
	if not perto:
		var era: String = tarefa
		_parar()
		return "Você se afastou da fogueira e %s parou." % ("a fervura" if era == "ferver" else "o fogo não pegou")
	t_tarefa += delta
	if tarefa == "acender":
		return _passo_acender()
	return _passo_ferver(largar)


func _passo_acender() -> String:
	if t_tarefa < float(Fogo.acendedor(acendedor)["tempo_s"]):
		return ""
	var i: int = Fogo.slot_acendedor(quem.inventario, acendedor)
	if i < 0 or combustivel_h <= 0.0:
		_parar()
		return "Não deu para acender."
	var extra: String = Fogo.gastar_acendedor(quem.inventario, i)
	_parar()
	acesa = true
	acendeu.emit()
	return "O fogo pegou." + extra


func _passo_ferver(largar: Callable) -> String:
	var inv: Inventario = quem.inventario
	if not acesa or inv.contar("agua_suja") <= 0:
		_parar()
		return ""
	if t_tarefa < float(Fogo.r()["ferver_s"]):
		return ""
	t_tarefa = 0.0
	var i: int = FogueiraDados._slot_de(inv, "agua_suja")
	var cabe: bool = inv.cabe_ao_trocar(i, 1, "agua_limpa", 1)
	if not cabe and not largar.is_valid():
		_parar()
		return "Mochila cheia: não há onde guardar a água fervida."
	inv.retirar(i, 1)
	var sobra: int = inv.adicionar_parcial("agua_limpa", 1)
	var msg: String = ""
	if sobra > 0:
		largar.call("agua_limpa", sobra, {})
		msg = "Sem espaço: a água fervida ficou no chão. "
	if inv.contar("agua_suja") <= 0:
		_parar()
		return msg + "A água ferveu: agora é água limpa."
	return msg


func texto(d: PersonagemDados) -> String:
	if tarefa == "acender":
		return "Acendendo... %d%%" % roundi(t_tarefa / float(Fogo.acendedor(acendedor)["tempo_s"]) * 100.0)
	if tarefa == "ferver":
		return "Fervendo água... (%d garrafa(s) restantes)" % (quem.inventario.contar("agua_suja") if quem != null else 0)
	if infinita:
		var n: int = d.inventario.contar("agua_suja")
		return "E — ferver água suja (%d garrafa(s))" % n if n > 0 else ""
	if acesa:
		return "E — fogueira acesa (%s de combustível)" % Fogo.texto_horas(combustivel_h)
	return "E — fogueira apagada (%s)" % (Fogo.texto_horas(combustivel_h) + " de combustível" if combustivel_h > 0.0 else "sem combustível")


func _comecar(t: String, d: PersonagemDados) -> void:
	tarefa = t
	t_tarefa = 0.0
	quem = d


func _parar() -> void:
	tarefa = ""
	t_tarefa = 0.0
	quem = null
	acendedor = ""


func _apagar() -> void:
	acesa = false
	if tarefa == "ferver":
		_parar()
	apagou.emit()


static func _slot_de(inv: Inventario, id: String) -> int:
	for i in range(inv.tamanho - 1, -1, -1):
		if inv.slots[i] != null and str(inv.slots[i]["id"]) == id:
			return i
	return -1


## Estado do fogo para o save (02.5) e para o AWE. A tarefa em andamento não vai.
func para_dict() -> Dictionary:
	return {"acesa": acesa, "combustivel_h": combustivel_h, "infinita": infinita}


func de_dict(dd: Dictionary) -> void:
	acesa = bool(dd.get("acesa", false))
	combustivel_h = maxf(0.0, float(dd.get("combustivel_h", 0.0)))
	infinita = bool(dd.get("infinita", false))
	_parar()
