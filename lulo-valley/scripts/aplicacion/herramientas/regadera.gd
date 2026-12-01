class_name Regadera
extends Herramienta


func _init() -> void:
	nombre = "Regadera"


func usar(parcela: Parcela) -> bool:
	return parcela.regar()
