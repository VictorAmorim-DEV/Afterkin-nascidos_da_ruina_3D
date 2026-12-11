# Portado de: scripts/systems/sangue.gd (2D v2d-final), só a regra de beber (estagio, FONTES, EFEITO e o fim de
# beber). Achar o alvo, nocautear, raptar, arrastar, farejar e o crime de ferir uma pessoa dependem de corpos e NPCs:
# ficam para o M3D-03.
class_name Sangue
extends RefCounted
## Beber sangue: o jeito de ceder à infecção. Na Marca não dá; da Fome em diante dá força (e, da Sede em diante,
## velocidade) por algumas horas de jogo, e no Limiar segura a perda de vida. Cada gole adianta a infecção.
## Fontes: bicho (meio efeito, +1 h), corpo fresco (inteiro, +3 h) e pessoa viva (dobrado, +6 h).
## Fome +10 × fonte para todos; sede +10 × fonte só para o vampiro (valor provisório, C4). Não mexe no sol.


static func r() -> Dictionary:
	return RegrasSobrevivencia.secao("sangue")


## Estágio que vale para o sangue: o da infecção, 3 para o vampiro, -1 para quem não tem por que beber.
static func estagio(d: PersonagemDados) -> int:
	if d.raca == "vampire":
		return 3
	return Infeccao.estagio(d)


## Bebe da 'fonte' ("bicho", "corpo" ou "pessoa"). Devolve o aviso; "" se nem tentou (não precisa de sangue).
static func beber(d: PersonagemDados, fonte: String) -> String:
	var e: int = estagio(d)
	if e < 0 or d.morto:
		return ""
	if e == 0:
		return "Só de pensar, o estômago revira. Ainda não."
	var f: Dictionary = (r()["fontes"] as Dictionary).get(fonte, {}) as Dictionary
	if f.is_empty():
		return ""
	var mult: float = float(f["mult"])
	var ef: Array = (r()["efeito"] as Array)[e]
	d.sangue_forca = maxf(d.sangue_forca, minf(float(r()["forca_max"]), float(ef[0]) * mult))
	d.sangue_vel = maxf(d.sangue_vel, minf(float(r()["vel_max"]), float(ef[1]) * mult))
	d.sangue_t = maxf(d.sangue_t, float(ef[2]) * mult)
	d.vida = minf(d.vida_max, d.vida + float(r()["vida"]) * mult)
	d.fome = minf(100.0, d.fome + float(r()["fome"]) * mult)
	if d.raca == "vampire":                      # o sangue é a fome e a sede do vampiro (a água não serve mais)
		d.sede = minf(100.0, d.sede + float(r()["sede"]) * mult)
	var inf: Dictionary = Infeccao.entrada(d)
	if not inf.is_empty():
		inf["horas"] = maxf(0.01, float(inf["horas"]) - float(f["avanco_h"]))
	return {"bicho": "Você bebe o sangue. Pouco, mas a fraqueza passa.",
		"corpo": "Você bebe o sangue. Ainda está morno. A força volta inteira.",
		"pessoa": "Você crava os dentes e bebe o sangue. Nunca se sentiu tão forte."}[fonte]
