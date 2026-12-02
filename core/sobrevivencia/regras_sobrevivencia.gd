class_name RegrasSobrevivencia
extends RefCounted
## Balanceamento da sobrevivência num lugar só: data/sobrevivencia/regras.json (regra: dados em arquivos).
## Os valores são os do 2D. Quem precisa de um número pede aqui; ninguém repete constante no código.

const ARQ: String = "res://data/sobrevivencia/regras.json"

static var _d: Dictionary = {}


static func tudo() -> Dictionary:
	if _d.is_empty():
		_d = JSON.parse_string(FileAccess.get_file_as_string(ARQ)) as Dictionary
	return _d


static func secao(nome: String) -> Dictionary:
	return tudo().get(nome, {}) as Dictionary


static func num(sec: String, chave: String, padrao: float = 0.0) -> float:
	return float(secao(sec).get(chave, padrao))


## Efeito de usar o item 'id' ({} = o item não se usa).
static func consumivel(id: String) -> Dictionary:
	return (secao("consumiveis").get(id, {}) as Dictionary)


static func doenca(tipo: String) -> Dictionary:
	return (secao("doencas").get(tipo, {}) as Dictionary)
