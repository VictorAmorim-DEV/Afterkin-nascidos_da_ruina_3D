# Portado de: scripts/player/player.gd (2D v2d-final): descansar_na_cama, levantar, dormir_na_cama,
# _passar_horas_dormindo e passar_tempo. A tela escura do 2D fica para o HUD (M3D-02.5).
class_name Sono
extends RefCounted
## Descanso e sono. NÃO conta tempo: dormir pede ao relógio do mundo (o único) que avance, e cada personagem
## recebe as horas por Relogio.tempo_passou, como sempre.
## MULTIPLAYER: quando e como o sono pode avançar o tempo de todos ainda não está decidido (pendência). Hoje,
## com um jogador, avançar_tempo() faz o que o 2D fazia: o relógio do mundo pula as horas.


## Deita para descansar: o tempo corre normal e o descanso volta 14 por hora. Devolve o aviso.
static func descansar(d: PersonagemDados, perigo: bool) -> String:
	if d.morto or d.dormindo:
		return ""
	if perigo:
		return "Não dá para relaxar com perigo por perto."
	d.descansando = true
	return "Você se deita para descansar. Mexa-se para levantar."


static func levantar(d: PersonagemDados) -> String:
	if not d.descansando:
		return ""
	d.descansando = false
	return "Você se levanta (%s)." % d.nome_cansaco().to_lower()


## Dorme 6–7 h de jogo: o relógio avança, a fome e a sede caem a 60%, doença e incubação seguem sem se resolver,
## e acorda com descanso 100 e fôlego cheio. Devolve o aviso.
static func dormir(d: PersonagemDados, relogio: Relogio, perigo: bool) -> String:
	var m: String = d.motivo_nao_dormir(perigo)
	if m != "" or d.morto:
		return m
	var r: Dictionary = RegrasSobrevivencia.secao("sono")
	var horas: float = lerpf(float(r["horas_min"]), float(r["horas_max"]), d.sortear())
	d.dormir()
	avancar_tempo(relogio, horas)
	d.acordar()
	var txt: String = "Você dormiu %d h %02d min." % [int(horas), int(fmod(horas, 1.0) * 60.0)]
	if relogio != null:
		txt += " " + relogio.texto_relogio()
	return txt


## Pede ao relógio do mundo que passe 'horas' (sono, cirurgia). Ver a nota de multiplayer acima.
static func avancar_tempo(relogio: Relogio, horas: float) -> void:
	if relogio != null and horas > 0.0:
		relogio.avancar_horas(horas)

