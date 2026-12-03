extends Node
## Punto único de audio. Cualquier escena pide sonidos por nombre del catálogo:
## `Sonido.efecto(&"estallido")`, `Sonido.musica(&"villancico")`, `Sonido.detener_musica()`.
## Los efectos usan un grupo limitado de voces con el tono variado; la música es una sola pista.

const MAX_VOCES: int = 8
const VARIACION_TONO: float = 0.08
const BUS_EFECTOS: StringName = &"Efectos"
const BUS_MUSICA: StringName = &"Musica"
const CATALOGO: CatalogoSonidos = preload("res://datos/audio/catalogo_sonidos.tres")

var ultimo_efecto: StringName = &""
var arranques_de_musica: int = 0

var _voces: Array[AudioStreamPlayer] = []
var _pista: AudioStreamPlayer
var _musica_actual: StringName = &""
var _azar := RandomNumberGenerator.new()


func _ready() -> void:
	_azar.randomize()
	for i in MAX_VOCES:
		_voces.append(_crear_reproductor(BUS_EFECTOS))
	_pista = _crear_reproductor(BUS_MUSICA)


## Reproduce un efecto con el tono algo distinto cada vez. Devuelve false si no existe o si
## todas las voces están ocupadas (el sonido se descarta en vez de amontonarse).
func efecto(nombre: StringName) -> bool:
	var flujo: AudioStream = CATALOGO.efecto(nombre)
	var voz: AudioStreamPlayer = _voz_libre()
	if flujo == null or voz == null:
		return false
	voz.stream = flujo
	voz.pitch_scale = 1.0 + _azar.randf_range(-VARIACION_TONO, VARIACION_TONO)
	voz.play()
	ultimo_efecto = nombre
	return true


## Pone una música en bucle; si ya suena esa misma, no la reinicia.
func musica(nombre: StringName) -> bool:
	var flujo: AudioStream = CATALOGO.musica(nombre)
	if flujo == null:
		return false
	if nombre == _musica_actual and _pista.playing:
		return true
	_pista.stream = flujo
	_pista.play()
	_musica_actual = nombre
	arranques_de_musica += 1
	return true


func detener_musica() -> void:
	_pista.stop()
	_musica_actual = &""


func detener_todo() -> void:
	detener_musica()
	for voz in _voces:
		voz.stop()
	ultimo_efecto = &""


func musica_actual() -> StringName:
	return _musica_actual


func sonando_musica() -> bool:
	return _pista.playing


func voces_activas() -> int:
	return _voces.filter(func(voz: AudioStreamPlayer) -> bool: return voz.playing).size()


func tonos_de_las_voces() -> Array[float]:
	var tonos: Array[float] = []
	for voz in _voces:
		if voz.playing:
			tonos.append(voz.pitch_scale)
	return tonos


func bus_de_la_musica() -> StringName:
	return _pista.bus


func bus_de_los_efectos() -> StringName:
	return _voces[0].bus


func _voz_libre() -> AudioStreamPlayer:
	for voz in _voces:
		if not voz.playing:
			return voz
	return null


func _crear_reproductor(bus: StringName) -> AudioStreamPlayer:
	var reproductor := AudioStreamPlayer.new()
	reproductor.bus = bus
	add_child(reproductor)
	return reproductor
