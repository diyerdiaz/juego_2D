class_name FuegosArtificiales
extends Node2D
## Pólvora reutilizable: cohetes con estela que explotan en chispas de colores, destello en
## pantalla, volcanes en el suelo y texto en el cielo. Las chispas van en una capa que sigue al
## mundo pero no se tiñe de noche; el destello y el texto van en una capa de pantalla.

signal cohete_lanzado
signal cohete_lanzado_por(lanzador: Node2D)
signal explosion_ocurrida(posicion: Vector2)
signal texto_terminado

const GRUPO_EXPLOSIONES: StringName = &"chispas_explosion"
const GRUPO_VOLCANES: StringName = &"chispas_volcan"
const MARGEN_LATERAL: float = 0.1
const DISPERSION_HORIZONTAL: float = 24.0
const CABEZA_COHETE: Vector2 = Vector2(2, 4)
const ESTELA_CANTIDAD: int = 16
const ESTELA_VIDA: float = 0.45
const ESTELA_ESCALA: float = 3.0
const ESTELA_ABERTURA: float = 12.0
const ESTELA_VELOCIDAD_MIN: float = 8.0
const ESTELA_VELOCIDAD_MAX: float = 22.0
const ABERTURA_EXPLOSION: float = 180.0
const CABEZA_COLOR: Color = Color.WHITE
const COLOR_VOLCAN: Color = Color(1.0, 0.85, 0.5, 1.0)
const COLOR_CHISPAS_TEXTO: Color = Color("ffe08a")
const GRAVEDAD_CHISPAS_TEXTO: Vector2 = Vector2(0, 14)
const VELOCIDAD_TEXTO_MIN: float = 4.0
const VELOCIDAD_TEXTO_MAX: float = 20.0
const ESCALA_TEXTO_MIN: float = 2.0
const ESCALA_TEXTO_MAX: float = 4.0
const COLOR_ESTELA: Color = Color(1.0, 0.8, 0.45, 1.0)
const AMORTIGUACION_MIN: float = 25.0
const AMORTIGUACION_MAX: float = 55.0
const VELOCIDAD_VOLCAN_MIN: float = 70.0
const VELOCIDAD_VOLCAN_MAX: float = 130.0
const GRAVEDAD_VOLCAN: float = 190.0
const ABERTURA_VOLCAN: float = 22.0
const VIDA_VOLCAN: float = 0.9
const DURACION_VOLCAN: float = 4.0
const PROPORCION_SUBIDA_DESTELLO: float = 0.15
const TEXTO_ALTURA: float = 0.14
const CHISPAS_TEXTO: int = 70
const VIDA_CHISPAS_TEXTO: float = 0.9

@export var datos: DatosFuegos
## Quienes tiran los cohetes (p. ej. los elfos): salen de su posición, por turnos. Sin lanzadores,
## salen desde el suelo del cielo.
var lanzadores: Array[Node2D] = []

var activo: bool = false
var cohetes_lanzados: int = 0
var explosiones: int = 0
var volcanes_encendidos: int = 0

var _pendiente: float = 0.0
var _turno_lanzador: int = 0
var _azar := RandomNumberGenerator.new()
var _rampa: Gradient = null
var _tween_destello: Tween = null
var _tween_texto: Tween = null

@onready var _capa_mundo: CanvasLayer = $CapaMundo
@onready var _destello: ColorRect = $CapaPantalla/Destello
@onready var _cielo: Control = $CapaPantalla/Cielo
@onready var _texto: Label = $CapaPantalla/Cielo/TextoCielo
@onready var _chispas_texto: CPUParticles2D = $CapaPantalla/Cielo/ChispasTexto


func _ready() -> void:
	_azar.randomize()
	_rampa = _crear_rampa()
	_cielo.modulate.a = 0.0
	_destello.color.a = 0.0
	_configurar_chispas_del_texto()
	cohete_lanzado.connect(Sonido.efecto.bind(&"silbido_cohete"))
	explosion_ocurrida.connect(_sonar_estallido)


func _process(delta: float) -> void:
	avanzar(delta)


func iniciar_espectaculo() -> void:
	activo = true
	_pendiente = 0.0
	for indice in datos.volcanes:
		lanzar_volcan(_punto_de_suelo(indice))


func detener() -> void:
	activo = false


func avanzar(delta: float) -> void:
	if not activo:
		return
	_pendiente += delta * datos.cohetes_por_segundo
	while _pendiente >= 1.0:
		_pendiente -= 1.0
		lanzar_cohete()


func _sonar_estallido(_posicion: Vector2) -> void:
	Sonido.efecto(&"estallido")


func lanzar_cohete() -> Node2D:
	var trayecto: Array[Vector2] = _trayecto_al_azar()
	var lanzador: Node2D = _siguiente_lanzador()
	var salida: Vector2 = trayecto[0] if lanzador == null else lanzador.global_position
	var cohete: Node2D = _crear_cohete(salida)
	_capa_mundo.add_child(cohete)
	_elevar(cohete, trayecto[1], _color_al_azar())
	cohetes_lanzados += 1
	cohete_lanzado.emit()
	if lanzador != null:
		cohete_lanzado_por.emit(lanzador)
	return cohete


func _siguiente_lanzador() -> Node2D:
	var vivos: Array[Node2D] = lanzadores.filter(is_instance_valid)
	if vivos.is_empty():
		return null
	_turno_lanzador += 1
	return vivos[(_turno_lanzador - 1) % vivos.size()]


func explotar_en(posicion: Vector2, color: Color) -> CPUParticles2D:
	var chispas: CPUParticles2D = _crear_chispas(color)
	chispas.position = posicion
	_capa_mundo.add_child(chispas)
	chispas.emitting = true
	chispas.finished.connect(chispas.queue_free)
	explosiones += 1
	_dar_destello(color)
	explosion_ocurrida.emit(posicion)
	return chispas


func lanzar_volcan(posicion: Vector2) -> CPUParticles2D:
	var volcan := CPUParticles2D.new()
	volcan.add_to_group(GRUPO_VOLCANES)
	volcan.position = posicion
	volcan.amount = datos.chispas_por_volcan
	volcan.lifetime = VIDA_VOLCAN
	volcan.direction = Vector2.UP
	volcan.spread = ABERTURA_VOLCAN
	volcan.initial_velocity_min = VELOCIDAD_VOLCAN_MIN
	volcan.initial_velocity_max = VELOCIDAD_VOLCAN_MAX
	volcan.gravity = Vector2(0, GRAVEDAD_VOLCAN)
	_estilizar(volcan, COLOR_VOLCAN)
	_capa_mundo.add_child(volcan)
	volcan.emitting = true
	volcanes_encendidos += 1
	get_tree().create_timer(DURACION_VOLCAN).timeout.connect(_apagar.bind(volcan))
	return volcan


## Forma `texto` grande en el cielo: aparece letra a letra con brillo y chispas, y se desvanece.
func lanzar_texto_en_el_cielo(texto: String) -> void:
	if _tween_texto != null:
		_tween_texto.kill()
	_texto.text = texto
	_texto.visible_ratio = 0.0
	_ajustar_texto()
	_cielo.modulate.a = 1.0
	_chispas_texto.emitting = true
	_tween_texto = create_tween()
	_tween_texto.tween_property(_texto, "visible_ratio", 1.0, datos.duracion_formacion_texto)
	_tween_texto.tween_interval(datos.duracion_texto)
	_tween_texto.tween_property(_cielo, "modulate:a", 0.0, datos.duracion_desvanecido_texto)
	_tween_texto.tween_callback(_terminar_texto)


func texto_en_el_cielo() -> String:
	return _texto.text


func alfa_texto() -> float:
	return _cielo.modulate.a


func chispas_del_texto_emitiendo() -> bool:
	return _chispas_texto.emitting


func alfa_destello() -> float:
	return _destello.color.a


func _terminar_texto() -> void:
	_chispas_texto.emitting = false
	texto_terminado.emit()


func _configurar_chispas_del_texto() -> void:
	_chispas_texto.emitting = false
	_chispas_texto.amount = CHISPAS_TEXTO
	_chispas_texto.lifetime = VIDA_CHISPAS_TEXTO
	_chispas_texto.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_chispas_texto.direction = Vector2.UP
	_chispas_texto.spread = ABERTURA_EXPLOSION
	_chispas_texto.initial_velocity_min = VELOCIDAD_TEXTO_MIN
	_chispas_texto.initial_velocity_max = VELOCIDAD_TEXTO_MAX
	_chispas_texto.gravity = GRAVEDAD_CHISPAS_TEXTO
	_chispas_texto.color = COLOR_CHISPAS_TEXTO
	_chispas_texto.color_ramp = _rampa
	_chispas_texto.scale_amount_min = ESCALA_TEXTO_MIN
	_chispas_texto.scale_amount_max = ESCALA_TEXTO_MAX


## Coloca el texto centrado en el tercio alto de la pantalla y ajusta sus chispas a su tamaño.
func _ajustar_texto() -> void:
	var pantalla: Vector2 = get_viewport().get_visible_rect().size
	var fuente: Font = _texto.get_theme_default_font()
	var medida: Vector2 = fuente.get_string_size(
		_texto.text, HORIZONTAL_ALIGNMENT_LEFT, -1, datos.tamano_texto
	)
	_texto.add_theme_font_size_override(&"font_size", datos.tamano_texto)
	_texto.add_theme_color_override(&"font_color", datos.color_texto)
	_texto.add_theme_color_override(&"font_outline_color", datos.color_brillo_texto)
	_texto.size = Vector2(pantalla.x, medida.y)
	_texto.position = Vector2(0.0, pantalla.y * TEXTO_ALTURA)
	_chispas_texto.position = _texto.position + _texto.size / 2.0
	_chispas_texto.emission_rect_extents = medida / 2.0
	_chispas_texto.color = datos.color_texto


## Salida (abajo) y destino (en el cielo) de un cohete: [salida, destino].
func _trayecto_al_azar() -> Array[Vector2]:
	var area: Rect2 = _area_de_cielo()
	var x_inicial: float = _azar.randf_range(area.position.x, area.end.x)
	var techo: float = area.position.y + area.size.y * datos.fraccion_cielo
	var desvio: float = _azar.randf_range(-DISPERSION_HORIZONTAL, DISPERSION_HORIZONTAL)
	var altura: float = _azar.randf_range(area.position.y, techo)
	return [Vector2(x_inicial, area.end.y), Vector2(x_inicial + desvio, altura)]


func _elevar(cohete: Node2D, destino: Vector2, color: Color) -> void:
	var tween: Tween = cohete.create_tween()
	(
		tween
		. tween_property(cohete, "position", destino, datos.duracion_vuelo)
		. set_ease(Tween.EASE_OUT)
		. set_trans(Tween.TRANS_QUAD)
	)
	tween.tween_callback(_detonar.bind(cohete, color))
	tween.tween_interval(datos.velocidad_estela)
	tween.tween_callback(cohete.queue_free)


func _detonar(cohete: Node2D, color: Color) -> void:
	(cohete.get_node("Estela") as CPUParticles2D).emitting = false
	(cohete.get_node("Cabeza") as ColorRect).visible = false
	explotar_en(cohete.position, color)


func _crear_cohete(salida: Vector2) -> Node2D:
	var cohete := Node2D.new()
	cohete.position = salida
	var estela := CPUParticles2D.new()
	estela.name = "Estela"
	estela.amount = ESTELA_CANTIDAD
	estela.lifetime = ESTELA_VIDA
	estela.local_coords = false
	estela.direction = Vector2.DOWN
	estela.spread = ESTELA_ABERTURA
	estela.initial_velocity_min = ESTELA_VELOCIDAD_MIN
	estela.initial_velocity_max = ESTELA_VELOCIDAD_MAX
	estela.gravity = Vector2.ZERO
	_estilizar(estela, COLOR_ESTELA)
	estela.scale_amount_min = ESTELA_ESCALA * 0.6
	estela.scale_amount_max = ESTELA_ESCALA
	estela.emitting = true
	cohete.add_child(estela)
	var cabeza := ColorRect.new()
	cabeza.name = "Cabeza"
	cabeza.size = CABEZA_COHETE
	cabeza.position = -CABEZA_COHETE / 2.0
	cabeza.color = CABEZA_COLOR
	cohete.add_child(cabeza)
	return cohete


func _crear_chispas(color: Color) -> CPUParticles2D:
	var chispas := CPUParticles2D.new()
	chispas.add_to_group(GRUPO_EXPLOSIONES)
	chispas.one_shot = true
	chispas.explosiveness = 1.0
	chispas.amount = datos.chispas_por_explosion
	chispas.lifetime = datos.vida_chispas
	chispas.spread = ABERTURA_EXPLOSION
	chispas.initial_velocity_min = datos.velocidad_chispas_min
	chispas.initial_velocity_max = datos.velocidad_chispas_max
	chispas.gravity = Vector2(0, datos.gravedad)
	chispas.damping_min = AMORTIGUACION_MIN
	chispas.damping_max = AMORTIGUACION_MAX
	_estilizar(chispas, color)
	return chispas


## Chispa luminosa: color base que se apaga con el tiempo.
func _estilizar(particulas: CPUParticles2D, color: Color) -> void:
	particulas.color = color
	particulas.color_ramp = _rampa
	particulas.scale_amount_min = datos.escala_chispas * 0.6
	particulas.scale_amount_max = datos.escala_chispas


func _crear_rampa() -> Gradient:
	var rampa := Gradient.new()
	rampa.offsets = PackedFloat32Array([0.0, 0.65, 1.0])
	rampa.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	return rampa


func _dar_destello(color: Color) -> void:
	if _tween_destello != null:
		_tween_destello.kill()
	_destello.color = Color(color.r, color.g, color.b, 0.0)
	var alfa_maximo: float = datos.intensidad_destello
	_tween_destello = create_tween()
	_tween_destello.tween_property(
		_destello, "color:a", alfa_maximo, datos.duracion_destello * PROPORCION_SUBIDA_DESTELLO
	)
	_tween_destello.tween_property(
		_destello, "color:a", 0.0, datos.duracion_destello * (1.0 - PROPORCION_SUBIDA_DESTELLO)
	)


func _apagar(volcan: CPUParticles2D) -> void:
	if is_instance_valid(volcan):
		volcan.emitting = false
		volcan.get_tree().create_timer(VIDA_VOLCAN).timeout.connect(volcan.queue_free)


func _color_al_azar() -> Color:
	return datos.colores[_azar.randi() % datos.colores.size()]


func _punto_de_suelo(indice: int) -> Vector2:
	var area: Rect2 = _area_de_cielo()
	var fraccion: float = (indice + 1.0) / (datos.volcanes + 1.0)
	return Vector2(area.position.x + area.size.x * fraccion, area.end.y)


## Cielo en coordenadas del mundo: lo que se ve en pantalla o, si no, un área fija en el nodo.
func _area_de_cielo() -> Rect2:
	if not datos.usar_vista:
		var tamano := Vector2(datos.ancho_area, datos.alto_area)
		return Rect2(global_position - tamano / 2.0, tamano)
	var vista: Rect2 = get_viewport().get_visible_rect()
	var transformacion: Transform2D = get_viewport().get_canvas_transform().affine_inverse()
	var visible_en_mundo: Rect2 = transformacion * vista
	return visible_en_mundo.grow_individual(
		-visible_en_mundo.size.x * MARGEN_LATERAL,
		0.0,
		-visible_en_mundo.size.x * MARGEN_LATERAL,
		0.0
	)
