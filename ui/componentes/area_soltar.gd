class_name AreaSoltar
extends Control
## Área que aceita itens arrastados (ex.: o painel "Chão" da mochila: soltar = largar). Quem decide é a 'tela'
## (pode_soltar / soltar / marcar_alvo), como no SlotItem; o destaque de destino é desenhado aqui.

var tela: Object = null
var origem: Dictionary = {}
var com_destaque: bool = true              ## false: aceita sem desenhar (o véu fora da janela = largar no chão)
var _alvo: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # sem os offsets, dentro de um Button ficava 0×0 (revisão 5)


func destacar(alvo: int) -> void:
	if alvo != _alvo and (com_destaque or alvo == 0):
		_alvo = alvo
		queue_redraw()


func _draw() -> void:
	if _alvo == 0:
		return
	var c: Color = TemaAfterkin.DESTAQUE if _alvo == 1 else TemaAfterkin.ALERTA
	draw_rect(Rect2(Vector2.ZERO, size), Color(c, 0.08))
	draw_rect(Rect2(Vector2.ZERO, size).grow(-1.0), Color(c, 0.8), false, 1.0)


func _can_drop_data(_pos: Vector2, data: Variant) -> bool:
	if tela == null or not data is Dictionary or not (data as Dictionary).has("de"):
		return false
	var ok: bool = bool(tela.call("pode_soltar", data["de"], origem, int((data as Dictionary).get("qtd", 0))))
	tela.call("marcar_alvo", self, ok)
	return ok


func _drop_data(_pos: Vector2, data: Variant) -> void:
	destacar(0)
	tela.call("soltar", data["de"], origem, int((data as Dictionary).get("qtd", 0)))


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		destacar(0)
