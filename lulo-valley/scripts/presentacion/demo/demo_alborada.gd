class_name DemoAlborada
extends Node2D
## Demostración guionizada del reto de la alborada en la granja real. El 1 de diciembre, a las
## 20:00, un elfo avisa que faltan las cervezas; el jugador las recoge con E en la mesa junto a
## su casa; al cruzar la línea del bosque Los Gruñones se las roban y huyen; las persigue y las
## recupera; las entrega a los elfos con E; cada elfo brinda y uno agradece y hay pólvora. Cada paso
## espera la señal real del evento, no un tiempo fijo.

signal demo_terminada

const ZOOM_DEMO: Vector2 = Vector2(2.4, 2.4)
const FECHA_ALBORADA: Dictionary = {"year": 2026, "month": 12, "day": 1}
const NOMBRE_DEL_EVENTO: StringName = &"alborada_diciembre"
const POSICION_INICIAL: Vector2 = Vector2(-60, 0)
const FRENTE_A_LA_MESA: Vector2 = Vector2(0, 34)
const RUTA_AL_BOSQUE: Array[Vector2] = [Vector2(-30, -50), Vector2(372, -50)]
const LUGAR_DE_ENTREGA: Vector2 = Vector2(-82, 0)
const RUTA_A_LOS_ELFOS: Array[Vector2] = [Vector2(480, -50), Vector2(480, 76)]
const VELOCIDAD_DEL_JUGADOR: float = 200.0
const UMBRAL_DE_LLEGADA: float = 6.0
const DISTANCIA_PARA_USAR_E: float = 26.0
const ESPERA_MAXIMA: float = 90.0
const LIMITE_DE_CAMINATA: float = 25.0
const LIMITE_DE_PERSECUCION: float = 40.0
const INTENTOS_DE_E: int = 30
const PAUSA_AVISO: float = 3.0
const PAUSA_TRAS_E: float = 0.6
const PAUSA_ROBO: float = 1.8
const PAUSA_BRINDIS: float = 7.0
const TEXTO_AVISO: String = "1. 1 de diciembre, 20:00: faltan las cervezas"
const TEXTO_MESA: String = "2. Las recoges con E en la mesa junto a tu casa"
const TEXTO_CAMINO: String = "3. Las llevas hacia los elfos, por el bosque..."
const TEXTO_ROBO: String = "4. ¡Los Gruñones te las roban y huyen!"
const TEXTO_PERSECUCION: String = "5. Los persigues y los atrapas: recuperas cada cerveza"
const TEXTO_ENTREGA: String = "6. Se las entregas a los elfos con E"
const TEXTO_BRINDIS: String = "7. Brindan y uno agradece: ¡pólvora y salud!"

## Con 0 (tests) los trayectos son saltos y no se espera tiempo de pantalla.
@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var hubo_aviso: bool = false
var cervezas_recogidas: int = 0
var cruzo_la_linea: bool = false
var hubo_robo: bool = false
var recuperadas: int = 0
var entregadas: int = 0
var elfos_brindaron: bool = false
var hubo_polvora: bool = false
var evento_termino: bool = false

var _fecha_previa: Dictionary = {}
var _persiguiendo: bool = false

@onready var _jugador: Jugador = $Granja/Jugador
@onready var _camara: Camera2D = $Granja/Jugador/Camera2D
@onready var _reloj: RelojMundo = $Granja/RelojMundo
@onready var _gestor: GestorEventos = $Granja/GestorEventos
@onready var _texto: Label = $Narracion/Texto


func _enter_tree() -> void:
	_fecha_previa = TemporadaNavidad.fecha_forzada
	TemporadaNavidad.fecha_forzada = FECHA_ALBORADA


func _exit_tree() -> void:
	TemporadaNavidad.fecha_forzada = _fecha_previa


func _ready() -> void:
	_jugador.control_manual = false
	_jugador.velocidad = VELOCIDAD_DEL_JUGADOR
	_camara.zoom = ZOOM_DEMO
	_ir_a(POSICION_INICIAL)
	_camara.reset_smoothing()
	_reloj.multiplicador = 0.0
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _physics_process(_delta: float) -> void:
	if _persiguiendo:
		_perseguir_al_mas_cercano()


func _ejecutar() -> void:
	var alborada: AlboradaDiciembre = await _empieza_la_alborada()
	if alborada != null:
		await _recoger_las_cervezas(alborada)
		await _cruzar_el_bosque(alborada)
		await _perseguir(alborada)
		await _entregar(alborada)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _empieza_la_alborada() -> AlboradaDiciembre:
	_texto.text = TEXTO_AVISO
	EstadoJuego.calendario.adelantar_a(_ficha().hora_inicio_juego)
	_gestor.evaluar()
	var alborada := get_node_or_null("Granja/AlboradaDiciembre") as AlboradaDiciembre
	if alborada == null:
		return null
	hubo_aviso = _hay_globo_con(alborada, alborada.mensaje_inicio)
	alborada.cerveza_recuperada.connect(_al_recuperar.unbind(1))
	alborada.cervezas_entregadas.connect(func(cantidad: int) -> void: entregadas += cantidad)
	await _esperar(PAUSA_AVISO)
	return alborada


func _recoger_las_cervezas(alborada: AlboradaDiciembre) -> void:
	_texto.text = TEXTO_MESA
	var mesa := alborada.get_node("MesaCasa/ZonaMesa") as Node2D
	await _acudir([mesa.global_position + FRENTE_A_LA_MESA], Vector2.UP)
	for _vuelta in alborada.reto.total():
		if await _pulsar_e():
			cervezas_recogidas += 1
		await _esperar(PAUSA_TRAS_E)


func _cruzar_el_bosque(alborada: AlboradaDiciembre) -> void:
	_texto.text = TEXTO_CAMINO
	var linea := alborada.get_node("LineaEmboscada") as Node2D
	await _acudir(RUTA_AL_BOSQUE, Vector2.RIGHT, linea.global_position)
	await _esperar_hasta(func() -> bool: return alborada.reto.robadas() > 0)
	_texto.text = TEXTO_ROBO
	cruzo_la_linea = alborada.reto.robadas() > 0
	await _esperar_hasta(func() -> bool: return _todos_huyen(alborada))
	hubo_robo = _todos_huyen(alborada) and alborada.texto_mensaje() == alborada.mensaje_robo
	await _esperar(PAUSA_ROBO)


func _perseguir(alborada: AlboradaDiciembre) -> void:
	_texto.text = TEXTO_PERSECUCION
	_persiguiendo = ritmo > 0.0
	if _persiguiendo:
		await _esperar_hasta(
			func() -> bool: return alborada.reto.robadas() == 0, LIMITE_DE_PERSECUCION
		)
	_persiguiendo = false
	_jugador.entrada_externa = Vector2.ZERO
	_completar_si_faltan(alborada)
	await _esperar(PAUSA_TRAS_E)


func _entregar(alborada: AlboradaDiciembre) -> void:
	_texto.text = TEXTO_ENTREGA
	var zona := alborada.get_node("ZonaEntrega") as Node2D
	var ruta: Array[Vector2] = RUTA_A_LOS_ELFOS.duplicate()
	ruta.append(zona.global_position + LUGAR_DE_ENTREGA)
	await _acudir(ruta, Vector2.RIGHT)
	await _pulsar_e()
	_texto.text = TEXTO_BRINDIS
	await _esperar_hasta(alborada.esta_completado)
	elfos_brindaron = alborada.elfos.all(
		func(elfo: Elfo) -> bool: return elfo.animacion() == alborada.accion_brindis
	)
	hubo_polvora = (alborada.get_node("Fuegos") as FuegosArtificiales).activo
	await _esperar(PAUSA_BRINDIS)
	alborada.finalizar()
	await _esperar_hasta(func() -> bool: return not _gestor.esta_activo(NOMBRE_DEL_EVENTO))
	evento_termino = not _gestor.esta_activo(NOMBRE_DEL_EVENTO)


func _ficha() -> DatosEventoFestivo:
	return RegistroEventos.buscar(NOMBRE_DEL_EVENTO)


func _todos_huyen(alborada: AlboradaDiciembre) -> bool:
	var huyendo: int = (
		alborada
		. grunones
		. filter(func(grunon: Grunon) -> bool: return grunon.estado() == Grunon.Estado.HUYENDO)
		. size()
	)
	return huyendo > 0 and huyendo == alborada.grunones.size()


func _hay_globo_con(alborada: AlboradaDiciembre, mensaje: String) -> bool:
	return alborada.elfos.any(
		func(elfo: Elfo) -> bool:
			var globo: GloboDialogo = elfo.globo_actual()
			return globo != null and globo.texto() == mensaje
	)


func _al_recuperar() -> void:
	recuperadas += 1


## Pulsa E; si todavía no hay nada al alcance (la física aún se actualiza), reintenta unos cuadros.
func _pulsar_e() -> bool:
	for _intento in INTENTOS_DE_E:
		if _jugador.interactuar():
			return true
		await get_tree().physics_frame
	return false


## Recorre los puntos (caminando; en los tests, de un salto) y queda mirando hacia `mirada`.
## En los tests, `salto_final` (si se da) es el punto al que salta para cruzar una línea.
func _acudir(ruta: Array[Vector2], mirada: Vector2, salto_final: Vector2 = Vector2.INF) -> void:
	for punto in ruta:
		if ritmo > 0.0:
			await _caminar_hasta(punto)
		else:
			_ir_a(punto)
	if ritmo <= 0.0 and salto_final != Vector2.INF:
		_ir_a(salto_final)
	_jugador.mirar_hacia(mirada)
	await get_tree().physics_frame
	await get_tree().physics_frame


func _caminar_hasta(destino: Vector2) -> void:
	var restante: float = LIMITE_DE_CAMINATA
	while _jugador.global_position.distance_to(destino) > UMBRAL_DE_LLEGADA and restante > 0.0:
		_jugador.entrada_externa = (destino - _jugador.global_position).normalized()
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
	_jugador.entrada_externa = Vector2.ZERO
	if _jugador.global_position.distance_to(destino) > UMBRAL_DE_LLEGADA:
		_ir_a(destino)


func _perseguir_al_mas_cercano() -> void:
	var alborada := get_node_or_null("Granja/AlboradaDiciembre") as AlboradaDiciembre
	var objetivo: Grunon = _grunon_mas_cercano(alborada)
	if objetivo == null:
		_jugador.entrada_externa = Vector2.ZERO
		return
	var hacia: Vector2 = objetivo.global_position - _jugador.global_position
	_jugador.entrada_externa = hacia.normalized()
	if hacia.length() <= DISTANCIA_PARA_USAR_E:
		_jugador.interactuar()


func _grunon_mas_cercano(alborada: AlboradaDiciembre) -> Grunon:
	var cercano: Grunon = null
	if alborada == null:
		return null
	for grunon: Grunon in alborada.grunones:
		if grunon.lleva_regalo() and _esta_mas_cerca(grunon, cercano):
			cercano = grunon
	return cercano


func _esta_mas_cerca(grunon: Grunon, otro: Grunon) -> bool:
	if otro == null:
		return true
	var origen: Vector2 = _jugador.global_position
	return grunon.global_position.distance_to(origen) < otro.global_position.distance_to(origen)


## Si el jugador no alcanza a todos, el director de la demo los atrapa.
func _completar_si_faltan(alborada: AlboradaDiciembre) -> void:
	for grunon: Grunon in alborada.grunones.duplicate():
		if grunon.lleva_regalo():
			grunon.atrapar()


func _ir_a(punto: Vector2) -> void:
	_jugador.global_position = punto
	_jugador.mirar_hacia(Vector2.DOWN)


func _esperar(segundos: float) -> void:
	if not is_inside_tree():
		return
	await get_tree().create_timer(segundos * ritmo).timeout


func _esperar_hasta(condicion: Callable, maximo: float = ESPERA_MAXIMA) -> void:
	var restante: float = maximo
	while is_inside_tree() and not (condicion.call() as bool) and restante > 0.0:
		await get_tree().process_frame
		restante -= get_process_delta_time()
