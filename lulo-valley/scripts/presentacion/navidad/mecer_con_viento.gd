class_name MecerConViento
extends Node
## Inclina (skew) un Node2D según el viento, con suavizado. Se añade como hijo de cualquier
## Sprite2D o Node2D cuyo origen esté en la base. Toma el viento de una ClimaNavidad:
## la indicada en `fuente` o, si no hay, la primera del grupo `fuentes_viento`.
## Para mecer el árbol normal: en arbol.tscn añadir un Node con este script como hijo de
## la raíz y apuntar `objetivo` a su Sprite2D (el origen del árbol ya está en la base).

const FUERZA_REFERENCIA_POR_DEFECTO: float = 90.0
const INCLINACION_MAXIMA_POR_DEFECTO: float = 0.12
const SUAVIZADO_POR_DEFECTO: float = 4.0
const INTERVALO_BUSQUEDA_POR_DEFECTO: float = 1.0

@export var objetivo: Node2D
@export var fuente: ClimaNavidad
@export var fuerza_referencia: float = FUERZA_REFERENCIA_POR_DEFECTO
@export var inclinacion_maxima: float = INCLINACION_MAXIMA_POR_DEFECTO
@export var suavizado: float = SUAVIZADO_POR_DEFECTO
@export var intervalo_busqueda: float = INTERVALO_BUSQUEDA_POR_DEFECTO

var fuerza_viento: Vector2 = Vector2.ZERO

var _temporizador_busqueda: Timer


func _ready() -> void:
	if objetivo == null:
		objetivo = get_parent() as Node2D
	_temporizador_busqueda = Timer.new()
	_temporizador_busqueda.wait_time = intervalo_busqueda
	_temporizador_busqueda.timeout.connect(_buscar_fuente)
	add_child(_temporizador_busqueda)
	if fuente != null:
		conectar_fuente(fuente)
	else:
		_buscar_fuente()
		if fuente == null:
			_temporizador_busqueda.start()


func _process(delta: float) -> void:
	actualizar(delta)


func conectar_fuente(clima: ClimaNavidad) -> void:
	if fuente != null and fuente != clima and fuente.viento_cambiado.is_connected(recibir_viento):
		fuente.viento_cambiado.disconnect(recibir_viento)
	fuente = clima
	fuerza_referencia = clima.datos.fuerza_rafaga_max
	if not clima.viento_cambiado.is_connected(recibir_viento):
		clima.viento_cambiado.connect(recibir_viento)
	recibir_viento(clima.velocidad_viento)
	if _temporizador_busqueda != null:
		_temporizador_busqueda.stop()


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
