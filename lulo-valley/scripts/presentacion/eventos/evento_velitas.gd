class_name EventoVelitas
extends EventoConElfos
## Día de las velitas (7 de diciembre): se perdieron las velitas y están repartidas por la
## granja. El jugador las encuentra y las recoge con E, y las entrega a los elfos con E junto a
## ellos (todas las que lleve de una vez). Por cada velita entregada se coloca una en el camino
## navideño y un elfo la prende. Con todas encendidas aparece un mensaje festivo, los elfos
## celebran y el evento termina. No hay prisa: no se cierra por tiempo.

signal velita_colocada(velita: Velita)
signal velitas_entregadas(cantidad: int)
signal velitas_completadas

const FORMATO_CONTADOR: String = "Velitas: %s"
const FORMATO_EN_MANO: String = "Velitas: %s  (llevas %d)"

@export var escena_velita: PackedScene
@export var escena_velita_perdida: PackedScene
## Dónde se coloca cada velita en el camino, relativo al evento (de la primera a la última).
@export var puntos_velitas: PackedVector2Array = PackedVector2Array()
## Dónde está escondida cada velita por la granja, relativo al evento.
@export var puntos_escondite: PackedVector2Array = PackedVector2Array()
@export var velocidad_elfos: float = 48.0
@export var pausa_antes_de_encender: float = 1.2
## Dónde se queda el elfo respecto de la velita que va a encender.
@export var junto_a_la_velita: Vector2 = Vector2(-14, 4)
@export var mensaje_inicio: String = "¡Se perdieron las velitas! Búscalas por la granja y tráelas."
@export var mensaje_sin_velitas: String = "Aún no traes velitas. ¡Búscalas por la granja!"
@export var mensaje_recogida: String = "¡Encontraste una velita! Llévala a los elfos."
@export var mensaje_entrega: String = "¡Gracias! Los elfos las van a prender."
@export var mensaje_final: String = "¡Feliz día de las velitas!"
@export var duracion_aviso: float = 7.0
@export var duracion_mensaje: float = 6.0
@export var duracion_mensaje_marcador: float = 4.0
## Segundos que los elfos celebran antes de que el evento termine.
@export var pausa_tras_celebrar: float = 8.0
@export var accion_celebracion: StringName = &"aplaudir"

var busqueda: BusquedaVelitas
var velitas: Array[Velita] = []
var perdidas: Array[VelitaPerdida] = []

var _completado: bool = false
var _pendientes_por_elfo: Dictionary = {}
var _ocupados: Dictionary = {}
var _tween_mensaje: Tween = null

@onready var _zona: ZonaEntregaVelitas = $ZonaEntrega
@onready var _marcador: CanvasLayer = $Marcador
@onready var _contador: Label = %Contador
@onready var _mensaje: Label = %Mensaje


func iniciar() -> void:
	super.iniciar()
	_temporizador.stop()
	busqueda = BusquedaVelitas.new(puntos_velitas.size())
	_zona.entrega_pedida.connect(entregar)
	_esconder_velitas()
	_marcador.visible = true
	_actualizar_contador()
	elfos[0].decir(mensaje_inicio, duracion_aviso)


func finalizar() -> void:
	_zona.desactivar()
	_marcador.visible = false
	for perdida: VelitaPerdida in perdidas:
		if is_instance_valid(perdida):
			perdida.queue_free()
	perdidas.clear()
	super.finalizar()


## Hace que los elfos vayan `factor` veces más rápido (las demostraciones lo usan).
func acelerar(factor: float) -> void:
	velocidad_elfos *= factor
	pausa_antes_de_encender /= factor


func esta_completado() -> bool:
	return _completado


func marcador_visible() -> bool:
	return _marcador.visible


func texto_contador() -> String:
	return _contador.text


func texto_mensaje() -> String:
	return _mensaje.text if _mensaje.visible else ""


## El jugador entrega lo que lleva: se coloca una velita en el camino por cada una y los elfos
## las prenden. Devuelve cuántas entregó (0 si no traía ninguna).
func entregar() -> int:
	if _completado or esta_terminando():
		return 0
	var cantidad: int = busqueda.entregar()
	if cantidad == 0:
		elfos[0].decir(mensaje_sin_velitas, duracion_aviso)
		return 0
	for _vuelta in cantidad:
		colocar_siguiente()
	_actualizar_contador()
	_mostrar_mensaje(mensaje_entrega)
	if _temporizador.is_stopped():
		_temporizador.start()
	velitas_entregadas.emit(cantidad)
	return cantidad


## Coloca la siguiente velita (apagada) y manda a un elfo a encenderla. Null si ya están todas.
func colocar_siguiente() -> Velita:
	if velitas.size() >= puntos_velitas.size():
		return null
	var indice: int = velitas.size()
	var velita := escena_velita.instantiate() as Velita
	velita.color_indice = indice % Velita.CANTIDAD_COLORES
	velita.position = puntos_velitas[indice]
	add_child(velita)
	velitas.append(velita)
	velita.encendida.connect(_al_encenderse)
	_enviar_elfo(elfos[indice % elfos.size()], velita)
	velita_colocada.emit(velita)
	return velita


func _esconder_velitas() -> void:
	for indice in mini(puntos_escondite.size(), busqueda.total()):
		var perdida := escena_velita_perdida.instantiate() as VelitaPerdida
		perdida.color_indice = indice % Velita.CANTIDAD_COLORES
		perdida.position = puntos_escondite[indice]
		add_child(perdida)
		perdida.recogida.connect(_al_recoger)
		perdidas.append(perdida)


func _al_recoger(perdida: VelitaPerdida) -> void:
	perdidas.erase(perdida)
	busqueda.recoger()
	_actualizar_contador()
	_mostrar_mensaje(mensaje_recogida)


## Cada elfo atiende sus velitas de una en una (cola), para que sus caminatas no se pisen.
func _enviar_elfo(elfo: Elfo, velita: Velita) -> void:
	_cola_de(elfo).append(velita)
	if not _ocupados.get(elfo, false):
		_atender_siguiente(elfo)


func _cola_de(elfo: Elfo) -> Array:
	if not _pendientes_por_elfo.has(elfo):
		_pendientes_por_elfo[elfo] = []
	return _pendientes_por_elfo[elfo] as Array


func _atender_siguiente(elfo: Elfo) -> void:
	var cola: Array = _cola_de(elfo)
	_ocupados[elfo] = not cola.is_empty()
	if cola.is_empty():
		return
	var velita: Velita = cola.pop_front() as Velita
	var tween: Tween = _caminar(elfo, velita.position + junto_a_la_velita)
	tween.tween_interval(pausa_antes_de_encender)
	tween.tween_callback(_encender_si_sigue_apagada.bind(velita))
	tween.tween_callback(_volver_o_seguir.bind(elfo))


func _volver_o_seguir(elfo: Elfo) -> void:
	if not _cola_de(elfo).is_empty():
		_atender_siguiente(elfo)
		return
	var puesto: Vector2 = celebracion.posiciones[elfos.find(elfo)]
	_caminar(elfo, puesto).tween_callback(_atender_siguiente.bind(elfo))


func _caminar(elfo: Elfo, destino: Vector2) -> Tween:
	var tween: Tween = elfo.create_tween()
	var duracion: float = elfo.position.distance_to(destino) / velocidad_elfos
	tween.tween_property(elfo, "position", destino, duracion)
	return tween


func _encender_si_sigue_apagada(velita: Velita) -> void:
	if is_instance_valid(velita):
		velita.encender()


func _al_encenderse(_velita: Velita) -> void:
	_revisar_final()


func _revisar_final() -> void:
	if _completado or not busqueda.esta_completado():
		return
	if velitas.all(func(velita: Velita) -> bool: return velita.esta_encendida()):
		_celebrar()


func _celebrar() -> void:
	_completado = true
	_temporizador.stop()
	for elfo: Elfo in elfos:
		elfo.actuar(accion_celebracion)
	elfos[0].decir(mensaje_final, duracion_mensaje)
	velitas_completadas.emit()
	var cierre: Tween = create_tween()
	cierre.tween_interval(pausa_tras_celebrar)
	cierre.tween_callback(finalizar)


func _actualizar_contador() -> void:
	var progreso: String = busqueda.texto_contador()
	if busqueda.en_mano() > 0:
		_contador.text = FORMATO_EN_MANO % [progreso, busqueda.en_mano()]
	else:
		_contador.text = FORMATO_CONTADOR % progreso


func _mostrar_mensaje(texto: String) -> void:
	_mensaje.text = texto
	_mensaje.visible = true
	if _tween_mensaje != null:
		_tween_mensaje.kill()
	_tween_mensaje = create_tween()
	_tween_mensaje.tween_interval(duracion_mensaje_marcador)
	_tween_mensaje.tween_callback(_mensaje.hide)
