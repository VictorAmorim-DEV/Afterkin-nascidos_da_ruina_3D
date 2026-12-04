class_name Interativo
extends Node3D
## Base dos pontos de interação do mundo (água, fogueira, cama...). Entra no grupo "interativo" e responde ao
## contrato de Interacoes (ponte): prioridade, alcance_m, texto(corpo) e opcoes(corpo).
## Tudo o que define um interativo são @export simples + para_dict(): o AWE vai poder colocá-los e configurá-los.
## O visual é PROVISÓRIO (malhas primitivas criadas aqui); o modelo definitivo vem no M3D-04/05.

## Prioridade contextual: só desempata objetos praticamente à mesma distância (Interacoes.melhor).
const PRIORIDADE_PRINCIPAL: int = 10          ## contêineres, loot, portas, camas, bancadas (e NPCs, veículos, cadáveres)
const PRIORIDADE_SUPORTE: int = 5             ## fogueiras, água e outras interações de suporte

@export var prioridade: int = PRIORIDADE_SUPORTE
@export var alcance_m: float = 1.6
## Meia largura (x) e meia profundidade (z) da base, em metros: a distância de interação vai até a borda do objeto,
## não até o centro (um objeto grande se alcança encostando nele). Zero = um ponto.
@export var meia_base: Vector2 = Vector2.ZERO
## "mapa" = faz parte do mapa (posto na cena ou pelo AWE); "partida" = criado jogando (montado, largado).
## O save da 02.5 guarda o estado dos dois, mas só recria os da partida.
@export_enum("mapa", "partida") var origem: String = "mapa"


func _ready() -> void:
	add_to_group("interativo")


func texto(_corpo: Node3D) -> String:
	return ""


## Ponto da base (no plano do chão) mais perto do corpo, com a rotação do objeto: onde se "encosta" para interagir.
func ponto_interacao(corpo: Node3D) -> Vector2:
	var c: Vector2 = Plano.de(self)
	if meia_base == Vector2.ZERO:
		return c
	var ang: float = global_rotation.y
	var local: Vector2 = (Plano.de(corpo) - c).rotated(ang)
	return c + local.clamp(-meia_base, meia_base).rotated(-ang)


func opcoes(_corpo: Node3D) -> Array:
	return []


## Para o save (02.5) e para o AWE: tipo + posição + o que cada um acrescenta.
func para_dict() -> Dictionary:
	return {"tipo": get_script().get_global_name(), "origem": origem, "pos": [global_position.x, global_position.y, global_position.z]}


func _dados(corpo: Node3D) -> PersonagemDados:
	return Jogadores.dados_de(corpo)


static func opcao(t: String, acao: Callable) -> Dictionary:
	return {"texto": t, "acao": acao}


## Malha simples com uma cor (visual provisório).
func malha(m: Mesh, cor: Color, pos: Vector3, emissao: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = 0.9
	if emissao > 0.0:
		mat.emission_enabled = true
		mat.emission = cor
		mat.emission_energy_multiplier = emissao
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi
