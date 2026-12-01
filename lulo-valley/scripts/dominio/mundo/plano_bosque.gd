class_name PlanoBosque
extends RefCounted
## Reparte árboles, arbustos y rocas en un área de baldosas de forma reproducible (semilla fija).
## Nunca pone dos elementos en la misma baldosa, separa los árboles y respeta las exclusiones.

const SEPARACION_POR_DEFECTO: int = 2
const VARIANTES_POR_DEFECTO: int = 2
const DENSIDAD_POR_DEFECTO: float = 0.15
const PROPORCION_ARBUSTOS_POR_DEFECTO: float = 0.25
const PROPORCION_ROCAS_POR_DEFECTO: float = 0.1

var area: Rect2i
var semilla: int
var densidad: float = DENSIDAD_POR_DEFECTO
var separacion_arboles: int = SEPARACION_POR_DEFECTO
var variantes_arbol: int = VARIANTES_POR_DEFECTO
var proporcion_arbustos: float = PROPORCION_ARBUSTOS_POR_DEFECTO
var proporcion_rocas: float = PROPORCION_ROCAS_POR_DEFECTO
var exclusiones: Array[Rect2i] = []
var fijos: Array[Vector2i] = []

var _rng := RandomNumberGenerator.new()
var _colocaciones: Array[ColocacionBosque] = []
var _ocupadas: Dictionary = {}


func _init(p_area: Rect2i, p_semilla: int) -> void:
	area = p_area
	semilla = p_semilla


func generar() -> Array[ColocacionBosque]:
	_rng.seed = semilla
	_colocaciones = []
	_ocupadas = {}
	for baldosa: Vector2i in fijos:
		_anadir(ColocacionBosque.Tipo.ARBOL, baldosa)
	var candidatas: Array[Vector2i] = _baldosas_libres()
	var objetivo: int = int(candidatas.size() * densidad)
	_mezclar(candidatas)
	for baldosa: Vector2i in candidatas:
		if _colocaciones.size() - fijos.size() >= objetivo:
			break
		_intentar(baldosa)
	return _colocaciones


func _intentar(baldosa: Vector2i) -> void:
	var tipo: ColocacionBosque.Tipo = _elegir_tipo()
	if _cabe(tipo, baldosa):
		_anadir(tipo, baldosa)


func _elegir_tipo() -> ColocacionBosque.Tipo:
	var sorteo: float = _rng.randf()
	if sorteo < proporcion_rocas:
		return ColocacionBosque.Tipo.ROCA
	if sorteo < proporcion_rocas + proporcion_arbustos:
		return ColocacionBosque.Tipo.ARBUSTO
	return ColocacionBosque.Tipo.ARBOL


func _cabe(tipo: ColocacionBosque.Tipo, baldosa: Vector2i) -> bool:
	if _ocupadas.has(baldosa):
		return false
	if tipo != ColocacionBosque.Tipo.ARBOL:
		return true
	for colocacion: ColocacionBosque in _colocaciones:
		if colocacion.tipo == ColocacionBosque.Tipo.ARBOL and _cerca(colocacion.baldosa, baldosa):
			return false
	return true


func _cerca(a: Vector2i, b: Vector2i) -> bool:
	var distancia: Vector2i = (a - b).abs()
	return maxi(distancia.x, distancia.y) < separacion_arboles


func _anadir(tipo: ColocacionBosque.Tipo, baldosa: Vector2i) -> void:
	var variante: int = 0
	if tipo == ColocacionBosque.Tipo.ARBOL:
		variante = _rng.randi_range(0, variantes_arbol - 1)
	_colocaciones.append(ColocacionBosque.new(tipo, baldosa, variante))
	_ocupadas[baldosa] = true


func _baldosas_libres() -> Array[Vector2i]:
	var libres: Array[Vector2i] = []
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if not _excluida(Vector2i(x, y)):
				libres.append(Vector2i(x, y))
	return libres


func _excluida(baldosa: Vector2i) -> bool:
	for exclusion: Rect2i in exclusiones:
		if exclusion.has_point(baldosa):
			return true
	return false


func _mezclar(baldosas: Array[Vector2i]) -> void:
	for i in range(baldosas.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var guardada: Vector2i = baldosas[i]
		baldosas[i] = baldosas[j]
		baldosas[j] = guardada
