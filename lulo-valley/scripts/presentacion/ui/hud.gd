class_name Hud
extends CanvasLayer

const AYUDA: String = "[1-3] Herramienta  Rueda: cambiar  Espacio/clic: usar  F2: pasar día"

@onready var _etiqueta: Label = $EtiquetaHerramienta


func mostrar_herramienta(herramienta: Herramienta) -> void:
	_etiqueta.text = "Herramienta: %s\n%s" % [herramienta.nombre, AYUDA]
