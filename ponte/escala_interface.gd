class_name EscalaInterface
extends RefCounted
## Escala da interface (M3D-02.5A rev. 2), independente da resolução: 80%, 100%, 115%, 130% ou 150%. 100% é a HUD
## revisada no playtest de 03/12/2026. Fica no arquivo de configurações (seção "interface"); a opção no menu entra na
## 02.5C. Quem desenha (HudJogo) compara 'valor' a cada quadro e se reorganiza quando muda.

const OPCOES: Array[float] = [0.8, 1.0, 1.15, 1.3, 1.5]

static var valor: float = 1.0
static var _lido: bool = false


static func carregar() -> void:
	if _lido:
		return
	_lido = true
	var cfg := ConfigFile.new()
	if cfg.load(Controles.arquivo) == OK:
		var v: Variant = cfg.get_value("interface", "escala", 1.0)
		valor = _valida(float(v)) if (v is float or v is int) else 1.0      # valor estranho no arquivo: 100%


## Troca e salva. Valores fora da lista vão para a opção mais próxima.
static func definir(v: float) -> void:
	valor = _valida(v)
	_lido = true
	var cfg := ConfigFile.new()
	cfg.load(Controles.arquivo)                  # mantém teclas, vídeo e áudio
	cfg.set_value("interface", "escala", valor)
	cfg.save(Controles.arquivo)


static func _valida(v: float) -> float:
	var melhor: float = 1.0
	for o in OPCOES:
		if absf(o - v) < absf(melhor - v):
			melhor = o
	return melhor
