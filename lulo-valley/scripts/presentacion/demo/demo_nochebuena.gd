class_name DemoNochebuena
extends Node2D
## Demostración guionizada de la Nochebuena en la granja real: a las 12 de la noche llega Papá
## Noel y deja los regalos; los Gruñones los roban; el jugador los persigue y los recupera; al
## amanecer llegan los elfos y cada uno recibe su regalo; la noche termina y empieza el día 25.

signal demo_terminada

const ZOOM_DEMO: Vector2 = Vector2(2.2, 2.2)
const FECHA_NOCHEBUENA: Dictionary = {"year": 2026, "month": 12, "day": 24}
const NOMBRE_DEL_EVENTO: StringName = &"nochebuena"
const HORA_INICIAL: int = 23 * Calendario.MINUTOS_POR_HORA + 40
const DURACION_ANTES_DE_MEDIANOCHE: float = 2.0
const DURACION_AMANECER: float = 4.0
const POSICION_INICIAL: Vector2 = Vector2(-110, 30)
const VELOCIDAD_RELATIVA_DEL_JUGADOR: float = 1.4
const DISTANCIA_PARA_USAR_E: float = 26.0
const LIMITE_DE_PERSECUCION: float = 70.0
const PAUSA_CORTA: float = 1.2
const PAUSA_FINAL: float = 2.5
const ESPERA_MAXIMA: float = 90.0
const TEXTO_MEDIANOCHE: String = "1. 24 de diciembre, las 12 de la noche"
const TEXTO_PAPA_NOEL: String = "2. Llega Papá Noel y deja 4 regalos"
const TEXTO_SALUDO: String = "   ¡Jo, jo, jo! Y se va volando"
const TEXTO_ROBO: String = "3. ¡Los Gruñones se llevan los regalos!"
const TEXTO_PERSECUCION: String = "4. Persíguelos: tócalos o pulsa E"
const TEXTO_AMANECER: String = "5. Amanece: se acaba el tiempo"
const TEXTO_ELFOS: String = "6. Llegan los elfos: cada uno recibe un regalo"
const TEXTO_NUEVO_DIA: String = "7. Termina la noche: empieza el día 2"

@export var aceleracion: float = 1.6
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var llego_papa_noel: bool = false
var dejo_regalos: bool = false
var saludo_papa_noel: bool = false
var robaron_los_regalos: bool = false
var recuperados: int = 0
var capturas_del_jugador: int = 0
var hubo_mensaje_de_victoria: bool = false
var amanecio: bool = false
var frases_de_los_elfos: Array[String] = []
var evento_termino: bool = false
var paso_al_dia_siguiente: bool = false

var _fecha_previa: Dictionary = {}
var _persiguiendo: bool = false

@onready var _jugador: Jugador = $Granja/Jugador
@onready var _camara: Camera2D = $Granja/Jugador/Camera2D
@onready var _reloj: RelojMundo = $Granja/RelojMundo
@onready var _gestor: GestorEventos = $Granja/GestorEventos
@onready var _texto: Label = $Narracion/Texto


func _enter_tree() -> void:
	_fecha_previa = TemporadaNavidad.fecha_forzada
	TemporadaNavidad.fecha_forzada = FECHA_NOCHEBUENA


func _exit_tree() -> void:
	TemporadaNavidad.fecha_forzada = _fecha_previa


func _ready() -> void:
	_jugador.control_manual = false
	_jugador.velocidad *= aceleracion * VELOCIDAD_RELATIVA_DEL_JUGADOR
	_jugador.global_position = POSICION_INICIAL
	_camara.zoom = ZOOM_DEMO
	_camara.reset_smoothing()
	EstadoJuego.calendario.adelantar_a(HORA_INICIAL)
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _physics_process(_delta: float) -> void:
	if _persiguiendo:
		_perseguir_al_mas_cercano()


func _ejecutar() -> void:
	var evento: EventoNochebuena = await _medianoche()
	if evento != null:
		await _papa_noel_deja_los_regalos(evento)
		await _los_grunones_roban(evento)
		await _perseguirlos(evento)
		await _amanece(evento)
		await _los_elfos_reciben(evento)
		await _empieza_el_dia()
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _medianoche() -> EventoNochebuena:
	_texto.text = TEXTO_MEDIANOCHE
	var medianoche: int = RegistroEventos.buscar(NOMBRE_DEL_EVENTO).hora_inicio_juego
	_reloj.multiplicador = float(medianoche - HORA_INICIAL) / DURACION_ANTES_DE_MEDIANOCHE
	await _esperar_hasta(func() -> bool: return _gestor.esta_activo(NOMBRE_DEL_EVENTO))
	_reloj.multiplicador = 1.0
	var evento := get_node_or_null("Granja/Nochebuena") as EventoNochebuena
	llego_papa_noel = evento != null
	if evento != null:
		evento.acelerar(aceleracion)
	return evento


func _papa_noel_deja_los_regalos(evento: EventoNochebuena) -> void:
	_texto.text = TEXTO_PAPA_NOEL
	var cantidad: int = evento.datos.cantidad_regalos
	await _esperar_hasta(func() -> bool: return evento.regalos.size() == cantidad)
	dejo_regalos = true
	await _esperar_hasta(func() -> bool: return _papa_noel_dice(evento, evento.datos.saludo_papa_noel))
	saludo_papa_noel = true
	_texto.text = TEXTO_SALUDO
	await _esperar_hasta(func() -> bool: return evento.papa_noel == null)


func _los_grunones_roban(evento: EventoNochebuena) -> void:
	_texto.text = TEXTO_ROBO
	var cantidad: int = evento.datos.cantidad_regalos
	await _esperar_hasta(func() -> bool: return evento.persecucion.pendientes() == cantidad)
	robaron_los_regalos = true
	await _esperar(PAUSA_CORTA)


func _perseguirlos(evento: EventoNochebuena) -> void:
	_texto.text = TEXTO_PERSECUCION
	var cantidad: int = evento.datos.cantidad_regalos
	evento.regalo_recuperado.connect(_al_recuperar_un_regalo.unbind(1))
	_persiguiendo = true
	await _esperar_hasta(
		func() -> bool: return evento.persecucion.recuperados() == cantidad, LIMITE_DE_PERSECUCION
	)
	_persiguiendo = false
	_jugador.entrada_externa = Vector2.ZERO
	_completar_si_faltan(evento)
	recuperados = evento.persecucion.recuperados()
	hubo_mensaje_de_victoria = evento.texto_mensaje() == evento.datos.mensaje_victoria
	await _esperar(PAUSA_CORTA)


func _amanece(evento: EventoNochebuena) -> void:
	_texto.text = TEXTO_AMANECER
	_reloj.multiplicador = (
		float(PersecucionRegalos.MINUTO_AMANECER - EstadoJuego.calendario.minutos_del_dia)
		/ DURACION_AMANECER
	)
	await _esperar_hasta(evento.esta_amanecido)
	_reloj.multiplicador = 1.0
	amanecio = true


func _los_elfos_reciben(evento: EventoNochebuena) -> void:
	_texto.text = TEXTO_ELFOS
	await _esperar_hasta(func() -> bool: return _todos_los_elfos_hablan(evento))
	frases_de_los_elfos = _frases_de(evento)
	await _esperar_hasta(func() -> bool: return not _gestor.esta_activo(NOMBRE_DEL_EVENTO))
	evento_termino = true


func _empieza_el_dia() -> void:
	_texto.text = TEXTO_NUEVO_DIA
	await _esperar_hasta(func() -> bool: return EstadoJuego.calendario.dia > 1)
	paso_al_dia_siguiente = true
	await _esperar(PAUSA_FINAL)


func _perseguir_al_mas_cercano() -> void:
	var evento := get_node_or_null("Granja/Nochebuena") as EventoNochebuena
	var objetivo: Grunon = _grunon_mas_cercano(evento)
	if objetivo == null:
		_jugador.entrada_externa = Vector2.ZERO
		return
	var hacia: Vector2 = objetivo.global_position - _jugador.global_position
	_jugador.entrada_externa = hacia.normalized()
	if hacia.length() <= DISTANCIA_PARA_USAR_E:
		_jugador.interactuar()


func _grunon_mas_cercano(evento: EventoNochebuena) -> Grunon:
	var cercano: Grunon = null
	if evento == null:
		return null
	for grunon: Grunon in evento.grunones:
		if grunon.lleva_regalo() and _esta_mas_cerca(grunon, cercano):
			cercano = grunon
	return cercano


func _esta_mas_cerca(grunon: Grunon, otro: Grunon) -> bool:
	if otro == null:
		return true
	var origen: Vector2 = _jugador.global_position
	return grunon.global_position.distance_to(origen) < otro.global_position.distance_to(origen)


func _al_recuperar_un_regalo() -> void:
	if _persiguiendo:
		capturas_del_jugador += 1


## Si el jugador no alcanza a todos a tiempo, el director de la demo los recupera.
func _completar_si_faltan(evento: EventoNochebuena) -> void:
	for grunon: Grunon in evento.grunones.duplicate():
		if grunon.lleva_regalo():
			grunon.atrapar()


func _papa_noel_dice(evento: EventoNochebuena, frase: String) -> bool:
	if evento.papa_noel == null:
		return false
	var globo: GloboDialogo = evento.papa_noel.globo_actual()
	return globo != null and globo.texto() == frase


func _todos_los_elfos_hablan(evento: EventoNochebuena) -> bool:
	var cantidad: int = evento.datos.cantidad_regalos
	return evento.elfos.size() == cantidad and _frases_de(evento).size() == cantidad


func _frases_de(evento: EventoNochebuena) -> Array[String]:
	var frases: Array[String] = []
	for elfo: Elfo in evento.elfos:
		var globo: GloboDialogo = elfo.globo_actual()
		if globo != null:
			frases.append(globo.texto())
	return frases


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout


func _esperar_hasta(condicion: Callable, maximo: float = ESPERA_MAXIMA) -> void:
	var restante: float = maximo
	while not (condicion.call() as bool) and restante > 0.0:
		await get_tree().process_frame
		restante -= get_process_delta_time()
