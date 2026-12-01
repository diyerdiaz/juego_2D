class_name ZonaInteraccion
extends Area2D
## Detecta lo que hay enfrente, lo resalta y le entrega la herramienta activa.
## No conoce a `Parcela`: solo habla con nodos del grupo "parcelas".

signal herramienta_cambiada(herramienta: Herramienta)

const DISTANCIA: float = 24.0
const GRUPO_PARCELAS: StringName = &"parcelas"
const CULTIVO_INICIAL: DatosCultivo = preload("res://datos/cultivos/lulo.tres")

var _selector: SelectorHerramientas
var _resaltada: Area2D = null


func _init() -> void:
	var herramientas: Array[Herramienta] = [
		Azada.new(), BolsaSemillas.new(CULTIVO_INICIAL), Regadera.new()
	]
	_selector = SelectorHerramientas.new(herramientas)
	_selector.herramienta_cambiada.connect(herramienta_cambiada.emit)


func _physics_process(_delta: float) -> void:
	_actualizar_resaltado(_objetivo())


func apuntar(direccion: Vector2) -> void:
	position = direccion * DISTANCIA


func usar_herramienta() -> bool:
	var objetivo: Area2D = _objetivo()
	if objetivo == null:
		return false
	return objetivo.call("recibir_herramienta", _selector.actual()) as bool


func seleccionar(indice: int) -> void:
	_selector.seleccionar(indice)


func siguiente() -> void:
	_selector.siguiente()


func anterior() -> void:
	_selector.anterior()


func herramienta_actual() -> Herramienta:
	return _selector.actual()


func _objetivo() -> Area2D:
	var mejor: Area2D = null
	for area in get_overlapping_areas():
		if not area.is_in_group(GRUPO_PARCELAS):
			continue
		if mejor == null or _mas_cerca(area, mejor):
			mejor = area
	return mejor


func _mas_cerca(a: Area2D, b: Area2D) -> bool:
	var origen: Vector2 = global_position
	return a.global_position.distance_to(origen) < b.global_position.distance_to(origen)


func _actualizar_resaltado(nueva: Area2D) -> void:
	if nueva == _resaltada:
		return
	if is_instance_valid(_resaltada):
		_resaltada.call("resaltar", false)
	_resaltada = nueva
	if _resaltada != null:
		_resaltada.call("resaltar", true)
