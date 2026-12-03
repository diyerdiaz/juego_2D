class_name DeteccionTactil
extends RefCounted
## Decide si el dispositivo es táctil (celular o navegador del celular).

const CARACTERISTICAS: Array[String] = ["mobile", "web_android", "web_ios"]


static func hay_pantalla_tactil() -> bool:
	if DisplayServer.is_touchscreen_available():
		return true
	for caracteristica: String in CARACTERISTICAS:
		if OS.has_feature(caracteristica):
			return true
	return false
