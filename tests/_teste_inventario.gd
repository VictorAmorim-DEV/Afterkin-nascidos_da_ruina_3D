extends "res://tests/util/teste_base.gd"
## M3D-02.3: Itens (catálogo do 2D em data/itens/) e Inventario: adicionar, remover, pilhas, dividir, mover,
## capacidade, peso, transferir sem perder nem duplicar, equipar, vestir, kit da origem, instâncias individuais,
## serialização e o efeito do peso no PersonagemDados (velocidade e fôlego, fórmulas do 2D).

func rodar() -> void:
	# --- catálogo ---
	checa(Itens.ids().size() == 33 and Itens.existe("machado") and Itens.existe("cama"), "28 itens do 2D + 5 do 3D (combustíveis e acendedores, 02.4), vindos de data/itens/itens.json")
	checa(Itens.stack_max("madeira") == 64 and perto(Itens.peso("madeira"), 0.6, 0.0001) and Itens.nome("agua_limpa") == "Água limpa", "pilha, peso e nome iguais ao 2D")
	checa(Itens.eh_ferramenta("pistola") and Itens.encaixe("capuz") == "cabeca" and Itens.tem_uso("comida"), "ferramenta, acessório e uso")
	checa(Itens.recurso("machado", "modelo") == "" and Itens.icone("folhas_secas") == null, "sem modelo nem ícone, a lógica funciona igual")
	checa(Itens.icone("machado") != null, "ícone provisório do 2D em assets/ui/icones (02.5A)")
	checa(Itens.compativel("capuz", "vampire", "human") and Itens.compativel("capuz", "rat", "rat"), "sem restrição no item, serve em qualquer corpo")
	checa(Itens.custo_receita("machado") == [["madeira", 4], ["pedra", 3]] and Itens.custo_receita("totem", "mestre_obras") == [["madeira", 8], ["sucata", 4]], "receitas e descontos da origem (só dados)")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var sq: Array = Itens.saque("caixa", rng)
	checa(not sq.is_empty() and str(sq[0][0]) == "madeira", "tabela de saque do 2D")

	# --- adicionar, empilhar, limites ---
	var inv := Inventario.new()
	checa(inv.slots.size() == 20 and inv.vazios() == 20 and inv.peso_total() == 0.0, "mochila de 20 slots, vazia")
	checa(inv.adicionar_parcial("madeira", 100) == 0 and inv.vazios() == 18 and int(inv.slots[0]["quantidade"]) == 64 and int(inv.slots[1]["quantidade"]) == 36, "100 madeiras = pilhas de 64 + 36")
	inv.adicionar_parcial("madeira", 10)
	checa(int(inv.slots[1]["quantidade"]) == 46 and inv.vazios() == 18, "completa a pilha existente antes de abrir outra")
	checa(perto(inv.peso_total(), 110 * 0.6, 0.001), "peso = soma de peso × quantidade (%.1f kg)" % inv.peso_total())
	var cheio := Inventario.new()
	cheio.adicionar_parcial("machado", 20)
	checa(cheio.vazios() == 0 and cheio.adicionar_parcial("comida", 5) == 5, "sem slot vazio, não entra (sobra 5)")
	checa(not cheio.adicionar_itens([["comida", 1]]) and cheio.contar("comida") == 0, "adicionar_itens é tudo ou nada")
	checa(inv.adicionar_itens([["comida", 3], ["pedra", 2]]) and inv.contar("comida") == 3, "adicionar uma lista")
	inv.remover("madeira", 50)
	checa(inv.contar("madeira") == 60 and inv.contar("comida") == 3, "remover tira só o pedido")
	inv.remover("madeira", 999)
	checa(inv.contar("madeira") == 0, "remover mais do que tem zera, sem ficar negativo")

	# --- dividir e mover ---
	var d1 := Inventario.new()
	d1.adicionar_parcial("sucata", 30)
	var j: int = d1.dividir(0, 10)
	checa(j == 1 and int(d1.slots[0]["quantidade"]) == 20 and int(d1.slots[1]["quantidade"]) == 10 and d1.contar("sucata") == 30, "dividir 30 em 20 + 10, sem perder")
	checa(d1.dividir(0, 20) == -1 and d1.dividir(0, 0) == -1, "não divide a pilha inteira nem zero")
	d1.mover(1, 0)
	checa(int(d1.slots[0]["quantidade"]) == 30 and d1.slots[1] == null, "mover junta pilhas iguais")
	d1.adicionar_parcial("pedra", 1)
	d1.mover(1, 5)
	checa(d1.slots[1] == null and str(d1.slots[5]["id"]) == "pedra", "mover para slot vazio")

	# --- instâncias individuais ---
	var ind := Inventario.new()
	ind.adicionar_parcial("machado", 2)
	var a: Dictionary = ind.slots[0]
	var b: Dictionary = ind.slots[1]
	checa(a.has("uid") and b.has("uid") and a["uid"] != b["uid"], "cada machado é um objeto, com uid próprio")
	a["durabilidade"] = 40
	checa(not b.has("durabilidade"), "mudar um não muda o outro")
	var gasto := Inventario.new()
	gasto.adicionar_parcial("sucata", 5, {"condicao": "enferrujada"})
	gasto.adicionar_parcial("sucata", 5)
	checa(gasto.vazios() == 18 and gasto.contar("sucata") == 10, "pilhas com estado diferente não se misturam")

	# --- transferir ---
	var mochila := Inventario.new()
	var bau := Inventario.new(4)
	mochila.adicionar_parcial("comida", 10)
	mochila.adicionar_parcial("machado", 1)
	var uid_machado: String = str(mochila.slots[1]["uid"])
	mochila.slots[1]["durabilidade"] = 77
	checa(mochila.transferir(0, bau, 4) == 4 and mochila.contar("comida") == 6 and bau.contar("comida") == 4, "transferir 4 de 10")
	checa(mochila.transferir(1, bau) == 1 and mochila.contar("machado") == 0 and bau.contar("machado") == 1, "transferir o machado inteiro")
	var levado: Dictionary = bau.slots[1]
	checa(str(levado["uid"]) == uid_machado and int(levado["durabilidade"]) == 77, "o estado individual vai junto (uid e durabilidade)")
	bau.adicionar_parcial("pedra", 64 * 2)
	checa(bau.vazios() == 0, "baú cheio")
	var antes_m: int = mochila.contar("comida")
	var antes_b: int = bau.contar("comida")
	var passou: int = mochila.transferir(0, bau)
	checa(passou == 6 and mochila.contar("comida") + bau.contar("comida") == antes_m + antes_b, "completa a pilha do destino (cabem 6)")
	mochila.adicionar_parcial("antibiotico", 3)
	checa(mochila.transferir(0, bau) == 0 and mochila.contar("antibiotico") == 3, "destino sem espaço: nada sai, nada some")
	checa(mochila.transferir(0, mochila) == 0, "não transfere para si mesmo")

	# --- equipar ---
	var eq := Inventario.new()
	eq.adicionar_parcial("comida", 1)
	eq.adicionar_parcial("machado", 1)
	checa(not eq.alternar_equipado(0) and eq.equipado == -1, "comida não se equipa")
	checa(eq.alternar_equipado(1) and eq.id_equipado() == "machado", "equipa o machado na mão")
	eq.mover(1, 7)
	checa(eq.equipado == 7 and eq.id_equipado() == "machado", "mover o slot leva a mão junto")
	checa(eq.alternar_equipado(7) and eq.id_equipado() == "", "desequipa")
	eq.alternar_equipado(7)
	eq.retirar(7)
	checa(eq.equipado == -1, "tirar a ferramenta da mochila solta a mão")

	# --- vestir ---
	var ve := Inventario.new()
	ve.adicionar_parcial("capuz", 1)
	ve.adicionar_parcial("cachecol_couro", 1)
	var peso_antes: float = ve.peso_total()
	checa(ve.vestir(0) and ve.veste("capuz") and ve.contar("capuz") == 0, "veste o capuz (sai da mochila)")
	checa(perto(ve.peso_total(), peso_antes - 0.2, 0.0001), "vestido não pesa na mochila (2D)")
	checa(not ve.vestir(5), "slot vazio não veste")
	ve.adicionar_parcial("comida", 1)
	checa(not ve.vestir(ve.slots.find(ve.slots.filter(func(x: Variant) -> bool: return x != null and str(x["id"]) == "comida")[0])), "comida não se veste")
	ve.adicionar_parcial("capuz", 1)
	var i_capuz2: int = -1
	for i in ve.slots.size():
		if ve.slots[i] != null and str(ve.slots[i]["id"]) == "capuz":
			i_capuz2 = i
	ve.vestir(i_capuz2)
	checa(ve.contar("capuz") == 1 and ve.veste("capuz"), "trocar o acessório devolve o antigo à mochila")
	checa(ve.tirar("cabeca") and not ve.veste("capuz") and ve.contar("capuz") == 2, "tirar devolve à mochila")
	var sobras: Array = []
	var lotado := Inventario.new(1)
	lotado.adicionar_parcial("capuz", 1)
	lotado.vestir(0)
	lotado.adicionar_parcial("machado", 1)
	lotado.sobrou.connect(func(id: String, q: int, _e: Dictionary) -> void: sobras.append([id, q]))
	lotado.tirar("cabeca")
	checa(sobras == [["capuz", 1]] and not lotado.veste("capuz"), "sem espaço, o acessório sai por 'sobrou' (não some)")

	# --- kit inicial e origem ---
	var k := Inventario.new()
	k.inicial()
	checa(k.contar("madeira") == 5 and k.contar("sucata") == 3 and k.contar("comida") == 2 and k.contar("agua_limpa") == 1 and k.contar("garrafa") == 1, "kit inicial do 2D")
	k.inicial("policial")
	checa(k.contar("pistola") == 1 and k.contar("municao") == 6 and k.contar("madeira") == 5, "Policial: + pistola e 6 balas")
	k.inicial("mecanico")
	checa(k.contar("sucata") == 7 and k.contar("pistola") == 0, "Mecânico: + 4 sucatas; recomeçar limpa o kit anterior")
	k.inicial("enfermeiro")
	checa(k.contar("bandagem") == 3 and k.contar("antibiotico") == 1, "Enfermeiro: 3 bandagens e 1 antibiótico")
	k.inicial("mestre_obras")
	checa(k.contar("madeira") == 11, "Mestre de Obras: + 6 madeiras")
	var pd := PersonagemDados.new()
	pd.definir_raca("human")
	pd.definir_origem("policial")
	checa(pd.origem == "policial" and pd.inventario.contar("pistola") == 1 and pd.inventario.contar("garrafa") == 1, "PersonagemDados: começo de partida + kit da origem")

	# --- peso → carga → velocidade e fôlego (fórmulas do 2D) ---
	var p := PersonagemDados.new()
	checa(p.carga == 0.0 and perto(p.fator_velocidade(), 1.0, 0.0001), "sem carga, sem efeito")
	p.inventario.adicionar_parcial("pedra", 39)        # 35,1 kg: só um pouco acima da capacidade
	checa(p.carga > 0.0 and p.carga < 0.01, "acima de 35 kg começa a sobrecarga (%.4f)" % p.carga)
	p.inventario.adicionar_parcial("pedra", 39)        # 70,2 kg: o dobro
	checa(perto(p.carga, 1.0, 0.0001) and perto(p.fator_velocidade(), 0.5, 0.0001), "com o dobro da capacidade: metade da velocidade")
	var s0: float = p.stamina
	p.atualizar(1.0, true, 4.5, false, false, 0.0)
	checa(perto(s0 - p.stamina, 100.0 / 30.0 * 2.0, 0.001), "e o dobro de fôlego no modo rápido")
	p.stamina = 50.0
	p.gastar_pulo()
	checa(perto(p.stamina, 30.0, 0.001), "o pulo também custa o dobro (2D)")
	p.inventario.remover("pedra", 999)
	checa(p.carga == 0.0, "esvaziar a mochila tira a carga")

	# --- serialização ---
	var sv := PersonagemDados.new()
	sv.definir_raca("human")
	sv.definir_origem("enfermeiro")
	sv.inventario.adicionar_parcial("machado", 1)
	var im: int = sv.inventario.slots.find(sv.inventario.slots.filter(func(x: Variant) -> bool: return x != null and str(x["id"]) == "machado")[0])
	sv.inventario.slots[im]["durabilidade"] = 12
	sv.inventario.alternar_equipado(im)
	sv.inventario.adicionar_parcial("capuz", 1)
	sv.inventario.vestir(sv.inventario.slots.find(sv.inventario.slots.filter(func(x: Variant) -> bool: return x != null and str(x["id"]) == "capuz")[0]))
	var txt: String = JSON.stringify(sv.para_dict())
	var sv2 := PersonagemDados.new()
	sv2.de_dict(JSON.parse_string(txt))
	checa(sv2.inventario.contar("bandagem") == 3 and sv2.inventario.id_equipado() == "machado" and sv2.inventario.veste("capuz"), "mochila, mão e acessório voltam pelo JSON")
	checa(int(sv2.inventario.slots[im]["durabilidade"]) == 12 and str(sv2.inventario.slots[im]["uid"]) == str(sv.inventario.slots[im]["uid"]), "o estado individual volta (uid e durabilidade)")
	checa(perto(sv2.inventario.peso_total(), sv.inventario.peso_total(), 0.0001), "mesmo peso depois de carregar")
	var velho := Inventario.new()
	velho.de_dict({"slots": [{"id": "comida", "quantidade": 2, "maximo": 16}, null, {"id": "nao_existe", "quantidade": 1}], "equipado": -1, "acessorios": {"cabeca": "capuz", "olhos": ""}})
	checa(velho.contar("comida") == 2 and velho.slots[2] == null and velho.veste("capuz"), "lê o save do 2D (acessório só com o id) e ignora item que não existe")

	# --- fabricar (2D) ---
	var fb := Inventario.new()
	fb.adicionar_itens([["madeira", 10], ["pedra", 10]])
	checa(fb.fabricar("machado") == "" and fb.contar("machado") == 1 and fb.contar("madeira") == 6 and fb.contar("pedra") == 7, "machado: gasta 4 madeiras e 3 pedras, nem mais nem menos")
	checa(fb.fabricar("cama") == "Materiais insuficientes." and fb.contar("madeira") == 6, "sem material: não fabrica e não gasta")
	checa(fb.fabricar("bandagem") == "Você ainda não sabe fazer isso.", "receita de Medicina pede a habilidade")
	checa(fb.fabricar("nada") == "Receita desconhecida.", "receita que não existe")
	var med := Inventario.new()
	med.adicionar_itens([["pano", 2], ["agua_limpa", 1]])
	checa(med.fabricar("bandagem", "", ["preparar_remedios"]) == "" and med.contar("bandagem") == 1 and med.contar("garrafa") == 1 and med.contar("agua_limpa") == 0, "bandagem com a habilidade; a garrafa volta vazia")
	var tt := Inventario.new()
	tt.adicionar_itens([["madeira", 20], ["sucata", 10]])
	checa(tt.fabricar("totem", "mestre_obras") == "" and tt.contar("madeira") == 12 and tt.contar("sucata") == 6, "totem com o desconto do Mestre de Obras (8 + 4)")
	checa(int(Itens.extras(tt.slots[tt.slots.find(tt.slots.filter(func(x: Variant) -> bool: return x != null and str(x["id"]) == "totem")[0])]).get("tier", -1)) == 0, "totem nasce no tier 0 (2D)")
	checa(tt.fabricar("totem") == "Você já possui um totem (ativo ou no inventário).", "um totem por jogador")
	var tt2 := Inventario.new()
	tt2.adicionar_itens([["madeira", 20], ["sucata", 10]])
	checa(tt2.fabricar("totem", "", [], true) != "" and tt2.contar("madeira") == 20, "com totem já colocado no mundo, não fabrica outro")
	var mc := Inventario.new()
	mc.adicionar_itens([["sucata", 8], ["pano", 8], ["bandagem", 2]])
	mc.fabricar("kit_cirurgico", "mecanico", ["preparar_remedios"])
	checa(mc.contar("sucata") == 6 and mc.contar("kit_cirurgico") == 1, "Mecânico gasta menos sucata (2 → 2, mínimo do arredondamento)")
	var lot := Inventario.new(2)
	lot.adicionar_parcial("madeira", 64)
	lot.adicionar_parcial("pedra", 64)
	checa(lot.fabricar("machado") == "Inventário cheio! Libere um slot para fabricar." and lot.contar("madeira") == 64 and lot.contar("pedra") == 64, "mochila cheia: não fabrica e não gasta nada")
	var justo := Inventario.new(2)
	justo.adicionar_itens([["madeira", 4], ["pedra", 3]])
	checa(justo.fabricar("machado") == "" and justo.contar("machado") == 1 and justo.vazios() == 1, "se o gasto libera um slot, o resultado cabe (simulação do 2D)")

	# --- painel da receita: analisar_receita() = o que fabricar() confere e gasta ---
	var an := Inventario.new()
	an.adicionar_itens([["madeira", 2], ["pedra", 5]])
	var am: Dictionary = an.analisar_receita("machado")
	var mad: Dictionary = (am["materiais"] as Array).filter(func(m: Dictionary) -> bool: return m["id"] == "madeira")[0]
	checa(not bool(am["pode"]) and am["motivo"] == "Materiais insuficientes." and int(mad["tem"]) == 2 and int(mad["exigido"]) == 4 and int(mad["falta"]) == 2, "análise: tem 2 de 4 madeiras, faltam 2, motivo igual ao do fabricar")
	checa(an.contar("madeira") == 2 and an.contar("pedra") == 5, "análise não mexe na mochila")
	var ab: Dictionary = Inventario.new().analisar_receita("bandagem")
	checa(ab["hab"] == "preparar_remedios" and ab["motivo"] == "Você ainda não sabe fazer isso." and str(ab["devolve"]) == str([["garrafa", 1]]), "análise mostra a habilidade e a garrafa que volta")
	var bate: bool = true
	var mot_bate: bool = true
	for o in ["", "mecanico", "mestre_obras"]:
		for rid in ["totem"] + (Itens.receitas()["receitas"] as Array).map(func(r: Dictionary) -> String: return str(r["id"])):
			var farto := Inventario.new()
			for mid in ["madeira", "pedra", "sucata", "pano", "agua_limpa", "bandagem", "comida", "erva", "garrafa"]:
				if Itens.existe(mid):
					farto.adicionar_parcial(mid, 30)
			var antes: Dictionary = {}
			var aa: Dictionary = farto.analisar_receita(rid, o, ["preparar_remedios"])
			for c in aa["custo"]:
				antes[str(c[0])] = farto.contar(str(c[0]))
			var res: String = farto.fabricar(rid, o, ["preparar_remedios"])
			mot_bate = mot_bate and res == str(aa["motivo"])
			if res == "":
				for c in aa["custo"]:
					if int(antes[str(c[0])]) - farto.contar(str(c[0])) != int(c[1]) and str(c[0]) != rid:
						bate = false
	checa(bate, "custo exibido = custo gasto, em todas as receitas e origens")
	checa(mot_bate, "o motivo da análise é o mesmo aviso do fabricar")
	Itens.bancada_ate = Time.get_ticks_msec() + 60000
	var bc: Array = Inventario.new().analisar_receita("machado")["custo"]
	Itens.bancada_ate = 0
	checa(str(bc) != str(Inventario.new().analisar_receita("machado")["custo"]) and str(Inventario.new().analisar_receita("machado")["custo_base"]) == str(Itens.custo_base("machado")), "na bancada o custo efetivo cai; o custo base fica")

