class_name Condicoes
extends RefCounted
## Condições de saúde ativas de um personagem (C4, 11/12/2026). Fonte única: PersonagemDados.condicoes, uma lista de
## dicionários serializáveis, uma entrada por tipo. Substitui o campo único 'doenca' do 2D, que só guardava UMA
## condição (doença comum OU infecção vampírica) e fazia a nova apagar a anterior.
##
## Entrada: {tipo, categoria, horas (restam), total, estagio, origem} e, quando se aplica: pausa_h (soro de contenção,
## infecção), completa (infecção chegou ao fim; o sinal só sai uma vez).
## Categorias hoje: "doenca" (Doencas: Leptospirose, Febre da carniça, Disenteria) e "infeccao" (Infeccao).
## Pontos de extensão (sem uso agora; entram com Medicina, combate e ferimentos do M3D-03):
##   - categoria nova ("ferimento", "sintoma"...) = um ramo em _def/_sintoma_de/_progredir/_terminar;
##   - "incompativel_com" na definição da condição (regras.json) = incompatibilidade explícita, já lida aqui;
##   - campos por entrada como "intensidade", "conhecida" (o personagem sabe que tem?) e "causada_por" (uma condição
##     que provoca outra) cabem no mesmo dicionário, sem mudar o formato da lista.
##
## Regras de coexistência: tipos distintos coexistem; reaplicar o mesmo tipo não duplica nem reinicia (a infecção
## segue a regra dela: a mordida adianta o prazo); incompatibilidade só por regra explícita (motivo_incompativel).
## Cada condição anda no seu tempo; tirar uma não mexe nas outras.
##
## Efeitos combinados (sintoma): por tipo de efeito vale o PIOR entre as condições ativas, nunca o produto. Com uma
## condição só, o resultado é exatamente o de antes. Ver COMBINACAO.

enum Resultado { APLICADA, JA_ATIVA, INCOMPATIVEL }

const DOENCA: String = "doenca"
const INFECCAO: String = "infeccao"
## Índices dos sintomas (os do 2D): 0 regeneração do fôlego (×), 1 velocidade (×), 2 fome (×), 3 vida perdida por
## segundo real (contínuo), 4 sede (×). Como combinar várias condições em cada um: "menor" = o menor fator vale
## (penalidade que reduz), "maior" = o maior vale (penalidade que aumenta ou dano contínuo).
const COMBINACAO: Array[String] = ["menor", "menor", "maior", "maior", "maior"]
const NEUTRO: Array[float] = [1.0, 1.0, 1.0, 0.0, 1.0]


# ---------------------------------------------------------------- consulta

static func ativas(d: PersonagemDados) -> Array[Dictionary]:
	return d.condicoes


static func alguma(d: PersonagemDados) -> bool:
	return not d.condicoes.is_empty()


## A entrada do tipo (a mesma referência que está no personagem) ou {} se não estiver ativa.
static func de(d: PersonagemDados, tipo: String) -> Dictionary:
	for c in d.condicoes:
		if str(c.get("tipo", "")) == tipo:
			return c
	return {}


static func tem(d: PersonagemDados, tipo: String) -> bool:
	return not de(d, tipo).is_empty()


## A primeira ativa (ordem de aplicação) ou {}. Para mensagens e testes com uma condição só.
static func primeira(d: PersonagemDados) -> Dictionary:
	return d.condicoes[0] if not d.condicoes.is_empty() else {}


## Doenças comuns ativas, na ordem em que vieram.
static func doencas(d: PersonagemDados) -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	for c in d.condicoes:
		if categoria(c) == DOENCA:
			r.append(c)
	return r


static func categoria_de(tipo: String) -> String:
	if tipo == Infeccao.tipo():
		return INFECCAO
	if not RegrasSobrevivencia.doenca(tipo).is_empty():
		return DOENCA
	return ""


## Categoria da entrada (a gravada ou, num dado antigo sem ela, a do tipo).
static func categoria(c: Dictionary) -> String:
	var k: String = str(c.get("categoria", ""))
	return k if k != "" else categoria_de(str(c.get("tipo", "")))


# ---------------------------------------------------------------- aplicar e remover

static func nova(tipo: String) -> Dictionary:
	match categoria_de(tipo):
		INFECCAO:
			return Infeccao.nova()
		DOENCA:
			return Doencas.nova(tipo)
	return {}


## Por que 'tipo' não pode entrar agora ("" = pode). Só regras explícitas, nunca o armazenamento.
static func motivo_incompativel(d: PersonagemDados, tipo: String) -> String:
	if d.morto:
		return "O personagem está morto."
	var cat: String = categoria_de(tipo)
	if cat == "":
		return "Condição desconhecida: %s." % tipo
	if cat == INFECCAO and d.raca == "vampire":
		return "Já é vampiro: a infecção vampírica não tem o que fazer."   # a mesma regra de Doencas.infectar
	var def: Dictionary = RegrasSobrevivencia.doenca(tipo)
	for outra in def.get("incompativel_com", []) as Array:              # ponto de extensão (nenhuma hoje)
		if tem(d, str(outra)):
			return "%s não coexiste com %s." % [tipo, str(outra)]
	return ""


## Põe a condição. Já ativa: não duplica nem reinicia o prazo. Não avisa (quem chama escolhe a fala).
static func aplicar(d: PersonagemDados, tipo: String) -> Resultado:
	if tem(d, tipo):
		return Resultado.JA_ATIVA
	if motivo_incompativel(d, tipo) != "":
		return Resultado.INCOMPATIVEL
	var c: Dictionary = nova(tipo)
	if c.is_empty():
		return Resultado.INCOMPATIVEL
	d.condicoes.append(c)
	return Resultado.APLICADA


## Tira só esta condição. Devolve se havia.
static func remover(d: PersonagemDados, tipo: String) -> bool:
	for i in d.condicoes.size():
		if str(d.condicoes[i].get("tipo", "")) == tipo:
			d.condicoes.remove_at(i)
			return true
	return false


## Tira todas (renascer, personagem novo; no painel DEV, o "remover todas").
static func limpar(d: PersonagemDados) -> void:
	d.condicoes.clear()


# ---------------------------------------------------------------- efeitos

## Sintoma 'i' combinado: o pior entre as condições ativas (COMBINACAO). Sem condição: o neutro.
static func sintoma(d: PersonagemDados, i: int) -> float:
	var v: float = NEUTRO[i]
	for c in d.condicoes:
		var s: float = _sintoma_de(d, c, i)
		v = minf(v, s) if COMBINACAO[i] == "menor" else maxf(v, s)
	return v


static func _sintoma_de(d: PersonagemDados, c: Dictionary, i: int) -> float:
	match categoria(c):
		INFECCAO:
			return Infeccao.sintoma_de(d, c, i)
		DOENCA:
			return Doencas.sintoma_de(c, i)
	return NEUTRO[i]


static func estagio(c: Dictionary) -> int:
	if categoria(c) == INFECCAO:
		return Infeccao.estagio_por_horas(float(c.get("horas", Infeccao.total_h())))
	return int(Doencas.estagio_de(c))


# ---------------------------------------------------------------- tempo

## Passaram 'horas' de jogo. 'piso' > 0 = avanço pulado ou dormindo: as condições andam, mas nada se resolve.
## Primeiro todas andam (cada uma no seu tempo); depois os fins, na ordem em que as condições vieram. Se um fim
## mata, os seguintes não disparam (o morto não se transforma nem morre de novo).
static func passar(d: PersonagemDados, horas: float, piso: float) -> void:
	var antes: Array[Dictionary] = d.condicoes.duplicate()   # a disenteria que aparece agora começa do zero
	Doencas.passar_incubacao(d, horas, piso)
	for c in antes:
		_progredir(d, c, horas, piso)
	for c in antes:
		if d.morto:
			break
		if float(c["horas"]) <= 0.0 and d.condicoes.has(c):
			_terminar(d, c)


static func _progredir(d: PersonagemDados, c: Dictionary, horas: float, piso: float) -> void:
	var infeccao: bool = categoria(c) == INFECCAO
	if infeccao:
		Infeccao.passar_entrada(d, c, horas)       # o soro de contenção segura antes
	else:
		c["horas"] = float(c["horas"]) - horas
	if piso > 0.0:
		c["horas"] = maxf(piso, float(c["horas"]))
	var era: int = int(c.get("estagio", 0.0))
	c["estagio"] = float(estagio(c))
	if int(c["estagio"]) > era:
		var avisos: Array = (Infeccao.r()["avisos"] if infeccao else RegrasSobrevivencia.doenca(str(c["tipo"])).get("avisos", [])) as Array
		var i: int = int(c["estagio"])
		if i < avisos.size() and str(avisos[i]) != "":
			d.avisar(str(avisos[i]))


## O prazo acabou. Doença comum: passa ou mata (sorteio da regra). Infecção: fica no Limiar com 0 h e avisa uma
## vez só que chegou ao fim (virar vampiro é a transformação, pendente).
static func _terminar(d: PersonagemDados, c: Dictionary) -> void:
	if categoria(c) == INFECCAO:
		c["horas"] = 0.0
		if not bool(c.get("completa", false)):
			c["completa"] = true
			d.infeccao_completa.emit()
		return
	var tipo: String = str(c["tipo"])
	var def: Dictionary = RegrasSobrevivencia.doenca(tipo)
	var morte: float = float(def.get("chance_morte_fim", 1.0))
	remover(d, tipo)
	if morte > 0.0 and not d.dev_invencivel and (morte >= 1.0 or d.sortear() < morte):
		d.avisar(str(def.get("fim_morte", "A doença foi fatal.")))
		d.causa_condicao = tipo
		d.matar()
	else:
		d.avisar(str(def.get("fim_resistiu", "")))


# ---------------------------------------------------------------- texto

## "Saudável" ou as condições, cada uma com o nome (e estágio e horas só com Diagnóstico), mais os sintomas
## combinados. A incubação não se sente (2D): não aparece aqui.
static func texto(d: PersonagemDados) -> String:
	if d.condicoes.is_empty():
		return "Saudável"
	var diag: bool = d.tem_habilidade("diagnostico")
	var nomes: PackedStringArray = []
	for c in d.condicoes:
		var t: String = str(c["tipo"])
		if categoria(c) == INFECCAO:
			t += " — " + Infeccao.nome_estagio(estagio(c))
			if d.sangue_t > 0.0:
				t += " · sangue: força +%d%%" % roundi(d.sangue_forca * 100.0) + (", velocidade +%d%%" % roundi(d.sangue_vel * 100.0) if d.sangue_vel > 0.0 else "")
		if diag:
			t += " · estágio %d · %dh restantes" % [estagio(c), maxi(0, ceili(float(c["horas"])))]
		nomes.append(t)
	var s: PackedStringArray = []
	if sintoma(d, 0) < 1.0:
		s.append("fôlego −%d%%" % roundi((1.0 - sintoma(d, 0)) * 100.0))
	if sintoma(d, 1) < 1.0:
		s.append("velocidade −%d%%" % roundi((1.0 - sintoma(d, 1)) * 100.0))
	if sintoma(d, 2) > 1.0:
		s.append("fome +%d%%" % roundi((sintoma(d, 2) - 1.0) * 100.0))
	if sintoma(d, 4) > 1.0:
		s.append("sede +%d%%" % roundi((sintoma(d, 4) - 1.0) * 100.0))
	if sintoma(d, 3) > 0.0:
		s.append("perdendo vida")
	if Infeccao.sol(d) > 0.0 and d.raca != "vampire":
		s.append("o sol queima")
	var txt: String = " + ".join(nomes)
	if not s.is_empty():
		txt += " · " + ", ".join(s)
	return txt


# ---------------------------------------------------------------- salvamento

## Lista para gravar (cópia funda).
static func para_lista(d: PersonagemDados) -> Array:
	var l: Array = []
	for c in d.condicoes:
		l.append(c.duplicate(true))
	return l


## Lê do dicionário salvo. Formato novo: "condicoes" (lista). Formato antigo (até a C4): "doenca" (uma entrada só,
## vazia = saudável); vira uma lista de um item, com a categoria pelo tipo. Nada se perde.
static func de_salvo(d: PersonagemDados, salvo: Dictionary) -> void:
	d.condicoes.clear()
	var lista: Array = []
	if salvo.has("condicoes"):
		lista = salvo["condicoes"] as Array
	elif salvo.get("doenca", {}) is Dictionary and not (salvo.get("doenca", {}) as Dictionary).is_empty():
		lista = [salvo["doenca"]]
	for x in lista:
		if not (x is Dictionary):
			continue
		var c: Dictionary = (x as Dictionary).duplicate(true)
		var tipo: String = str(c.get("tipo", ""))
		if tipo == "" or tem(d, tipo):
			continue                               # sem tipo ou repetida: não entra
		if not c.has("categoria"):
			c["categoria"] = categoria_de(tipo)
		d.condicoes.append(c)
