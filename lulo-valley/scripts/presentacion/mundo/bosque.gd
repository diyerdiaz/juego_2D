class_name Bosque
extends Node2D
## Puebla un área de baldosas con árboles, arbustos y rocas, siempre igual para la misma semilla.

@export var area: Rect2i
@export var semilla: int = 0
@export_range(0.0, 1.0) var densidad: float = PlanoBosque.DENSIDAD_POR_DEFECTO
@export var separacion_arboles: int = PlanoBosque.SEPARACION_POR_DEFECTO
@export_range(0.0, 1.0) var proporcion_arbustos: float = PlanoBosque.PROPORCION_ARBUSTOS_POR_DEFECTO
@export_range(0.0, 1.0) var proporcion_rocas: float = PlanoBosque.PROPORCION_ROCAS_POR_DEFECTO
@export var exclusiones: Array[Rect2i] = []
@export var arboles_fijos: Array[Vector2i] = []
@export var sendero: Sendero
@export var margen_sendero: int = 1
@export var escena_arbol: PackedScene
@export var escena_arbusto: PackedScene
@export var escena_roca: PackedScene

var colocaciones: Array[ColocacionBosque] = []


func _ready() -> void:
	assert(escena_arbol != null, "Bosque necesita escena_arbol")
	assert(escena_arbusto != null, "Bosque necesita escena_arbusto")
	assert(escena_roca != null, "Bosque necesita escena_roca")
	y_sort_enabled = true
	colocaciones = _crear_plano().generar()
	for colocacion: ColocacionBosque in colocaciones:
		_instanciar(colocacion)


func _crear_plano() -> PlanoBosque:
	var plano := PlanoBosque.new(area, semilla)
	plano.densidad = densidad
	plano.separacion_arboles = separacion_arboles
	plano.proporcion_arbustos = proporcion_arbustos
	plano.proporcion_rocas = proporcion_rocas
	plano.fijos = arboles_fijos
	plano.exclusiones = _zonas_libres()
	return plano


func _zonas_libres() -> Array[Rect2i]:
	var zonas: Array[Rect2i] = exclusiones.duplicate()
	if sendero != null:
		for tramo: Rect2i in sendero.tramos:
			zonas.append(tramo.grow(margen_sendero))
	return zonas


func _instanciar(colocacion: ColocacionBosque) -> void:
	var elemento := _escena_de(colocacion.tipo).instantiate() as Decorado
	elemento.position = MedidasMundo.centro_de(colocacion.baldosa)
	add_child(elemento)
	elemento.aplicar_variante(colocacion.variante)


func _escena_de(tipo: ColocacionBosque.Tipo) -> PackedScene:
	match tipo:
		ColocacionBosque.Tipo.ARBUSTO:
			return escena_arbusto
		ColocacionBosque.Tipo.ROCA:
			return escena_roca
		_:
			return escena_arbol
