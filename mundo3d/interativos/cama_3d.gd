# Portado de: scripts/world/cama_no.gd e scripts/ui/menu_cama.gd (2D v2d-final). Regras do sono em Sono (core).
# Renascer na cama (Respawn) entra com o fluxo da morte, na 02.5.
class_name Cama3D
extends Interativo
## Cama montada por um jogador (estrado e colchão, 1 × 2 m, sem colisão, como no 2D). E perto: menu com
## descansar, dormir, recolher (só o dono) ou cancelar. Qualquer um pode deitar nela (regra do co-op).

var dono: Node3D = null                      ## corpo de quem montou (null = cama do mundo, ninguém recolhe)


func _ready() -> void:
	super()
	prioridade = PRIORIDADE_PRINCIPAL
	meia_base = Vector2(0.5, 1.0)
	alcance_m = RegrasSobrevivencia.num("cama", "alcance_m")
	add_to_group("cama")
	var estrado := BoxMesh.new()
	estrado.size = Vector3(1.0, 0.2, 2.0)
	malha(estrado, Color(0.42, 0.3, 0.18), Vector3(0, 0.1, 0))
	var colchao := BoxMesh.new()
	colchao.size = Vector3(0.9, 0.12, 1.85)
	malha(colchao, Color(0.62, 0.6, 0.52), Vector3(0, 0.26, 0))


func texto(corpo: Node3D) -> String:
	var d: PersonagemDados = _dados(corpo)
	if d == null or d.morto:
		return ""
	return "E — levantar" if d.descansando else "E — cama"


func opcoes(corpo: Node3D) -> Array:
	var d: PersonagemDados = _dados(corpo)
	if d == null:
		return []
	if d.descansando:
		return [opcao("Levantar", func() -> void: levantar(corpo))]
	var ops: Array = [opcao("Deitar e descansar", func() -> void: descansar(corpo)),
		opcao("Deitar e dormir", func() -> void: dormir(corpo))]
	if dono == null or dono == corpo:
		ops.append(opcao("Recolher a cama", func() -> void: recolher(corpo)))
	ops.append(opcao("Cancelar", func() -> void: pass))
	return ops


func descansar(corpo: Node3D) -> void:
	var d: PersonagemDados = _dados(corpo)
	var msg: String = Sono.descansar(d, Interacoes.perigo_perto(corpo))
	if d.descansando:
		corpo.global_position = global_position + Vector3(0, 0.35, 0)
		if corpo.has_method("definir_postura"):
			corpo.call("definir_postura", 2)       # Jogador.Postura.DEITADO
	d.avisar(msg)


func levantar(corpo: Node3D) -> void:
	var d: PersonagemDados = _dados(corpo)
	d.avisar(Sono.levantar(d))
	if corpo.has_method("definir_postura"):
		corpo.call("definir_postura", 0)


func dormir(corpo: Node3D) -> void:
	var d: PersonagemDados = _dados(corpo)
	d.avisar(Sono.dormir(d, Relogio.do_mundo, Interacoes.perigo_perto(corpo)))


func recolher(corpo: Node3D) -> void:
	var d: PersonagemDados = _dados(corpo)
	if d.inventario.adicionar_parcial("cama", 1) > 0:
		d.avisar("Mochila cheia! Libere um espaço para recolher a cama.")
		return
	d.avisar("Você recolheu a cama.")
	remove_from_group("cama")
	queue_free()
