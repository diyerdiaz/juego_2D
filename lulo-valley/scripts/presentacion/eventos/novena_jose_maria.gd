class_name NovenaJoseMaria
extends EventoFestivo
## Primera noche de la novena (16 de diciembre): José y María caminan solos hacia la novena y
## Los Gruñones se les acercan. El jugador los protege: atrapa a cada Gruñón (contacto o E). No hay
## derrota ni límite de tiempo: si un Gruñón los alcanza se detienen asustados hasta que lo
## atrapen y luego siguen. Al llegar, José, María y los elfos de la novena (el `anfitrion`, que
## se calla mientras tanto) cantan un verso a la vez y el evento termina. Siempre habla UN solo
## personaje: varios globos juntos se tapan y no se leen.

signal grunon_alcanzo_a_los_peregrinos
signal grunon_atrapado
signal peregrinos_llegaron
signal canto_terminado

const FORMATO_CONTADOR: String = "Gruñones atrapados: %d / %d"
const FORMATO_AHUYENTADOS: String = ", ahuyentados %d"
const DURACION_LLEGADA: float = 0.8
const DURACION_AVISO: float = 6.0
const MAXIMO_VARIANTES_GRUNON: int = 4

@export var escena_peregrino: PackedScene
@export var escena_grunon: PackedScene
@export var datos: DatosNovenaJoseMaria
## Recorrido de José (relativo al evento, que se coloca en la novena).
@export var ruta: PackedVector2Array = PackedVector2Array()
@export var velocidad_caminata: float = 48.0
## Cuánto va María detrás de José (px de ruta).
@export var rezago: float = 26.0
## Fracciones (0..1) del recorrido en que sale un Gruñón.
@export var hitos_acecho: PackedFloat32Array = PackedFloat32Array()
## A qué distancia, sobre la ruta, aparece cada Gruñón respecto a José.
@export var separacion_acecho: float = 100.0
@export var velocidad_grunones: float = 70.0
## Segundos que un Gruñón puede amenazar sin que lo atrapen: luego se rinde y huye.
@export var tiempo_maximo_amenaza: float = 25.0
@export var llegada_jose: Vector2 = Vector2(-14, 12)
@export var llegada_maria: Vector2 = Vector2(14, 12)
## Segundos que se quedan quietos tras el último verso antes de cerrar el evento.
@export var pausa_final: float = 4.0
@export
var mensaje_espera: String = "José y María te esperan al otro lado de la granja. ¡Ve a buscarlos!"
@export
var mensaje_inicio: String = "¡Protege a José y a María! Atrapa a Los Gruñones que se acerquen."
@export var mensaje_alcanzados: String = "¡Un Gruñón los alcanzó! ¡Atrápalo para que sigan!"
@export var mensaje_alivio: String = "¡Bien! Siguen su camino hacia la novena."
@export var mensaje_llegada: String = "¡Llegaron a la novena! Escucha el canto."

var escolta: EscoltaNovena
var ruta_caminata: RutaCaminata
var jose: Elfo
var maria: Elfo
var grunones: Array[Grunon] = []

var _coro: CoroNovena
var _cantantes: Array[Elfo] = []
var _victimas: Dictionary = {}
var _alcanzados: Dictionary = {}
var _hablante: Elfo = null
var _accion: StringName = &""
var _enviados: int = 0
var _sustos: int = 0
var _atrapados: int = 0
var _ahuyentados: int = 0
var _en_marcha: bool = false
var _completado: bool = false
var _tween_mensaje: Tween = null

@onready var _temporizador_canto: Timer = $TemporizadorCanto
@onready var _zona_llamado: Area2D = $ZonaLlamado
@onready var _marcador: CanvasLayer = $Marcador
@onready var _contador: Label = %Contador
@onready var _mensaje: Label = %Mensaje


func _physics_process(delta: float) -> void:
	avanzar(delta)


func _exit_tree() -> void:
	_reanudar_novena()


func iniciar() -> void:
	ruta_caminata = RutaCaminata.new(ruta)
	escolta = EscoltaNovena.new(ruta_caminata.longitud(), velocidad_caminata, rezago, hitos_acecho)
	assert(configuracion_valida(), "Novena de José y María sin ruta, velocidad o textos válidos")
	jose = _crear_peregrino(0)
	maria = _crear_peregrino(1)
	_colocar()
	_animar(&"quieto")
	_zona_llamado.position = ruta[0]
	_zona_llamado.body_entered.connect(_al_llegar_el_jugador.unbind(1))
	var novena := anfitrion as Novena
	if novena != null:
		novena.pausar_guion()
	_temporizador_canto.timeout.connect(_cantar_siguiente)
	_marcador.visible = true
	_actualizar_contador()
	_mostrar_mensaje(mensaje_espera, true)


func finalizar() -> void:
	_temporizador_canto.stop()
	_marcador.visible = false
	for grunon: Grunon in grunones:
		grunon.escapar_con_el_regalo()
	_reanudar_novena()
	super.finalizar()


func configuracion_valida() -> bool:
	return (
		escolta.es_valida()
		and ruta_caminata.es_valida()
		and datos != null
		and datos.es_valido()
		and escena_peregrino != null
		and escena_grunon != null
	)


func en_marcha() -> bool:
	return _en_marcha


func ahuyentados() -> int:
	return _ahuyentados


## El jugador llegó: piden protección (un solo globo) y echan a andar. Solo se hace una vez.
func empezar_marcha() -> void:
	if _en_marcha or esta_terminando():
		return
	_en_marcha = true
	_zona_llamado.set_deferred("monitoring", false)
	_animar(&"caminar")
	_mostrar_mensaje(mensaje_inicio)
	_decir(jose, datos.mensaje_inicio)


func esta_completado() -> bool:
	return _completado


func marcador_visible() -> bool:
	return _marcador.visible


func texto_contador() -> String:
	return _contador.text


func texto_mensaje() -> String:
	return _mensaje.text if _mensaje.visible else ""


func atrapados() -> int:
	return _atrapados


## José, María y, si hay anfitrión, los elfos de la novena: quienes cantan al llegar.
func cantantes() -> Array[Elfo]:
	var voces: Array[Elfo] = [jose, maria]
	var novena := anfitrion as Novena
	if novena != null:
		voces.append_array(novena.elfos)
	return voces


## Camina `segundos` (si nada los amenaza), saca los Gruñones que toquen y detecta la llegada.
func avanzar(segundos: float) -> void:
	if escolta == null or not _en_marcha or _completado or esta_terminando():
		return
	if escolta.llegaron():
		return
	_vigilar_amenazas(segundos)
	escolta.avanzar(segundos)
	_colocar()
	_animar_segun_fase()
	for _hito in escolta.tomar_hitos():
		_enviar_grunon()
	if escolta.llegaron():
		_al_llegar()


func _al_llegar_el_jugador() -> void:
	empezar_marcha()


## Red de seguridad: un Gruñón que amenaza demasiado tiempo se rinde y huye; la marcha sigue.
func _vigilar_amenazas(segundos: float) -> void:
	for grunon: Grunon in _alcanzados.keys():
		_alcanzados[grunon] = (_alcanzados[grunon] as float) + segundos
		if (_alcanzados[grunon] as float) >= tiempo_maximo_amenaza:
			_alcanzados.erase(grunon)
			escolta.amenaza_terminada()
			_ahuyentar(grunon)


func _ahuyentar(grunon: Grunon) -> void:
	if grunon.estado() == Grunon.Estado.ESCAPANDO:
		return
	grunon.escapar_con_el_regalo()
	_ahuyentados += 1
	_actualizar_contador()


func _crear_peregrino(indice: int) -> Elfo:
	var peregrino := escena_peregrino.instantiate() as Elfo
	peregrino.variante = indice
	add_child(peregrino)
	return peregrino


func _colocar() -> void:
	var distancia: float = escolta.distancia_de_jose()
	jose.position = ruta_caminata.posicion_en(distancia)
	maria.position = ruta_caminata.posicion_en(escolta.distancia_de_maria())
	var mirada: float = ruta_caminata.direccion_en(distancia).x
	if absf(mirada) > 0.1:
		jose.voltear(mirada < 0.0)
		maria.voltear(mirada < 0.0)


func _animar_segun_fase() -> void:
	match escolta.fase():
		EscoltaNovena.Fase.CAMINANDO:
			_animar(&"caminar")
		EscoltaNovena.Fase.ASUSTADOS:
			_animar(&"asustado")
		_:
			_animar(&"quieto")


func _animar(accion: StringName) -> void:
	if accion == _accion:
		return
	_accion = accion
	jose.actuar(accion)
	maria.actuar(accion)


## Punto (relativo al evento) donde sale un Gruñón: sobre la propia ruta, `separacion_acecho` px
## por delante o por detrás de José, así siempre es un sitio por donde el jugador puede pisar.
func punto_de_aparicion(distancia_de_jose: float, adelante: bool) -> Vector2:
	var signo: float = 1.0 if adelante else -1.0
	return ruta_caminata.posicion_en(distancia_de_jose + signo * separacion_acecho)


## Un Gruñón sale al encuentro de José o de María, por turnos, alternando delante y detrás.
func _enviar_grunon() -> void:
	var victima: Elfo = jose if _enviados % 2 == 0 else maria
	var adelante: bool = floori(_enviados / 2.0) % 2 == 0
	var grunon := escena_grunon.instantiate() as Grunon
	grunon.variante = _enviados % MAXIMO_VARIANTES_GRUNON
	grunon.velocidad_ir = velocidad_grunones
	grunon.position = punto_de_aparicion(escolta.distancia_de_jose(), adelante)
	add_child(grunon)
	grunon.objetivo_alcanzado.connect(_al_alcanzar)
	grunon.atrapado.connect(_al_atrapar)
	grunon.desaparecido.connect(_al_desaparecer)
	grunones.append(grunon)
	_victimas[grunon] = victima
	grunon.acechar(victima)
	_enviados += 1


func _al_alcanzar(grunon: Grunon, victima: Node2D) -> void:
	if escolta.llegaron() or esta_terminando():
		return
	_alcanzados[grunon] = 0.0
	escolta.amenazar()
	_animar_segun_fase()
	_decir(victima as Elfo, datos.frase_de_susto(_sustos))
	_sustos += 1
	_mostrar_mensaje(mensaje_alcanzados)
	grunon_alcanzo_a_los_peregrinos.emit()


func _al_atrapar(grunon: Grunon, _botin: Node2D) -> void:
	if _alcanzados.erase(grunon):
		escolta.amenaza_terminada()
	_atrapados += 1
	_actualizar_contador()
	_animar_segun_fase()
	var victima := _victimas.get(grunon) as Elfo
	if victima != null and not escolta.llegaron():
		_decir(victima, datos.frase_de_alivio(_atrapados - 1))
		_mostrar_mensaje(mensaje_alivio)
	grunon_atrapado.emit()


func _al_desaparecer(grunon: Grunon) -> void:
	grunones.erase(grunon)
	_victimas.erase(grunon)
	_alcanzados.erase(grunon)


func _al_llegar() -> void:
	for grunon: Grunon in grunones.duplicate():
		_ahuyentar(grunon)
	_animar(&"quieto")
	_acomodar_en_la_novena()
	_cantantes = cantantes()
	_coro = CoroNovena.new(_cantantes.size(), datos.versos)
	_decir(jose, datos.mensaje_llegada)
	_mostrar_mensaje(mensaje_llegada)
	_temporizador_canto.start(_intervalo_de_canto())
	peregrinos_llegaron.emit()


func _acomodar_en_la_novena() -> void:
	var movimiento: Tween = create_tween().set_parallel()
	movimiento.tween_property(jose, "position", llegada_jose, DURACION_LLEGADA)
	movimiento.tween_property(maria, "position", llegada_maria, DURACION_LLEGADA)


func _cantar_siguiente() -> void:
	if _coro.terminado():
		_terminar_canto()
		return
	if _coro.indice() == 0:
		for cantante: Elfo in _cantantes:
			cantante.actuar(&"cantar")
	_decir(_cantantes[_coro.cantante_actual()], _coro.verso_actual())
	_coro.avanzar()
	_temporizador_canto.start(_intervalo_de_canto())


func _intervalo_de_canto() -> float:
	return datos.duracion_globo + datos.pausa_entre_versos


func _terminar_canto() -> void:
	_completado = true
	canto_terminado.emit()
	var cierre: Tween = create_tween()
	cierre.tween_interval(pausa_final)
	cierre.tween_callback(finalizar)


## Un solo hablante a la vez: antes de hablar uno nuevo se cierra el globo del anterior.
func _decir(hablante: Elfo, frase: String) -> void:
	if _hablante != null and is_instance_valid(_hablante) and _hablante != hablante:
		_hablante.cerrar_globo()
	_hablante = hablante
	hablante.decir(frase, datos.duracion_globo)


func _reanudar_novena() -> void:
	if not is_instance_valid(anfitrion) or not anfitrion is Novena:
		return
	var novena := anfitrion as Novena
	if novena.en_espera():
		for elfo: Elfo in novena.elfos:
			elfo.cerrar_globo()
	novena.reanudar_guion()


func _actualizar_contador() -> void:
	_contador.text = FORMATO_CONTADOR % [_atrapados, hitos_acecho.size()]
	if _ahuyentados > 0:
		_contador.text += FORMATO_AHUYENTADOS % _ahuyentados


func _mostrar_mensaje(texto: String, fijo: bool = false) -> void:
	_mensaje.text = texto
	_mensaje.visible = true
	if _tween_mensaje != null:
		_tween_mensaje.kill()
	if fijo:
		return
	_tween_mensaje = create_tween()
	_tween_mensaje.tween_interval(DURACION_AVISO)
	_tween_mensaje.tween_callback(_mensaje.hide)
