class_name EstadoHud
extends RefCounted
## O QUE a HUD mostra (M3D-02.5A), separado de COMO ela desenha: funções puras sobre o PersonagemDados, o Relogio
## e o Inventario. Não muda nada do jogo. Respeita as regras de conhecimento do 2D:
##  - doença em incubação não aparece (não se sente);
##  - a infecção mostra só o nome do estágio, sem porcentagem; estágio e horas só com a habilidade Diagnóstico;
##  - o vampiro não tem sede: no lugar da barra de sede entra a tolerância ao sol, e o efeito do sangue é condição.


## Barras básicas, na ordem oficial: vida, fome, sede (ou sol, no vampiro), fôlego, fadiga.
## Cada uma: {id, icone, cor, valor 0..1, critico, rotulo}.
static func barras(d: PersonagemDados) -> Array[Dictionary]:
	var b: Array[Dictionary] = []
	var vm: float = maxf(1.0, d.vida_max_atual())
	b.append({"id": "vida", "icone": "vida", "cor": TemaAfterkin.VIDA, "valor": d.vida / vm, "critico": d.vida / vm <= 0.25,
		"rotulo": "%d" % ceili(d.vida)})
	b.append({"id": "fome", "icone": "fome", "cor": TemaAfterkin.FOME, "valor": d.fome / 100.0, "critico": d.fome <= 15.0,
		"rotulo": "%d" % roundi(d.fome)})
	if d.raca == "vampire":
		var lim: float = RegrasSobrevivencia.num("sol", "limite_s")
		var resta: float = clampf(1.0 - d.sol / lim, 0.0, 1.0)
		b.append({"id": "sol", "icone": "sol", "cor": TemaAfterkin.SOL, "valor": resta, "critico": d.sol >= lim * 0.66,
			"rotulo": "%d" % roundi(resta * 100.0)})
	else:
		b.append({"id": "sede", "icone": "sede", "cor": TemaAfterkin.SEDE, "valor": d.sede / 100.0, "critico": d.sede <= 15.0,
			"rotulo": "%d" % roundi(d.sede)})
	b.append({"id": "folego", "icone": "folego", "cor": TemaAfterkin.FOLEGO, "valor": d.stamina / maxf(1.0, d.stamina_max),
		"critico": d.exausto, "rotulo": "%d" % roundi(d.stamina)})
	b.append({"id": "fadiga", "icone": "fadiga", "cor": TemaAfterkin.FADIGA, "valor": d.descanso / 100.0, "critico": d.descanso <= 20.0,
		"rotulo": "%d" % roundi(d.descanso)})
	return b


## Condições visíveis agora (canto superior direito). Cada uma: {id, icone, cor, texto}.
static func condicoes(d: PersonagemDados) -> Array[Dictionary]:
	var c: Array[Dictionary] = []
	var diag: bool = d.tem_habilidade("diagnostico")
	for x in Condicoes.ativas(d):              # uma linha por condição ativa (C4: várias coexistem)
		var horas: String = " · %dh" % maxi(0, ceili(float(x["horas"]))) if diag else ""
		var e: int = Condicoes.estagio(x)
		if Condicoes.categoria(x) == Condicoes.INFECCAO:
			c.append({"id": "infeccao", "icone": "infeccao", "cor": TemaAfterkin.ALERTA,
				"texto": "Infecção — %s%s" % [Infeccao.nome_estagio(e).capitalize(), (" · estágio %d" % e + horas) if diag else ""]})
		else:
			c.append({"id": "doenca:" + str(x["tipo"]), "icone": "doenca", "cor": TemaAfterkin.DOENCA,
				"texto": str(x["tipo"]) + ((" · estágio %d" % e + horas) if diag else "")})
	if d.sequela_h > 0.0:
		c.append({"id": "sequela", "icone": "sequela", "cor": TemaAfterkin.VIDA, "texto": "Sequela do tratamento"})
	if d.sangue_t > 0.0:
		var t: String = "Sangue: força +%d%%" % roundi(d.sangue_forca * 100.0)
		if d.sangue_vel > 0.0:
			t += ", velocidade +%d%%" % roundi(d.sangue_vel * 100.0)
		c.append({"id": "sangue", "icone": "sangue", "cor": TemaAfterkin.SANGUE, "texto": t})
	if d.exposto_ao_sol():
		var queima: bool = d.sol > RegrasSobrevivencia.num("sol", "limite_s")
		c.append({"id": "sol", "icone": "sol", "cor": TemaAfterkin.ALERTA if queima else TemaAfterkin.SOL,
			"texto": "Queimando ao sol" if queima else "Exposto ao sol"})
	if d.aquecido:
		c.append({"id": "aquecido", "icone": "aquecido", "cor": TemaAfterkin.CALOR, "texto": "Aquecido"})
	if d.exausto:
		c.append({"id": "exausto", "icone": "exausto", "cor": TemaAfterkin.FOLEGO, "texto": "Exausto"})
	if d.fome <= 0.0:
		c.append({"id": "faminto", "icone": "fome", "cor": TemaAfterkin.ALERTA, "texto": "Faminto"})
	if d.raca != "vampire" and d.sede <= 0.0:
		c.append({"id": "desidratado", "icone": "sede", "cor": TemaAfterkin.ALERTA, "texto": "Desidratado"})
	if d.carga > 0.0:
		c.append({"id": "sobrecarga", "icone": "sobrecarga", "cor": TemaAfterkin.DESTAQUE, "texto": "Sobrecarga"})
	if d.forma_rato():
		c.append({"id": "rato", "icone": "rato", "cor": TemaAfterkin.TEXTO, "texto": "Forma de rato"})
	if d.dormindo or d.descansando:
		c.append({"id": "cama", "icone": "cama", "cor": TemaAfterkin.FADIGA, "texto": "Dormindo" if d.dormindo else "Descansando"})
	return c


## Relógio: {icone da fase, "Dia N", "HH:MM", nome da fase}.
static func relogio(r: Relogio) -> Dictionary:
	if r == null:
		return {"icone": "fase_2", "dia": "Dia —", "hora": "--:--", "fase": ""}
	var f: int = int(r.fase())
	return {"icone": "fase_%d" % f, "dia": "Dia %d" % r.dia, "hora": "%02d:%02d" % [r.hora(), int(r.minutos) % 60],
		"fase": Relogio.NOMES_FASE[f].capitalize()}


## Temperatura sentida (ambiente + o calor acumulado da fogueira, que já sobe e desce aos poucos).
static func temperatura(d: PersonagemDados) -> String:
	return "%d °C" % roundi(d.temperatura_sentida)


## Equipamento da mão: {id, nome, icone, municao}. "municao" só aparece para arma que usa munição: carregada fica
## "–" até existir o carregador (M3D-03) e a disponível é a contagem real na mochila.
static func equipamento(d: PersonagemDados) -> Dictionary:
	var id: String = d.inventario.id_equipado()
	if id == "":
		return {"id": "", "nome": "Mãos livres", "icone": null, "municao": ""}
	var mun: String = ""
	if id == "pistola":
		mun = "– / %d" % d.inventario.contar("municao")
	return {"id": id, "nome": Itens.nome(id), "icone": Itens.icone(id), "municao": mun}


# --- minimapa e bússola ---

## Giro (rad, em Y) de uma câmera: 0 = olhando para o norte (-Z). Mesmo padrão do CameraRig e do Jogador.face.
static func giro_da_camera(cam: Camera3D) -> float:
	if cam == null:
		return 0.0
	var f: Vector3 = -cam.global_basis.z
	return atan2(-f.x, -f.z)


## Converte um deslocamento no chão (x, z em metros, a partir do jogador) para a tela do minimapa, com a frente da
## câmera para cima. Norte do mundo = -Z, leste = +X.
static func para_tela(rel_xz: Vector2, giro: float, px_por_m: float) -> Vector2:
	return rel_xz.rotated(giro) * px_por_m


## Direção na tela (unitária) de um rumo do mundo. 0 = norte, PI/2 = leste (sentido horário visto de cima).
static func rumo_na_tela(rumo: float, giro: float) -> Vector2:
	return Vector2(sin(rumo), -cos(rumo)).rotated(giro)
