extends "res://tests/util/teste_base.gd"
## C4 (11/12/2026): condições de saúde modulares (Condicoes). Várias condições coexistem, cada uma com o seu prazo;
## reaplicar não duplica; tirar uma não mexe nas outras; efeitos combinados pelo pior de cada tipo (com uma só,
## igual a antes); incubação, transformação e tratamentos preservados; fins sem disparo duplo; migração do save
## antigo ("doenca", uma só) para a lista. Sangue do vampiro: fome e sede (C4, playtest).

var _sempre: Callable = func() -> float: return 0.0     ## qualquer chance acontece
var _nunca: Callable = func() -> float: return 0.999    ## nenhuma chance acontece


func rodar() -> void:
	_coexistencia()
	_progressao()
	_combinacao()
	_tratamentos()
	_incubacao()
	_terminais()
	_migracao()
	_sangue()


func _novo() -> PersonagemDados:
	var d := PersonagemDados.new()
	d.inventario.slots.fill(null)
	d.sorteador = _nunca
	return d


func _horas(d: PersonagemDados, tipo: String) -> float:
	return float(Condicoes.de(d, tipo).get("horas", -1.0))


func _coexistencia() -> void:
	var d := _novo()
	var r1: int = Condicoes.aplicar(d, "Leptospirose")
	var r2: int = Condicoes.aplicar(d, "Disenteria")
	checa(r1 == Condicoes.Resultado.APLICADA and r2 == Condicoes.Resultado.APLICADA and d.condicoes.size() == 2
		and Condicoes.tem(d, "Leptospirose") and Condicoes.tem(d, "Disenteria"), "duas doenças comuns coexistem")
	Infeccao.morder(d)
	checa(Infeccao.ativa(d) and d.condicoes.size() == 3 and Condicoes.tem(d, "Disenteria"), "doença comum + infecção vampírica coexistem (mordida não apaga a doença)")
	var inv := _novo()
	Infeccao.morder(inv)
	Condicoes.aplicar(inv, "Febre da carniça")
	checa(Infeccao.ativa(inv) and Condicoes.tem(inv, "Febre da carniça") and inv.condicoes[0]["tipo"] == Infeccao.tipo(),
		"ordem inversa (infecção antes, doença depois): as duas ficam, na ordem em que vieram")
	var h: float = _horas(d, "Leptospirose")
	d.passar_horas(5.0, true)
	var h2: float = _horas(d, "Leptospirose")
	var r3: int = Condicoes.aplicar(d, "Leptospirose")
	checa(r3 == Condicoes.Resultado.JA_ATIVA and is_equal_approx(_horas(d, "Leptospirose"), h2) and h2 < h and d.condicoes.size() == 3,
		"reaplicar a mesma doença: não duplica nem reinicia o prazo")
	var c := _novo()
	c.sorteador = _sempre
	Condicoes.aplicar(c, "Leptospirose")
	c.passar_horas(10.0, true)
	var antes: float = _horas(c, "Leptospirose")
	var pegou: bool = Doencas.infectar(c, "rat")
	checa(not pegou and is_equal_approx(_horas(c, "Leptospirose"), antes) and c.condicoes.size() == 1,
		"nova mordida de rato com leptospirose ativa: não pega de novo nem zera o prazo")
	var hi: float = _horas(d, Infeccao.tipo())
	Infeccao.morder(d)
	checa(perto(_horas(d, Infeccao.tipo()), hi - 6.0, 0.01) and d.condicoes.size() == 3, "infecção reaplicada segue a regra dela (+6 h), sem duplicar")
	var v := _novo()
	v.definir_raca("vampire", false)
	checa(Condicoes.aplicar(v, Infeccao.tipo()) == Condicoes.Resultado.INCOMPATIVEL and Condicoes.motivo_incompativel(v, Infeccao.tipo()).contains("vampiro")
		and Condicoes.aplicar(v, "Disenteria") == Condicoes.Resultado.APLICADA, "incompatível só por regra explícita: vampiro não pega a infecção vampírica")
	checa(Condicoes.aplicar(d, "Peste inventada") == Condicoes.Resultado.INCOMPATIVEL and d.condicoes.size() == 3, "tipo desconhecido não entra")


func _progressao() -> void:
	var d := _novo()
	Condicoes.aplicar(d, "Disenteria")
	Condicoes.aplicar(d, "Leptospirose")
	d.passar_horas(1.0, true)
	var dis: Dictionary = Condicoes.de(d, "Disenteria")
	var lep: Dictionary = Condicoes.de(d, "Leptospirose")
	checa(perto(float(dis["horas"]), 35.0, 0.01) and perto(float(lep["horas"]), 47.0, 0.01) and int(dis["estagio"]) == 1 and int(lep["estagio"]) == 0,
		"cada doença anda no seu prazo e no seu estágio (disenteria 1 h → estágio 1; leptospirose ainda 0)")
	Condicoes.remover(d, "Disenteria")
	d.passar_horas(11.0, true)
	checa(not Condicoes.tem(d, "Disenteria") and perto(float(lep["horas"]), 36.0, 0.01) and int(lep["estagio"]) == 1,
		"remover uma não mexe na outra, que continua de onde estava")
	var s := _novo()
	Condicoes.aplicar(s, "Disenteria")
	Condicoes.aplicar(s, "Febre da carniça")
	Condicoes.de(s, "Disenteria")["horas"] = 1.0
	Condicoes.de(s, "Febre da carniça")["horas"] = 1.0
	s.dormindo = true
	s.passar_horas(5.0, false)
	s.dormindo = false
	checa(s.condicoes.size() == 2 and not s.morto, "dormindo, as duas andam mas nenhuma se resolve (piso de cada uma)")


func _combinacao() -> void:
	var d := _novo()
	Condicoes.aplicar(d, "Leptospirose")
	var so: Array = []
	for i in 5:
		so.append(d.sintoma(i))
	var lep: Dictionary = Condicoes.de(d, "Leptospirose")
	var igual: bool = true
	for i in 5:
		igual = igual and is_equal_approx(float(so[i]), Doencas.sintoma_de(lep, i))
	checa(igual, "uma condição só: os sintomas são exatamente os dela (comportamento de antes)")
	lep["horas"] = 5.0
	lep["estagio"] = 3.0                         # leptospirose grave: 0.45 · 0.85 · 1.3 · 0.12 · 1.3
	Condicoes.aplicar(d, "Disenteria")
	var dis: Dictionary = Condicoes.de(d, "Disenteria")
	dis["estagio"] = 2.0                         # disenteria: 0.8 · 0.95 · 1.1 · 0 · 2.0
	checa(perto(d.sintoma(0), 0.45, 0.001) and perto(d.sintoma(1), 0.85, 0.001) and perto(d.sintoma(2), 1.3, 0.001)
		and perto(d.sintoma(3), 0.12, 0.001) and perto(d.sintoma(4), 2.0, 0.001),
		"duas condições: vale o pior de cada efeito, sem multiplicar (fôlego 0,45, veloc. 0,85, fome 1,3, vida 0,12/s, sede 2,0)")
	Condicoes.limpar(d)
	checa(perto(d.sintoma(0), 1.0, 0.0001) and perto(d.sintoma(3), 0.0, 0.0001), "sem condição: neutro")
	var t := _novo()
	Condicoes.aplicar(t, "Disenteria")
	Infeccao.morder(t)
	var txt: String = Condicoes.texto(t)
	checa(txt.contains("Disenteria") and txt.contains("Infecção vampírica") and not txt.contains("estágio"),
		"o texto de saúde lista as duas; sem Diagnóstico, sem estágio nem horas")
	t.habilidades.append("diagnostico")
	checa(Condicoes.texto(t).count("estágio") == 2, "com Diagnóstico, estágio e horas de cada uma")


func _tratamentos() -> void:
	# antibiótico cura a doença comum e deixa a infecção
	var a := _novo()
	a.inventario.adicionar_parcial("antibiotico", 1)
	Infeccao.morder(a)
	Condicoes.aplicar(a, "Disenteria")
	UsoItens.usar(a, _slot(a, "antibiotico"))
	checa(not Condicoes.tem(a, "Disenteria") and Infeccao.ativa(a) and perto(_horas(a, Infeccao.tipo()), 48.0, 0.01),
		"antibiótico com disenteria + infecção: cura a disenteria, a infecção fica intacta")
	# alvo: a doença comum mais perto do fim
	var b := _novo()
	b.inventario.adicionar_parcial("antibiotico", 1)
	Condicoes.aplicar(b, "Disenteria")
	Condicoes.aplicar(b, "Febre da carniça")
	Condicoes.de(b, "Febre da carniça")["horas"] = 3.0
	UsoItens.usar(b, _slot(b, "antibiotico"))
	checa(not Condicoes.tem(b, "Febre da carniça") and Condicoes.tem(b, "Disenteria"), "duas doenças: a dose age na mais perto do fim (regra provisória)")
	# só a infecção: o antibiótico retarda, como antes
	var r := _novo()
	r.inventario.adicionar_parcial("antibiotico", 1)
	Infeccao.morder(r)
	Condicoes.de(r, Infeccao.tipo())["horas"] = 40.0
	UsoItens.usar(r, _slot(r, "antibiotico"))
	checa(perto(_horas(r, Infeccao.tipo()), 46.0, 0.01), "só a infecção: antibiótico retarda +6 h (como antes)")
	# antídoto cura a infecção e deixa a doença
	var x := _novo()
	x.inventario.adicionar_parcial("antidoto", 1)
	Condicoes.aplicar(x, "Leptospirose")
	Infeccao.morder(x)
	x.sol = 5.0
	UsoItens.usar(x, _slot(x, "antidoto"))
	checa(not Infeccao.ativa(x) and Condicoes.tem(x, "Leptospirose") and x.sol == 0.0, "antídoto: cura a infecção (e o sol), a leptospirose fica")
	# soro de contenção segura só a infecção; soro caseiro corta só a disenteria
	var s := _novo()
	s.inventario.adicionar_parcial("soro_contencao", 1)
	s.inventario.adicionar_parcial("soro", 1)
	Infeccao.morder(s)
	Condicoes.aplicar(s, "Disenteria")
	Condicoes.de(s, "Disenteria")["horas"] = 20.0
	s.sede = 50.0
	UsoItens.usar(s, _slot(s, "soro_contencao"))
	UsoItens.usar(s, _slot(s, "soro"), {"largar": func(_i: String, _q: int, _e: Dictionary) -> void: pass})
	s.passar_horas(2.0, true)
	checa(perto(_horas(s, Infeccao.tipo()), 48.0, 0.01) and perto(float(Condicoes.de(s, Infeccao.tipo())["pausa_h"]), 4.0, 0.01)
		and perto(_horas(s, "Disenteria"), 8.0, 0.01), "soro de contenção segura só a infecção; soro caseiro corta só a disenteria")
	# o antibiótico recusa quando só sobra a infecção no Limiar
	var l := _novo()
	l.inventario.adicionar_parcial("antibiotico", 1)
	Infeccao.morder(l)
	Condicoes.de(l, Infeccao.tipo())["horas"] = 2.0
	checa(not bool(UsoItens.avaliar(l, _slot(l, "antibiotico"))["pode"]), "antibiótico recusado com só a infecção no Limiar (como antes)")
	Condicoes.aplicar(l, "Disenteria")
	checa(bool(UsoItens.avaliar(l, _slot(l, "antibiotico"))["pode"]), "com uma doença comum ao lado, o antibiótico serve para ela")


func _incubacao() -> void:
	var d := _novo()
	Condicoes.aplicar(d, "Leptospirose")
	d.incubacao_h = 2.0
	d.passar_horas(3.0, false)                  # tempo pulado não deixa nada se resolver (piso): aqui é tempo normal
	checa(Condicoes.tem(d, "Disenteria") and Condicoes.tem(d, "Leptospirose") and d.incubacao_h < 0.0 and perto(_horas(d, "Disenteria"), 36.0, 0.01),
		"a incubação traz a disenteria ao lado da leptospirose (começando do zero)")
	var e := _novo()
	Condicoes.aplicar(e, "Disenteria")
	var h: float = _horas(e, "Disenteria")
	e.incubacao_h = 1.0
	e.passar_horas(2.0, false)
	checa(e.condicoes.size() == 1 and e.incubacao_h < 0.0 and perto(_horas(e, "Disenteria"), h - 2.0, 0.01),
		"com disenteria ativa, a incubação acaba sem duplicar nem reiniciar")
	var b := _novo()
	b.sorteador = _sempre
	Condicoes.aplicar(b, "Leptospirose")
	b.sede = 50.0
	b.beber(10.0, 0.5, "poça")
	checa(b.incubacao_h > 0.0, "beber água suja com outra doença ativa também pode incubar disenteria")
	var c := _novo()
	c.sorteador = _sempre
	Condicoes.aplicar(c, "Disenteria")
	c.sede = 50.0
	c.beber(10.0, 0.5, "poça")
	checa(c.incubacao_h < 0.0, "com disenteria ativa, não incuba outra")


func _terminais() -> void:
	# transformação: o fim da infecção avisa uma vez só e ela fica no Limiar
	var d := _novo()
	Condicoes.aplicar(d, "Disenteria")
	Infeccao.morder(d)
	var fins: Array[int] = [0]
	d.infeccao_completa.connect(func() -> void: fins[0] += 1)
	Condicoes.de(d, Infeccao.tipo())["horas"] = 0.5
	d.passar_horas(1.0, false)
	d.passar_horas(1.0, false)
	d.passar_horas(1.0, false)
	checa(fins[0] == 1 and Infeccao.ativa(d) and Infeccao.no_limiar(d) and Condicoes.tem(d, "Disenteria") and not d.morto,
		"fim da infecção: um aviso só (não a cada passo), fica no Limiar; a disenteria continua (%d)" % fins[0])
	# duas doenças fatais acabam no mesmo passo: morre uma vez, pela primeira que veio
	var m := _novo()
	Condicoes.aplicar(m, "Febre da carniça")
	Condicoes.aplicar(m, "Leptospirose")
	m.sorteador = _sempre
	Condicoes.de(m, "Febre da carniça")["horas"] = 0.5
	Condicoes.de(m, "Leptospirose")["horas"] = 0.5
	var mortes: Array[String] = []
	m.morreu.connect(func(c: String) -> void: mortes.append(c))
	m.passar_horas(1.0, false)
	checa(m.morto and mortes.size() == 1 and mortes[0] == "de febre da carniça" and Condicoes.tem(m, "Leptospirose"),
		"dois fins fatais no mesmo passo: uma morte só, pela primeira condição; a outra não dispara %s" % str(mortes))
	# doença fatal e fim da infecção no mesmo passo: a ordem de aplicação decide; morto não se transforma
	var t := _novo()
	t.sorteador = _sempre
	Condicoes.aplicar(t, "Febre da carniça")
	Infeccao.morder(t)
	Condicoes.de(t, "Febre da carniça")["horas"] = 0.5
	Condicoes.de(t, Infeccao.tipo())["horas"] = 0.5
	var tf: Array[int] = [0]
	t.infeccao_completa.connect(func() -> void: tf[0] += 1)
	t.passar_horas(1.0, false)
	var u := _novo()
	u.sorteador = _sempre
	Infeccao.morder(u)
	Condicoes.aplicar(u, "Febre da carniça")
	Condicoes.de(u, "Febre da carniça")["horas"] = 0.5
	Condicoes.de(u, Infeccao.tipo())["horas"] = 0.5
	var uf: Array[int] = [0]
	u.infeccao_completa.connect(func() -> void: uf[0] += 1)
	u.passar_horas(1.0, false)
	checa(t.morto and tf[0] == 0 and u.morto and uf[0] == 1, "fins simultâneos: na ordem em que as condições vieram; depois da morte nada mais dispara")
	# uma doença acaba e resiste, a outra segue
	var r := _novo()
	Condicoes.aplicar(r, "Disenteria")
	Condicoes.aplicar(r, "Leptospirose")
	Condicoes.de(r, "Disenteria")["horas"] = 0.5
	r.passar_horas(1.0, false)
	checa(not r.morto and not Condicoes.tem(r, "Disenteria") and Condicoes.tem(r, "Leptospirose"), "a disenteria passa sozinha e a leptospirose segue")
	var inv := _novo()
	inv.dev_invencivel = true
	inv.sorteador = _sempre
	Condicoes.aplicar(inv, "Febre da carniça")
	Condicoes.de(inv, "Febre da carniça")["horas"] = 0.5
	inv.passar_horas(1.0, false)
	checa(not inv.morto and not Condicoes.tem(inv, "Febre da carniça"), "trava DEV invencível: o fim fatal não mata (preservada)")


func _migracao() -> void:
	var antigo := _novo()
	antigo.de_dict({"raca": "human", "doenca": {"tipo": Infeccao.tipo(), "horas": 30.0, "total": 48.0, "estagio": 1.0, "origem": "vampire", "pausa_h": 2.0}})
	var c: Dictionary = Condicoes.primeira(antigo)
	checa(antigo.condicoes.size() == 1 and Infeccao.ativa(antigo) and Condicoes.categoria(c) == Condicoes.INFECCAO and perto(float(c["horas"]), 30.0, 0.001)
		and perto(float(c["pausa_h"]), 2.0, 0.001), "save antigo (\"doenca\" = infecção) vira a lista, sem perder horas nem o soro")
	var vazio := _novo()
	vazio.de_dict({"raca": "human", "doenca": {}})
	checa(vazio.condicoes.is_empty(), "save antigo saudável (\"doenca\" vazia): nenhuma condição")
	var d := _novo()
	Condicoes.aplicar(d, "Leptospirose")
	Infeccao.morder(d)
	Condicoes.de(d, "Leptospirose")["horas"] = 12.0
	var dic: Dictionary = d.para_dict()
	var d2 := _novo()
	d2.de_dict(dic)
	checa(not dic.has("doenca") and (dic["condicoes"] as Array).size() == 2 and d2.condicoes.size() == 2 and perto(_horas(d2, "Leptospirose"), 12.0, 0.001)
		and Infeccao.ativa(d2), "formato novo: \"condicoes\" (lista) vai e volta com as duas; \"doenca\" não é mais gravado")
	dic["condicoes"] = (dic["condicoes"] as Array) + [(dic["condicoes"] as Array)[0]]
	var d3 := _novo()
	d3.de_dict(dic)
	checa(d3.condicoes.size() == 2, "lista salva com repetida: entra uma só")
	(dic["condicoes"] as Array)[0]["horas"] = 1.0
	checa(perto(_horas(d2, "Leptospirose"), 12.0, 0.001), "o salvo é cópia: mexer no dicionário não muda o personagem")


func _slot(d: PersonagemDados, id: String) -> int:
	for i in d.inventario.tamanho:
		if d.inventario.slots[i] != null and str(d.inventario.slots[i]["id"]) == id:
			return i
	return -1


## Sangue (playtest C4): o vampiro recupera fome e sede; o resto do efeito, o sol e as outras espécies, como antes.
func _sangue() -> void:
	var v := _novo()
	v.definir_raca("vampire", false)
	v.fome = 40.0
	v.sede = 40.0
	v.sol = 12.0
	v.vida = 50.0
	Sangue.beber(v, "corpo")
	checa(perto(v.fome, 50.0, 0.001) and perto(v.sede, 50.0, 0.001), "vampiro, sangue de corpo: fome +10 e sede +10")
	checa(perto(v.sol, 12.0, 0.001) and perto(v.sangue_forca, 0.5, 0.001) and perto(v.sangue_vel, 0.2, 0.001) and perto(v.sangue_t, 9.0, 0.001)
		and perto(v.vida, 60.0, 0.001), "o sangue não mexe no sol; força, velocidade, duração e vida como antes")
	var f: Array = [["bicho", 5.0], ["pessoa", 20.0]]
	var ok: bool = true
	for x in f:
		var w := _novo()
		w.definir_raca("vampire", false)
		w.fome = 30.0
		w.sede = 30.0
		Sangue.beber(w, str(x[0]))
		ok = ok and perto(w.fome, 30.0 + float(x[1]), 0.001) and perto(w.sede, 30.0 + float(x[1]), 0.001)
	checa(ok, "a fonte multiplica as duas: bicho +5, pessoa +20 (fome e sede)")
	v.fome = 95.0
	v.sede = 98.0
	Sangue.beber(v, "pessoa")
	checa(v.fome == 100.0 and v.sede == 100.0, "fome e sede não passam de 100")
	var h := _novo()
	Infeccao.morder(h)
	Condicoes.de(h, Infeccao.tipo())["horas"] = 20.0
	h.fome = 40.0
	h.sede = 40.0
	Sangue.beber(h, "corpo")
	checa(perto(h.fome, 50.0, 0.001) and perto(h.sede, 40.0, 0.001) and perto(_horas(h, Infeccao.tipo()), 17.0, 0.001),
		"humano infectado: fome +10, sede igual (ainda bebe água), a infecção adianta 3 h, como antes")
	var sem := _novo()
	sem.sede = 40.0
	sem.fome = 40.0
	checa(Sangue.beber(sem, "corpo") == "" and sem.sede == 40.0 and sem.fome == 40.0, "humano sem infecção nem tenta: nada muda")
	var rato := _novo()
	rato.definir_raca("rat", false)
	rato.sede = 40.0
	checa(Sangue.beber(rato, "corpo") == "" and rato.sede == 40.0, "rato: o sangue não é dele, nada muda")
	var c := _novo()
	c.definir_raca("vampire", false)
	Condicoes.aplicar(c, "Disenteria")
	Condicoes.aplicar(c, "Leptospirose")
	var hd: float = _horas(c, "Disenteria")
	c.fome = 20.0
	c.sede = 20.0
	Sangue.beber(c, "corpo")
	checa(perto(c.fome, 30.0, 0.001) and perto(c.sede, 30.0, 0.001) and c.condicoes.size() == 2 and perto(_horas(c, "Disenteria"), hd, 0.001),
		"vampiro com duas doenças: o sangue recupera fome e sede e não mexe nas condições")
