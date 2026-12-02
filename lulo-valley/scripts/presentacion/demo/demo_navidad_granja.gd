class_name DemoNavidadGranja
extends Node2D
## Demostración guionizada de la Navidad en la granja real: el jugador sale de la casa decorada
## sobre el pasto nevado, pasa junto al árbol y los muñecos, sale por el portón, sigue el
## sendero hasta la novena y, al pulsar E, recibe la bienvenida de los elfos.

signal demo_terminada

const ZOOM_DEMO: Vector2 = Vector2(2, 2)
const VELOCIDAD_DEMO: float = 150.0
const TIEMPO_MAXIMO_TRAMO: float = 8.0
const LLEGADA: float = 3.0
const DISTANCIA_JUNTO_AL_ARBOL: float = 60.0
const DISTANCIA_A_LA_NOVENA: float = 30.0
const FRENTE_A_LA_NOVENA: Vector2 = Vector2(0, 74)
const RAFAGA_A_LA_DERECHA: Vector2 = Vector2(95, 6)
const RAFAGA_A_LA_IZQUIERDA: Vector2 = Vector2(-95, -6)
const ANCHO_CLIMA: float = 520.0
const ALTO_CLIMA: float = 300.0
const BOLAS_CLIMA: int = 120
const PAUSA_CORTA: float = 0.5
const PAUSA_BIENVENIDA: float = 2.5
const TEXTO_SALIDA: String = "1. Sale de la casa decorada, sobre el pasto nevado"
const TEXTO_ARBOL: String = "2. Pasa junto al árbol de Navidad y los muñecos"
const TEXTO_PORTON: String = "3. Sale por el portón y sigue el sendero"
const TEXTO_LLEGADA: String = "4. Llega a la novena y pulsa E"
const TEXTO_BIENVENIDA: String = "5. ¡Los elfos le dan la bienvenida!"
const RUTA_SALIDA: Array[Vector2] = [Vector2(-112, 10), Vector2(-54, 10)]
const PUNTO_BAJO_EL_ARBOL: Vector2 = Vector2(-16, -26)
const RUTA_ARBOL: Array[Vector2] = [Vector2(-54, -26), PUNTO_BAJO_EL_ARBOL, Vector2(60, -26)]
const RUTA_PORTON: Array[Vector2] = [Vector2(190, -26), Vector2(190, -48), Vector2(420, -48)]
const RUTA_NOVENA: Array[Vector2] = [Vector2(560, -48)]

@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var ruta_completa: bool = true
var paso_junto_al_arbol: bool = false
var salio_por_el_porton: bool = false
var llego_a_la_novena: bool = false
var recibio_la_bienvenida: bool = false

var _modo_previo: TemporadaNavidad.Modo = TemporadaNavidad.Modo.AUTOMATICO

@onready var _jugador: Jugador = $Granja/Jugador
@onready var _camara: Camera2D = $Granja/Jugador/Camera2D
@onready var _clima: ClimaNavidad = $Granja/Jugador/Camera2D/ClimaNavidad
@onready var _arbol: Node2D = $Granja/DecoracionNavidad/ArbolNavidad
@onready var _cerramiento: Cerramiento = $Granja/Cerramiento
@onready var _novena: Novena = $Granja/Novena
@onready var _texto: Label = $Narracion/Texto


func _enter_tree() -> void:
	_modo_previo = TemporadaNavidad.modo
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA


func _exit_tree() -> void:
	TemporadaNavidad.modo = _modo_previo


func _ready() -> void:
	_jugador.global_position = ($Granja/Casa/MarcadorSalida as Node2D).global_position
	_jugador.velocidad = VELOCIDAD_DEMO
	_jugador.control_manual = false
	_camara.zoom = ZOOM_DEMO
	_camara.reset_smoothing()
	_novena.bienvenida_dada.connect(func() -> void: recibio_la_bienvenida = true)
	_ampliar_clima()
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _ejecutar() -> void:
	_clima.lanzar_rafaga(RAFAGA_A_LA_DERECHA)
	await _narrar(TEXTO_SALIDA, PAUSA_CORTA)
	await _recorrer(RUTA_SALIDA)
	await _narrar(TEXTO_ARBOL, 0.0)
	await _recorrer(RUTA_ARBOL)
	await _narrar(TEXTO_PORTON, 0.0)
	_clima.lanzar_rafaga(RAFAGA_A_LA_IZQUIERDA)
	await _recorrer(RUTA_PORTON)
	salio_por_el_porton = _jugador.global_position.x > _borde_este_del_lote()
	await _narrar(TEXTO_LLEGADA, 0.0)
	await _recorrer(RUTA_NOVENA)
	await _saludar()
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _ampliar_clima() -> void:
	var amplios: DatosClimaNavidad = _clima.datos.duplicate() as DatosClimaNavidad
	amplios.ancho_area = ANCHO_CLIMA
	amplios.alto_area = ALTO_CLIMA
	amplios.cantidad_bolas = BOLAS_CLIMA
	_clima.aplicar_datos(amplios)


func _recorrer(ruta: Array[Vector2]) -> void:
	for punto: Vector2 in ruta:
		var llego: bool = await _ir_a(punto)
		ruta_completa = ruta_completa and llego
		if punto == PUNTO_BAJO_EL_ARBOL:
			var distancia: float = _jugador.global_position.distance_to(_arbol.global_position)
			paso_junto_al_arbol = distancia < DISTANCIA_JUNTO_AL_ARBOL


func _saludar() -> void:
	_jugador.mirar_hacia(Vector2.UP)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var frente: Vector2 = _novena.to_global(FRENTE_A_LA_NOVENA)
	llego_a_la_novena = _jugador.global_position.distance_to(frente) < DISTANCIA_A_LA_NOVENA
	await _narrar(TEXTO_BIENVENIDA, 0.0)
	_jugador.interactuar()
	await _esperar(PAUSA_BIENVENIDA)


func _borde_este_del_lote() -> float:
	return MedidasMundo.a_pixeles(_cerramiento.area).end.x


func _ir_a(destino: Vector2) -> bool:
	var restante: float = TIEMPO_MAXIMO_TRAMO
	while restante > 0.0 and _jugador.global_position.distance_to(destino) > LLEGADA:
		_jugador.entrada_externa = (destino - _jugador.global_position).normalized()
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
	_jugador.entrada_externa = Vector2.ZERO
	await get_tree().physics_frame
	return _jugador.global_position.distance_to(destino) <= LLEGADA


func _narrar(mensaje: String, pausa: float) -> void:
	_texto.text = mensaje
	await _esperar(pausa)


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos * ritmo).timeout
