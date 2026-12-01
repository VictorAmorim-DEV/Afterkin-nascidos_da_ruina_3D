# Portado de: scripts/systems/dia_noite.gd (2D v2d-final). Só a lógica: a cor da luz, o sol e a lua ficam para o
# ciclo solar (M3D-02.6), e o alcance de visão, a neblina e o som para quando houver inimigos (M3D-03).
class_name Relogio
extends RefCounted
## Relógio do mundo: a ÚNICA contagem de tempo de jogo. Dia de 40 min reais (0,6 minuto de jogo por segundo,
## docs/DECISOES_DESIGN.md Q17) e seis fases (Q27). Ninguém conta horas por conta própria: quem precisa do tempo
## (necessidades, sono, doenças, infecção) escuta tempo_passou e recebe as horas que passaram.
## É do mundo, não de um jogador (regra do co-op). Quem faz o tempo andar é o nó TempoMundo.

## Passaram 'horas' de jogo. 'pulado' = avanço controlado (dormir, esperar, dev), sem o tempo correr quadro a quadro.
signal tempo_passou(horas: float, pulado: bool)
signal hora_mudou(hora: int, dia: int)
signal fase_mudou(fase: int, dia: int)
signal dia_mudou(dia: int)

enum Fase { MADRUGADA, AMANHECER, MANHA, TARDE, TARDEZINHA, NOITE }
const NOMES_FASE: Array[String] = ["MADRUGADA", "AMANHECER", "MANHÃ", "TARDE", "TARDEZINHA", "NOITE"]
## Hora em que cada fase começa (a madrugada começa à 0h).
const INICIO_FASE: Array[float] = [0.0, 5.0, 7.0, 12.0, 16.0, 19.0]
const MINUTOS_DIA: float = 1440.0

## O relógio do mundo em jogo (o TempoMundo o registra). null = nenhum mundo rodando.
static var do_mundo: Relogio = null

var minutos: float = 480.0                   ## hora atual em minutos (480 = 08:00)
var dia: int = 1
var minutos_por_segundo: float = 0.6         ## 1440 / 0,6 = 2400 s = dia de 40 min (valor do 2D)
var escala: float = 1.0                      ## multiplicador só para playtest e dev; o valor de jogo é 1
var pausado: bool = false

# Clima (valores do 2D)
var temp_media: float = 23.0                 ## °C
var temp_amplitude: float = 10.0             ## mínima ~13 °C às 2h, máxima ~33 °C às 14h


## O tempo real passou 'delta' segundos (chamado a cada quadro pelo TempoMundo).
func avancar_real(delta: float) -> void:
	if pausado or delta <= 0.0:
		return
	_passar(delta * minutos_por_segundo * escala, false)


## Avanço controlado: passa 'qtd_min' minutos de jogo de uma vez (vale mesmo pausado). Emite os mesmos eventos.
func avancar(qtd_min: float) -> void:
	_passar(qtd_min, true)


func avancar_horas(horas: float) -> void:
	avancar(horas * 60.0)


## Acerta a hora sem fazer o tempo passar (começo de partida, carregar save). Não emite eventos.
func definir(novo_dia: int, novos_minutos: float) -> void:
	dia = maxi(1, novo_dia)
	minutos = clampf(novos_minutos, 0.0, MINUTOS_DIA - 0.001)


## Minutos desde o começo do dia 1.
func total_minutos() -> float:
	return float(dia - 1) * MINUTOS_DIA + minutos


func hora() -> int:
	return int(minutos / 60.0)


## Fase do dia agora.
func fase() -> Fase:
	return Relogio.fase_na_hora(minutos / 60.0)


static func fase_na_hora(h: float) -> Fase:
	for i in range(INICIO_FASE.size() - 1, -1, -1):
		if h >= INICIO_FASE[i]:
			return i as Fase
	return Fase.MADRUGADA


func nome_fase() -> String:
	return NOMES_FASE[fase()]


## Noite para quem enxerga: antes das 6h ou a partir das 19h (como no 2D; não é o mesmo que as fases).
func eh_noite() -> bool:
	return minutos < 6.0 * 60.0 or minutos >= 19.0 * 60.0


## Temperatura do ar em °C: curva diária, mínima às 2h e máxima às 14h.
func temperatura() -> float:
	var h: float = minutos / 60.0
	return temp_media + temp_amplitude * cos(TAU * (h - 14.0) / 24.0)


## Calor de 0 (até 26 °C) a 1 (33 °C ou mais). A sede e o fôlego usam isto.
func calor() -> float:
	return clampf((temperatura() - 26.0) / 7.0, 0.0, 1.0)


func texto_relogio() -> String:
	return "DIA %d • %02d:%02d • %s • %d °C" % [dia, hora(), int(minutos) % 60, nome_fase(), roundi(temperatura())]


func para_dict() -> Dictionary:
	return {"dia": dia, "minutos": minutos}


func de_dict(d: Dictionary) -> void:
	definir(int(d.get("dia", 1)), float(d.get("minutos", 480.0)))


## Anda hora cheia por hora cheia: cada trecho vira um tempo_passou, e cada virada de hora emite hora_mudou
## (e dia_mudou / fase_mudou quando for o caso). A soma das horas emitidas é sempre igual ao tempo que passou.
func _passar(qtd_min: float, pulado: bool) -> void:
	var restante: float = qtd_min
	while restante > 0.0:
		var agora: float = total_minutos()
		var proxima: float = (floorf(agora / 60.0) + 1.0) * 60.0
		var passo: float = minf(restante, proxima - agora)
		var fase_antes: Fase = fase()
		restante -= passo
		var virou: bool = agora + passo >= proxima - 0.0001
		_definir_total(proxima if virou else agora + passo)
		tempo_passou.emit(passo / 60.0, pulado)
		if virou:
			if hora() == 0:
				dia_mudou.emit(dia)
			hora_mudou.emit(hora(), dia)
			if fase() != fase_antes:
				fase_mudou.emit(fase(), dia)


func _definir_total(t: float) -> void:
	dia = int(floorf(t / MINUTOS_DIA)) + 1
	minutos = t - float(dia - 1) * MINUTOS_DIA
