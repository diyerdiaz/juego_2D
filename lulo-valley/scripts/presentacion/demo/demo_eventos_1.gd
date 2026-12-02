class_name DemoEventos1
extends Node2D
## Demostración guionizada de los eventos festivos en la granja real: anochece con el ciclo
## acelerado, a las 20:00 arranca sola la alborada (el reto de las cervezas; E sin cervezas
## hace que un elfo las pida) y la vista previa (F9) salta al Año nuevo, con el año escrito en
## el cielo.

signal demo_terminada

const ZOOM_DEMO: Vector2 = Vector2(2, 2)
const HORA_INICIAL: int = 17 * 60 + 30
const HORA_NOCHE: int = 20 * 60
const DURACION_ANOCHECER: float = 2.6
const PAUSA_ALBORADA: float = 1.6
const PAUSA_CERVEZA: float = 1.8
const PAUSA_MENU: float = 0.9
const PAUSA_ANIO: float = 4.6
const FRENTE_A_LA_MESA: Vector2 = Vector2(0, 62)
const AL_LADO_DE_LOS_ELFOS: Vector2 = Vector2(90, 10)
const LUMINANCIA_NOCHE: float = 0.5
const TEXTO_ANOCHECER: String = "1. Anochece en la granja (reloj acelerado)"
const TEXTO_ALBORADA: String = "2. 20:00 - Alborada de diciembre: faltan las cervezas"
const TEXTO_CERVEZA: String = "   Pulsa E sin cervezas: un elfo las pide"
const TEXTO_MENU: String = "3. F9: vista previa de eventos"
const TEXTO_ANIO: String = "   ¡Año nuevo! El año sale del calendario"

@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var llego_la_noche: bool = false
var hubo_alborada: bool = false
var elfos_esperaban: bool = false
var elfo_pidio_cervezas: bool = false
var hubo_anio_nuevo: bool = false
var anio_en_el_cielo: bool = false

var _modo_previo: TemporadaNavidad.Modo = TemporadaNavidad.Modo.AUTOMATICO
var _fecha_previa: Dictionary = {}

@onready var _granja: Node2D = $Granja
@onready var _jugador: Jugador = $Granja/Jugador
@onready var _camara: Camera2D = $Granja/Jugador/Camera2D
@onready var _reloj: RelojMundo = $Granja/RelojMundo
@onready var _gestor: GestorEventos = $Granja/GestorEventos
@onready var _menu: MenuEventos = $Granja/MenuEventos
@onready var _ciclo: CicloDia = $Granja/CicloDia
@onready var _texto: Label = $Narracion/Texto


func _enter_tree() -> void:
	_modo_previo = TemporadaNavidad.modo
	_fecha_previa = TemporadaNavidad.fecha_forzada
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA


func _exit_tree() -> void:
	TemporadaNavidad.modo = _modo_previo
	TemporadaNavidad.fecha_forzada = _fecha_previa


func _ready() -> void:
	_jugador.control_manual = false
	_camara.zoom = ZOOM_DEMO
	_camara.reset_smoothing()
	_forzar_fecha_de_la_alborada()
	EstadoJuego.calendario.adelantar_a(HORA_INICIAL)
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _ejecutar() -> void:
	await _anochecer()
	await _alborada()
	await _anio_nuevo()
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _anochecer() -> void:
	_texto.text = TEXTO_ANOCHECER
	_reloj.multiplicador = _multiplicador_del_anochecer()
	await _esperar(DURACION_ANOCHECER)
	_reloj.multiplicador = 1.0
	EstadoJuego.calendario.adelantar_a(maxi(EstadoJuego.calendario.minutos_del_dia, HORA_NOCHE))
	_ciclo.actualizar()
	var tinte := _ciclo.get_node("CanvasModulate") as CanvasModulate
	llego_la_noche = tinte.color.get_luminance() < LUMINANCIA_NOCHE


## Con ritmo 0 (tests) el reloj no corre: la hora se fija al final del anochecer.
func _multiplicador_del_anochecer() -> float:
	if ritmo <= 0.0:
		return 0.0
	return float(HORA_NOCHE - HORA_INICIAL) / (DURACION_ANOCHECER * ritmo)


func _alborada() -> void:
	var datos: DatosEventoFestivo = RegistroEventos.buscar(&"alborada_diciembre")
	_ir_junto_a(datos.posicion + FRENTE_A_LA_MESA)
	_texto.text = TEXTO_ALBORADA
	_gestor.evaluar()
	var alborada := _granja.get_node_or_null("AlboradaDiciembre") as AlboradaDiciembre
	hubo_alborada = alborada != null and _gestor.esta_activo(datos.id)
	await _esperar(PAUSA_ALBORADA)
	if alborada == null:
		return
	elfos_esperaban = alborada.elfos.all(
		func(elfo: Elfo) -> bool: return elfo.animacion() == &"quieto"
	)
	alborada.sin_cervezas_avisado.connect(func() -> void: elfo_pidio_cervezas = true)
	_texto.text = TEXTO_CERVEZA
	await get_tree().physics_frame
	await get_tree().physics_frame
	_jugador.interactuar()
	await _esperar(PAUSA_CERVEZA)


func _anio_nuevo() -> void:
	var datos: DatosEventoFestivo = RegistroEventos.buscar(&"anio_nuevo")
	_texto.text = TEXTO_MENU
	_menu.abrir()
	await _esperar(PAUSA_MENU)
	_ir_junto_a(datos.posicion + AL_LADO_DE_LOS_ELFOS)
	_menu.elegir(datos)
	_texto.text = TEXTO_ANIO
	await get_tree().process_frame
	var evento := _granja.get_node_or_null("AnioNuevo") as AnioNuevo
	hubo_anio_nuevo = evento != null
	await _esperar(PAUSA_ANIO)
	if evento != null:
		var fuegos := evento.get_node("Fuegos") as FuegosArtificiales
		anio_en_el_cielo = fuegos.texto_en_el_cielo() == str(evento.anio) and evento.anio > 0


## La fecha de la demo es la próxima ocurrencia de la alborada, para que se lance sola.
func _forzar_fecha_de_la_alborada() -> void:
	var alborada: DatosEventoFestivo = RegistroEventos.buscar(&"alborada_diciembre")
	TemporadaNavidad.fecha_forzada = alborada.proxima_fecha(Time.get_date_dict_from_system())


func _ir_junto_a(punto: Vector2) -> void:
	_jugador.global_position = punto
	_jugador.mirar_hacia(Vector2.UP)
	_camara.reset_smoothing()


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos * ritmo).timeout
