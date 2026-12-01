class_name ZonaInteraccion
extends Area2D
## Detecta lo que hay enfrente, lo resalta y le entrega la herramienta activa.
## No conoce a `Parcela` ni a `Cama`: habla con nodos del grupo "parcelas" (herramientas)
## y del grupo "interactuables" (método `interactuar()`).

signal herramienta_cambiada(herramienta: Herramienta)

const DISTANCIA: float = 24.0
const GRUPO_PARCELAS: StringName = &"parcelas"
const GRUPO_INTERACTUABLES: StringName = &"interactuables"

var _selector: SelectorHerramientas = null
var _resaltada: Area2D = null


func configurar(selector: SelectorHerramientas) -> void:
	_selector = selector
	_selector.herramienta_cambiada.connect(herramienta_cambiada.emit)


func _physics_process(_delta: float) -> void:
	_actualizar_resaltado(_objetivo())


func apuntar(direccion: Vector2) -> void:
	position = direccion * DISTANCIA


func usar_herramienta() -> bool:
	var objetivo: Area2D = _objetivo()
	if objetivo == null or _selector == null:
		return false
	return objetivo.call("recibir_herramienta", _selector.actual()) as bool


func interactuar() -> bool:
	var objetivo: Area2D = _mas_cercano(GRUPO_INTERACTUABLES)
	if objetivo == null or not objetivo.has_method("interactuar"):
		return false
	return objetivo.call("interactuar") as bool


func seleccionar(indice: int) -> void:
	if _selector != null:
		_selector.seleccionar(indice)


func siguiente() -> void:
	if _selector != null:
		_selector.siguiente()


func anterior() -> void:
	if _selector != null:
		_selector.anterior()


func herramienta_actual() -> Herramienta:
	return null if _selector == null else _selector.actual()


func cantidad_herramientas() -> int:
	return 0 if _selector == null else _selector.cantidad()


func _objetivo() -> Area2D:
	return _mas_cercano(GRUPO_PARCELAS)


func _mas_cercano(grupo: StringName) -> Area2D:
	var mejor: Area2D = null
	for area in get_overlapping_areas():
		if not area.is_in_group(grupo):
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
