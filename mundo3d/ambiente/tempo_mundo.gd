class_name TempoMundo
extends Node
## Faz o relógio do mundo andar: um por mundo, na cena do lugar. Cria o Relogio, o registra em Relogio.do_mundo
## e o avança a cada quadro. Com o jogo pausado (menu), o tempo para. O ciclo solar (M3D-02.6) vai ler este relógio.

@export var dia_inicial: int = 1
@export_range(0.0, 1439.0, 1.0) var minutos_iniciais: float = 480.0   ## 08:00, como no 2D

var relogio: Relogio = Relogio.new()
var _dono: bool = false                         ## só quem criou o relógio o faz andar (nada de contar o tempo duas vezes)


func _enter_tree() -> void:
	if Relogio.do_mundo == null:
		relogio.definir(dia_inicial, minutos_iniciais)
		Relogio.do_mundo = relogio
		_dono = true
	else:
		relogio = Relogio.do_mundo                # outro TempoMundo já criou o relógio do mundo: só usa o mesmo


func _exit_tree() -> void:
	if _dono and Relogio.do_mundo == relogio:
		Relogio.do_mundo = null
	_dono = false


func _process(delta: float) -> void:
	if _dono:
		relogio.avancar_real(delta)
