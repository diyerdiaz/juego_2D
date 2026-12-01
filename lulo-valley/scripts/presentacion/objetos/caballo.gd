class_name Caballo
extends CharacterBody2D
## Caballo montable. Sin jinete se queda quieto, pasta o da un paseo corto. Al montarlo toma
## el control del jinete (`entregar_control`), lee la entrada y arrastra al jugador consigo.

enum Estado { QUIETO, PASTANDO, PASEANDO }

const UMBRAL_MOVIMIENTO: float = 1.0
const RADIO_PASEO: float = 64.0
const FORMA_JINETE: Vector2 = Vector2(12, 10)
const PIES_JINETE: Vector2 = Vector2(0, 9)
const MASCARA_MUROS: int = 1
const DIRECCIONES_LIBRES: Array[Vector2] = [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN, Vector2.UP]
const DIAGONALES: Array[Vector2] = [Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1)]
const DISTANCIAS_DESMONTE: Array[float] = [30.0, 48.0]

@export var velocidad_montado: float = 216.0
@export var velocidad_paseo: float = 40.0
@export var vagar: bool = true
## Mismo patrón que `Jugador`: con false lee `entrada_externa` (pruebas y demos).
var control_manual: bool = true
var entrada_externa: Vector2 = Vector2.ZERO
var direccion_mirada: Vector2 = Vector2.DOWN

var _jinete: Jugador = null
var _estado: Estado = Estado.QUIETO
var _direccion_paseo: Vector2 = Vector2.ZERO
var _origen: Vector2 = Vector2.ZERO
var _cuadro_montaje: int = -1
var _azar: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _zona: ZonaMontura = $ZonaMontura
@onready var _temporizador: Timer = $Temporizador


func _ready() -> void:
	_origen = global_position
	_zona.accion = montar
	_temporizador.timeout.connect(_al_temporizador)
	if vagar:
		_temporizador.start()
	_reproducir_animacion()


func _physics_process(_delta: float) -> void:
	_soltar_jinete_si_ya_no_esta_entregado()
	velocity = _velocidad_deseada()
	move_and_slide()
	if tiene_jinete():
		_jinete.global_position = global_position
	_reproducir_animacion()


func _unhandled_input(evento: InputEvent) -> void:
	if not control_manual or not tiene_jinete():
		return
	if evento.is_action_pressed("interactuar") and Engine.get_process_frames() != _cuadro_montaje:
		desmontar()
		get_viewport().set_input_as_handled()


func tiene_jinete() -> bool:
	return is_instance_valid(_jinete)


func montar(jinete: Jugador) -> bool:
	if tiene_jinete() or jinete.esta_entregado():
		return false
	_jinete = jinete
	_cuadro_montaje = Engine.get_process_frames()
	jinete.entregar_control(self)
	jinete.control_recuperado.connect(_al_recuperar_control, CONNECT_ONE_SHOT)
	get_viewport().set_input_as_handled()
	jinete.global_position = global_position
	direccion_mirada = jinete.direccion_mirada
	_estado = Estado.QUIETO
	return true


func desmontar() -> bool:
	if not tiene_jinete():
		return false
	var lugar: Variant = _lugar_libre()
	if lugar == null:
		return false
	var jinete: Jugador = _jinete
	_jinete = null
	jinete.control_recuperado.disconnect(_al_recuperar_control)
	jinete.recuperar_control(lugar as Vector2)
	return true


func _soltar_jinete_si_ya_no_esta_entregado() -> void:
	if _jinete != null and not (is_instance_valid(_jinete) and _jinete.esta_entregado()):
		_jinete = null


func _al_recuperar_control() -> void:
	_jinete = null
	_estado = Estado.QUIETO


func pastar() -> void:
	_estado = Estado.PASTANDO


func mirar_hacia(direccion: Vector2) -> void:
	direccion_mirada = direccion


func _velocidad_deseada() -> Vector2:
	if tiene_jinete():
		var entrada: Vector2 = _leer_entrada()
		if entrada != Vector2.ZERO:
			direccion_mirada = _eje_dominante(entrada)
		return entrada * velocidad_montado
	if _estado == Estado.PASEANDO:
		direccion_mirada = _eje_dominante(_direccion_paseo)
		return _direccion_paseo * velocidad_paseo
	return Vector2.ZERO


func _leer_entrada() -> Vector2:
	if not control_manual:
		return entrada_externa
	return Input.get_vector("mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo")


func _reproducir_animacion() -> void:
	var animacion: StringName = _nombre_animacion()
	_sprite.flip_h = animacion == &"pastar" and direccion_mirada.x > 0.0
	if _sprite.animation != animacion or not _sprite.is_playing():
		_sprite.play(animacion)


func _nombre_animacion() -> StringName:
	if tiene_jinete():
		var moviendose: bool = velocity.length() > UMBRAL_MOVIMIENTO
		var estado: StringName = &"montado_galope" if moviendose else &"montado_quieto"
		return AnimadorJugador.nombre_animacion(estado, direccion_mirada)
	if _estado == Estado.PASTANDO:
		return &"pastar"
	var estado_libre: StringName = &"caminar" if _estado == Estado.PASEANDO else &"quieto"
	return AnimadorJugador.nombre_animacion(estado_libre, direccion_mirada)


func _al_temporizador() -> void:
	if tiene_jinete():
		return
	_estado = _azar.randi_range(0, Estado.size() - 1) as Estado
	if _estado == Estado.PASEANDO:
		_direccion_paseo = _elegir_direccion_paseo()


func _elegir_direccion_paseo() -> Vector2:
	if global_position.distance_to(_origen) > RADIO_PASEO:
		return (_origen - global_position).normalized()
	return DIRECCIONES_LIBRES[_azar.randi_range(0, DIRECCIONES_LIBRES.size() - 1)]


func _lugar_libre() -> Variant:
	var direcciones: Array[Vector2] = DIRECCIONES_LIBRES + DIAGONALES
	for distancia in DISTANCIAS_DESMONTE:
		for direccion in direcciones:
			var candidato: Vector2 = global_position + direccion.normalized() * distancia
			if _esta_libre(candidato):
				return candidato
	return null


func _esta_libre(posicion: Vector2) -> bool:
	var forma := RectangleShape2D.new()
	forma.size = FORMA_JINETE
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma
	consulta.transform = Transform2D(0.0, posicion + PIES_JINETE)
	consulta.collision_mask = MASCARA_MUROS
	return get_world_2d().direct_space_state.intersect_shape(consulta, 1).is_empty()


func _eje_dominante(entrada: Vector2) -> Vector2:
	if absf(entrada.x) >= absf(entrada.y):
		return Vector2(signf(entrada.x), 0.0)
	return Vector2(0.0, signf(entrada.y))
