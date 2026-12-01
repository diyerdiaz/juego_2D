class_name Azada
extends Herramienta

const ICONO: Texture2D = preload("res://assets/sprites/icono_azada.png")


func _init() -> void:
	nombre = "Azada"
	icono = ICONO


func usar(parcela: Parcela) -> bool:
	return parcela.preparar()
