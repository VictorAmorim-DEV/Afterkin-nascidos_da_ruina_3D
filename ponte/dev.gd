class_name Dev
extends RefCounted
## Ferramentas de desenvolvimento (painel DEV, monitor, diagnóstico, espécies liberadas na criação). Só valem em build
## de depuração (editor e exportação "debug"): numa exportação de lançamento, OS.is_debug_build() é falso e elas
## somem sozinhas. 'forcar' existe só para os testes (-1 = automático, 0 = desligado, 1 = ligado).

static var forcar: int = -1


static func ativo() -> bool:
	if forcar >= 0:
		return forcar == 1
	return OS.is_debug_build()
