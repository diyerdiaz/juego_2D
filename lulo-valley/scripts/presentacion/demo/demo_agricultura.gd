class_name DemoAgricultura
extends Node2D
## Demostración guionizada: usa el mismo Jugador y CampoCultivo que el juego.

signal demo_terminada

const POSICION_INICIAL: Vector2 = Vector2(-56, 16)
const PUNTO_DE_PARADA_X: float = -8.0
const VELOCIDAD_DEMO: float = 60.0
const HERRAMIENTA_AZADA: int = 0
const HERRAMIENTA_SEMILLAS: int = 1
const HERRAMIENTA_REGADERA: int = 2
const HERRAMIENTA_ABONO: int = 4
const MAX_DIAS: int = 40
const TIEMPO_MAXIMO_CAMINATA: float = 3.0

@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

@onready var _jugador: Jugador = $Jugador
@onready var _campo: CampoCultivo = $CampoCultivo
@onready var _texto: Label = $Narracion/Texto


func _ready() -> void:
	_jugador.position = POSICION_INICIAL
	_jugador.velocidad = VELOCIDAD_DEMO
	_jugador.control_manual = false
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _ejecutar() -> void:
	var vista := _campo.get_child(0) as ParcelaVista
	await _narrar("1. El jugador camina hasta una parcela", 0.8)
	await _caminar_hasta_la_parcela()
	await _usar(HERRAMIENTA_AZADA, "2. Azada: prepara la tierra")
	await _usar(HERRAMIENTA_SEMILLAS, "3. Semillas de lulo: siembra")
	await _usar(HERRAMIENTA_REGADERA, "4. Regadera: la tierra se ve húmeda")
	await _usar(HERRAMIENTA_ABONO, "5. Abono: nutrientes para la planta")
	await _pasar_dia("6. Pasa el día: la semilla crece")
	await _repetir_hasta_la_cosecha(vista)
	await _narrar("Lista para cosechar", 1.5)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _repetir_hasta_la_cosecha(vista: ParcelaVista) -> void:
	var dia: int = 1
	while not vista.parcela.puede_cosechar() and dia < MAX_DIAS:
		dia += 1
		await _cuidar_hoy(vista)
		await _pasar_dia("Día %d: riega y pasa el día (%s)" % [dia, _nombre_etapa(vista)])


func _cuidar_hoy(vista: ParcelaVista) -> void:
	_jugador.seleccionar_herramienta(HERRAMIENTA_REGADERA)
	await _esperar_libre()
	_jugador.usar_herramienta()
	var umbral: float = vista.parcela.cultivo.reglas_salud.umbral_nutrientes_bajos
	if vista.parcela.nutrientes < umbral:
		_jugador.seleccionar_herramienta(HERRAMIENTA_ABONO)
		await _esperar_libre()
		_jugador.usar_herramienta()


func _nombre_etapa(vista: ParcelaVista) -> String:
	return vista.parcela.planta.etapa().nombre


func _caminar_hasta_la_parcela() -> void:
	var restante: float = TIEMPO_MAXIMO_CAMINATA
	_jugador.entrada_externa = Vector2.RIGHT
	while _jugador.position.x < PUNTO_DE_PARADA_X and restante > 0.0:
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
	_jugador.entrada_externa = Vector2.ZERO
	await _esperar(0.6)


func _usar(indice: int, mensaje: String) -> void:
	_jugador.seleccionar_herramienta(indice)
	await _narrar(mensaje, 0.5)
	await _esperar_libre()
	_jugador.usar_herramienta()
	await _esperar(1.0)


func _esperar_libre() -> void:
	while _jugador.movimiento_bloqueado:
		await get_tree().physics_frame


func _pasar_dia(mensaje: String) -> void:
	await _narrar(mensaje, 0.3)
	EstadoJuego.calendario.dormir()
	await _esperar(0.6)


func _narrar(mensaje: String, pausa: float) -> void:
	_texto.text = mensaje
	await _esperar(pausa)


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos * ritmo).timeout
