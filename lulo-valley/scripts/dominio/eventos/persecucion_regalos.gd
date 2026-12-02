class_name PersecucionRegalos
extends RefCounted
## Estado de la persecución de Nochebuena, sin nodos: cada regalo pasa por sin entregar, en la
## casa, robado y recuperado (o perdido si amanece con él en manos de los Gruñones).

enum EstadoRegalo { SIN_ENTREGAR, EN_CASA, ROBADO, RECUPERADO, PERDIDO }
enum Resultado { EN_CURSO, VICTORIA, DERROTA }

## Minuto del reloj (contado desde el día en que empezó la noche) en que amanece.
const MINUTO_AMANECER: int = Calendario.MINUTOS_POR_DIA + Calendario.MINUTOS_INICIO_DIA
## Minutos que la noche sigue abierta tras el amanecer para la ceremonia de los elfos.
const MARGEN_TRAS_AMANECER: int = 90
const SIN_REGALO: int = -1

var _estados: Array[EstadoRegalo] = []
var _orden_de_recuperacion: Array[int] = []
var _amanecio: bool = false


func _init(cantidad_regalos: int) -> void:
	_estados.resize(cantidad_regalos)
	_estados.fill(EstadoRegalo.SIN_ENTREGAR)


static func es_amanecer(minutos_del_dia: int) -> bool:
	return minutos_del_dia >= MINUTO_AMANECER


func total() -> int:
	return _estados.size()


func recuperados() -> int:
	return _orden_de_recuperacion.size()


## Regalos que siguen en manos de los Gruñones.
func pendientes() -> int:
	return _estados.count(EstadoRegalo.ROBADO)


func hay_persecucion() -> bool:
	return pendientes() > 0


func texto_contador() -> String:
	return "%d/%d" % [recuperados(), total()]


func dejar_regalo(indice: int) -> bool:
	return _cambiar(indice, EstadoRegalo.SIN_ENTREGAR, EstadoRegalo.EN_CASA)


func robar(indice: int) -> bool:
	return _cambiar(indice, EstadoRegalo.EN_CASA, EstadoRegalo.ROBADO)


func recuperar(indice: int) -> bool:
	if _amanecio or not _cambiar(indice, EstadoRegalo.ROBADO, EstadoRegalo.RECUPERADO):
		return false
	_orden_de_recuperacion.append(indice)
	return true


## Llega el día: lo que seguía robado ya no se puede recuperar.
func amanecer() -> void:
	_amanecio = true
	for indice in _estados.size():
		if _estados[indice] == EstadoRegalo.ROBADO:
			_estados[indice] = EstadoRegalo.PERDIDO


func resultado() -> Resultado:
	if recuperados() == total():
		return Resultado.VICTORIA
	return Resultado.DERROTA if _amanecio else Resultado.EN_CURSO


## Índices de los regalos recuperados, en el orden en que se recuperaron.
func regalos_recuperados() -> Array[int]:
	return _orden_de_recuperacion.duplicate()


## El k-ésimo elfo recibe el k-ésimo regalo recuperado; si ya no hay, no recibe ninguno.
func regalo_para_elfo(elfo: int) -> int:
	if elfo < 0 or elfo >= _orden_de_recuperacion.size():
		return SIN_REGALO
	return _orden_de_recuperacion[elfo]


func _cambiar(indice: int, desde: EstadoRegalo, hasta: EstadoRegalo) -> bool:
	if indice < 0 or indice >= _estados.size() or _estados[indice] != desde:
		return false
	_estados[indice] = hasta
	return true
