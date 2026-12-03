class_name AlboradaDiciembre
extends EventoConElfos
## Alborada de diciembre (1 de diciembre, 20:00), convertida en reto:
## 1. En la mesa junto a la casa hay 4 cervezas; el jugador las recoge con E.
## 2. Al cruzar con cervezas en la mano la línea del bosque (`LineaEmboscada`, una franja que
##    atraviesa el mapa de norte a sur) Los Gruñones saltan del bosque: las cervezas caen al suelo
##    y cada Gruñón se lleva una. Cada cruce roba las que lleve en la mano; las recuperadas no.
## 3. El jugador persigue a los Gruñones por el bosque y los atrapa (contacto o E): recupera la
##    cerveza.
## 4. Las lleva a los elfos y las entrega con E (varias a la vez o una por una). Cada elfo recibe
##    una y brinda; uno solo agradece. Con las cuatro entregadas hay pólvora y el evento termina.
## No hay prisa: no se cierra por tiempo (ver la ficha: `duracion_minutos = 0`). El reto dura
## hasta que termina el día de juego (o la noche extendida de la ficha, `extiende_noche_hasta`);
## si el día cambia antes de completarlo, el evento termina como cualquier otro.

signal cerveza_recogida(indice: int)
signal cervezas_robadas(cantidad: int)
signal cerveza_recuperada(indice: int)
signal cervezas_entregadas(cantidad: int)
signal sin_cervezas_avisado
signal reto_completado

const FORMATO_CONTADOR: String = "Cervezas: %s"
const FORMATO_EN_MANO: String = "llevas %d"
const FORMATO_ROBADAS: String = "robadas %d"
const MSEC_POR_SEGUNDO: float = 1000.0
const DURACION_CAIDA: float = 0.4
const ALTURA_CAIDA: float = 18.0
const DURACION_RECUPERADA: float = 0.5
const ALTURA_RECUPERADA: float = 24.0
const MARGEN_DE_CAIDA: float = 12.0
const ALTURA_GLOBO: Vector2 = Vector2(0, -44)

@export var escena_cerveza: PackedScene
@export var escena_grunon: PackedScene
@export var escena_globo: PackedScene
## Dónde está cada botella sobre la mesa de la casa, relativo a la mesa.
@export var puntos_botellas: PackedVector2Array = PackedVector2Array()
## De dónde sale cada Gruñón (en el bosque), relativo al evento.
@export var puntos_entrada_grunones: PackedVector2Array = PackedVector2Array()
## Rectángulo del bosque (relativo al evento) del que no salen mientras huyen con la cerveza.
@export var zona_grunones: Rect2 = Rect2()
## Por dónde se van, bosque adentro, al ser atrapados (relativo al evento).
@export var ruta_escape_grunones: PackedVector2Array = PackedVector2Array()
@export var velocidad_grunones: float = 110.0
## Separación entre las cervezas que caen al suelo.
@export var separacion_caida: float = 14.0
@export var accion_brindis: StringName = &"brindar"
@export var mensaje_inicio: String = "¡Faltan las cervezas! Recógelas en tu mesa y tráelas."
@export var mensaje_recogida: String = "¡Cerveza en mano! Llévala a los elfos."
@export var mensaje_robo: String = "¡Los Gruñones se llevaron las cervezas! ¡Al bosque tras ellos!"
@export var mensaje_recuperada: String = "¡Recuperaste una cerveza! Llévala a los elfos."
@export var mensaje_sin_cervezas: String = "Aún no traes cervezas. ¡Recógelas en tu mesa!"
@export var mensaje_persecucion: String = "¡Los Gruñones tienen las cervezas! ¡Atrápalos!"
@export var mensaje_entrega: String = "¡Gracias! ¡Salud!"
@export var mensaje_final: String = "¡Feliz alborada! ¡Salud!"
@export var duracion_aviso: float = 6.0
@export var duracion_globo_entrega: float = 3.0
@export var enfriamiento_aviso: float = 2.5
@export var duracion_mensaje_marcador: float = 4.0
## Segundos que los elfos celebran, con pólvora, antes de que el evento termine.
@export var pausa_tras_celebrar: float = 9.0

var reto: RetoCervezas
var grunones: Array[Grunon] = []

var _completado: bool = false
var _botellas: Array[Cerveza] = []
var _en_juego: Dictionary = {}
var _saltos: Dictionary = {}
var _tween_mensaje: Tween = null
var _aviso_permitido_desde_msec: int = 0
var _agradecimientos: int = 0

@onready var _zona_mesa: ZonaEntrega = $MesaCasa/ZonaMesa
@onready var _botellas_de_mesa: Node2D = $MesaCasa/Botellas
@onready var _zona_entrega: ZonaEntrega = $ZonaEntrega
@onready var _linea: Area2D = $LineaEmboscada
@onready var _marcador: CanvasLayer = $Marcador
@onready var _contador: Label = %Contador
@onready var _mensaje: Label = %Mensaje


func iniciar() -> void:
	super.iniciar()
	assert(configuracion_valida(), "Alborada sin puntos de entrada, elfos o frases de entrega")
	_temporizador.stop()
	reto = RetoCervezas.new(puntos_botellas.size())
	_poner_botellas_en_la_mesa()
	_zona_mesa.configurar(recoger_cerveza)
	_zona_entrega.configurar(_atender_entrega)
	_linea.body_entered.connect(_al_cruzar_la_linea)
	_marcador.visible = true
	_actualizar_contador()
	_mostrar_mensaje(mensaje_inicio)
	_portavoz().decir(mensaje_inicio, duracion_aviso)


func finalizar() -> void:
	_zona_mesa.desactivar()
	_zona_entrega.desactivar()
	_marcador.visible = false
	super.finalizar()


## Lo mínimo que necesita el reto para no dividir entre cero al repartir Gruñones, elfos y frases.
func configuracion_valida() -> bool:
	return (
		not puntos_entrada_grunones.is_empty()
		and not elfos.is_empty()
		and celebracion != null
		and not celebracion.frases_entrega.is_empty()
	)


func esta_completado() -> bool:
	return _completado


func marcador_visible() -> bool:
	return _marcador.visible


func texto_contador() -> String:
	return _contador.text


func texto_mensaje() -> String:
	return _mensaje.text if _mensaje.visible else ""


## Cervezas que están en el suelo o en manos de un Gruñón (no en la mesa ni entregadas).
func cervezas_en_juego() -> Array[Cerveza]:
	var cervezas: Array[Cerveza] = []
	for cerveza: Variant in _en_juego.values():
		cervezas.append(cerveza as Cerveza)
	return cervezas


## Lo que hace E en la mesa: recoge la siguiente cerveza. False si ya no queda ninguna.
func recoger_cerveza() -> bool:
	var indice: int = reto.recoger()
	if indice == RetoCervezas.SIN_CERVEZA:
		return false
	_botellas[indice].queue_free()
	if reto.en_mesa() == 0:
		_zona_mesa.desactivar()
	_actualizar_contador()
	_mostrar_mensaje(mensaje_recogida)
	cerveza_recogida.emit(indice)
	return true


## Emboscada en `punto` (global): las cervezas de la mano caen y Los Gruñones salen por ellas.
func emboscar(punto: Vector2) -> void:
	if _completado or esta_terminando():
		return
	var indices: Array[int] = reto.robar_en_mano()
	if indices.is_empty():
		return
	for orden in indices.size():
		var cerveza: Cerveza = _soltar_cerveza(indices[orden], punto, orden, indices.size())
		_enviar_grunon(cerveza)
	_actualizar_contador()
	_mostrar_mensaje(mensaje_robo)
	_portavoz().decir(mensaje_robo, duracion_aviso)
	_globo_sobre(_grunon_que_avisa(), mensaje_robo)
	cervezas_robadas.emit(indices.size())


## El jugador entrega lo que lleva: cada cerveza va a su elfo, que brinda, y uno agradece. Devuelve
## cuántas entregó (0 si no traía ninguna).
func entregar() -> int:
	if _completado or esta_terminando():
		return 0
	var indices: Array[int] = reto.entregar()
	if indices.is_empty():
		return 0
	for indice in indices:
		elfos[indice % elfos.size()].actuar(accion_brindis)
	_agradecer()
	_actualizar_contador()
	_mostrar_mensaje(mensaje_entrega)
	cervezas_entregadas.emit(indices.size())
	if reto.esta_completado():
		_celebrar()
	return indices.size()


func _poner_botellas_en_la_mesa() -> void:
	for indice in puntos_botellas.size():
		var botella := escena_cerveza.instantiate() as Cerveza
		botella.indice = indice
		botella.position = puntos_botellas[indice]
		_botellas_de_mesa.add_child(botella)
		_botellas.append(botella)


## La física no deja crear áreas mientras avisa de un contacto: la emboscada se hace después.
func _al_cruzar_la_linea(cuerpo: Node2D) -> void:
	emboscar.call_deferred(cuerpo.global_position)


## Deja caer la cerveza cerca de `punto`, ya dentro del bosque (así el Gruñón no se teletransporta).
func _soltar_cerveza(indice: int, punto: Vector2, orden: int, cantidad: int) -> Cerveza:
	var cerveza := escena_cerveza.instantiate() as Cerveza
	cerveza.indice = indice
	var centrado: float = orden - (cantidad - 1) / 2.0
	var caida: Vector2 = to_local(punto) + Vector2(centrado * separacion_caida, 0.0)
	cerveza.position = Huida.limitar(caida, zona_grunones.grow(-MARGEN_DE_CAIDA))
	add_child(cerveza)
	_en_juego[indice] = cerveza
	var salto: Tween = cerveza.create_tween()
	_saltos[indice] = salto
	salto.tween_property(
		cerveza, "position:y", cerveza.position.y - ALTURA_CAIDA, DURACION_CAIDA / 2
	)
	salto.tween_property(cerveza, "position:y", cerveza.position.y, DURACION_CAIDA / 2)
	return cerveza


func _enviar_grunon(cerveza: Cerveza) -> void:
	var grunon := escena_grunon.instantiate() as Grunon
	grunon.variante = cerveza.indice
	grunon.zona = zona_grunones
	grunon.ruta_de_escape = ruta_escape_grunones
	grunon.velocidad_ir = velocidad_grunones
	grunon.position = puntos_entrada_grunones[cerveza.indice % puntos_entrada_grunones.size()]
	add_child(grunon)
	grunon.atrapado.connect(_al_atrapar)
	grunon.desaparecido.connect(_al_desaparecer)
	grunon.regalo_robado.connect(_al_agarrar.bind(cerveza))
	grunones.append(grunon)
	grunon.ir_por(cerveza)


func _al_agarrar(_grunon: Grunon, cerveza: Cerveza) -> void:
	_detener_salto(cerveza.indice)


func _detener_salto(indice: int) -> void:
	var salto: Tween = _saltos.get(indice) as Tween
	if salto != null:
		salto.kill()
	_saltos.erase(indice)


func _al_atrapar(_grunon: Grunon, botin: Node2D) -> void:
	var cerveza := botin as Cerveza
	if cerveza == null:
		return
	if not reto.recuperar(cerveza.indice):
		cerveza.queue_free()
		return
	_en_juego.erase(cerveza.indice)
	_volver_a_la_mano(cerveza)
	_actualizar_contador()
	_mostrar_mensaje(mensaje_recuperada)
	cerveza_recuperada.emit(cerveza.indice)


## La cerveza recuperada sube y se desvanece: ya va en la mano del jugador.
func _volver_a_la_mano(cerveza: Cerveza) -> void:
	var tween: Tween = cerveza.create_tween().set_parallel()
	tween.tween_property(
		cerveza, "position:y", cerveza.position.y - ALTURA_RECUPERADA, DURACION_RECUPERADA
	)
	tween.tween_property(cerveza, "modulate:a", 0.0, DURACION_RECUPERADA)
	tween.chain().tween_callback(cerveza.queue_free)


func _al_desaparecer(grunon: Grunon) -> void:
	grunones.erase(grunon)


## El Gruñón más reciente que no esté escapando: el que habla en el globo del aviso.
func _grunon_que_avisa() -> Grunon:
	for indice in range(grunones.size() - 1, -1, -1):
		if grunones[indice].estado() != Grunon.Estado.ESCAPANDO:
			return grunones[indice]
	return grunones.back()


func _globo_sobre(personaje: Node2D, texto: String) -> void:
	var globo := escena_globo.instantiate() as GloboDialogo
	personaje.add_child(globo)
	globo.position = ALTURA_GLOBO
	globo.mostrar(texto, duracion_aviso)


## Un solo elfo habla por todos: varios globos a la vez se tapan y no se leen.
func _agradecer() -> void:
	var frases: PackedStringArray = celebracion.frases_entrega
	_portavoz().decir(frases[_agradecimientos % frases.size()], duracion_globo_entrega)
	_agradecimientos += 1


## Lo que hace E junto a los elfos: entrega lo que lleva o, si llega con las manos vacías,
## avisa qué falta. False si no hizo nada (reto terminado o aviso en enfriamiento).
func _atender_entrega() -> bool:
	if _completado or esta_terminando():
		return false
	if reto.en_mano() > 0:
		return entregar() > 0
	return _avisar_sin_cervezas()


func _avisar_sin_cervezas() -> bool:
	var ahora: int = Time.get_ticks_msec()
	if ahora < _aviso_permitido_desde_msec:
		return false
	_aviso_permitido_desde_msec = ahora + roundi(enfriamiento_aviso * MSEC_POR_SEGUNDO)
	var aviso: String = mensaje_persecucion if reto.robadas() > 0 else mensaje_sin_cervezas
	_portavoz().decir(aviso, duracion_aviso)
	sin_cervezas_avisado.emit()
	return true


func _portavoz() -> Elfo:
	return elfos[0]


func _celebrar() -> void:
	_completado = true
	_zona_mesa.desactivar()
	_zona_entrega.desactivar()
	if _fuegos != null:
		_fuegos.iniciar_espectaculo()
	for elfo: Elfo in elfos:
		elfo.actuar(accion_brindis)
	_temporizador.start()
	_mostrar_mensaje(mensaje_final)
	reto_completado.emit()
	var cierre: Tween = create_tween()
	cierre.tween_interval(pausa_tras_celebrar)
	cierre.tween_callback(finalizar)


func _actualizar_contador() -> void:
	var detalle: PackedStringArray = []
	if reto.en_mano() > 0:
		detalle.append(FORMATO_EN_MANO % reto.en_mano())
	if reto.robadas() > 0:
		detalle.append(FORMATO_ROBADAS % reto.robadas())
	_contador.text = FORMATO_CONTADOR % reto.texto_contador()
	if not detalle.is_empty():
		_contador.text += "  (%s)" % ", ".join(detalle)


func _mostrar_mensaje(texto: String) -> void:
	_mensaje.text = texto
	_mensaje.visible = true
	if _tween_mensaje != null:
		_tween_mensaje.kill()
	_tween_mensaje = create_tween()
	_tween_mensaje.tween_interval(duracion_mensaje_marcador)
	_tween_mensaje.tween_callback(_mensaje.hide)
