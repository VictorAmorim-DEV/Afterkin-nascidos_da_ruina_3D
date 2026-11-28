class_name Plano
extends RefCounted
## Ponte de coordenadas entre a lógica (plano do chão) e o 3D.
## 1 unidade = 1 metro. O chão é o plano XZ e Y aponta para cima.
## A lógica (core/) trabalha com Vector2(x, z) em metros; só esta classe sabe disso.

## 1 m em unidades do 2D (IsoMath.METRO do v2d-final). Só serve para converter valores portados.
const METRO_2D: float = 49.48


## Posição de um nó no plano do chão, em metros.
static func de(no: Node3D) -> Vector2:
	var p: Vector3 = no.global_position
	return Vector2(p.x, p.z)


## Ponto do plano para o espaço 3D, na altura y.
static func para_3d(p: Vector2, y: float = 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)


## Distância no chão (ignora a altura).
static func dist(a: Vector2, b: Vector2) -> float:
	return a.distance_to(b)


## Distância no chão entre dois nós.
static func dist_nos(a: Node3D, b: Node3D) -> float:
	return de(a).distance_to(de(b))


## Vetor 3D projetado no chão (descarta Y).
static func achatar(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


## Valor do 2D (u) para metros. Ex.: velocidade 78 u/s → 1,58 m/s.
static func metros_do_2d(u: float) -> float:
	return u / METRO_2D


## Posição lógica do 2D (u, no plano "mundo") para o plano 3D em metros.
static func ponto_do_2d(p: Vector2) -> Vector2:
	return p / METRO_2D
