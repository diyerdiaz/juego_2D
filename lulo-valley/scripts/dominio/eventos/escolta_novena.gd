class_name EscoltaNovena
extends RefCounted
## José y María caminan por una ruta de `longitud` px. María va `rezago` px detrás de José. Si un
## Gruñón los alcanza se detienen asustados hasta que no quede ninguno; nunca hay derrota. Los
## `hitos` (fracciones 0..1 del recorrido de José) marcan cuándo sale cada Gruñón.

enum Fase { CAMINANDO, ASUSTADOS, LLEGARON }

var _longitud: float
var _velocidad: float
var _rezago: float
var _hitos: PackedFloat32Array
var _recorrido: float = 0.0
var _amenazas: int = 0
var _hitos_tomados: int = 0


func _init(longitud: float, velocidad: float, rezago: float, hitos: PackedFloat32Array) -> void:
	_longitud = longitud
	_velocidad = velocidad
	_rezago = rezago
	_hitos = hitos.duplicate()
	_hitos.sort()


func es_valida() -> bool:
	var hitos_en_rango: bool = _hitos.is_empty() or (_hitos[0] >= 0.0 and _hitos[-1] <= 1.0)
	return _longitud > 0.0 and _velocidad > 0.0 and _rezago >= 0.0 and hitos_en_rango


func fase() -> Fase:
	if llegaron():
		return Fase.LLEGARON
	return Fase.ASUSTADOS if _amenazas > 0 else Fase.CAMINANDO


func llegaron() -> bool:
	return _recorrido >= _longitud + _rezago


func amenazas() -> int:
	return _amenazas


func hitos_totales() -> int:
	return _hitos.size()


func distancia_de_jose() -> float:
	return minf(_recorrido, _longitud)


func distancia_de_maria() -> float:
	return clampf(_recorrido - _rezago, 0.0, _longitud)


func progreso() -> float:
	return distancia_de_jose() / _longitud


## Camina `segundos` si nada los amenaza. Devuelve los px recorridos.
func avanzar(segundos: float) -> float:
	if segundos <= 0.0 or _amenazas > 0:
		return 0.0
	var antes: float = _recorrido
	_recorrido = minf(_recorrido + segundos * _velocidad, _longitud + _rezago)
	return _recorrido - antes


func amenazar() -> void:
	if not llegaron():
		_amenazas += 1


func amenaza_terminada() -> void:
	_amenazas = maxi(_amenazas - 1, 0)


## Cuántos hitos se cruzaron desde la última vez (cada uno se entrega una sola vez).
func tomar_hitos() -> int:
	var cruzados: int = 0
	while _hitos_tomados < _hitos.size() and _hitos[_hitos_tomados] * _longitud <= _recorrido:
		_hitos_tomados += 1
		cruzados += 1
	return cruzados
