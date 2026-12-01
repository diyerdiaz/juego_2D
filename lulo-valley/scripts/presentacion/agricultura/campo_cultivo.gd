class_name CampoCultivo
extends Node2D
## Instancia una rejilla de parcelas. No conoce su lógica interna.

const LADO_CELDA: int = 32

@export var columnas: int = 6
@export var filas: int = 4
@export var escena_parcela: PackedScene


func _ready() -> void:
	for fila in filas:
		for columna in columnas:
			_crear_parcela(Vector2i(columna, fila))


func _crear_parcela(celda: Vector2i) -> void:
	var vista := escena_parcela.instantiate() as Node2D
	vista.position = Vector2(celda * LADO_CELDA) + Vector2.ONE * (LADO_CELDA / 2.0)
	add_child(vista)
