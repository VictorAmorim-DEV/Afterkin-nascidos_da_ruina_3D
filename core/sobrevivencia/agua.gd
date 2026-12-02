# Portado de: scripts/systems/agua.gd (2D v2d-final): a regra de beber da fonte e encher as garrafas.
# "Onde há água" deixou de vir do mapa: é o PontoAgua (mundo3d/interativos/), configurável depois pelo AWE.
class_name Agua
extends RefCounted
## Água doce (docs/DECISOES_DESIGN.md Q29). Poça: perto e muito contaminada; rio/lago: mais limpo, mas longe e
## exposto; mar: não serve. Encher garrafa dá água suja, que ainda arrisca disenteria: ferva numa fogueira.

const TIPOS: Array[String] = ["poca", "rio", "mar"]


static func chance(tipo: String) -> float:
	return RegrasSobrevivencia.num("agua", "chance_poca" if tipo == "poca" else "chance_rio")


static func texto(tipo: String, inv: Inventario) -> String:
	match tipo:
		"mar":
			return "Água salgada: não serve para beber"
		"poca":
			return "E — beber da poça" + _texto_garrafas(inv)
		"rio":
			return "E — beber água" + _texto_garrafas(inv)
	return ""


static func _texto_garrafas(inv: Inventario) -> String:
	var n: int = inv.contar("garrafa")
	return " e encher %d garrafa(s)" % n if n > 0 else ""


## Troca as garrafas vazias por água suja, no que couber (o que não couber volta a ser garrafa). Devolve quantas.
static func encher_garrafas(inv: Inventario) -> int:
	var n: int = inv.contar("garrafa")
	if n <= 0:
		return 0
	inv.remover("garrafa", n)
	var sobra: int = inv.adicionar_parcial("agua_suja", n)
	if sobra > 0:
		inv.adicionar_parcial("garrafa", sobra)
	return n - sobra


## E na fonte (2D): primeiro enche as garrafas, depois bebe um gole. Devolve true se algo aconteceu.
static func usar_fonte(d: PersonagemDados, tipo: String) -> bool:
	if tipo == "mar" or not TIPOS.has(tipo) or d.morto:
		return false
	var cheias: int = encher_garrafas(d.inventario)
	var extra: String = " Encheu %d garrafa(s) de água suja." % cheias if cheias > 0 else ""
	var poca: bool = tipo == "poca"
	if d.beber(RegrasSobrevivencia.num("agua", "gole"), chance(tipo), "água da poça" if poca else "água do rio", extra):
		return true
	return cheias > 0
