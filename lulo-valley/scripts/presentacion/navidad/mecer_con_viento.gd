class_name MecerConViento
extends Node
## Inclina (skew) un Node2D según el viento, con suavizado. Se añade como hijo de cualquier
## Sprite2D o Node2D cuyo origen esté en la base. Toma el viento de una ClimaNavidad:
## la indicada en `fuente` o, si no hay, la primera del grupo `fuentes_viento`.
## Para mecer el árbol normal: en arbol.tscn añadir un Node con este script como hijo de
## la raíz y apuntar `objetivo` a su Sprite2D (el origen del árbol ya está en la base).

@export var objetivo: Node2D
@export var fuente: ClimaNavidad
@export var fuerza_referencia: float = 90.0
@export var inclinacion_maxima: float = 0.12
@export var suavizado: float = 4.0

var fuerza_viento: Vector2 = Vector2.ZERO


func _ready() -> void:
	if objetivo == null:
		objetivo = get_parent() as Node2D
	_buscar_fuente()


func _process(delta: float) -> void:
	if fuente == null:
		_buscar_fuente()
	actualizar(delta)


func conectar_fuente(clima: ClimaNavidad) -> void:
	fuente = clima
	clima.viento_cambiado.connect(recibir_viento)
	recibir_viento(clima.velocidad_viento)


func recibir_viento(fuerza: Vector2) -> void:
	fuerza_viento = fuerza


func inclinacion_para(fuerza: Vector2) -> float:
	return clampf(fuerza.x / fuerza_referencia, -1.0, 1.0) * inclinacion_maxima


func actualizar(delta: float) -> void:
	var meta: float = inclinacion_para(fuerza_viento)
	objetivo.skew = lerpf(objetivo.skew, meta, 1.0 - exp(-suavizado * delta))


func _buscar_fuente() -> void:
	var clima := get_tree().get_first_node_in_group(ClimaNavidad.GRUPO_VIENTO) as ClimaNavidad
	if clima != null:
		conectar_fuente(clima)
