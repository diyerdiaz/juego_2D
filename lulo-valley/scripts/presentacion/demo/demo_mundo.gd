class_name DemoMundo
extends Node2D
## Demostración guionizada de la cerca, el sendero y el bosque sobre la granja real.

signal demo_terminada

const POSICION_INICIAL: Vector2 = Vector2(-48, 16)
const VELOCIDAD_DEMO: float = 150.0
const ZOOM_DEMO: Vector2 = Vector2(2, 2)
const TIEMPO_MAXIMO_TRAMO: float = 8.0
const FRAMES_PARA_DAR_POR_BLOQUEADO: int = 8
const AVANCE_MINIMO: float = 0.2
const DESTINO_LEJANO: float = 1000.0
const X_RECORRIDO_EN_EL_LOTE: float = 48.0
const DETRAS_DEL_TRONCO: float = 28.0
const DELANTE_DEL_TRONCO: float = 22.0
const AVANCE_MAS_ALLA_DEL_ARBOL: float = 64.0
const RETROCESO_FINAL: float = 48.0
const PAUSA_JUNTO_AL_ARBOL: float = 0.9

@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var choco_con_la_cerca: bool = false
var paso_por_detras_de_la_copa: bool = false

@onready var _jugador: Jugador = $Granja/Jugador
@onready var _camara: Camera2D = $Granja/Jugador/Camera2D
@onready var _cerramiento: Cerramiento = $Granja/Cerramiento
@onready var _sendero: Sendero = $Granja/Sendero
@onready var _bosque: Bosque = $Granja/BosqueEste
@onready var _texto: Label = $Narracion/Texto


func _ready() -> void:
	_jugador.position = POSICION_INICIAL
	_jugador.velocidad = VELOCIDAD_DEMO
	_jugador.control_manual = false
	_camara.zoom = ZOOM_DEMO
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _ejecutar() -> void:
	await _recorrer_el_lote()
	await _salir_por_el_porton()
	await _seguir_el_sendero()
	await _entrar_al_bosque()
	await _narrar("Fin de la demostración", 1.0)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _recorrer_el_lote() -> void:
	await _narrar("1. El jugador camina por el lote cercado", 0.6)
	await _caminar_a(Vector2(X_RECORRIDO_EN_EL_LOTE, POSICION_INICIAL.y))
	await _narrar("2. Choca con la cerca: no puede salir por ahí", 0.3)
	var llego: bool = await _caminar_a(Vector2(X_RECORRIDO_EN_EL_LOTE, DESTINO_LEJANO))
	choco_con_la_cerca = not llego
	await _esperar(1.0)


func _salir_por_el_porton() -> void:
	await _narrar("3. Busca el portón y sale del lote", 0.4)
	var porton: Array[Vector2i] = _cerramiento.baldosas_porton()
	var fila: float = MedidasMundo.centro_de(porton[porton.size() - 1]).y
	await _caminar_a(Vector2(X_RECORRIDO_EN_EL_LOTE, fila))
	await _caminar_a(Vector2(_columna_del_sendero(), fila))


func _seguir_el_sendero() -> void:
	await _narrar("4. Sigue el sendero de tierra hacia el bosque", 0.4)
	await _caminar_a(Vector2(_columna_del_sendero(), _fila_detras_del_arbol()))


func _entrar_al_bosque() -> void:
	var arbol: Vector2 = _posicion_del_arbol()
	await _narrar("5. Se mete entre los árboles: pasa por detrás de la copa", 0.4)
	await _caminar_a(Vector2(arbol.x, _fila_detras_del_arbol()))
	await _esperar(PAUSA_JUNTO_AL_ARBOL)
	await _caminar_a(Vector2(arbol.x + AVANCE_MAS_ALLA_DEL_ARBOL, _fila_detras_del_arbol()))
	paso_por_detras_de_la_copa = _jugador.position.x > arbol.x and _jugador.position.y < arbol.y
	await _pasar_por_delante(arbol)


func _pasar_por_delante(arbol: Vector2) -> void:
	await _narrar("Y ahora por delante del tronco", 0.3)
	await _caminar_a(Vector2(_jugador.position.x, arbol.y + DELANTE_DEL_TRONCO))
	await _caminar_a(Vector2(arbol.x, arbol.y + DELANTE_DEL_TRONCO))
	await _esperar(PAUSA_JUNTO_AL_ARBOL)
	await _caminar_a(Vector2(arbol.x - RETROCESO_FINAL, arbol.y + DELANTE_DEL_TRONCO))
	await _esperar(0.6)


func _columna_del_sendero() -> float:
	var vertical: Rect2i = _sendero.tramos.back()
	return (vertical.position.x + vertical.size.x / 2.0) * MedidasMundo.LADO_BALDOSA


func _posicion_del_arbol() -> Vector2:
	return MedidasMundo.centro_de(_bosque.arboles_fijos[0])


func _fila_detras_del_arbol() -> float:
	return _posicion_del_arbol().y - DETRAS_DEL_TRONCO


## Camina en línea recta hasta el destino. Devuelve false si algo lo detuvo antes.
func _caminar_a(destino: Vector2) -> bool:
	var direccion: Vector2 = (destino - _jugador.position).normalized()
	var restante: float = TIEMPO_MAXIMO_TRAMO
	var parado: int = 0
	while restante > 0.0 and (destino - _jugador.position).dot(direccion) > 0.0:
		var antes: Vector2 = _jugador.position
		_jugador.entrada_externa = direccion
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
		parado = parado + 1 if antes.distance_to(_jugador.position) < AVANCE_MINIMO else 0
		if parado >= FRAMES_PARA_DAR_POR_BLOQUEADO:
			break
	_jugador.entrada_externa = Vector2.ZERO
	await get_tree().physics_frame
	return parado < FRAMES_PARA_DAR_POR_BLOQUEADO and restante > 0.0


func _narrar(mensaje: String, pausa: float) -> void:
	_texto.text = mensaje
	await _esperar(pausa)


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos * ritmo).timeout
