extends SceneTree
## Carga cada .gd de res://scripts y res://tests; sale con 1 si alguno no compila.
## Los avisos configurados como error en project.godot también hacen fallar la carga.

const CARPETAS: Array[String] = ["res://scripts", "res://tests"]


func _initialize() -> void:
	var fallos: int = 0
	for carpeta in CARPETAS:
		for ruta in _listar_gd(carpeta):
			var recurso: Resource = ResourceLoader.load(ruta, "", ResourceLoader.CACHE_MODE_IGNORE)
			var script := recurso as GDScript
			if script == null or not script.can_instantiate():
				printerr("FALLO al cargar: ", ruta)
				fallos += 1
	print("Scripts con error: ", fallos)
	quit(1 if fallos > 0 else 0)


func _listar_gd(carpeta: String) -> Array[String]:
	var resultado: Array[String] = []
	for archivo in DirAccess.get_files_at(carpeta):
		if archivo.ends_with(".gd"):
			resultado.append(carpeta.path_join(archivo))
	for sub in DirAccess.get_directories_at(carpeta):
		resultado.append_array(_listar_gd(carpeta.path_join(sub)))
	return resultado
