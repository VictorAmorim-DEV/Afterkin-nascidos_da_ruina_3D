class_name PreferenciasJogo
extends RefCounted
## Preferências de jogo (revisão da HUD, 08/12/2026; categoria "JOGO" das configurações desde a M3D-02.5C2, que reorganiza
## a tela sem mudar o arquivo: seção "jogo" de user://configuracoes.cfg (o mesmo de teclas, vídeo, áudio e escala).
## barra_ao_iniciar: a barra de acesso rápido aparece expandida ao entrar numa partida (padrão: sim). Minimizar ou
## fechar durante a partida NÃO muda esta preferência.

## minimapa_norte_fixo: Norte fixo no topo (padrão) ou acompanhar a câmera.
## animacoes_menu (C2): fundo vivo, brasas, brilho do logo e parallax do menu principal (padrão: ativadas).

static var barra_ao_iniciar: bool = true
static var minimapa_norte_fixo: bool = true
static var animacoes_menu: bool = true
static var _lido: bool = false


static func carregar() -> void:
	if _lido:
		return
	_lido = true
	var cfg := ConfigFile.new()
	if cfg.load(Controles.arquivo) == OK:
		barra_ao_iniciar = _bool(cfg.get_value("jogo", "barra_rapida_ao_iniciar", true), true)
		minimapa_norte_fixo = _bool(cfg.get_value("jogo", "minimapa_norte_fixo", true), true)
		animacoes_menu = _bool(cfg.get_value("jogo", "animacoes_menu", true), true)


static func definir_barra_ao_iniciar(v: bool) -> void:
	barra_ao_iniciar = v
	_salvar("barra_rapida_ao_iniciar", v)


static func definir_minimapa_norte_fixo(v: bool) -> void:
	minimapa_norte_fixo = v
	_salvar("minimapa_norte_fixo", v)


static func definir_animacoes_menu(v: bool) -> void:
	animacoes_menu = v
	_salvar("animacoes_menu", v)


## Padrões da categoria JOGO (a escala da interface volta a 100% em EscalaInterface).
static func restaurar() -> void:
	definir_barra_ao_iniciar(true)
	definir_minimapa_norte_fixo(true)
	definir_animacoes_menu(true)


## Valor salvo inválido (texto, número estranho) vira o padrão.
static func _bool(v: Variant, padrao: bool) -> bool:
	return v if v is bool else padrao


static func _salvar(chave: String, v: Variant) -> void:
	carregar()                                   # não perde o que ainda não foi lido do arquivo
	_lido = true
	var cfg := ConfigFile.new()
	cfg.load(Controles.arquivo)                  # mantém o resto do arquivo
	cfg.set_value("jogo", chave, v)
	cfg.save(Controles.arquivo)
