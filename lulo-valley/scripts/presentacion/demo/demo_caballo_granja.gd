class_name DemoCaballoGranja
extends Node2D
## Demostración guionizada: el jugador monta el caballo de la granja, sale por el portón,
## galopa por el sendero hacia el bosque y regresa al lote.

signal demo_terminada

const POSICION_INICIAL: Vector2 = Vector2(-48, 16)
const ZOOM_DEMO: Vector2 = Vector2(2, 2)
const TIEMPO_MAXIMO_TRAMO: float = 8.0
const FRAMES_PARA_DAR_POR_BLOQUEADO: int = 8
const AVANCE_MINIMO: float = 0.2
const DISTANCIA_PARA_MONTAR: float = 40.0
const BALDOSAS_SENDERO_ADENTRO: int = 3
const MARGEN_FUERA_DEL_PORTON: float = 64.0
const PAUSA_CORTA: float = 0.3

@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var monto_el_caballo: bool = false
var salio_por_el_porton: bool = false
var llego_al_bosque: bool = false
var volvio_al_lote: bool = false

var _lugar_del_caballo: Vector2 = Vector2.ZERO

@onready var _jugador: Jugador = $Granja/Jugador
@onready var _caballo: Caballo = $Granja/Caballo
@onready var _camara: Camera2D = $Granja/Jugador/Camera2D
@onready var _cerramiento: Cerramiento = $Granja/Cerramiento
@onready var _sendero: Sendero = $Granja/Sendero
@onready var _texto: Label = $Narracion/Texto


func _ready() -> void:
	_jugador.position = POSICION_INICIAL
	_jugador.control_manual = false
	_caballo.control_manual = false
	_lugar_del_caballo = _caballo.position
	_camara.zoom = ZOOM_DEMO
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _ejecutar() -> void:
	await _caminar_hasta_el_caballo()
	await _montar()
	await _salir_por_el_porton()
	await _seguir_el_sendero()
	await _volver_y_desmontar()
	await _narrar("Fin de la demostración", 0.6)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _caminar_hasta_el_caballo() -> void:
	await _narrar("1. El jugador camina por la granja hasta el caballo", PAUSA_CORTA)
	await _ir_a(_jugador, _entrada_jugador, Vector2(POSICION_INICIAL.x, _lugar_del_caballo.y))
	await _ir_a(
		_jugador, _entrada_jugador, _lugar_del_caballo - Vector2(DISTANCIA_PARA_MONTAR, 0.0)
	)


func _montar() -> void:
	await _narrar("2. Pulsa E y lo monta", PAUSA_CORTA)
	_jugador.interactuar()
	monto_el_caballo = _caballo.tiene_jinete()
	await _esperar(PAUSA_CORTA)


func _salir_por_el_porton() -> void:
	await _narrar("3. Galopa y sale por el portón", PAUSA_CORTA)
	var este: float = MedidasMundo.a_pixeles(_cerramiento.area).end.x
	await _ir_a(_caballo, _entrada_caballo, Vector2(este + MARGEN_FUERA_DEL_PORTON, _fila()))
	salio_por_el_porton = _caballo.position.x > este


func _seguir_el_sendero() -> void:
	await _narrar("4. Sigue el sendero hacia el bosque", PAUSA_CORTA)
	await _ir_a(_caballo, _entrada_caballo, Vector2(_columna_del_sendero(), _fila()))
	await _ir_a(_caballo, _entrada_caballo, Vector2(_columna_del_sendero(), _tope_del_sendero()))
	llego_al_bosque = _caballo.position.y < _tope_del_sendero() + MedidasMundo.LADO_BALDOSA
	await _esperar(PAUSA_CORTA)


func _volver_y_desmontar() -> void:
	await _narrar("5. Regresa a la granja y desmonta", PAUSA_CORTA)
	await _ir_a(_caballo, _entrada_caballo, Vector2(_columna_del_sendero(), _fila()))
	await _ir_a(_caballo, _entrada_caballo, _lugar_del_caballo)
	_caballo.desmontar()
	await _esperar(PAUSA_CORTA)
	var lote: Rect2i = MedidasMundo.a_pixeles(_cerramiento.area)
	volvio_al_lote = lote.has_point(Vector2i(_jugador.position)) and not _jugador.esta_entregado()


func _fila() -> float:
	return _lugar_del_caballo.y


func _columna_del_sendero() -> float:
	var vertical: Rect2i = _sendero.tramos.back()
	return (vertical.position.x + vertical.size.x / 2) * MedidasMundo.LADO_BALDOSA


func _tope_del_sendero() -> float:
	var vertical: Rect2i = _sendero.tramos.back()
	return (vertical.position.y + BALDOSAS_SENDERO_ADENTRO) * MedidasMundo.LADO_BALDOSA


func _entrada_jugador(direccion: Vector2) -> void:
	_jugador.entrada_externa = direccion


func _entrada_caballo(direccion: Vector2) -> void:
	_caballo.entrada_externa = direccion


## Mueve a `cuerpo` en línea recta hasta el destino. Devuelve false si algo lo detuvo antes.
func _ir_a(cuerpo: Node2D, entrada: Callable, destino: Vector2) -> bool:
	var direccion: Vector2 = (destino - cuerpo.position).normalized()
	var restante: float = TIEMPO_MAXIMO_TRAMO
	var parado: int = 0
	while restante > 0.0 and (destino - cuerpo.position).dot(direccion) > 0.0:
		var antes: Vector2 = cuerpo.position
		entrada.call(direccion)
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
		parado = parado + 1 if antes.distance_to(cuerpo.position) < AVANCE_MINIMO else 0
		if parado >= FRAMES_PARA_DAR_POR_BLOQUEADO:
			break
	entrada.call(Vector2.ZERO)
	await get_tree().physics_frame
	return parado < FRAMES_PARA_DAR_POR_BLOQUEADO and restante > 0.0


func _narrar(mensaje: String, pausa: float) -> void:
	_texto.text = mensaje
	await _esperar(pausa)


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos * ritmo).timeout
