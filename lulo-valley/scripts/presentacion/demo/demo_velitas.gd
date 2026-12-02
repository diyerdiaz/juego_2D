class_name DemoVelitas
extends Node2D
## Demostración guionizada del camino navideño y del reto del Día de las velitas en la granja
## real: en diciembre el camino decorado reemplaza al cultivo; el 7 de diciembre, a las 18:00, un
## elfo avisa que se perdieron las velitas; el jugador las busca por la granja, las recoge al pasar,
## las entrega a los elfos (en varios viajes) y los elfos las colocan y las prenden; con todas
## encendidas aparece el mensaje festivo y celebran; al salir de la temporada vuelve el cultivo.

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
const FRENTE_A_LA_VELITA: Vector2 = Vector2(0, -24)
const FRENTE_A_LOS_ELFOS: Vector2 = Vector2(-46, 0)
const VELOCIDAD_DEL_JUGADOR: float = 190.0
const UMBRAL_DE_LLEGADA: float = 4.0
const PAUSA_CAMINO: float = 4.0
const PAUSA_AVISO: float = 3.5
const PAUSA_TRAS_E: float = 0.7
const PAUSA_CELEBRACION: float = 4.5
const PAUSA_CULTIVO: float = 4.0
const PAUSA_DESVANECIDO: float = 1.4
const ESPERA_MAXIMA: float = 60.0
const ESPERA_CAMINATA: float = 12.0
const INTENTOS_DE_E: int = 30
const VELITAS_POR_VIAJE: Array[int] = [2, 4]
const PARCELAS_A_SEMBRAR: int = 8
const TEXTO_CAMINO: String = "1. Diciembre: el camino navideño reemplaza al cultivo"
const TEXTO_ANOCHECER: String = "2. 7 de diciembre, anochece: Día de las velitas"
const TEXTO_AVISO: String = "3. ¡Se perdieron las velitas! Hay que buscarlas"
const TEXTO_BUSCAR: String = "4. Las encuentras por la granja y las recoges al pasarles cerca"
const TEXTO_ENTREGAR: String = "5. Se las entregas a los elfos con E"
const TEXTO_ELFOS: String = "6. Los elfos las colocan en el camino y las prenden"
const TEXTO_SEGUIR: String = "7. Sigues buscando: la entrega es de a poco"
const TEXTO_FINAL: String = "8. Todas encendidas: ¡Feliz día de las velitas!"
const TEXTO_CULTIVO: String = "9. Fuera de temporada vuelve el cultivo, tal como estaba"

@export var ritmo: float = 1.0
## Velocidad de los elfos (1 = la del juego); la demostración la apura para el video.
@export var aceleracion: float = 2.2
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var parcelas_sembradas: int = 0
var vio_camino: bool = false
var hubo_velitas: bool = false
var hubo_aviso: bool = false
var velitas_recogidas: int = 0
var entregas_hechas: int = 0
var encendidas_por_elfos: int = 0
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
	var evento: EventoVelitas = await _el_reto()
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


func _el_reto() -> EventoVelitas:
	var evento := _granja.get_node_or_null("Velitas") as EventoVelitas
	if evento == null:
		return null
	evento.acelerar(aceleracion)
	evento.velitas_entregadas.connect(func(_cantidad: int) -> void: entregas_hechas += 1)
	_texto.text = TEXTO_AVISO
	hubo_aviso = _hay_globo_con(evento, evento.mensaje_inicio)
	await _esperar(PAUSA_AVISO)
	_jugador.velocidad = VELOCIDAD_DEL_JUGADOR
	var primer_viaje: bool = true
	for cantidad: int in VELITAS_POR_VIAJE:
		await _viaje(evento, cantidad, primer_viaje)
		primer_viaje = false
		_texto.text = TEXTO_SEGUIR
	await _viaje(evento, evento.busqueda.faltan_por_encontrar(), false)
	return evento


## Busca `cantidad` velitas (caminando en el primer viaje) y se las lleva a los elfos.
func _viaje(evento: EventoVelitas, cantidad: int, caminando: bool) -> void:
	if caminando:
		_texto.text = TEXTO_BUSCAR
	for _vuelta in cantidad:
		if evento.perdidas.is_empty():
			break
		await _recoger(evento.perdidas[0], caminando)
	_texto.text = TEXTO_ENTREGAR
	await _entregar_con_e(evento, caminando)
	_texto.text = TEXTO_ELFOS
	await _esperar_hasta(func() -> bool: return _todas_prendidas(evento))


func _todas_prendidas(evento: EventoVelitas) -> bool:
	return (
		evento.velitas.size() == evento.busqueda.entregadas()
		and evento.velitas.all(func(velita: Velita) -> bool: return velita.esta_encendida())
	)


## Basta con pasarle cerca; si al llegar sigue en el mapa, la recoge con E.
func _recoger(perdida: VelitaPerdida, caminando: bool) -> void:
	perdida.recogida.connect(func(_velita: VelitaPerdida) -> void: velitas_recogidas += 1)
	await _acudir(perdida.global_position + FRENTE_A_LA_VELITA, Vector2.DOWN, caminando)
	if is_instance_valid(perdida) and not perdida.esta_recogida():
		await _pulsar_e()
	await _esperar(PAUSA_TRAS_E)


func _entregar_con_e(evento: EventoVelitas, caminando: bool) -> void:
	var zona := evento.get_node("ZonaEntrega") as Node2D
	await _acudir(zona.global_position + FRENTE_A_LOS_ELFOS, Vector2.RIGHT, caminando)
	await _pulsar_e()
	await _esperar(PAUSA_TRAS_E)


## Pulsa E; si todavía no hay nada al alcance (la física aún se actualiza), reintenta unos cuadros.
func _pulsar_e() -> bool:
	for _intento in INTENTOS_DE_E:
		if _jugador.interactuar():
			return true
		await get_tree().physics_frame
	return false


## Lleva al jugador a un punto (caminando en L, o de un salto en los viajes largos) y lo orienta.
func _acudir(destino: Vector2, mirada: Vector2, caminando: bool) -> void:
	if caminando and ritmo > 0.0:
		await _caminar_hasta(Vector2(_jugador.global_position.x, destino.y))
		await _caminar_hasta(destino)
	else:
		_ir_a(destino)
	_jugador.mirar_hacia(mirada)
	await get_tree().physics_frame
	await get_tree().physics_frame


func _caminar_hasta(destino: Vector2) -> void:
	var restante: float = ESPERA_CAMINATA
	while _jugador.global_position.distance_to(destino) > UMBRAL_DE_LLEGADA and restante > 0.0:
		_jugador.entrada_externa = (destino - _jugador.global_position).normalized()
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
	_jugador.entrada_externa = Vector2.ZERO


func _celebracion(evento: EventoVelitas) -> void:
	if evento == null:
		return
	await _esperar_hasta(evento.esta_completado)
	_texto.text = TEXTO_FINAL
	encendidas_por_elfos = (
		evento.velitas.filter(func(velita: Velita) -> bool: return velita.esta_encendida()).size()
	)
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
