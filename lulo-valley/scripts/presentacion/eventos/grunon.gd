class_name Grunon
extends Area2D
## Uno de "Los Gruñones", ladrones peludos y de mal genio. Va por su botín (el regalo de
## Nochebuena, la cerveza de la alborada: cualquier `Node2D`), se lo lleva y huye esquivando al
## jugador. Se le atrapa con el contacto o con E estando cerca: suelta el botín, huye sin él y
## desaparece.

signal regalo_robado(grunon: Grunon)
signal atrapado(grunon: Grunon, botin: Node2D)
signal desaparecido(grunon: Grunon)
## Acechando: llegó junto a su víctima (José o María) y se queda amenazándola.
signal objetivo_alcanzado(grunon: Grunon, objetivo: Node2D)

enum Estado { ESPERANDO, YENDO_POR_REGALO, HUYENDO, ESCAPANDO, ACECHANDO, AMENAZANDO }

const GRUPO_INTERACTUABLES: StringName = &"interactuables"
const CAPA_INTERACTUABLES: int = 4
const CUADROS_DE_PASO: int = 2
const SEGUNDOS_POR_CUADRO: float = 0.18
const DISTANCIA_AGARRE: float = 6.0
const MARGEN_PARED: float = 10.0
const LLEVA_EL_REGALO_EN: Vector2 = Vector2(0, -26)
const DESVIO_ESQUIVA: float = 0.7
const SEGUNDOS_POR_ESQUIVA: float = 0.5
const SEGUNDOS_POR_DESTINO: float = 1.6
const DISTANCIA_DE_LLEGADA: float = 4.0
const MOVIMIENTO_PARA_GIRAR: float = 0.01
const DISTANCIA_ESCAPE: float = 170.0
## A qué distancia de su víctima se detiene al acecharla.
const DISTANCIA_ACOSO: float = 22.0

@export_range(0, 3) var variante: int = 0:
	set = _poner_variante
@export var velocidad_ir: float = 64.0
@export var velocidad_huida: float = 82.0
@export var velocidad_paseo: float = 44.0
## Rectángulo (en las coordenadas del padre) del que no sale mientras huye.
@export var zona: Rect2 = Rect2(-10000, -10000, 20000, 20000)
## Puntos (en las coordenadas del padre) por los que se va al escapar, p. ej. el portón.
@export var ruta_de_escape: PackedVector2Array = PackedVector2Array()

var _estado: Estado = Estado.ESPERANDO
var _objetivo: Node2D = null
var _regalo: Node2D = null
var _origen_del_regalo: Node = null
var _destino_de_paseo: Vector2 = Vector2.ZERO
var _desvio: float = DESVIO_ESQUIVA
var _reloj_esquiva: float = 0.0
var _reloj_destino: float = 0.0
var _reloj_paso: float = 0.0
var _azar := RandomNumberGenerator.new()

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _alerta: Area2D = $Alerta


func _ready() -> void:
	_azar.randomize()
	_poner_variante(variante)
	body_entered.connect(_al_entrar_un_cuerpo)


func _physics_process(delta: float) -> void:
	match _estado:
		Estado.YENDO_POR_REGALO:
			_ir_hacia_el_regalo(delta)
		Estado.HUYENDO:
			_huir(delta)
		Estado.ACECHANDO:
			_acercarse_a_la_victima(delta)
	_animar_paso(delta)


func estado() -> Estado:
	return _estado


func lleva_regalo() -> bool:
	return _regalo != null


## El botín que lleva, sea cual sea (null si va con las manos vacías).
func botin_llevado() -> Node2D:
	return _regalo


## El botín como regalo de Nochebuena (null si lleva otra cosa).
func regalo_llevado() -> Regalo:
	return _regalo as Regalo


func ir_por(botin: Node2D) -> void:
	_objetivo = botin
	_estado = Estado.YENDO_POR_REGALO


## Va hacia `victima` sin robarla: al llegar la amenaza quieto hasta que lo atrapen.
func acechar(victima: Node2D) -> void:
	_objetivo = victima
	_estado = Estado.ACECHANDO


func acelerar(factor: float) -> void:
	velocidad_ir *= factor
	velocidad_huida *= factor
	velocidad_paseo *= factor


func interactuar() -> bool:
	return atrapar()


## Lo atrapan (huyendo con un botín o acechando): suelta el botín si lo lleva (queda donde está),
## huye sin él y desaparece.
func atrapar() -> bool:
	if not _se_puede_atrapar():
		return false
	var soltado: Node2D = _regalo
	if soltado != null:
		_soltar_regalo()
	_empezar_a_escapar()
	atrapado.emit(self, soltado)
	return true


## Amanece: se va corriendo con el regalo que lleve (los dos desaparecen).
func escapar_con_el_regalo() -> void:
	if _estado == Estado.ESCAPANDO:
		return
	_empezar_a_escapar()


func _se_puede_atrapar() -> bool:
	return _estado in [Estado.HUYENDO, Estado.ACECHANDO, Estado.AMENAZANDO]


func _acercarse_a_la_victima(delta: float) -> void:
	if not is_instance_valid(_objetivo):
		_estado = Estado.AMENAZANDO
		return
	var destino: Vector2 = _objetivo.global_position
	var falta: float = global_position.distance_to(destino) - DISTANCIA_ACOSO
	var paso: float = clampf(velocidad_ir * delta, 0.0, maxf(falta, 0.0))
	var nueva: Vector2 = global_position.move_toward(destino, paso)
	_mirar_hacia(nueva.x - global_position.x)
	global_position = nueva
	if falta <= 0.0 or paso >= falta:
		_estado = Estado.AMENAZANDO
		objetivo_alcanzado.emit(self, _objetivo)


func _ir_hacia_el_regalo(delta: float) -> void:
	var destino: Vector2 = _objetivo.global_position
	var nueva: Vector2 = global_position.move_toward(destino, velocidad_ir * delta)
	_mirar_hacia(nueva.x - global_position.x)
	global_position = nueva
	if global_position.distance_to(destino) <= DISTANCIA_AGARRE:
		_agarrar()


func _agarrar() -> void:
	_origen_del_regalo = _objetivo.get_parent()
	_objetivo.reparent(self, false)
	_objetivo.position = LLEVA_EL_REGALO_EN
	_regalo = _objetivo
	_estado = Estado.HUYENDO
	_destino_de_paseo = position
	regalo_robado.emit(self)


func _soltar_regalo() -> void:
	_regalo.reparent(_origen_del_regalo, true)
	_regalo = null


func _huir(delta: float) -> void:
	var amenaza: Node2D = _amenaza_mas_cercana()
	var direccion: Vector2
	var velocidad: float
	if amenaza != null:
		direccion = _direccion_de_huida(amenaza, delta)
		velocidad = velocidad_huida
	else:
		direccion = _direccion_de_paseo(delta)
		velocidad = velocidad_paseo
	var nueva: Vector2 = Huida.limitar(position + direccion * velocidad * delta, zona)
	_mirar_hacia(nueva.x - position.x)
	position = nueva


func _direccion_de_huida(amenaza: Node2D, delta: float) -> Vector2:
	_reloj_esquiva += delta
	if _reloj_esquiva >= SEGUNDOS_POR_ESQUIVA:
		_reloj_esquiva = 0.0
		_desvio = -_desvio
	var amenaza_local: Vector2 = position + (amenaza.global_position - global_position)
	return Huida.direccion(position, amenaza_local, zona, MARGEN_PARED, _desvio)


func _direccion_de_paseo(delta: float) -> Vector2:
	_reloj_destino += delta
	var llego: bool = position.distance_to(_destino_de_paseo) <= DISTANCIA_DE_LLEGADA
	if llego or _reloj_destino >= SEGUNDOS_POR_DESTINO:
		_reloj_destino = 0.0
		_destino_de_paseo = Huida.punto_en(zona, MARGEN_PARED, _azar)
	return (_destino_de_paseo - position).normalized()


func _amenaza_mas_cercana() -> Node2D:
	var cercana: Node2D = null
	for cuerpo: Node2D in _alerta.get_overlapping_bodies():
		if cercana == null or _mas_cerca(cuerpo, cercana):
			cercana = cuerpo
	return cercana


func _mas_cerca(a: Node2D, b: Node2D) -> bool:
	var origen: Vector2 = global_position
	return a.global_position.distance_to(origen) < b.global_position.distance_to(origen)


func _mirar_hacia(desplazamiento_x: float) -> void:
	if absf(desplazamiento_x) > MOVIMIENTO_PARA_GIRAR:
		_sprite.flip_h = desplazamiento_x < 0.0


func _empezar_a_escapar() -> void:
	_estado = Estado.ESCAPANDO
	remove_from_group(GRUPO_INTERACTUABLES)
	collision_layer = 0
	var movimiento: Tween = create_tween()
	var desde: Vector2 = position
	var total: float = 0.0
	for punto in _camino_de_escape():
		var duracion: float = desde.distance_to(punto) / velocidad_huida
		movimiento.tween_property(self, "position", punto, duracion)
		total += duracion
		desde = punto
	create_tween().tween_property(self, "modulate:a", 0.0, total)
	movimiento.tween_callback(_desaparecer)


func _camino_de_escape() -> Array[Vector2]:
	var camino: Array[Vector2] = []
	for punto in ruta_de_escape:
		camino.append(punto)
	if camino.is_empty():
		camino.append(position + _direccion_de_escape() * DISTANCIA_ESCAPE)
	return camino


func _direccion_de_escape() -> Vector2:
	var amenaza: Node2D = _amenaza_mas_cercana()
	if amenaza == null:
		return Vector2.RIGHT if zona.get_center().x >= position.x else Vector2.LEFT
	return (global_position - amenaza.global_position).normalized()


func _desaparecer() -> void:
	desaparecido.emit(self)
	queue_free()


func _al_entrar_un_cuerpo(_cuerpo: Node2D) -> void:
	atrapar()


func _animar_paso(delta: float) -> void:
	if _estado == Estado.ESPERANDO:
		return
	_reloj_paso += delta
	var paso: int = int(_reloj_paso / SEGUNDOS_POR_CUADRO) % CUADROS_DE_PASO
	_sprite.frame = variante * CUADROS_DE_PASO + paso


func _poner_variante(valor: int) -> void:
	variante = clampi(valor, 0, 3)
	if is_node_ready():
		_sprite.frame = variante * CUADROS_DE_PASO
