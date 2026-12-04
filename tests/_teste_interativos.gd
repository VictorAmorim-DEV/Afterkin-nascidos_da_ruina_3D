extends "res://tests/util/teste_base.gd"
## M3D-02.4 (mundo): os pontos provisórios da cena de teste com o corpo do jogador: água (poça, rio, mar), fogueira
## (ferver, montar, apagar no relógio do mundo), cobertura e sol, cama (descansar, levantar, dormir, montar,
## recolher) e usar item pela ponte (Interacoes), com o relógio único do mundo.

var j: Jogador
var d: PersonagemDados


func _ir(p: Vector3) -> void:
	j.global_position = p
	j.velocity = Vector3.ZERO
	await fisica(3)


func _limpar(itens: Array) -> void:
	d.inventario.slots.fill(null)
	for k in itens:
		d.inventario.adicionar_parcial(str(k[0]), int(k[1]))


func _slot(id: String) -> int:
	for i in d.inventario.tamanho:
		if d.inventario.slots[i] != null and str(d.inventario.slots[i]["id"]) == id:
			return i
	return -1


func rodar() -> void:
	Controles.arquivo = "user://teste_interativos.cfg"
	var cena: Node = (load("res://mundo3d/lugares/teste_cinza/teste_cinza.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	j = cena.get_node("Jogador")
	await fisica(60)
	d = Jogadores.dados_de(j)
	d.sorteador = func() -> float: return 0.999
	var rel: Relogio = Relogio.do_mundo
	checa(d != null and rel != null and Interacoes.montar.is_valid() and Interacoes.abrir_menu.is_valid(), "cena com personagem, relógio do mundo, montador e menu")

	# --- água ---
	_limpar([["garrafa", 2]])
	d.sede = 20.0
	await _ir(Vector3(-3, 0, 2))
	checa(Interacoes.melhor(j) is PontoAgua and Interacoes.texto(j).contains("poça") and Interacoes.texto(j).contains("2 garrafa"), "perto da poça: " + Interacoes.texto(j))
	Interacoes.interagir(j)
	checa(perto(d.sede, 70.0, 0.05) and d.inventario.contar("agua_suja") == 2, "E na poça: bebe e enche as garrafas (sede %.3f, %d suja)" % [d.sede, d.inventario.contar("agua_suja")])
	await _ir(Vector3(-5, 0, -6))
	checa(Interacoes.texto(j).begins_with("E — beber água"), "rio: beber água")
	await _ir(Vector3(4, 0, -9))
	checa(Interacoes.texto(j).contains("salgada") and not Interacoes.interagir(j), "mar: não serve, E não faz nada")
	await _ir(Vector3(0, 0, 8))
	checa(Interacoes.melhor(j) == null and Interacoes.texto(j) == "", "longe de tudo: nada a fazer")

	# --- fogueira da comunidade: ferver ---
	await _ir(Vector3(2, 0, 2.6))
	checa(Interacoes.melhor(j) is Fogueira3D and Interacoes.texto(j).contains("ferver água suja (2"), "fogueira: ferver 2 garrafas")
	Interacoes.interagir(j)
	await fisica(380)
	checa(d.inventario.contar("agua_limpa") == 1 and d.inventario.contar("agua_suja") == 1, "6 s ao lado: uma garrafa fervida")
	await _ir(Vector3(2, 0, 6))
	await fisica(5)
	checa(d.inventario.contar("agua_suja") == 1 and (cena.get_node("Sobrevivencia/FogueiraComunidade") as Fogueira3D).dados.tarefa == "", "afastou-se: parou de ferver")

	# --- sol: relógio + cobertura ---
	d.definir_raca("vampire", false)
	rel.definir(rel.dia, 12.0 * 60.0)
	await _ir(Vector3(0, 0, 6))
	checa(d.ao_sol and not d.noite and d.exposto_ao_sol(), "meio-dia a céu aberto: vampiro ao sol")
	await _ir(Vector3(1.8, 0, -2.2))
	checa(not d.ao_sol and Interacoes.coberto(j), "embaixo da tenda: protegido do sol")
	rel.definir(rel.dia, 22.0 * 60.0)
	await _ir(Vector3(0, 0, 6))
	checa(d.noite and not d.ao_sol, "à noite não há sol")
	d.definir_raca("human", false)
	d.sol = 0.0

	# --- cama do mundo: menu, descansar, levantar, dormir ---
	await _ir(Vector3(0.3, 0, -2.2))
	var cama: Cama3D = cena.get_node("Sobrevivencia/CamaTeste")
	checa(Interacoes.melhor(j) == cama and cama.opcoes(j).size() == 4, "cama: descansar, dormir, recolher, cancelar")
	d.descanso = 30.0
	cama.descansar(j)
	await fisica(2)
	checa(d.descansando and j.deitado, "deitou para descansar")
	Input.action_press("move_up")
	await fisica(3)
	Input.action_release("move_up")
	checa(not d.descansando and not j.deitado, "mexer-se levanta")
	var antes: float = rel.total_minutos()
	cama.dormir(j)
	var h: float = (rel.total_minutos() - antes) / 60.0
	checa(h >= 6.0 and h <= 7.0 and d.descanso == 100.0, "dormir: o relógio do mundo avança %.1f h e acorda descansado" % h)

	# --- montar estruturas pela mochila ---
	_limpar([["fogueira", 1], ["cama", 2], ["isqueiro", 1], ["galho", 2]])
	await _ir(Vector3(0, 0, 9))
	var n0: int = j.get_tree().get_nodes_in_group("fogueira").size()
	checa(bool(Interacoes.usar_item(j, _slot("fogueira"))["ok"]) and d.inventario.contar("fogueira") == 0, "usar a fogueira: monta e gasta o item")
	await fisica(2)
	var minha_f: Fogueira3D = null
	for f in j.get_tree().get_nodes_in_group("fogueira"):
		if (f as Fogueira3D).origem == "partida":
			minha_f = f
	checa(j.get_tree().get_nodes_in_group("fogueira").size() == n0 + 1 and minha_f != null and not minha_f.dados.acesa, "a fogueira apareceu, apagada, com origem 'partida'")
	checa(not d.aquecido, "apagada não aquece")
	var ops: Array = minha_f.opcoes(j)
	checa(ops.size() == 3 and str(ops[0]["texto"]).contains("isqueiro") and str(ops[1]["texto"]).contains("galho"), "menu: acender com isqueiro, pôr galho, cancelar")
	d.calor_atual = 0.0                          # zera o calor que sobrou da fogueira da comunidade
	ops[0]["acao"].call()
	await fisica(130)
	checa(minha_f.dados.acesa, "acendeu com o isqueiro (2 s ao lado)")
	await fisica(2)
	checa(d.aquecido and perto(d.calor_alvo, 8.5, 0.5), "a 0,8 m dela acesa: alvo de +%.2f °C (máx. 10 até 0,5 m)" % d.calor_alvo)
	checa(d.calor_atual > 0.0 and d.calor_atual < 1.5 and perto(d.temperatura_sentida, d.temperatura_ambiente + d.calor_atual, 0.001), "o calor sobe aos poucos (+%.2f agora)" % d.calor_atual)
	await fisica(120)
	var c2: float = d.calor_atual
	checa(c2 > 0.9 and c2 < 2.6, "2 s depois, ~+1 °C a mais (0,5 °C/s): +%.2f" % c2)
	j.get_tree().paused = true
	await frames(30)
	checa(d.calor_atual == c2, "com o jogo pausado, o calor não muda")
	j.get_tree().paused = false
	var extra := Fogueira3D.new()
	extra.comeca_acesa = true
	cena.add_child(extra)
	extra.global_position = minha_f.global_position
	await fisica(2)
	checa(perto(Interacoes.influencia_termica(j), d.calor_alvo, 0.001) and d.calor_alvo <= 10.0, "duas fogueiras juntas não somam (vale a mais forte)")
	extra.queue_free()
	rel.avancar_horas(3.2)
	await frames(3)
	checa(is_instance_valid(minha_f) and not minha_f.dados.acesa and j.get_tree().get_nodes_in_group("fogueira").size() == n0 + 1, "3 h de relógio depois apagou, e a estrutura ficou")
	await fisica(2)
	checa(not d.aquecido and d.calor_alvo == 0.0 and d.calor_atual > 0.0, "apagou: o alvo zera e o calor acumulado vai saindo aos poucos")
	checa(minha_f.para_dict()["origem"] == "partida" and minha_f.para_dict().has("fogo"), "estrutura serializável, com origem e o estado do fogo")
	var mapa_f: Fogueira3D = cena.get_node("Sobrevivencia/FogueiraMapa")
	checa(mapa_f.origem == "mapa" and mapa_f.dados.combustivel_h == 0.0 and not mapa_f.dados.acesa, "fogueira do mapa: origem 'mapa', configurada sem combustível")

	# --- garrafa no chão com a mochila cheia, e recolher ---
	_limpar([["agua_limpa", 2]])
	d.inventario.adicionar_parcial("machado", 19)
	d.sede = 10.0
	await _ir(Vector3(0, 0, 11))
	var n_chao: int = j.get_tree().get_nodes_in_group("item_no_chao").size()
	checa(bool(Interacoes.usar_item(j, _slot("agua_limpa"))["ok"]) and d.sede > 69.0, "mochila cheia: bebeu assim mesmo")
	await fisica(2)
	var garrafa: ItemNoChao3D = null
	for it in j.get_tree().get_nodes_in_group("item_no_chao"):
		if (it as ItemNoChao3D).id() == "garrafa":
			garrafa = it
	checa(garrafa != null and garrafa.quantidade() == 1 and garrafa.origem == "partida" and j.get_tree().get_nodes_in_group("item_no_chao").size() == n_chao + 1, "a garrafa vazia está no chão (1)")
	checa(Interacoes.melhor(j) == garrafa and Interacoes.texto(j).contains("pegar garrafa"), "E — pegar garrafa")
	Interacoes.interagir(j)
	checa(garrafa.quantidade() == 1 and d.inventario.contar("garrafa") == 0, "mochila cheia: não pega e a garrafa continua lá")
	d.inventario.remover("machado", 1)
	Interacoes.interagir(j)
	await frames(2)
	checa(d.inventario.contar("garrafa") == 1 and not is_instance_valid(garrafa), "liberou espaço: pegou e sumiu do chão (sem duplicar)")
	checa(Interacoes.largar_do_slot(j, _slot("garrafa")) and d.inventario.contar("garrafa") == 0, "largar da mochila")
	await fisica(2)
	Interacoes.interagir(j)
	checa(d.inventario.contar("garrafa") == 1, "e recolher de novo")

	# --- rachar o tronco do mapa ---
	_limpar([["machado", 1]])
	await _ir(Vector3(1.5, 0, 8.3))
	var tronco: ItemNoChao3D = cena.get_node("Sobrevivencia/Tronco")
	checa(Interacoes.melhor(j) == tronco and tronco.opcoes(j).size() == 1, "tronco sem machado na mão: só pegar")
	d.inventario.alternar_equipado(0)
	checa(tronco.opcoes(j).size() == 3, "machado na mão: pegar, rachar (provisório), cancelar")
	tronco.rachar(d)
	await frames(2)
	var lenhas: int = 0
	for it in j.get_tree().get_nodes_in_group("item_no_chao"):
		if (it as ItemNoChao3D).id() == "lenha":
			lenhas += (it as ItemNoChao3D).quantidade()
	checa(tronco.quantidade() == 1 and lenhas == 2, "um tronco virou 2 lenhas no chão; sobrou 1 tronco")
	tronco.rachar(d)
	await frames(2)
	checa(not is_instance_valid(tronco), "o último tronco rachado some do chão")
	_limpar([["cama", 2]])
	await _ir(Vector3(0, 0, 6))
	var r1: Dictionary = Interacoes.usar_item(j, _slot("cama"))
	checa(not bool(r1["ok"]) and str(r1["msg"]).contains("coberto") and d.inventario.contar("cama") == 2, "cama a céu aberto: recusa sem gastar")
	await _ir(Vector3(0.6, 0, -3.2))
	checa(str(Interacoes.usar_item(j, _slot("cama"))["msg"]).contains("Já existe"), "cama colada em outra: recusa")
	await _ir(Vector3(2.2, 0, -4.2))
	checa(bool(Interacoes.usar_item(j, _slot("cama"))["ok"]) and d.inventario.contar("cama") == 1, "dentro da tenda: monta a cama")
	await fisica(2)
	var minha: Cama3D = Interacoes.melhor(j) as Cama3D
	checa(minha != null and minha.dono == j, "a cama é de quem montou")
	minha.recolher(j)
	await frames(2)
	checa(d.inventario.contar("cama") == 2 and not is_instance_valid(minha), "recolher devolve a cama à mochila")

	# --- cirurgia avança o relógio do mundo ---
	_limpar([["kit_cirurgico", 1]])
	await _ir(Vector3(0, 0, 6))
	d.habilidades.append("cirurgia")
	d.vida = 30.0
	var t0: float = rel.total_minutos()
	Interacoes.usar_item(j, 0)
	checa(d.vida == 80.0 and perto(rel.total_minutos() - t0, 60.0, 1.0), "cirurgia: vida a 80% e 1 h no relógio do mundo")
	var hud: InteracaoTeste = cena.get_node("InteracaoTeste")
	checa(hud._lista.size() > 0, "os avisos chegam à interface provisória")
	await _selecao(cena)


## Põe o corpo no lugar sem rodar a física (a seleção é calculada na hora; a física da cena empurraria o corpo).
func _pos(p: Vector3) -> void:
	j.global_position = p
	j.velocity = Vector3.ZERO


## Correção da 02.5B: um único alvo de E (distância até a borda > direção do personagem > prioridade contextual).
func _olhar(dir: Vector2) -> void:
	j.face = Jogador.angulo_da_direcao(dir)


func _selecao(cena: Node) -> void:
	var sob: Node3D = cena.get_node("Sobrevivencia")
	var bau: Conteiner3D = sob.get_node("BauTeste")
	var arm: Conteiner3D = sob.get_node("ArmarioTeste")
	var fog: Fogueira3D = sob.get_node("FogueiraMapa")
	var poca: PontoAgua = sob.get_node("Poca")
	d.descansando = false
	# baú e fogueira próximos (o caso do playtest): encostado no baú, olhando para a fogueira
	_pos(Vector3(-2.5, 0, 8.0))
	_olhar(Vector2(1, -0.5))
	checa(fog.texto(j) != "" and Plano.dist_nos(fog, j) <= fog.alcance_m and Interacoes.melhor(j) == bau and Interacoes.texto(j).contains("baú"),
		"encostado no baú com a fogueira ao alcance (mesmo olhando para ela): o alvo é o baú")
	_pos(Vector3(-1.5, 0, 6.3))
	checa(Interacoes.melhor(j) == fog, "perto da fogueira: o alvo é a fogueira")
	# dois contêineres
	_pos(Vector3(-2.7, 0, 8.2))
	var a1: Node3D = Interacoes.melhor(j)
	_pos(Vector3(-3.6, 0, 8.2))
	checa(a1 == bau and Interacoes.melhor(j) == arm, "dois contêineres: vale o mais perto da borda %s" % str(j.global_position))
	# mesma distância: a direção decide; parado, não oscila
	_pos(Vector3(-3.15, 0, 8.3))                # bordas do baú e do armário à mesma distância
	_olhar(Vector2(-1, 0))
	var r1: Node3D = Interacoes.melhor(j)
	_olhar(Vector2(1, 0))
	var r2: Node3D = Interacoes.melhor(j)
	checa(r1 == arm and r2 == bau, "à mesma distância: o que está à frente do personagem (virar troca o alvo)")
	_olhar(Vector2(0, -1))
	var estavel: bool = true
	var primeiro: Node3D = Interacoes.melhor(j)
	for k in 30:
		j.global_position = Vector3(-3.15 + (0.04 if k % 2 == 0 else -0.04), 0, 8.3 + (0.05 if k % 3 == 0 else -0.05))
		estavel = estavel and Interacoes.melhor(j) == primeiro
	checa(estavel, "parado entre dois alvos (com pequenos tremores): não oscila")
	# área livre para objetos montados
	var base := Vector3(0, 0, 12.5)
	var cama := Cama3D.new()
	sob.add_child(cama)
	cama.global_position = base
	var fog2 := Fogueira3D.new()
	sob.add_child(fog2)
	fog2.global_position = base + Vector3(1.6, 0, 0)
	_pos(base + Vector3(0.875, 0, 0))       # bordas da cama e da fogueira a 0,375 m
	_olhar(Vector2(-1, 0))
	var c1: Node3D = Interacoes.melhor(j)
	_olhar(Vector2(1, 0))
	var c2: Node3D = Interacoes.melhor(j)
	_olhar(Vector2(0, 1))
	var c3: Node3D = Interacoes.melhor(j)
	checa(c1 == cama and c2 == fog2, "cama e fogueira à mesma distância: a direção decide %s" % str(j.global_position))
	_olhar(Vector2(0, -1))
	Interacoes._atual.clear()
	checa(c3 != null and Interacoes.melhor(j) == cama, "empate de distância e direção: a cama (principal) vence a fogueira (suporte)")
	_pos(base + Vector3(1.2, 0, 0))
	_olhar(Vector2(-1, 0))
	checa(Interacoes.melhor(j) == fog2, "prioridade não faz o mais longe vencer: perto da fogueira, olhando para a cama, é a fogueira")
	_pos(base + Vector3(-0.2, 0, 1.35))
	checa(Interacoes.melhor(j) == cama, "objeto comprido: a distância vai até a borda da cama, não ao centro")
	# obstáculo entre o personagem e o objeto
	var parede := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(0.1, 2.0, 2.0)
	forma.shape = caixa
	parede.add_child(forma)
	sob.add_child(parede)
	parede.global_position = base + Vector3(1.05, 1.0, 0)
	await fisica(2)
	_pos(base + Vector3(0.75, 0, 0))
	_olhar(Vector2(1, 0))
	checa(Interacoes.melhor(j) == cama, "fogueira atrás de uma parede: não é alvo")
	parede.queue_free()
	# fonte de água e item no chão (tamanhos diferentes)
	_pos(Vector3(-3, 0, 3.0))
	var it: ItemNoChao3D = ItemNoChao3D.largar(cena, Vector3(-3, 0, 3.6), "galho", 1)
	checa(Interacoes.melhor(j) == poca, "poça grande (borda a 0,2 m) × item pequeno a 0,6 m: a poça")
	_pos(Vector3(-3, 0, 3.5))
	checa(Interacoes.melhor(j) == it, "encostado no item, com a poça ao lado: o item")
	# remoção e saída do alcance
	it.queue_free()
	checa(Interacoes.melhor(j) == poca, "alvo removido: sai na hora")
	_pos(Vector3(-3, 0, 6.5))
	checa(Interacoes.melhor(j) == null or Interacoes.melhor(j) != poca, "fora do alcance: perde o alvo")
	# o E faz exatamente o que a dica mostra (cena real: tecla, controlador, HUD provisória, tela)
	var tela: TelaInventario = cena.get_node("TelaInventario")
	var hud: InteracaoTeste = cena.get_node("InteracaoTeste")
	await _ir(Vector3(-2.5, 0, 8.0))
	_olhar(Vector2(1, -0.5))
	await frames(12)
	var dica: String = hud._dica.text
	for p in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = KEY_E
		ev.physical_keycode = KEY_E
		ev.pressed = p
		Input.parse_input_event(ev)
		await frames(2)
	checa(dica.contains("baú") and tela.visible and tela.conteiner == bau, "dica \"%s\" e o E abre exatamente o baú" % dica)
	tela.fechar()
	cama.queue_free()
	fog2.queue_free()
	await frames(2)
