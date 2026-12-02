class_name RopaEstacional
extends Node
## Cambia la ropa según la temporada navideña (jugador a pie y jinete del caballo): alterna los
## `SpriteFrames` del sprite entre la ropa normal y la navideña (mismas animaciones y cuadros).
## Al cambiar conserva la animación en curso, el cuadro, su progreso y si estaba reproduciéndose.
## Se une al grupo
## `estacionales` (vista previa F9) y reevalúa la fecha cada `intervalo_reevaluacion` segundos.

const INTERVALO_REEVALUACION_POR_DEFECTO: float = 60.0
const GRUPO: StringName = &"estacionales"

@export var sprite: AnimatedSprite2D
@export var frames_normal: SpriteFrames
@export var frames_navidad: SpriteFrames
@export var intervalo_reevaluacion: float = INTERVALO_REEVALUACION_POR_DEFECTO


func _ready() -> void:
	add_to_group(GRUPO)
	aplicar()
	var temporizador := Timer.new()
	temporizador.wait_time = intervalo_reevaluacion
	temporizador.autostart = true
	temporizador.process_mode = Node.PROCESS_MODE_ALWAYS
	temporizador.timeout.connect(aplicar)
	add_child(temporizador)


func aplicar() -> void:
	var deseada: SpriteFrames = frames_navidad if TemporadaNavidad.esta_activa() else frames_normal
	if sprite.sprite_frames != deseada:
		_cambiar_frames(deseada)


func _cambiar_frames(frames: SpriteFrames) -> void:
	var animacion: StringName = sprite.animation
	var cuadro: int = sprite.frame
	var progreso: float = sprite.frame_progress
	var reproduciendo: bool = sprite.is_playing()
	sprite.sprite_frames = frames
	if not frames.has_animation(animacion):
		return
	sprite.animation = animacion
	if reproduciendo:
		sprite.play(animacion)
	sprite.set_frame_and_progress(cuadro, progreso)
	if not reproduciendo:
		sprite.pause()
