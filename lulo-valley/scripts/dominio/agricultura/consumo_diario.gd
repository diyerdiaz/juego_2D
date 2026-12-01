class_name ConsumoDiario
extends RefCounted
## Agua y nutrientes que una planta toma del suelo en un día.

var agua: float
var nutrientes: float


func _init(agua_consumida: float = 0.0, nutrientes_consumidos: float = 0.0) -> void:
	agua = agua_consumida
	nutrientes = nutrientes_consumidos
