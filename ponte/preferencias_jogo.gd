class_name PreferenciasJogo
extends RefCounted
## Preferências de jogo (revisão da HUD, 08/12/2026). Provisório até a categoria "JOGO" da M3D-02.5C2, que reorganiza
## a tela sem mudar o arquivo: seção "jogo" de user://configuracoes.cfg (o mesmo de teclas, vídeo, áudio e escala).
## barra_ao_iniciar: a barra de acesso rápido aparece expandida ao entrar numa partida (padrão: sim). Minimizar ou
## fechar durante a partida NÃO muda esta preferência.

## minimapa_norte_fixo: Norte fixo no topo (padrão) ou acompanhar a câmera.

static var barra_ao_iniciar: bool = true
static var minimapa_norte_fixo: bool = true
static var _lido: bool = false


static func carregar() -> void:
	if _lido:
		return
	_lido = true
	var cfg := ConfigFile.new()
	if cfg.load(Controles.arquivo) == OK:
		barra_ao_iniciar = bool(cfg.get_value("jogo", "barra_rapida_ao_iniciar", true))
		minimapa_norte_fixo = bool(cfg.get_value("jogo", "minimapa_norte_fixo", true))


static func definir_barra_ao_iniciar(v: bool) -> void:
	barra_ao_iniciar = v
	_salvar("barra_rapida_ao_iniciar", v)


static func definir_minimapa_norte_fixo(v: bool) -> void:
	minimapa_norte_fixo = v
	_salvar("minimapa_norte_fixo", v)


static func _salvar(chave: String, v: Variant) -> void:
	carregar()                                   # não perde o que ainda não foi lido do arquivo
	_lido = true
	var cfg := ConfigFile.new()
	cfg.load(Controles.arquivo)                  # mantém o resto do arquivo
	cfg.set_value("jogo", chave, v)
	cfg.save(Controles.arquivo)
