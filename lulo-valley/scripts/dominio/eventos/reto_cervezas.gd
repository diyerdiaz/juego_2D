class_name RetoCervezas
extends RefCounted
## Estado del reto de la alborada, sin nodos. Cada cerveza está en la mesa, en la mano, robada
## por un Gruñón, recuperada (vuelve a la mano) o entregada a un elfo. Al cruzar la línea del
## bosque se roban las que van EN_MANO; las recuperadas no se vuelven a robar. Un índice que no
## existe da el estado INEXISTENTE y se ignora.

enum EstadoCerveza { EN_MESA, EN_MANO, ROBADA, RECUPERADA, ENTREGADA, INEXISTENTE }

const SIN_CERVEZA: int = -1

var _estados: Array[EstadoCerveza] = []


func _init(cantidad_cervezas: int) -> void:
	_estados.resize(maxi(cantidad_cervezas, 0))
	_estados.fill(EstadoCerveza.EN_MESA)


func total() -> int:
	return _estados.size()


func estado(indice: int) -> EstadoCerveza:
	if not _existe(indice):
		return EstadoCerveza.INEXISTENTE
	return _estados[indice]


func en_mesa() -> int:
	return _estados.count(EstadoCerveza.EN_MESA)


## Las que lleva el jugador: recién recogidas o recuperadas.
func en_mano() -> int:
	return _estados.count(EstadoCerveza.EN_MANO) + _estados.count(EstadoCerveza.RECUPERADA)


func robadas() -> int:
	return _estados.count(EstadoCerveza.ROBADA)


func entregadas() -> int:
	return _estados.count(EstadoCerveza.ENTREGADA)


func faltan_por_entregar() -> int:
	return total() - entregadas()


func esta_completado() -> bool:
	return total() > 0 and entregadas() == total()


func texto_contador() -> String:
	return "%d / %d" % [entregadas(), total()]


## Toma la siguiente cerveza de la mesa. Devuelve su índice o SIN_CERVEZA si la mesa quedó vacía.
func recoger() -> int:
	var indice: int = _estados.find(EstadoCerveza.EN_MESA)
	if indice == -1:
		return SIN_CERVEZA
	_estados[indice] = EstadoCerveza.EN_MANO
	return indice


## Los Gruñones se llevan las cervezas que van EN_MANO y devuelve sus índices.
func robar_en_mano() -> Array[int]:
	return _mover_todas(EstadoCerveza.EN_MANO, EstadoCerveza.ROBADA)


func recuperar(indice: int) -> bool:
	if estado(indice) != EstadoCerveza.ROBADA:
		return false
	_estados[indice] = EstadoCerveza.RECUPERADA
	return true


## Entrega todo lo que lleva (recogidas y recuperadas) y devuelve los índices entregados.
func entregar() -> Array[int]:
	var entregadas_ahora: Array[int] = _mover_todas(EstadoCerveza.EN_MANO, EstadoCerveza.ENTREGADA)
	entregadas_ahora.append_array(_mover_todas(EstadoCerveza.RECUPERADA, EstadoCerveza.ENTREGADA))
	entregadas_ahora.sort()
	return entregadas_ahora


func _existe(indice: int) -> bool:
	return indice >= 0 and indice < _estados.size()


func _mover_todas(desde: EstadoCerveza, hasta: EstadoCerveza) -> Array[int]:
	var movidas: Array[int] = []
	for indice in _estados.size():
		if _estados[indice] == desde:
			_estados[indice] = hasta
			movidas.append(indice)
	return movidas
