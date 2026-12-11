extends "res://tests/util/teste_base.gd"
## M3D-02.4 (núcleo): usar itens (comer, beber + garrafa, remédios), validação antes de consumir, sem perda nem
## duplicação, água e purificação, fogueira, sono e descanso, doenças, infecção, sangue, espécies, sol pelo relógio
## e serialização. Valores = os do 2D (data/sobrevivencia/regras.json).

var _sempre: Callable = func() -> float: return 0.0     ## qualquer chance acontece
var _nunca: Callable = func() -> float: return 0.999    ## nenhuma chance acontece


func _novo(itens: Array = []) -> PersonagemDados:
	var d := PersonagemDados.new()
	d.inventario.slots.fill(null)
	d.sorteador = _nunca
	for k in itens:
		d.inventario.adicionar_parcial(str(k[0]), int(k[1]))
	return d


func _slot(d: PersonagemDados, id: String) -> int:
	for i in d.inventario.tamanho:
		if d.inventario.slots[i] != null and str(d.inventario.slots[i]["id"]) == id:
			return i
	return -1


func _soma(d: PersonagemDados) -> int:
	var n: int = 0
	for x in d.inventario.slots:
		if x != null:
			n += int(x["quantidade"])
	return n


func rodar() -> void:
	_regras()
	_comer()
	_beber()
	_validacao_e_consistencia()
	_garrafa_no_chao()
	_calor_e_capacidade()
	_remedios()
	_agua_e_fogueira()
	_sono()
	_doencas()
	_infeccao_e_sangue()
	_especies_e_sol()
	_serializacao()


func _regras() -> void:
	checa(RegrasSobrevivencia.consumivel("comida")["fome"] == 35.0 and RegrasSobrevivencia.num("agua", "gole") == 50.0, "regras centralizadas em data/sobrevivencia/regras.json")
	checa(Doencas.tipos().size() == 3 and Doencas.tipos().has("Leptospirose"), "3 doenças do 2D (nenhuma inventada)")
	var usaveis: Array = []
	for id in Itens.ids():
		if Itens.tem_uso(str(id)):
			usaveis.append(id)
	var todos: bool = true
	for id in usaveis:
		todos = todos and not RegrasSobrevivencia.consumivel(str(id)).is_empty()
	checa(todos and usaveis.size() == 13, "todo item com 'uso' do catálogo tem regra de uso (13)")


func _comer() -> void:
	var d := _novo([["comida", 2]])
	d.fome = 50.0
	d.vida = 80.0
	var r: Dictionary = UsoItens.usar(d, _slot(d, "comida"))
	checa(bool(r["ok"]) and perto(d.fome, 85.0, 0.001) and perto(d.vida, 88.0, 0.001), "comida: fome +35 e vida +8")
	checa(d.inventario.contar("comida") == 1, "gastou só 1 comida")
	d.fome = 99.0
	UsoItens.usar(d, _slot(d, "comida"))
	checa(d.fome == 100.0 and d.inventario.contar("comida") == 0, "fome não passa de 100 (o 2D deixa comer cheio)")
	var inf := _novo([["comida", 1]])
	inf.condicoes.assign([Infeccao.nova()])
	Condicoes.primeira(inf)["horas"] = 30.0                    # passou 18 h: Fome
	inf.fome = 20.0
	UsoItens.usar(inf, 0)
	checa(perto(inf.fome, 37.5, 0.001), "infectado na Fome: a comida sacia metade (+17,5)")


func _beber() -> void:
	var d := _novo([["agua_limpa", 1]])
	d.sede = 30.0
	var r: Dictionary = UsoItens.usar(d, 0)
	checa(bool(r["ok"]) and perto(d.sede, 90.0, 0.001), "água limpa: sede +60")
	checa(d.inventario.contar("agua_limpa") == 0 and d.inventario.contar("garrafa") == 1, "beber devolve a garrafa vazia")
	checa(d.incubacao_h < 0.0, "água limpa não contamina")
	var s := _novo([["agua_suja", 1]])
	s.sede = 10.0
	s.sorteador = _sempre
	UsoItens.usar(s, 0)
	checa(s.incubacao_h >= 2.0 and s.incubacao_h <= 5.0 and Condicoes.primeira(s).is_empty(), "água suja contaminada: incuba 2–5 h, sem aviso na hora")
	checa(s.inventario.contar("garrafa") == 1, "água suja também devolve a garrafa")
	var cheia := _novo([["agua_limpa", 1]])
	cheia.sede = 99.0
	var r2: Dictionary = UsoItens.usar(cheia, 0)
	checa(not bool(r2["ok"]) and cheia.inventario.contar("agua_limpa") == 1 and cheia.inventario.contar("garrafa") == 0, "sem sede: recusa e não gasta nada")


func _validacao_e_consistencia() -> void:
	# mochila cheia e pilha de 3 águas: a garrafa não teria onde ir → recusa ANTES de consumir
	var d := _novo([["agua_limpa", 3]])
	d.inventario.adicionar_parcial("machado", 19)
	d.sede = 20.0
	checa(d.inventario.vazios() == 0, "mochila sem slot vazio")
	var av: Dictionary = UsoItens.avaliar(d, _slot(d, "agua_limpa"))
	checa(not bool(av["pode"]) and str(av["motivo"]).contains("garrafa"), "avaliar: mochila cheia, não há onde guardar a garrafa")
	var antes: int = _soma(d)
	UsoItens.usar(d, _slot(d, "agua_limpa"))
	checa(_soma(d) == antes and d.sede == 20.0, "recusado: nada consumido, nada criado")
	# última água da pilha: a garrafa fica no lugar dela
	var u := _novo([["agua_limpa", 1]])
	u.inventario.adicionar_parcial("machado", 19)
	u.sede = 20.0
	checa(bool(UsoItens.usar(u, _slot(u, "agua_limpa"))["ok"]) and u.inventario.contar("garrafa") == 1 and u.inventario.vazios() == 0, "última água: a garrafa ocupa o slot que ficou livre")
	# garrafas empilham sem duplicar
	var e := _novo([["agua_limpa", 3], ["garrafa", 2]])
	e.sede = 0.0
	for k in 3:
		e.sede = 0.0
		UsoItens.usar(e, _slot(e, "agua_limpa"))
	checa(e.inventario.contar("garrafa") == 5 and e.inventario.contar("agua_limpa") == 0 and _soma(e) == 5, "3 águas → 3 garrafas a mais, total conservado")
	var x := _novo([["madeira", 5]])
	checa(not bool(UsoItens.avaliar(x, 0)["pode"]) and not bool(UsoItens.avaliar(x, 5)["pode"]), "item sem uso e slot vazio: recusa")
	var m := _novo([["comida", 1]])
	m.morto = true
	checa(not bool(UsoItens.usar(m, 0)["ok"]) and m.inventario.contar("comida") == 1, "morto não usa nada")
	var p := _novo([["radio", 1], ["totem", 1]])
	checa(not bool(UsoItens.avaliar(p, 0)["pode"]) and not bool(UsoItens.avaliar(p, 1)["pode"]), "rádio e totem: dependem de marco futuro (recusa sem gastar)")
	var av2: Dictionary = UsoItens.avaliar(_novo([["agua_suja", 1]]), 0)
	checa(str(av2["efeito"]).contains("Sede +60") and str(av2["efeito"]).contains("disenteria"), "efeito visível antes de usar: " + str(av2["efeito"]))


func _remedios() -> void:
	var b := _novo([["bandagem", 2]])
	checa(not bool(UsoItens.usar(b, 0)["ok"]) and b.inventario.contar("bandagem") == 2, "bandagem sem ferimento: recusa")
	b.vida = 50.0
	UsoItens.usar(b, 0)
	checa(perto(b.vida, 65.0, 0.001) and b.inventario.contar("bandagem") == 1, "bandagem: +15 de vida")
	b.habilidades.append("tratar_ferimentos")
	b.vida = 50.0
	UsoItens.usar(b, 0)
	checa(perto(b.vida, 85.0, 0.001), "com Tratar ferimentos: +35")
	var a := _novo([["antibiotico", 3]])
	checa(not bool(UsoItens.usar(a, 0)["ok"]) and a.inventario.contar("antibiotico") == 3, "antibiótico saudável: não gasta")
	a.condicoes.assign([Doencas.nova("Disenteria")])
	UsoItens.usar(a, 0)
	checa(Condicoes.primeira(a).is_empty() and a.inventario.contar("antibiotico") == 2, "antibiótico cura a disenteria")
	a.condicoes.assign([Doencas.nova("Leptospirose")])
	UsoItens.usar(a, _slot(a, "antibiotico"))
	checa(Condicoes.primeira(a).is_empty() and a.inventario.contar("antibiotico") == 0, "leptospirose: dois antibióticos curam")
	var l := _novo([["antibiotico", 1]])
	l.condicoes.assign([Doencas.nova("Leptospirose")])
	Condicoes.primeira(l)["horas"] = 20.0
	UsoItens.usar(l, 0)
	checa(perto(float(Condicoes.primeira(l)["horas"]), 32.0, 0.001), "leptospirose com 1 antibiótico: alivia 12 h")
	var f := _novo([["antibiotico", 1]])
	f.condicoes.assign([Doencas.nova("Febre da carniça")])
	UsoItens.usar(f, 0)
	checa(Condicoes.primeira(f).is_empty(), "antibiótico cura a febre da carniça")
	var v := _novo([["antibiotico", 1], ["antidoto", 2], ["soro_contencao", 1]])
	v.condicoes.assign([Infeccao.nova()])
	Condicoes.primeira(v)["horas"] = 40.0
	UsoItens.usar(v, 0)
	checa(Infeccao.ativa(v) and perto(float(Condicoes.primeira(v)["horas"]), 46.0, 0.001), "antibiótico só retarda a infecção (+6 h)")
	UsoItens.usar(v, _slot(v, "soro_contencao"))
	checa(perto(float(Condicoes.primeira(v)["pausa_h"]), 6.0, 0.001), "soro de contenção segura 6 h")
	v.passar_horas(4.0, false)
	checa(perto(float(Condicoes.primeira(v)["horas"]), 46.0, 0.001), "com o soro, a infecção não anda")
	UsoItens.usar(v, _slot(v, "antidoto"))
	checa(Condicoes.primeira(v).is_empty() and v.inventario.contar("antidoto") == 1, "antídoto na Marca: cura")
	v.condicoes.assign([Infeccao.nova()])
	Condicoes.primeira(v)["horas"] = 20.0                      # passou 28 h: Sede
	checa(not bool(UsoItens.usar(v, _slot(v, "antidoto"))["ok"]) and v.inventario.contar("antidoto") == 1, "antídoto na Sede sem Cirurgia: recusa")
	v.habilidades.append("cirurgia")
	v.sorteador = _sempre
	UsoItens.usar(v, _slot(v, "antidoto"))
	checa(Condicoes.primeira(v).is_empty() and v.inventario.contar("antidoto") == 0, "na Sede com Cirurgia de campo: tratamento (50%) deu certo")
	var q := _novo([["antidoto", 1]])
	q.habilidades.append("cirurgia")
	q.condicoes.assign([Infeccao.nova()])
	Condicoes.primeira(q)["horas"] = 20.0
	UsoItens.usar(q, 0)
	checa(Infeccao.ativa(q) and q.sequela_h == 72.0 and q.vida_max == 90.0, "tratamento falhou: antídoto perdido e sequela (vida máx. −10 por 72 h)")
	Condicoes.primeira(q)["horas"] = 5.0
	q.inventario.adicionar_parcial("antidoto", 1)
	checa(not bool(UsoItens.avaliar(q, 0)["pode"]), "no Limiar nada cura")
	var s := _novo([["soro", 1]])
	s.condicoes.assign([Doencas.nova("Disenteria")])
	Condicoes.primeira(s)["horas"] = 20.0
	s.sede = 100.0
	UsoItens.usar(s, 0)
	checa(perto(float(Condicoes.primeira(s)["horas"]), 10.0, 0.001) and s.inventario.contar("garrafa") == 1, "soro com disenteria: corta pela metade e devolve a garrafa (mesmo sem sede)")
	var k := _novo([["kit_cirurgico", 1]])
	k.vida = 30.0
	checa(not bool(UsoItens.avaliar(k, 0)["pode"]), "kit cirúrgico sem Cirurgia de campo: recusa")
	k.habilidades.append("cirurgia")
	checa(not bool(UsoItens.avaliar(k, 0, {"perigo": true})["pode"]), "kit cirúrgico com perigo por perto: recusa")
	var rk: Dictionary = UsoItens.usar(k, 0)
	checa(bool(rk["ok"]) and k.vida == 80.0 and float(rk["horas"]) == 1.0, "cirurgia: vida a 80% e pede 1 h de relógio")
	var fg := _novo([["fogueira", 1]])
	checa(not bool(UsoItens.avaliar(fg, 0)["pode"]), "fogueira fora do mundo: recusa")
	var r1: Dictionary = UsoItens.usar(fg, 0, {"colocar": func(_e: String) -> String: return "não dá aqui"})
	checa(not bool(r1["ok"]) and fg.inventario.contar("fogueira") == 1, "o mundo recusou montar: o item não é gasto")
	var montou: Array = []
	UsoItens.usar(fg, 0, {"colocar": func(e: String) -> String:
		montou.append(e)
		return ""})
	checa(montou == ["fogueira"] and fg.inventario.contar("fogueira") == 0, "montou a fogueira: item gasto uma vez")


func _agua_e_fogueira() -> void:
	var d := _novo([["garrafa", 3]])
	d.sede = 40.0
	checa(Agua.usar_fonte(d, "rio") and d.inventario.contar("agua_suja") == 3 and d.inventario.contar("garrafa") == 0, "rio: enche as 3 garrafas com água suja")
	checa(perto(d.sede, 90.0, 0.001), "e bebe um gole (+50)")
	checa(not Agua.usar_fonte(d, "mar") and Agua.texto("mar", d.inventario).contains("salgada"), "mar não serve")
	var p := _novo()
	p.sede = 10.0
	p.sorteador = _sempre
	Agua.usar_fonte(p, "poca")
	checa(p.incubacao_h > 0.0, "poça: chance de 50% de contaminar")
	checa(Agua.chance("poca") == 0.5 and Agua.chance("rio") == 0.15, "chances do 2D (poça 50%, rio 15%)")
	var cheio := _novo([["garrafa", 2]])
	cheio.inventario.adicionar_parcial("machado", 14)
	cheio.sede = 100.0
	Agua.usar_fonte(cheio, "rio")
	checa(cheio.inventario.contar("agua_suja") == 2 and cheio.inventario.contar("garrafa") == 0, "encher na mochila cheia: troca no mesmo slot, sem perder")
	# fogueira (rev. 2): estrutura persistente, combustível, ignição, apagar/reacender, relógio do mundo
	_fogueira()


func _sono() -> void:
	var d := _novo()
	d.descanso = 40.0
	d.fome = 80.0
	d.sede = 80.0
	d.stamina = 10.0
	var rel := Relogio.new()
	rel.tempo_passou.connect(func(h: float, p: bool) -> void: d.passar_horas(h, p))
	var antes: float = rel.total_minutos()
	var msg: String = Sono.dormir(d, rel, false)
	var horas: float = (rel.total_minutos() - antes) / 60.0
	checa(horas >= 6.0 and horas <= 7.0 and msg.contains("dormiu"), "dormir avança o relógio do mundo 6–7 h (%.2f h)" % horas)
	checa(d.descanso == 100.0 and d.stamina == d.stamina_max and not d.dormindo, "acorda descansado e com fôlego cheio")
	checa(perto(d.fome, 80.0 - horas * 2.78 * 0.6, 0.01) and perto(d.sede, 80.0 - horas * 5.56 * 0.6, 0.01), "fome e sede caem a 60% dormindo")
	checa(Sono.dormir(d, rel, false) == "Você não está com sono.", "descansado (90+) não dorme")
	d.descanso = 50.0
	checa(Sono.dormir(d, rel, true).contains("perigo") and d.descanso == 50.0, "com perigo por perto não dorme")
	var doente := _novo()
	doente.descanso = 10.0
	doente.condicoes.assign([Doencas.nova("Disenteria")])
	Condicoes.primeira(doente)["horas"] = 2.0
	doente.incubacao_h = -1.0
	var rel2 := Relogio.new()
	rel2.tempo_passou.connect(func(h: float, p: bool) -> void: doente.passar_horas(h, p))
	Sono.dormir(doente, rel2, false)
	checa(not Condicoes.primeira(doente).is_empty() and perto(float(Condicoes.primeira(doente)["horas"]), 0.05, 0.001), "dormindo a doença anda, mas não se resolve")
	var c := _novo()
	c.descanso = 30.0
	checa(Sono.descansar(c, false) != "" and c.descansando, "deitar para descansar")
	c.passar_horas(2.0, false)
	checa(perto(c.descanso, 58.0, 0.01), "descansando: +14 por hora")
	checa(Sono.levantar(c).contains("levanta") and not c.descansando, "levantar")
	checa(Sono.descansar(c, true).contains("perigo") and not c.descansando, "com perigo não descansa")


func _doencas() -> void:
	var d := _novo()
	d.incubacao_h = 2.0
	var avisos: Array = []
	d.aviso.connect(func(t: String) -> void: avisos.append(t))
	d.passar_horas(2.5, false)
	checa(str(Condicoes.primeira(d).get("tipo", "")) == "Disenteria" and d.incubacao_h < 0.0, "incubação acabou: disenteria")
	checa(avisos.any(func(t: String) -> bool: return t.contains("contaminada")), "o aviso é o sintoma")
	d.passar_horas(1.0, false)
	checa(int(Condicoes.primeira(d)["estagio"]) == 1 and perto(d.sintoma(4), 1.6, 0.001), "disenteria 1 h: estágio 1 (sede ×1,6)")
	d.passar_horas(3.0, false)
	checa(int(Condicoes.primeira(d)["estagio"]) == 2 and perto(d.sintoma(4), 2.0, 0.001) and perto(d.sintoma(0), 0.8, 0.001), "3 h: platô do estágio 2 (sede ×2, fôlego −20%)")
	d.passar_horas(40.0, false)
	checa(Condicoes.primeira(d).is_empty() and not d.morto, "a disenteria passa sozinha")
	var l := _novo()
	l.condicoes.assign([Doencas.nova("Leptospirose")])
	l.passar_horas(37.0, false)
	checa(int(Condicoes.primeira(l)["estagio"]) == 3 and perto(l.sintoma(3), 0.12, 0.001) and perto(l.sintoma(1), 0.85, 0.001), "leptospirose grave: perde vida (0,12/s) e anda mais devagar")
	var vel_antes: float = _novo().fator_velocidade()
	checa(perto(l.fator_velocidade(), vel_antes * 0.85, 0.001), "a velocidade do corpo sente o sintoma")
	l.fome = 100.0
	l.sede = 100.0
	var vida0: float = l.vida
	l.atualizar(1.0, false, 0.0, false, false, 0.0)
	checa(perto(vida0 - l.vida, 0.12, 0.001), "a perda de vida corre em segundos reais")
	l.sorteador = _sempre
	l.passar_horas(20.0, false)
	checa(l.morto and Condicoes.primeira(l).is_empty(), "leptospirose sem tratamento: 70% de morte (sorteado)")
	var r := _novo()
	r.condicoes.assign([Doencas.nova("Leptospirose")])
	r.passar_horas(49.0, false)
	checa(not r.morto and Condicoes.primeira(r).is_empty(), "ou o organismo resiste (30%)")
	var f := _novo()
	f.condicoes.assign([Doencas.nova("Febre da carniça")])
	checa(float(Condicoes.primeira(f)["total"]) == 72.0, "febre da carniça: 3 dias")
	f.passar_horas(73.0, false)
	checa(f.morto and f.causa_morte() != "", "ignorada, a febre da carniça mata")
	var c := _novo()
	c.sorteador = _sempre
	checa(Doencas.infectar(c, "rat") and str(Condicoes.primeira(c)["tipo"]) == "Leptospirose", "mordida de rato: leptospirose")
	var z := _novo()
	z.sorteador = _sempre
	checa(Doencas.infectar(z, "zombie") and str(Condicoes.primeira(z)["tipo"]) == "Febre da carniça", "mordida de zumbi: febre da carniça")
	var n := _novo()
	checa(not Doencas.infectar(n, "rat") and Condicoes.primeira(n).is_empty(), "sem azar, não pega nada")
	var pul := _novo()
	pul.condicoes.assign([Doencas.nova("Disenteria")])
	Condicoes.primeira(pul)["horas"] = 1.0
	pul.passar_horas(5.0, true)
	checa(not Condicoes.primeira(pul).is_empty(), "tempo pulado: a doença não se resolve")


func _infeccao_e_sangue() -> void:
	var d := _novo()
	d.sorteador = _sempre
	checa(Doencas.infectar(d, "vampire") and Infeccao.ativa(d) and Infeccao.estagio(d) == 0, "mordida de vampiro: infecção na Marca")
	checa(Sangue.beber(d, "corpo").contains("revira") and d.sangue_t == 0.0, "na Marca não dá para beber sangue")
	d.passar_horas(13.0, false)
	checa(Infeccao.estagio(d) == 1 and Infeccao.fator_comida(d) == 0.5, "13 h: Fome (comida sacia metade)")
	d.fome = 50.0
	Sangue.beber(d, "corpo")
	checa(d.sangue_forca == 0.3 and d.sangue_t == 4.0 and d.fome == 60.0, "sangue de corpo na Fome: força +30% por 4 h, fome +10")
	checa(perto(float(Condicoes.primeira(d)["horas"]), 32.0, 0.001), "e adianta a infecção 3 h")
	d.passar_horas(12.0, false)
	checa(Infeccao.estagio(d) == 2 and Infeccao.sol(d) == 0.6 and Infeccao.olhos_mudados(d), "Sede: o sol queima (0,6) e os olhos mudam")
	checa(d.sangue_t == 0.0 and d.sangue_forca == 0.0, "o efeito do sangue passou")
	Infeccao.morder(d)
	checa(perto(float(Condicoes.primeira(d)["horas"]), 14.0, 0.001), "mordida nova adianta 6 h")
	d.passar_horas(8.0, false)
	checa(Infeccao.no_limiar(d) and perto(d.sintoma(3), 0.08, 0.001), "Limiar: perde vida sem sangue")
	Sangue.beber(d, "bicho")
	checa(d.sintoma(3) == 0.0 and d.sangue_t == 4.5, "com sangue no corpo, a vida não cai (bicho: meio efeito)")
	var fim: Array = [false]
	d.infeccao_completa.connect(func() -> void: fim[0] = true)
	d.passar_horas(10.0, false)
	checa(fim[0] and d.raca == "human" and Infeccao.ativa(d), "48 h: avisa o fim, sem transformar (pendência)")
	var g := _novo()
	g.inventario.adicionar_parcial("cachecol_couro", 1)
	g.inventario.vestir(0)
	checa(perto(Infeccao.chance_mordida(g, false, false, false), 0.10, 0.001) and perto(Infeccao.chance_mordida(g, true, false, false), 0.65, 0.001), "chance da mordida pelo jeito, menos 15% com cachecol")
	checa(Infeccao.diagnostico(_novo()).contains("limpo"), "diagnóstico do médico (texto do 2D)")


func _especies_e_sol() -> void:
	var v := _novo([["agua_limpa", 1], ["soro", 1]])
	v.definir_raca("vampire", false)
	v.sede = 10.0
	checa(not bool(UsoItens.avaliar(v, 0)["pode"]) and not bool(UsoItens.avaliar(v, 1)["pode"]), "vampiro: água e soro não matam a sede")
	v.passar_horas(5.0, false)
	checa(v.sede == 10.0, "vampiro: a sede não cai")
	checa(Sangue.estagio(v) == 3 and Infeccao.sol(v) == 1.0 and Infeccao.visao_escuro(v) == 0.6, "vampiro: sangue como no Limiar, sol inteiro, enxerga no escuro")
	# sol pelo relógio: a fase define, quem tem o corpo informa 'ao_sol'
	var rel := Relogio.new()
	rel.definir(1, 12.0 * 60.0)
	v.noite = rel.eh_noite()
	v.ao_sol = not v.noite
	v.vida = 100.0
	for i in 60:
		v.atualizar(1.0, false, 0.0, false, false, 0.0)
	checa(v.vida == 100.0 and perto(v.sol, 60.0, 0.01), "meio-dia: 60 s ao sol sem dano ainda")
	v.atualizar(1.0, false, 0.0, false, false, 0.0)
	checa(perto(v.vida, 97.0, 0.01), "passou de 60 s: 3 de vida por segundo")
	v.ao_sol = false
	v.atualizar(10.0, false, 0.0, false, false, 0.0)
	checa(perto(v.sol, 59.0, 0.01), "na sombra, a exposição cai devagar (0,2/s)")
	rel.definir(1, 22.0 * 60.0)
	v.noite = rel.eh_noite()
	v.atualizar(30.0, false, 0.0, false, false, 0.0)
	checa(perto(v.sol, 29.0, 0.01), "à noite cai 1/s")
	var h := _novo()
	h.ao_sol = true
	h.atualizar(100.0, false, 0.0, false, false, 0.0)
	checa(h.sol == 0.0 and h.vida == 100.0, "humano não sente o sol")
	var z := _novo()
	z.definir_raca("zombie", false)
	checa(perto(z.fator_velocidade(), 0.85, 0.001), "zumbi: 15% mais lento")
	z.sorteador = _sempre
	checa(not Doencas.infectar(z, "rat") and not Doencas.infectar(z, "zombie"), "zumbi: imune ao rato e à própria raça")
	z.receber_dano(10.0, "rat")
	checa(z.vida == 100.0, "zumbi não sente a mordida do rato")
	var r := _novo()
	r.definir_raca("rat")
	checa(r.vida_max == 60.0 and perto(r.fator_velocidade(), 1.25, 0.001), "rato (forma de rato): 60 de vida, 25% mais rápido")
	r.sorteador = _sempre
	checa(Doencas.infectar(r, "rat"), "rato ainda pega leptospirose (regra do 2D)")


func _serializacao() -> void:
	var d := _novo([["agua_limpa", 1]])
	d.condicoes.assign([Infeccao.nova()])
	Condicoes.primeira(d)["pausa_h"] = 3.0
	d.incubacao_h = 2.5
	d.sangue_t = 2.0
	d.sangue_forca = 0.3
	d.sequela_h = 10.0
	d.habilidades.append("cirurgia")
	d.sol = 12.0
	var dic: Dictionary = d.para_dict()
	checa(JSON.parse_string(JSON.stringify(dic)) is Dictionary, "o estado da sobrevivência vira JSON")
	var c := PersonagemDados.new()
	c.de_dict(JSON.parse_string(JSON.stringify(dic)) as Dictionary)
	checa(Infeccao.ativa(c) and float(Condicoes.primeira(c)["pausa_h"]) == 3.0 and c.incubacao_h == 2.5, "volta: infecção, soro e incubação")
	checa(c.sangue_t == 2.0 and c.sequela_h == 10.0 and c.vida_max == 90.0 and c.habilidades == ["cirurgia"] and c.sol == 12.0, "volta: sangue, sequela, habilidades e sol")
	checa(not c.dormindo and not c.descansando, "dormindo/descansando não vão para o save (são do corpo)")
	var f := FogueiraDados.montada()
	f.acesa = true
	f.passar_horas(1.0)
	var f2 := FogueiraDados.new()
	f2.de_dict(JSON.parse_string(JSON.stringify(f.para_dict())) as Dictionary)
	checa(f2.acesa and perto(f2.combustivel_h, 2.0, 0.001), "fogueira volta acesa com o combustível que restava")


## Inventário cheio (rev. 2): bebe assim mesmo e a garrafa vai para o chão, sem perder nem duplicar.
func _garrafa_no_chao() -> void:
	var d := _novo([["agua_limpa", 3]])
	d.inventario.adicionar_parcial("machado", 19)
	d.sede = 20.0
	var chao: Array = []
	var ctx: Dictionary = {"largar": func(id: String, q: int, _e: Dictionary) -> void: chao.append([id, q])}
	checa(bool(UsoItens.avaliar(d, _slot(d, "agua_limpa"), ctx)["pode"]), "com chão, mochila cheia não impede beber")
	var r: Dictionary = UsoItens.usar(d, _slot(d, "agua_limpa"), ctx)
	checa(bool(r["ok"]) and perto(d.sede, 80.0, 0.001) and d.inventario.contar("agua_limpa") == 2, "bebeu com a mochila cheia")
	checa(chao == [["garrafa", 1]] and d.inventario.contar("garrafa") == 0 and str(r["msg"]).contains("chão"), "a garrafa vazia foi para o chão (1, avisado)")
	var s := _novo([["soro", 2]])
	s.inventario.adicionar_parcial("machado", 19)
	s.sede = 10.0
	chao.clear()
	UsoItens.usar(s, 0, ctx)
	checa(chao == [["garrafa", 1]] and s.inventario.contar("soro") == 1, "o soro também larga a garrafa")
	var u := _novo([["agua_limpa", 1]])
	u.sede = 10.0
	chao.clear()
	UsoItens.usar(u, 0, ctx)
	checa(chao.is_empty() and u.inventario.contar("garrafa") == 1, "com espaço, a garrafa volta para a mochila (nada no chão)")


func _fogueira() -> void:
	checa(Fogo.horas_combustivel("folhas_secas") == 0.25 and Fogo.horas_combustivel("galho") == 0.75 and Fogo.horas_combustivel("lenha") == 2.0 and Fogo.horas_combustivel("madeira") == 0.0,
		"combustíveis: folha 15 min, galho 45 min, lenha 2 h (o tronco precisa ser rachado)")
	var d := _novo([["folhas_secas", 2], ["galho", 1], ["lenha", 1], ["isqueiro", 1], ["broca_manual", 1]])
	var f := FogueiraDados.new()
	checa(not f.acesa and f.combustivel_h == 0.0, "fogueira vazia e apagada")
	checa(f.motivo_nao_acender(d, "isqueiro").contains("Sem combustível") and f.comecar_acender(d, "isqueiro").contains("Sem combustível") and f.tarefa == "", "sem combustível não acende")
	f.abastecer(d, _slot(d, "folhas_secas"))
	f.abastecer(d, _slot(d, "galho"))
	f.abastecer(d, _slot(d, "lenha"))
	checa(perto(f.combustivel_h, 3.0, 0.001) and d.inventario.contar("folhas_secas") == 1 and d.inventario.contar("lenha") == 0, "abastecer apagada: 0,25 + 0,75 + 2 = 3 h, um item de cada")
	checa(f.abastecer(d, _slot(d, "isqueiro")).contains("não serve") and d.inventario.contar("isqueiro") == 1, "isqueiro não é combustível")
	var rel := Relogio.new()
	rel.tempo_passou.connect(func(h: float, _p: bool) -> void: f.passar_horas(h))
	rel.avancar_horas(5.0)
	checa(perto(f.combustivel_h, 3.0, 0.001), "apagada não gasta combustível")
	# isqueiro: rápido, gasta 1 carga
	checa(f.comecar_acender(d, "isqueiro") != "" and f.tarefa == "acender", "começa a acender com o isqueiro")
	f.passo(1.9, true)
	checa(not f.acesa, "isqueiro: antes de 2 s ainda não pegou")
	checa(f.passo(0.2, true).contains("pegou") and f.acesa, "isqueiro: pegou em 2 s")
	var isq: Dictionary = d.inventario.slots[_slot(d, "isqueiro")]
	checa(Fogo.recurso(isq) == 29, "o isqueiro gastou 1 carga (30 → 29)")
	rel.avancar_horas(1.0)
	checa(perto(f.combustivel_h, 2.0, 0.001), "acesa gasta 1 h de combustível por hora do relógio do mundo")
	checa(f.apagar().contains("2 h") and not f.acesa and perto(f.combustivel_h, 2.0, 0.001), "apagar na mão guarda o combustível")
	rel.avancar_horas(3.0)
	checa(perto(f.combustivel_h, 2.0, 0.001), "apagada, o combustível fica")
	# broca manual: demora, gasta 1 uso; afastar-se falha sem gastar
	f.comecar_acender(d, "broca_manual")
	checa(f.passo(5.0, false).contains("afastou") and f.tarefa == "" and Fogo.recurso(d.inventario.slots[_slot(d, "broca_manual")]) == 20, "afastou-se: o fogo não pega e a broca não gasta")
	f.comecar_acender(d, "broca_manual")
	f.passo(9.5, true)
	checa(not f.acesa, "broca: 9,5 s ainda não")
	f.passo(0.6, true)
	checa(f.acesa and Fogo.recurso(d.inventario.slots[_slot(d, "broca_manual")]) == 19, "broca: reacendeu em 10 s e gastou 1 uso")
	f.abastecer(d, _slot(d, "folhas_secas"))
	checa(perto(f.combustivel_h, 2.25, 0.001), "abastecer acesa (+15 min)")
	var apagou: Array = [false]
	f.apagou.connect(func() -> void: apagou[0] = true)
	rel.avancar_horas(1.85)
	checa(f.acesa and f.intensidade() < 1.0, "na última meia hora as chamas baixam")
	rel.avancar_horas(0.5)
	checa(not f.acesa and apagou[0] and f.combustivel_h == 0.0, "acabou o combustível: apaga sozinha (a estrutura fica: é do nó)")
	# isqueiro acaba
	var i2 := _novo([["isqueiro", 1], ["lenha", 1]])
	i2.inventario.slots[0]["cargas"] = 1
	var g := FogueiraDados.new()
	g.abastecer(i2, 1)
	g.comecar_acender(i2, "isqueiro")
	checa(g.passo(2.0, true).contains("acabou") and g.acesa and i2.inventario.contar("isqueiro") == 0, "última carga: acende e o isqueiro vazio sai da mochila")
	# ferver (acesa) e a da comunidade
	var com := FogueiraDados.da_comunidade()
	com.passar_horas(100.0)
	checa(com.acesa and com.apagar().contains("comunidade") and com.acesa, "comunidade: sempre acesa, não gasta, não se apaga na mão")
	var w := _novo([["agua_suja", 2]])
	checa(com.comecar_ferver(w) != "" and com.tarefa == "ferver", "começa a ferver a água suja")
	com.passo(5.9, true)
	checa(w.inventario.contar("agua_suja") == 2, "antes de 6 s, nada muda")
	com.passo(0.2, true)
	checa(w.inventario.contar("agua_suja") == 1 and w.inventario.contar("agua_limpa") == 1, "6 s: uma garrafa fervida")
	com.passo(6.0, true)
	checa(w.inventario.contar("agua_limpa") == 2 and com.tarefa == "" and _soma(w) == 2, "ferveu tudo e parou, sem perder nem duplicar")
	var apagada := FogueiraDados.montada()
	checa(apagada.comecar_ferver(_novo([["agua_suja", 1]])) == "", "apagada não ferve")
	var cheio := _novo([["agua_suja", 2]])
	cheio.inventario.adicionar_parcial("machado", 14)
	var chao: Array = []
	com.comecar_ferver(cheio)
	com.passo(6.0, true, func(id: String, q: int, _e: Dictionary) -> void: chao.append([id, q]))
	checa(chao == [["agua_limpa", 1]] and cheio.inventario.contar("agua_suja") == 1 and _soma(cheio) == 15, "mochila cheia: a água fervida vai para o chão")
	com.passo(0.0, false)
	checa(FogueiraDados.montada().combustivel_h == 3.0 and not FogueiraDados.montada().acesa, "fogueira montada pelo item: apagada, com 3 h de lenha (proposta)")
	# rachar
	var r := _novo([["machado", 1]])
	checa(Fogo.motivo_nao_rachar(r, "madeira").contains("machado"), "rachar pede o machado na mão")
	r.inventario.alternar_equipado(0)
	checa(Fogo.motivo_nao_rachar(r, "madeira") == "" and Fogo.motivo_nao_rachar(r, "pedra") != "" and Fogo.resultado_rachar() == ["lenha", 2], "machado na mão: o tronco racha em 2 lenhas")


## Rev. 3: aquecimento gradual, capacidade de 24 h, receita da broca e isqueiro no saque.
func _calor_e_capacidade() -> void:
	var f := FogueiraDados.montada()
	checa(f.influencia_termica(0.3) == 0.0, "apagada não aquece")
	f.acesa = true
	checa(f.influencia_termica(0.3) == 10.0 and f.influencia_termica(0.5) == 10.0, "até 0,5 m: +10 °C")
	checa(perto(f.influencia_termica(1.5), 5.0, 0.001) and f.influencia_termica(2.5) == 0.0 and f.influencia_termica(4.0) == 0.0, "1,5 m: +5; 2,5 m ou mais: 0 (cai em linha reta)")
	var d := _novo()
	d.temperatura_ambiente = 20.0
	d.calor_alvo = 10.0
	for i in 60:
		d.atualizar_calor(1.0 / 60.0)
	var a60: float = d.calor_atual
	var d2 := _novo()
	d2.calor_alvo = 10.0
	d2.atualizar_calor(1.0)
	checa(perto(a60, 0.5, 0.0001) and perto(d2.calor_atual, 0.5, 0.0001), "sobe 0,5 °C por segundo real, igual a 60 ou a 1 quadro por segundo")
	checa(perto(d.temperatura_sentida, 20.5, 0.0001), "sentida = ambiente + calor atual")
	d.atualizar_calor(100.0)
	checa(d.calor_atual == 10.0, "não passa do alvo")
	d.calor_alvo = 0.0
	d.atualizar_calor(4.0)
	checa(perto(d.calor_atual, 9.0, 0.0001), "esfria 0,25 °C por segundo real")
	d.calor_alvo = 5.0
	d.atualizar_calor(1.0)
	checa(perto(d.calor_atual, 8.75, 0.0001), "acima do alvo menor, também esfria devagar")
	d.atualizar(2.0, false, 0.0, false, false, 0.0)
	checa(perto(d.calor_atual, 8.25, 0.0001), "atualizar() (quadro de física) anda o calor")
	# capacidade
	var c := _novo([["lenha", 16]])
	var g := FogueiraDados.new()
	for i in 12:
		g.abastecer(c, _slot(c, "lenha"))
	checa(g.combustivel_h == 24.0 and c.inventario.contar("lenha") == 4, "12 lenhas = 24 h, o limite")
	checa(g.abastecer(c, _slot(c, "lenha")).contains("cheia") and c.inventario.contar("lenha") == 4 and g.combustivel_h == 24.0, "passar de 24 h: recusa e o item fica na mochila")
	var fo := _novo([["folhas_secas", 1]])
	g.combustivel_h = 23.8
	checa(g.abastecer(fo, 0).contains("cheia") and fo.inventario.contar("folhas_secas") == 1, "nem 15 min a mais cabem em 23,8 h")
	g.combustivel_h = 23.75
	g.abastecer(fo, 0)
	checa(g.combustivel_h == 24.0 and fo.inventario.contar("folhas_secas") == 0, "completa exatamente 24 h")
	checa(FogueiraDados.da_comunidade().abastecer(c, _slot(c, "lenha")).contains("comunidade"), "a da comunidade continua sem receber combustível")
	# receita e saque
	var b := _novo([["madeira", 2], ["pano", 1]])
	checa(Itens.custo_receita("broca_manual") == [["madeira", 2], ["pano", 1]] and b.inventario.fabricar("broca_manual") == "" and b.inventario.contar("broca_manual") == 1 and b.inventario.contar("madeira") == 0, "receita da broca manual: 2 madeiras + 1 pano")
	var achou: bool = false
	var rng := RandomNumberGenerator.new()
	for semente in 400:
		rng.seed = semente
		for x in Itens.saque("balcao", rng):
			achou = achou or str(x[0]) == "isqueiro"
	checa(achou and not Itens.receitas()["receitas"].any(func(rr: Dictionary) -> bool: return str(rr["id"]) == "isqueiro"), "isqueiro: só no saque, sem receita")

