# Gera a trilha PROVISÓRIA do menu principal (M3D-02.5C1): ambiente sombrio composto e sintetizado do zero pelo projeto,
# sem amostras de terceiros (sem risco de direitos autorais).
# Rev. 2 (playtest de 07/12/2026: "não ouvi a trilha"): a rev. 1 tinha quase toda a energia abaixo de 200 Hz (drones de
# 55–110 Hz), que alto-falante de notebook não reproduz. Agora a música vive nos médios:
#   - harmonia em lá menor, acordes lentos (Am F Dm Em | Am F C E), timbre de pad quente com coro leve;
#   - melodia esparsa e solitária (notas de sino/piano distante), que muda ao longo do laço;
#   - vento na faixa média que sobe e desce; grave só de base; pulsação distante rara;
#   - reverberação por atrasos realimentados; laço de 96 s sem emenda (a cauda cruza com o começo).
# Rodar: python tools/menu/gerar_trilha_menu.py   (só biblioteca padrão; ~1 min; saída em assets/audio/musica/)
import math
import random
import struct
import wave

TAXA = 22050
DURACAO = 96.0
EMENDA = 4.0
SAIDA = "assets/audio/musica/menu_trilha_provisoria.wav"
TAB = 4096
random.seed(2026)

NOTAS = {"A1": 55.0, "E2": 82.41, "F2": 87.31, "G2": 98.0, "A2": 110.0, "C3": 130.81, "D3": 146.83, "E3": 164.81,
	"F3": 174.61, "G3": 196.0, "G#3": 207.65, "A3": 220.0, "B3": 246.94, "C4": 261.63, "D4": 293.66, "E4": 329.63,
	"F4": 349.23, "G4": 392.0, "A4": 440.0, "B4": 493.88, "C5": 523.25, "D5": 587.33, "E5": 659.25}
ACORDES = [  # (baixo, vozes do pad) — 12 s cada
	("A2", ["E3", "A3", "C4", "E4"]), ("F2", ["C3", "F3", "A3", "C4"]), ("D3", ["F3", "A3", "D4", "F4"]), ("E2", ["E3", "G3", "B3", "E4"]),
	("A2", ["E3", "A3", "C4", "E4"]), ("F2", ["C3", "F3", "A3", "E4"]), ("C3", ["E3", "G3", "C4", "E4"]), ("E2", ["E3", "G#3", "B3", "E4"]),
]
ESCALA_MEL = ["E4", "G4", "A4", "B4", "C5", "D5", "E5"]


def tabela(harm):
	return [sum(a * math.sin(2 * math.pi * h * i / TAB) for h, a in harm) for i in range(TAB)]


PAD = tabela([(1, 1.0), (2, 0.45), (3, 0.22), (4, 0.12), (5, 0.06)])
SINO = tabela([(1, 1.0), (2, 0.35), (3, 0.12), (4.2, 0.06)])


def env_acorde(t, ini, dur, ataque=2.5, solta=3.0):
	if t < ini or t > ini + dur + solta:
		return 0.0
	if t < ini + ataque:
		return (t - ini) / ataque
	if t <= ini + dur:
		return 1.0
	return 1.0 - (t - ini - dur) / solta


def main():
	n = int(TAXA * (DURACAO + EMENDA))
	seg = DURACAO / len(ACORDES)
	musica = [0.0] * n
	# --- pad e baixo, por acorde (só nas amostras em que soam) ---
	for k, (baixo, vozes) in enumerate(ACORDES):
		ini = k * seg
		a = int(ini * TAXA)
		b = min(n, int((ini + seg + 3.0) * TAXA))
		osc = []
		for v in vozes:
			for desaf in (0.9985, 1.0015):
				osc.append([NOTAS[v] * desaf, random.random() * TAB, 0.055])
		osc.append([NOTAS[baixo], 0.0, 0.05])
		osc.append([NOTAS[baixo] * 0.5, 0.0, 0.02])
		for i in range(a, b):
			t = i / TAXA
			e = env_acorde(t, ini, seg)
			if e <= 0.0:
				continue
			trem = 0.85 + 0.15 * math.sin(2 * math.pi * 0.13 * t + k)
			s = 0.0
			for o in osc:
				o[1] = (o[1] + o[0] * TAB / TAXA) % TAB
				s += o[2] * PAD[int(o[1])]
			musica[i] += s * e * trem
	# --- melodia esparsa (cada nota cabe no acorde do momento) ---
	t = 3.0
	while t < DURACAO - 2.0:
		k = int(t // seg)
		_, vozes = ACORDES[k]
		cands = [m for m in ESCALA_MEL if any(m[:-1] == v[:-1] for v in vozes)] or ESCALA_MEL
		nota = NOTAS[random.choice(cands)]
		forca = random.uniform(0.5, 1.0)
		a = int(t * TAXA)
		dur = int(4.5 * TAXA)
		fase = 0.0
		for j in range(dur):
			i = a + j
			if i >= n:
				break
			dt = j / TAXA
			env = min(1.0, dt * 200.0) * math.exp(-dt * 1.1)
			fase = (fase + nota * TAB / TAXA) % TAB
			musica[i] += 0.22 * forca * env * SINO[int(fase)]
		t += random.choice([2.5, 3.0, 4.0, 5.5, 7.0])
	# --- reverberação: quatro atrasos realimentados (tamanhos primos entre si) ---
	reverb = [0.0] * n
	for atraso, fb in ((0.0473, 0.72), (0.0571, 0.70), (0.0681, 0.68), (0.0797, 0.66)):
		d = int(atraso * TAXA)
		buf = [0.0] * n
		for i in range(n):
			buf[i] = musica[i] + (fb * buf[i - d] if i >= d else 0.0)
		for i in range(n):
			reverb[i] += buf[i] * 0.22
	eco = [0.0] * n
	d = int(0.41 * TAXA)
	for i in range(n):
		eco[i] = reverb[i] + (0.35 * eco[i - d] if i >= d else 0.0)
	# --- vento médio, grave de base e pulsação distante ---
	saida = [0.0] * n
	lp = bp = 0.0
	for i in range(n):
		t = i / TAXA
		tl = t % DURACAO
		abre = 0.5 + 0.5 * math.sin(2 * math.pi * 3 * tl / DURACAO) * math.sin(2 * math.pi * 0.07 * t)
		r = random.uniform(-1, 1)
		lp += 0.18 * (r - lp)            # ~700 Hz
		bp += 0.025 * (lp - bp)          # tira o grave do vento
		vento = (lp - bp) * (0.05 + 0.07 * abre)
		grave = 0.03 * math.sin(2 * math.pi * 55.0 * t) * (0.6 + 0.4 * math.sin(2 * math.pi * tl / DURACAO))
		puls = 0.0
		for p in (20.0, 68.0):
			dt = tl - p
			if 0.0 <= dt < 1.0:
				puls += math.exp(-dt * 7.0) * (0.25 * math.sin(2 * math.pi * 52.0 * dt) + 0.08 * math.sin(2 * math.pi * 140.0 * dt))
		saida[i] = musica[i] * 0.55 + eco[i] * 0.6 + vento + grave + puls
	laco = int(TAXA * DURACAO)
	cauda = int(TAXA * EMENDA)
	for i in range(cauda):
		m = i / cauda
		saida[i] = saida[i] * m + saida[laco + i] * (1.0 - m)
	saida = saida[:laco]
	rms = math.sqrt(sum(x * x for x in saida) / laco)
	pico = max(abs(x) for x in saida)
	ganho = min(0.126 / rms, 0.89 / pico)   # RMS ~ -18 dBFS, pico ≤ -1 dBFS
	with wave.open(SAIDA, "wb") as w:
		w.setnchannels(1)
		w.setsampwidth(2)
		w.setframerate(TAXA)
		w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, x * ganho)) * 32767)) for x in saida))
	print("ok:", SAIDA, laco, "amostras; RMS %.1f dBFS, pico %.1f dBFS" % (20 * math.log10(rms * ganho), 20 * math.log10(pico * ganho)))


if __name__ == "__main__":
	main()
