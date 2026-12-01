class_name Azada
extends Herramienta


func _init() -> void:
	nombre = "Azada"


func usar(parcela: Parcela) -> bool:
	return parcela.preparar()
