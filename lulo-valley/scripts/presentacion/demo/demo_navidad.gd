class_name DemoNavidad
extends Node2D
## Demostración guionizada de la temporada navideña: casa decorada, árbol, muñecos, bolas
## que caen y ráfagas de viento, con el jugador caminando entre todo.

signal demo_terminada

const POSICION_INICIAL: Vector2 = Vector2(-110, 78)
const VELOCIDAD_DEMO: float = 70.0
const PUNTO_MUNECOS: Vector2 = Vector2(-30, 78)
const PUNTO_ARBOL: Vector2 = Vector2(114, 78)
const PUNTO_BAJO_EL_ARBOL: Vector2 = Vector2(114, 28)
const RAFAGA_A_LA_DERECHA: Vector2 = Vector2(100, 8)
const RAFAGA_A_LA_IZQUIERDA: Vector2 = Vector2(-100, -8)
const TIEMPO_MAXIMO_TRAMO: float = 8.0
const PAUSA_RAFAGA: float = 2.6
const PAUSA_CORTA: float = 0.8

@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var _modo_previo: TemporadaNavidad.Modo = TemporadaNavidad.Modo.AUTOMATICO

@onready var _jugador: Jugador = $Jugador
@onready var _clima: ClimaNavidad = $Camera2D/ClimaNavidad
@onready var _texto: Label = $Narracion/Texto


func _enter_tree() -> void:
	_modo_previo = TemporadaNavidad.modo
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA


func _exit_tree() -> void:
	TemporadaNavidad.modo = _modo_previo


func _ready() -> void:
	_jugador.position = POSICION_INICIAL
	_jugador.velocidad = VELOCIDAD_DEMO
	_jugador.control_manual = false
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _ejecutar() -> void:
	if not await _acto_recorrido() or not await _acto_rafagas():
		return
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _acto_recorrido() -> bool:
	await _narrar("Es Navidad en Noches de Diciembre", PAUSA_CORTA)
	if not is_inside_tree():
		return false
	_texto.text = "Muñeco de nieve y Papá Noel se mueven sin parar"
	await _caminar_hasta(PUNTO_MUNECOS, Vector2.RIGHT)
	if not is_inside_tree():
		return false
	_texto.text = "Las luces de la casa cambian de color"
	await _caminar_hasta(PUNTO_ARBOL, Vector2.RIGHT)
	return is_inside_tree()


func _acto_rafagas() -> bool:
	_clima.lanzar_rafaga(RAFAGA_A_LA_DERECHA)
	_texto.text = "Una ráfaga de viento: bolas desviadas y árbol que se mece"
	await _caminar_hasta(PUNTO_BAJO_EL_ARBOL, Vector2.UP)
	if not is_inside_tree():
		return false
	await _esperar(PAUSA_RAFAGA)
	if not is_inside_tree():
		return false
	_clima.lanzar_rafaga(RAFAGA_A_LA_IZQUIERDA)
	await _narrar("Otra ráfaga, ahora hacia el otro lado", PAUSA_RAFAGA)
	if not is_inside_tree():
		return false
	await _narrar("¡Feliz Navidad!", PAUSA_CORTA)
	return is_inside_tree()


func _caminar_hasta(meta: Vector2, direccion: Vector2) -> void:
	var restante: float = TIEMPO_MAXIMO_TRAMO
	_jugador.entrada_externa = direccion
	while (meta - _jugador.position).dot(direccion) > 0.0 and restante > 0.0:
		if not is_inside_tree():
			return
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
	_jugador.entrada_externa = Vector2.ZERO


func _narrar(mensaje: String, pausa: float) -> void:
	_texto.text = mensaje
	await _esperar(pausa)


func _esperar(segundos: float) -> void:
	if not is_inside_tree():
		return
	await get_tree().create_timer(segundos * ritmo).timeout
