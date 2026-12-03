extends SceneTree
## Sintetiza el audio retro (chiptune) del juego, sin archivos con derechos:
## silbido y estallido de la pólvora (WAV) y el villancico "Noche de paz" (OGG, vía ffmpeg).
## Uso: godot --headless --path lulo-valley -s ../scripts_dev/generar_audio.gd
## Luego: godot --headless --path lulo-valley --import  (crea los .import)
## Además deja una muestra con todo en ../demos/sonidos_muestra.wav (no se versiona).

const TASA: int = 22050
const CARPETA_EFECTOS: String = "res://assets/audio/efectos/"
const CARPETA_MUSICA: String = "res://assets/audio/musica/"
const MUESTRA: String = "res://../demos/sonidos_muestra.wav"
const OCTAVAS: Dictionary = {
	"G2": 98.0,
	"C3": 130.81,
	"F3": 174.61,
	"G3": 196.0,
	"C4": 261.63,
	"D4": 293.66,
	"E4": 329.63,
	"F4": 349.23,
	"G4": 392.0,
	"A4": 440.0,
	"B4": 493.88,
	"C5": 523.25,
	"D5": 587.33,
	"E5": 659.25,
	"F5": 698.46,
}
const OCHAVO: float = 0.26
const COMPAS: int = 6
## Melodía de "Noche de paz" (Franz Gruber, 1818, dominio público): [nota, ochavos] por compás.
const MELODIA: Array = [
	[["G4", 3], ["A4", 1], ["G4", 2]],
	[["E4", 6]],
	[["G4", 3], ["A4", 1], ["G4", 2]],
	[["E4", 6]],
	[["D5", 3], ["D5", 1], ["B4", 2]],
	[["B4", 6]],
	[["C5", 3], ["C5", 1], ["G4", 2]],
	[["G4", 6]],
	[["A4", 3], ["A4", 1], ["C5", 2]],
	[["B4", 3], ["A4", 1], ["G4", 2]],
	[["A4", 3], ["G4", 1], ["E4", 2]],
	[["E4", 6]],
	[["A4", 3], ["A4", 1], ["C5", 2]],
	[["B4", 3], ["A4", 1], ["G4", 2]],
	[["A4", 3], ["G4", 1], ["E4", 2]],
	[["E4", 6]],
	[["D5", 3], ["D5", 1], ["F5", 2]],
	[["D5", 3], ["B4", 1], ["C5", 2]],
	[["E5", 6]],
	[["C5", 3], ["G4", 1], ["E4", 2]],
	[["G4", 3], ["F4", 1], ["D4", 2]],
	[["C4", 6]],
]
const BAJOS: Array[String] = [
	"C3", "C3", "C3", "C3", "G2", "G2", "C3", "C3", "F3", "C3", "F3",
	"C3", "F3", "C3", "F3", "C3", "G2", "G2", "C3", "C3", "G2", "C3",
]

var _azar := RandomNumberGenerator.new()


func _init() -> void:
	_azar.seed = 20261224
	var silbido: PackedFloat32Array = _silbido()
	var estallido: PackedFloat32Array = _estallido()
	var villancico: PackedFloat32Array = _villancico()
	_guardar_wav(CARPETA_EFECTOS + "silbido_cohete.wav", silbido)
	_guardar_wav(CARPETA_EFECTOS + "estallido.wav", estallido)
	_guardar_ogg(CARPETA_MUSICA + "villancico", villancico)
	var muestra := PackedFloat32Array()
	muestra.append_array(silbido)
	muestra.append_array(estallido)
	muestra.append_array(_pausa(0.4))
	muestra.append_array(villancico.slice(0, int(TASA * 12.0)))
	_guardar_wav(MUESTRA, muestra)
	print("Audio generado.")
	quit()


func _pausa(segundos: float) -> PackedFloat32Array:
	var vacio := PackedFloat32Array()
	vacio.resize(int(TASA * segundos))
	return vacio


## Tono que sube con un temblor leve y se apaga; arranca con sonido desde la primera muestra.
func _silbido() -> PackedFloat32Array:
	var duracion: float = 0.7
	var muestras := PackedFloat32Array()
	var fase: float = 0.0
	for i in int(TASA * duracion):
		var t: float = float(i) / TASA
		var avance: float = t / duracion
		var frecuencia: float = 700.0 + 1900.0 * pow(avance, 1.4) + 25.0 * sin(t * 70.0)
		fase += TAU * frecuencia / TASA
		var onda: float = sin(fase) * 0.7 + _azar.randf_range(-1.0, 1.0) * 0.12
		muestras.append(onda * pow(1.0 - avance, 1.3) * 0.42)
	return muestras


## Estruendo grave (ruido que se oscurece, cuantizado a 5 bits) más crepitar de chispas.
func _estallido() -> PackedFloat32Array:
	var duracion: float = 1.0
	var muestras := PackedFloat32Array()
	var filtro: float = 0.0
	var fase: float = 0.0
	for i in int(TASA * duracion):
		var t: float = float(i) / TASA
		var suavizado: float = lerpf(0.6, 0.04, minf(t / 0.5, 1.0))
		filtro += (_azar.randf_range(-1.0, 1.0) - filtro) * suavizado
		fase += TAU * lerpf(110.0, 40.0, minf(t / 0.3, 1.0)) / TASA
		var chisporroteo: float = 0.0
		if t > 0.25 and _azar.randf() < 0.012 * (1.0 - t):
			chisporroteo = _azar.randf_range(-0.5, 0.5)
		var onda: float = filtro * 1.6 * exp(-t * 4.5) + sin(fase) * 0.6 * exp(-t * 9.0)
		onda = roundf((onda + chisporroteo) * 16.0) / 16.0
		muestras.append(clampf(onda, -1.0, 1.0) * 0.6)
	return muestras


func _villancico() -> PackedFloat32Array:
	var muestras := PackedFloat32Array()
	for compas in MELODIA.size():
		var voz := PackedFloat32Array()
		var notas: Array = MELODIA[compas]
		for nota: Array in notas:
			var frecuencia: float = OCTAVAS[nota[0] as String] as float
			voz.append_array(_pulso(frecuencia, (nota[1] as int) * OCHAVO))
		var bajo := PackedFloat32Array()
		var raiz: float = OCTAVAS[BAJOS[compas]] as float
		for _mitad in 2:
			bajo.append_array(_triangulo(raiz, COMPAS / 2.0 * OCHAVO))
		for i in voz.size():
			muestras.append(clampf(voz[i] + bajo[mini(i, bajo.size() - 1)], -1.0, 1.0))
	return muestras


func _pulso(frecuencia: float, duracion: float) -> PackedFloat32Array:
	var muestras := PackedFloat32Array()
	var total: int = int(TASA * duracion)
	for i in total:
		var t: float = float(i) / TASA
		var ciclo: float = fmod(t * frecuencia, 1.0)
		var onda: float = 1.0 if ciclo < 0.25 else -1.0
		var envolvente: float = minf(t / 0.01, 1.0) * lerpf(1.0, 0.45, float(i) / total)
		envolvente *= minf((duracion - t) / 0.03, 1.0)
		muestras.append(onda * envolvente * 0.22)
	return muestras


func _triangulo(frecuencia: float, duracion: float) -> PackedFloat32Array:
	var muestras := PackedFloat32Array()
	var total: int = int(TASA * duracion)
	for i in total:
		var t: float = float(i) / TASA
		var ciclo: float = fmod(t * frecuencia, 1.0)
		var onda: float = 4.0 * absf(ciclo - 0.5) - 1.0
		var envolvente: float = minf(t / 0.01, 1.0) * minf((duracion - t) / 0.05, 1.0)
		muestras.append(onda * envolvente * 0.26)
	return muestras


func _a_wav(muestras: PackedFloat32Array) -> AudioStreamWAV:
	var datos := PackedByteArray()
	datos.resize(muestras.size() * 2)
	for i in muestras.size():
		datos.encode_s16(i * 2, int(clampf(muestras[i], -1.0, 1.0) * 32767.0))
	var onda := AudioStreamWAV.new()
	onda.format = AudioStreamWAV.FORMAT_16_BITS
	onda.mix_rate = TASA
	onda.stereo = false
	onda.data = datos
	return onda


func _guardar_wav(ruta: String, muestras: PackedFloat32Array) -> void:
	var destino: String = ProjectSettings.globalize_path(ruta)
	DirAccess.make_dir_recursive_absolute(destino.get_base_dir())
	_a_wav(muestras).save_to_wav(destino)


## Guarda un WAV temporal y lo convierte a OGG con ffmpeg; si no hay ffmpeg deja el WAV.
func _guardar_ogg(ruta_sin_extension: String, muestras: PackedFloat32Array) -> void:
	var wav: String = ProjectSettings.globalize_path(ruta_sin_extension + ".wav")
	_guardar_wav(ruta_sin_extension + ".wav", muestras)
	var ogg: String = wav.get_basename() + ".ogg"
	var argumentos: PackedStringArray = ["-y", "-loglevel", "error", "-i", wav, "-q:a", "4", ogg]
	if OS.execute("ffmpeg", argumentos) == 0:
		DirAccess.remove_absolute(wav)
	else:
		push_warning("ffmpeg no disponible: la música queda en WAV")
