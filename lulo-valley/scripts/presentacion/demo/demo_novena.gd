class_name DemoNovena
extends Node2D
## Demostración guionizada: una noche de novena en el prado. Los elfos rezan, cantan, tocan
## maracas y aplauden; un vecino llega, pulsa interactuar durante la pausa y recibe la bienvenida.

signal demo_terminada

const POSICION_INICIAL: Vector2 = Vector2(0, 115)
const PUNTO_DE_PARADA_Y: float = 74.0
const VELOCIDAD_DEMO: float = 60.0
const TIEMPO_MAXIMO_CAMINATA: float = 4.0
const PAUSA_ANTES_DE_SALUDAR: float = 0.6
const PAUSA_FINAL: float = 1.5
const TEXTO_ORACION: String = "1. Los elfos rezan la oración"
const TEXTO_GOZOS: String = "2. Cantan los gozos"
const TEXTO_VILLANCICOS: String = "3. Villancicos: maracas y aplausos"
const TEXTO_LLEGADA: String = "4. Llega un vecino a la novena"
const TEXTO_BIENVENIDA: String = "5. En la pausa pulsa E: ¡bienvenida!"
const TEXTO_RETOMAN: String = "6. Los elfos retoman el villancico"

@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true
@export var velocidad_novena: float = 1.5

@onready var _novena: Novena = $Novena
@onready var _jugador: Jugador = $Jugador
@onready var _texto: Label = $Narracion/Texto


func _ready() -> void:
	_novena.velocidad = velocidad_novena
	_jugador.position = POSICION_INICIAL
	_jugador.velocidad = VELOCIDAD_DEMO
	_jugador.control_manual = false
	_jugador.mirar_hacia(Vector2.UP)
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _ejecutar() -> void:
	_texto.text = TEXTO_ORACION
	await _esperar_paso(_es_etapa.bind(PasoNovena.ETAPA_GOZOS))
	_texto.text = TEXTO_GOZOS
	await _esperar_paso(_es_etapa.bind(PasoNovena.ETAPA_VILLANCICOS))
	_texto.text = TEXTO_VILLANCICOS
	await _esperar_paso(_es_accion.bind(&"aplaudir"))
	_texto.text = TEXTO_LLEGADA
	await _caminar_hasta_la_novena()
	await _esperar_paso(_es_etapa.bind(PasoNovena.ETAPA_PAUSA))
	await _narrar(TEXTO_BIENVENIDA, PAUSA_ANTES_DE_SALUDAR)
	_jugador.interactuar()
	await _esperar_paso(_es_etapa.bind(PasoNovena.ETAPA_VILLANCICOS))
	await _narrar(TEXTO_RETOMAN, PAUSA_FINAL)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _caminar_hasta_la_novena() -> void:
	var restante: float = TIEMPO_MAXIMO_CAMINATA
	_jugador.entrada_externa = Vector2.UP
	while _jugador.position.y > PUNTO_DE_PARADA_Y and restante > 0.0:
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
	_jugador.entrada_externa = Vector2.ZERO
	_jugador.mirar_hacia(Vector2.UP)
	await get_tree().physics_frame
	await get_tree().physics_frame


func _esperar_paso(coincide: Callable) -> void:
	var indice: int = await _novena.paso_iniciado
	while not coincide.call(indice) as bool:
		indice = await _novena.paso_iniciado


func _es_etapa(indice: int, etapa: StringName) -> bool:
	return _novena.guion.pasos[indice].etapa == etapa


func _es_accion(indice: int, accion: StringName) -> bool:
	return _novena.guion.pasos[indice].accion == accion


func _narrar(mensaje: String, pausa: float) -> void:
	_texto.text = mensaje
	await _esperar(pausa)


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos * ritmo).timeout
