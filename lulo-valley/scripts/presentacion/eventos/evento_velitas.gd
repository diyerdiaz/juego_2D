class_name EventoVelitas
extends EventoConElfos
## Día de las velitas (7 de diciembre): al anochecer los elfos van colocando velitas a lo largo
## del camino navideño y caminan hasta cada una para encenderla. El jugador puede adelantarse
## y encenderlas con E. Con todas encendidas aparece un mensaje festivo y los elfos celebran.

signal velita_colocada(velita: Velita)
signal velitas_completadas

@export var escena_velita: PackedScene
## Dónde se coloca cada velita, relativo al evento (de la primera a la última).
@export var puntos_velitas: PackedVector2Array = PackedVector2Array()
@export var intervalo_colocacion: float = 2.4
@export var velocidad_elfos: float = 48.0
@export var pausa_antes_de_encender: float = 1.2
## Dónde se queda el elfo respecto de la velita que va a encender.
@export var junto_a_la_velita: Vector2 = Vector2(-14, 4)
@export var mensaje_final: String = "¡Feliz día de las velitas!"
@export var duracion_mensaje: float = 6.0
@export var accion_celebracion: StringName = &"aplaudir"

var velitas: Array[Velita] = []

var _completado: bool = false

@onready var _reloj_velitas: Timer = $TemporizadorVelitas


func iniciar() -> void:
	super.iniciar()
	_reloj_velitas.wait_time = intervalo_colocacion
	_reloj_velitas.timeout.connect(colocar_siguiente)
	_reloj_velitas.start()


func finalizar() -> void:
	_reloj_velitas.stop()
	super.finalizar()


## Hace que todo ocurra `factor` veces más rápido (las demostraciones lo usan para ir al grano).
func acelerar(factor: float) -> void:
	intervalo_colocacion /= factor
	velocidad_elfos *= factor
	pausa_antes_de_encender /= factor
	_reloj_velitas.wait_time = intervalo_colocacion


func esta_completado() -> bool:
	return _completado


## Coloca la siguiente velita (apagada) y manda a un elfo a encenderla. Null si ya están todas.
func colocar_siguiente() -> Velita:
	if _completado or velitas.size() >= puntos_velitas.size():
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
	if velitas.size() == puntos_velitas.size():
		_reloj_velitas.stop()
	_revisar_final()
	return velita


func _enviar_elfo(elfo: Elfo, velita: Velita) -> void:
	var destino: Vector2 = velita.position + junto_a_la_velita
	var tween: Tween = elfo.create_tween()
	tween.tween_property(
		elfo, "position", destino, elfo.position.distance_to(destino) / velocidad_elfos
	)
	tween.tween_interval(pausa_antes_de_encender)
	tween.tween_callback(_encender_si_sigue_apagada.bind(velita))


func _encender_si_sigue_apagada(velita: Velita) -> void:
	if is_instance_valid(velita):
		velita.encender()


func _al_encenderse(_velita: Velita) -> void:
	_revisar_final()


func _revisar_final() -> void:
	if _completado or velitas.size() < puntos_velitas.size():
		return
	if velitas.all(func(velita: Velita) -> bool: return velita.esta_encendida()):
		_celebrar()


func _celebrar() -> void:
	_completado = true
	_reloj_velitas.stop()
	_temporizador.stop()
	for elfo: Elfo in elfos:
		elfo.actuar(accion_celebracion)
	elfos[0].decir(mensaje_final, duracion_mensaje)
	velitas_completadas.emit()
