class_name ClimaNavidad
extends Node2D
## Bolas de Navidad que caen, ráfagas de viento que las desvían e hilos de viento visibles.
## Cubre un área centrada en su origen: se coloca como hijo de la cámara para seguirla.

signal viento_cambiado(fuerza: Vector2)
signal rafaga_iniciada(fuerza: Vector2)

const GRUPO_VIENTO: StringName = &"fuentes_viento"
const PROBABILIDAD_RAFAGA_DERECHA: float = 0.5

@export var datos: DatosClimaNavidad = DatosClimaNavidad.new()

var velocidad_viento: Vector2 = Vector2.ZERO:
	set(valor):
		if valor == velocidad_viento:
			return
		velocidad_viento = valor
		_aplicar_viento()
		viento_cambiado.emit(valor)

var _tween: Tween
var _azar := RandomNumberGenerator.new()

@onready var _bolas: CPUParticles2D = $Bolas
@onready var _hilos: CPUParticles2D = $Hilos
@onready var _temporizador: Timer = $TemporizadorRafaga


func _ready() -> void:
	add_to_group(GRUPO_VIENTO)
	_azar.randomize()
	_configurar_bolas()
	_configurar_hilos()
	velocidad_viento = datos.viento_base
	_aplicar_viento()
	_temporizador.timeout.connect(_al_vencer_temporizador)
	_reiniciar_temporizador()


## Cambia los datos del clima en marcha (p. ej. para cubrir una vista más amplia).
func aplicar_datos(nuevos: DatosClimaNavidad) -> void:
	datos = nuevos
	_configurar_bolas()
	_configurar_hilos()
	_aplicar_viento()
	_bolas.restart()


## Muestra u oculta las bolas y los hilos sin detener la simulación (al volver no hay "vacío").
func mostrar_precipitacion(visible_ahora: bool) -> void:
	_bolas.visible = visible_ahora
	_hilos.visible = visible_ahora


func lanzar_rafaga(fuerza: Vector2) -> Tween:
	if _tween != null:
		_tween.kill()
	var pico: Vector2 = datos.viento_base + fuerza
	_tween = create_tween().set_trans(Tween.TRANS_SINE)
	_tween.tween_method(_fijar_viento, velocidad_viento, pico, datos.duracion_subida)
	_tween.tween_interval(datos.duracion_sostenida)
	_tween.tween_method(_fijar_viento, pico, datos.viento_base, datos.duracion_bajada)
	_tween.finished.connect(_reiniciar_temporizador)
	rafaga_iniciada.emit(fuerza)
	return _tween


func _fijar_viento(valor: Vector2) -> void:
	velocidad_viento = valor


func _al_vencer_temporizador() -> void:
	lanzar_rafaga(_rafaga_aleatoria())


func _rafaga_aleatoria() -> Vector2:
	var fuerza: float = _azar.randf_range(datos.fuerza_rafaga_min, datos.fuerza_rafaga_max)
	var lado: float = 1.0 if _azar.randf() < PROBABILIDAD_RAFAGA_DERECHA else -1.0
	var desvio: float = _azar.randf_range(
		-datos.desvio_vertical_rafaga, datos.desvio_vertical_rafaga
	)
	return Vector2(lado, desvio) * fuerza


func _reiniciar_temporizador() -> void:
	_temporizador.start(_azar.randf_range(datos.intervalo_rafaga_min, datos.intervalo_rafaga_max))


func _amortiguacion_media() -> float:
	return (datos.amortiguacion_min + datos.amortiguacion_max) * 0.5


func _configurar_bolas() -> void:
	_bolas.amount = datos.cantidad_bolas
	_bolas.lifetime = datos.vida_bolas
	_bolas.preprocess = datos.vida_bolas
	_bolas.position = Vector2(0.0, -(datos.alto_area * 0.5 + datos.margen_superior))
	_bolas.emission_rect_extents = Vector2(datos.ancho_area * 0.5, 1.0)
	_bolas.initial_velocity_min = datos.velocidad_caida * datos.proporcion_velocidad_caida_min
	_bolas.initial_velocity_max = datos.velocidad_caida
	_bolas.damping_min = datos.amortiguacion_min
	_bolas.damping_max = datos.amortiguacion_max
	_bolas.angular_velocity_min = -datos.giro_max_grados
	_bolas.angular_velocity_max = datos.giro_max_grados
	_bolas.scale_amount_min = datos.escala_min
	_bolas.scale_amount_max = datos.escala_max


func _configurar_hilos() -> void:
	_hilos.amount = datos.cantidad_hilos
	_hilos.lifetime = datos.vida_hilos
	_hilos.emission_rect_extents = Vector2(datos.ancho_area * 0.5, datos.alto_area * 0.5)
	_hilos.color = Color(1, 1, 1, datos.opacidad_hilos)


func _aplicar_viento() -> void:
	if not is_node_ready():
		return
	var media: float = _amortiguacion_media()
	_bolas.gravity = (velocidad_viento + Vector2(0.0, datos.velocidad_caida)) * media
	var rapidez: float = velocidad_viento.length() * datos.factor_velocidad_hilos
	_hilos.emitting = velocidad_viento.length() > datos.umbral_hilos
	_hilos.initial_velocity_min = rapidez * datos.proporcion_rapidez_hilos_min
	_hilos.initial_velocity_max = rapidez
	if velocidad_viento != Vector2.ZERO:
		_hilos.direction = velocidad_viento.normalized()
