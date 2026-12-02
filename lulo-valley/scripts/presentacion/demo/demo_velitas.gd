class_name DemoVelitas
extends Node2D
## Demostración guionizada del camino navideño y del Día de las velitas en la granja real:
## en diciembre el camino decorado reemplaza al cultivo; el 7 de diciembre, a las 18:00, los
## elfos colocan y encienden velitas, el jugador enciende algunas con E, aparece el mensaje
## festivo y celebran; al salir de la temporada vuelve el cultivo tal como estaba.

signal demo_terminada

const ZOOM_DEMO: Vector2 = Vector2(2.5, 2.5)
const FECHA_DICIEMBRE: Dictionary = {"year": 2026, "month": 12, "day": 1}
const FECHA_VELITAS: Dictionary = {"year": 2026, "month": 12, "day": 7}
const FECHA_FUERA_DE_TEMPORADA: Dictionary = {"year": 2026, "month": 7, "day": 4}
const GRUPO_ESTACIONALES: StringName = &"estacionales"
const HORA_DE_DIA: int = 10 * Calendario.MINUTOS_POR_HORA
const HORA_INICIAL: int = 17 * Calendario.MINUTOS_POR_HORA + 30
const DURACION_ANOCHECER: float = 2.4
const CENTRO_DEL_CAMINO: Vector2 = Vector2(96, 70)
const FRENTE_A_LA_VELITA: Vector2 = Vector2(0, 20)
const PAUSA_CAMINO: float = 4.5
const PAUSA_CELEBRACION: float = 4.5
const PAUSA_CULTIVO: float = 4.0
const PAUSA_DESVANECIDO: float = 1.4
const ESPERA_MAXIMA: float = 60.0
const VELITAS_QUE_ENCIENDE_EL_JUGADOR: Array[int] = [1, 4]
const PARCELAS_A_SEMBRAR: int = 8
const TEXTO_CAMINO: String = "1. Diciembre: el camino navideño reemplaza al cultivo"
const TEXTO_ANOCHECER: String = "2. 7 de diciembre, anochece: Día de las velitas"
const TEXTO_ELFOS: String = "3. Los elfos van colocando y encendiendo velitas"
const TEXTO_JUGADOR: String = "   Pulsa E: tú también enciendes una velita"
const TEXTO_FINAL: String = "4. Todas encendidas: ¡Feliz día de las velitas!"
const TEXTO_CULTIVO: String = "5. Fuera de temporada vuelve el cultivo, tal como estaba"

@export var ritmo: float = 1.0
## Velocidad del evento de velitas (1 = la del juego); la demostración lo apura para el video.
@export var aceleracion: float = 2.2
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var parcelas_sembradas: int = 0
var vio_camino: bool = false
var hubo_velitas: bool = false
var elfos_colocaron: bool = false
var encendidas_por_el_jugador: int = 0
var hubo_mensaje: bool = false
var elfos_celebraron: bool = false
var volvio_el_cultivo: bool = false
var parcelas_conservadas: bool = false

var _fecha_previa: Dictionary = {}
var _estado_inicial: Dictionary = {}

@onready var _granja: Node2D = $Granja
@onready var _jugador: Jugador = $Granja/Jugador
@onready var _camara: Camera2D = $Granja/Jugador/Camera2D
@onready var _reloj: RelojMundo = $Granja/RelojMundo
@onready var _gestor: GestorEventos = $Granja/GestorEventos
@onready var _ciclo: CicloDia = $Granja/CicloDia
@onready var _campo: Node2D = $Granja/CampoCultivo
@onready var _camino: Node2D = $Granja/CaminoNavideno
@onready var _texto: Label = $Narracion/Texto


func _enter_tree() -> void:
	_fecha_previa = TemporadaNavidad.fecha_forzada
	TemporadaNavidad.fecha_forzada = FECHA_FUERA_DE_TEMPORADA


func _exit_tree() -> void:
	TemporadaNavidad.fecha_forzada = _fecha_previa


func _ready() -> void:
	_jugador.control_manual = false
	_camara.zoom = ZOOM_DEMO
	_sembrar_algunas_parcelas()
	_ir_a(CENTRO_DEL_CAMINO)
	_camara.reset_smoothing()
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _ejecutar() -> void:
	await _diciembre()
	await _anochecer()
	var evento: EventoVelitas = await _ayudar_a_encender()
	await _celebracion(evento)
	await _volver_el_cultivo(evento)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _diciembre() -> void:
	_texto.text = TEXTO_CAMINO
	EstadoJuego.calendario.adelantar_a(HORA_DE_DIA)
	_cambiar_fecha(FECHA_DICIEMBRE)
	vio_camino = _camino.visible and not _campo.visible
	await _esperar(PAUSA_CAMINO)


func _anochecer() -> void:
	_texto.text = TEXTO_ANOCHECER
	_cambiar_fecha(FECHA_VELITAS)
	var datos: DatosEventoFestivo = RegistroEventos.buscar(&"velitas")
	EstadoJuego.calendario.adelantar_a(HORA_INICIAL)
	_reloj.multiplicador = _multiplicador_del_anochecer(datos.hora_inicio_juego)
	await _esperar_hasta(func() -> bool: return _gestor.esta_activo(datos.id))
	_reloj.multiplicador = 1.0
	_ciclo.actualizar()
	hubo_velitas = _gestor.esta_activo(datos.id)


## Con ritmo 0 (tests) el reloj no corre: la hora se fija directamente.
func _multiplicador_del_anochecer(hora_de_inicio: int) -> float:
	if ritmo <= 0.0:
		EstadoJuego.calendario.adelantar_a(hora_de_inicio)
		return 0.0
	return float(hora_de_inicio - HORA_INICIAL) / (DURACION_ANOCHECER * ritmo)


func _ayudar_a_encender() -> EventoVelitas:
	var evento := _granja.get_node_or_null("Velitas") as EventoVelitas
	if evento == null:
		return null
	evento.acelerar(aceleracion)
	_texto.text = TEXTO_ELFOS
	for indice: int in VELITAS_QUE_ENCIENDE_EL_JUGADOR:
		await _esperar_hasta(func() -> bool: return evento.velitas.size() > indice)
		elfos_colocaron = true
		await _encender_con_e(evento.velitas[indice])
	return evento


func _encender_con_e(velita: Velita) -> void:
	_texto.text = TEXTO_JUGADOR
	_ir_a(velita.global_position + FRENTE_A_LA_VELITA)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var estaba_apagada: bool = not velita.esta_encendida()
	if _jugador.interactuar() and estaba_apagada:
		encendidas_por_el_jugador += 1
	await _esperar(0.8)


func _celebracion(evento: EventoVelitas) -> void:
	if evento == null:
		return
	await _esperar_hasta(evento.esta_completado)
	_texto.text = TEXTO_FINAL
	hubo_mensaje = evento.esta_completado() and _hay_globo_con(evento, evento.mensaje_final)
	elfos_celebraron = evento.elfos.all(
		func(elfo: Elfo) -> bool: return elfo.animacion() == evento.accion_celebracion
	)
	await _esperar(PAUSA_CELEBRACION)


func _hay_globo_con(evento: EventoVelitas, mensaje: String) -> bool:
	return evento.elfos.any(
		func(elfo: Elfo) -> bool:
			var globo: GloboDialogo = elfo.globo_actual()
			return globo != null and globo.texto() == mensaje
	)


func _volver_el_cultivo(evento: EventoVelitas) -> void:
	if evento != null:
		evento.finalizar()
	await _esperar(PAUSA_DESVANECIDO)
	EstadoJuego.calendario.dormir()
	EstadoJuego.calendario.adelantar_a(HORA_DE_DIA)
	_ir_a(CENTRO_DEL_CAMINO)
	_texto.text = TEXTO_CULTIVO
	_cambiar_fecha(FECHA_FUERA_DE_TEMPORADA)
	volvio_el_cultivo = _campo.visible and not _camino.visible
	parcelas_conservadas = _estado_de_parcelas() == _estado_inicial
	await _esperar(PAUSA_CULTIVO)


func _sembrar_algunas_parcelas() -> void:
	var vistas: Array[ParcelaVista] = _parcelas()
	for indice: int in mini(PARCELAS_A_SEMBRAR, vistas.size()):
		vistas[indice].parcela.preparar()
		vistas[indice].parcela.sembrar(EstadoJuego.CULTIVO_INICIAL)
		vistas[indice].parcela.regar()
		parcelas_sembradas += 1
	_estado_inicial = _estado_de_parcelas()


func _parcelas() -> Array[ParcelaVista]:
	var vistas: Array[ParcelaVista] = []
	for hijo: Node in _campo.get_children():
		if hijo is ParcelaVista:
			vistas.append(hijo as ParcelaVista)
	return vistas


func _estado_de_parcelas() -> Dictionary:
	var estado: Dictionary = {}
	for vista: ParcelaVista in _parcelas():
		var planta: Planta = vista.parcela.planta
		estado[vista.get_instance_id()] = [
			vista.parcela.suelo, vista.parcela.agua, planta, planta.edad_dias if planta else -1
		]
	return estado


func _cambiar_fecha(fecha: Dictionary) -> void:
	TemporadaNavidad.fecha_forzada = fecha
	get_tree().call_group(GRUPO_ESTACIONALES, &"aplicar")


func _ir_a(punto: Vector2) -> void:
	_jugador.global_position = punto
	_jugador.mirar_hacia(Vector2.UP)


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos * ritmo).timeout


func _esperar_hasta(condicion: Callable) -> void:
	var restante: float = ESPERA_MAXIMA
	while not (condicion.call() as bool) and restante > 0.0:
		await get_tree().process_frame
		restante -= get_process_delta_time()
