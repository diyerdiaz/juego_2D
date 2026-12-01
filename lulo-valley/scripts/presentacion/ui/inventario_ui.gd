class_name InventarioUi
extends Control
## Rejilla del inventario. Se abre y cierra con `abrir_inventario` sin pausar el juego.

@export var escena_casilla: PackedScene

var _inventario: Inventario = null

@onready var _rejilla: GridContainer = %Rejilla


func configurar(inventario: Inventario) -> void:
	if _inventario != null:
		_inventario.cambiado.disconnect(_actualizar)
	_inventario = inventario
	_inventario.cambiado.connect(_actualizar)
	_crear_casillas()
	_actualizar()


func abrir() -> void:
	visible = true


func cerrar() -> void:
	visible = false


func esta_abierto() -> bool:
	return visible


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("abrir_inventario"):
		visible = not visible
		get_viewport().set_input_as_handled()


func _crear_casillas() -> void:
	for casilla in _rejilla.get_children():
		casilla.queue_free()
		_rejilla.remove_child(casilla)
	for i in _inventario.cantidad_espacios():
		_rejilla.add_child(escena_casilla.instantiate())


func _actualizar() -> void:
	for i in _rejilla.get_child_count():
		(_rejilla.get_child(i) as CasillaInventario).mostrar(_inventario.espacio(i))
