class_name DemoNovenaJoseMaria
extends Node2D
## Demostración guionizada de la primera noche de la novena en la granja real. El 16 de diciembre,
## José y María salen caminando hacia la novena; Los Gruñones se les acercan y los asustan; el
## jugador corre a atraparlos (contacto o E); al llegar, José, María y los elfos cantan un verso
## a la vez y el evento termina. Cada paso espera la señal real del evento, no un tiempo fijo.

signal demo_terminada

const ZOOM_DEMO: Vector2 = Vector2(2.4, 2.4)
const FECHA_NOVENA: Dictionary = {"year": 2026, "month": 12, "day": 16}
const NOMBRE_DEL_EVENTO: StringName = &"novena_jose_maria"
const POSICION_INICIAL: Vector2 = Vector2(235, -20)
const PUESTO_DE_ESPECTADOR: Vector2 = Vector2(625, -100)
const VELOCIDAD_DEL_JUGADOR: float = 130.0
const DISTANCIA_PARA_USAR_E: float = 26.0
const CERCA_DEL_GRUNON: Vector2 = Vector2(0, -6)
const ESPERA_MAXIMA: float = 120.0
const LIMITE_DE_PERSECUCION: float = 400.0
const ACELERACION_EN_PRUEBAS: float = 4.0
const PAUSA_AVISO: float = 1.5
const CERCA_DE_JOSE: Vector2 = Vector2(-26, 8)
const DISTANCIA_DE_ESCOLTA: float = 30.0
const ACELERACION_DE_LA_MUESTRA: float = 4.0
const PAUSA_FINAL: float = 2.0
const TEXTO_AVISO: String = "1. 16 de diciembre: José y María te esperan al otro lado de la granja"
const TEXTO_ACECHO: String = "2. Llegas, te piden protección y empiezan a caminar"
const TEXTO_SUSTO: String = "3. Los Gruñones atacan por el camino: si los alcanzan, se asustan"
const TEXTO_ATRAPAR: String = "4. Los atrapas con contacto o con E y siguen su camino"
const TEXTO_LLEGADA: String = "5. Llegan a la novena"
const TEXTO_CANTO: String = "6. Cantan con los elfos, un verso a la vez"

## Con 0 (tests) el jugador salta junto a cada Gruñón y el tiempo corre más rápido.
@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var hubo_aviso: bool = false
var grunones_salieron: int = 0
var se_asustaron: bool = false
var atrapados: int = 0
var llegaron: bool = false
var versos_cantados: int = 0
var total_versos: int = 0
var maximo_de_globos: int = 0
var evento_termino: bool = false
var novena_en_espera: bool = true

var _fecha_previa: Dictionary = {}
var _persiguiendo: bool = false
var _versos_oidos: Dictionary = {}
var _vigilando: bool = false

@onready var _jugador: Jugador = $Granja/Jugador
@onready var _camara: Camera2D = $Granja/Jugador/Camera2D
@onready var _reloj: RelojMundo = $Granja/RelojMundo
@onready var _gestor: GestorEventos = $Granja/GestorEventos
@onready var _cartel: CartelEvento = $Granja/CartelEvento
@onready var _texto: Label = $Narracion/Texto


func _enter_tree() -> void:
	_fecha_previa = TemporadaNavidad.fecha_forzada
	TemporadaNavidad.fecha_forzada = FECHA_NOVENA


func _exit_tree() -> void:
	TemporadaNavidad.fecha_forzada = _fecha_previa
	Engine.time_scale = 1.0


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
	if _vigilando:
		_vigilar_globos()


func _ejecutar() -> void:
	if ritmo <= 0.0:
		Engine.time_scale = ACELERACION_EN_PRUEBAS
	else:
		Engine.time_scale = ACELERACION_DE_LA_MUESTRA
	var evento: NovenaJoseMaria = await _empieza_la_novena()
	if evento != null:
		await _proteger_a_los_peregrinos(evento)
		await _ver_llegada_y_canto(evento)
	Engine.time_scale = 1.0
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _empieza_la_novena() -> NovenaJoseMaria:
	_texto.text = TEXTO_AVISO
	EstadoJuego.calendario.adelantar_a(_ficha().hora_inicio_juego)
	_gestor.evaluar()
	var evento := get_node_or_null("Granja/NovenaJoseMaria") as NovenaJoseMaria
	if evento == null:
		return null
	_vigilando = true
	total_versos = evento.datos.versos.size()
	evento.grunon_alcanzo_a_los_peregrinos.connect(func() -> void: se_asustaron = true)
	await _esperar_hasta(func() -> bool: return not _cartel.esta_visible())
	await _esperar(PAUSA_AVISO)
	return evento


func _proteger_a_los_peregrinos(evento: NovenaJoseMaria) -> void:
	_texto.text = TEXTO_ACECHO
	_ir_a(evento.global_position + evento.ruta[0] + CERCA_DE_JOSE)
	_camara.reset_smoothing()
	await _esperar_hasta(evento.en_marcha)
	hubo_aviso = evento.jose.globo_actual() != null
	_texto.text = TEXTO_SUSTO
	_persiguiendo = true
	await _esperar_hasta(func() -> bool: return evento.escolta.llegaron(), LIMITE_DE_PERSECUCION)
	_persiguiendo = false
	_jugador.entrada_externa = Vector2.ZERO
	grunones_salieron = evento.hitos_acecho.size()
	atrapados = evento.atrapados()
	_texto.text = TEXTO_ATRAPAR
	_ir_a(PUESTO_DE_ESPECTADOR)
	_camara.reset_smoothing()


func _ver_llegada_y_canto(evento: NovenaJoseMaria) -> void:
	await _esperar_hasta(func() -> bool: return evento.escolta.llegaron())
	_texto.text = TEXTO_LLEGADA
	llegaron = evento.escolta.llegaron()
	await _esperar_hasta(func() -> bool: return evento.jose.animacion() == &"cantar")
	_texto.text = TEXTO_CANTO
	await _esperar_hasta(evento.esta_completado)
	versos_cantados = _versos_oidos.size()
	await _esperar(PAUSA_FINAL)
	evento.finalizar()
	await _esperar_hasta(func() -> bool: return not _gestor.esta_activo(NOMBRE_DEL_EVENTO))
	_vigilando = false
	evento_termino = not _gestor.esta_activo(NOMBRE_DEL_EVENTO)
	novena_en_espera = ($Granja/Novena as Novena).en_espera()


## Cuenta los globos visibles a la vez y anota cada verso oído.
func _vigilar_globos() -> void:
	var visibles: int = 0
	for nodo: Node in find_children("*", "GloboDialogo", true, false):
		var globo := nodo as GloboDialogo
		if globo.is_queued_for_deletion():
			continue
		visibles += 1 if globo.esta_visible_ahora() else 0
		if _es_un_verso(globo.texto()):
			_versos_oidos[globo.texto()] = true
	maximo_de_globos = maxi(maximo_de_globos, visibles)


func _es_un_verso(texto: String) -> bool:
	var evento := get_node_or_null("Granja/NovenaJoseMaria") as NovenaJoseMaria
	return evento != null and texto in evento.datos.versos


func _ficha() -> DatosEventoFestivo:
	return RegistroEventos.buscar(NOMBRE_DEL_EVENTO)


## Corre hacia el Gruñón más cercano y lo atrapa (con el contacto o, ya cerca, con E).
func _perseguir_al_mas_cercano() -> void:
	var evento := get_node_or_null("Granja/NovenaJoseMaria") as NovenaJoseMaria
	var objetivo: Grunon = _grunon_mas_cercano(evento)
	if objetivo == null:
		_escoltar(evento)
		return
	if ritmo <= 0.0:
		_ir_a(objetivo.global_position + CERCA_DEL_GRUNON)
		_jugador.interactuar()
		return
	var hacia: Vector2 = objetivo.global_position - _jugador.global_position
	_jugador.entrada_externa = hacia.normalized()
	if hacia.length() <= DISTANCIA_PARA_USAR_E:
		_jugador.interactuar()


## Sin Gruñones a la vista, va tras María por el camino (que siempre es transitable).
func _escoltar(evento: NovenaJoseMaria) -> void:
	var destino: Vector2 = evento.maria.global_position
	if ritmo <= 0.0:
		_ir_a(destino)
		return
	var hacia: Vector2 = destino - _jugador.global_position
	var lejos: bool = hacia.length() > DISTANCIA_DE_ESCOLTA
	_jugador.entrada_externa = hacia.normalized() if lejos else Vector2.ZERO


func _grunon_mas_cercano(evento: NovenaJoseMaria) -> Grunon:
	var cercano: Grunon = null
	if evento == null:
		return null
	for grunon: Grunon in evento.grunones:
		if _se_puede_atrapar(grunon) and _esta_mas_cerca(grunon, cercano):
			cercano = grunon
	return cercano


func _se_puede_atrapar(grunon: Grunon) -> bool:
	return grunon.estado() == Grunon.Estado.AMENAZANDO


func _esta_mas_cerca(grunon: Grunon, otro: Grunon) -> bool:
	if otro == null:
		return true
	var origen: Vector2 = _jugador.global_position
	return grunon.global_position.distance_to(origen) < otro.global_position.distance_to(origen)


func _ir_a(punto: Vector2) -> void:
	_jugador.global_position = punto
	_jugador.mirar_hacia(Vector2.RIGHT)


func _esperar(segundos: float) -> void:
	if not is_inside_tree():
		return
	await get_tree().create_timer(maxf(segundos * ritmo, 0.05)).timeout


func _esperar_hasta(condicion: Callable, maximo: float = ESPERA_MAXIMA) -> void:
	var restante: float = maximo
	while is_inside_tree() and not (condicion.call() as bool) and restante > 0.0:
		await get_tree().process_frame
		restante -= get_process_delta_time()
