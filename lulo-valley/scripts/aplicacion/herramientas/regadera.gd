class_name Regadera
extends Herramienta

const ICONO: Texture2D = preload("res://assets/sprites/icono_regadera.png")


func _init() -> void:
	nombre = "Regadera"
	icono = ICONO


func usar(parcela: Parcela) -> bool:
	return parcela.regar()
