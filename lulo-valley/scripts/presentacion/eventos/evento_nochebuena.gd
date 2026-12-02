class_name EventoNochebuena
extends EventoConElfos
## Nochebuena (24 de diciembre): a medianoche llega Papá Noel en su trineo, deja cuatro regalos
## junto a la casa y se va. Entonces "Los Gruñones" los roban y huyen por la granja; el jugador
## los persigue y los recupera antes del amanecer. Al amanecer llegan los elfos y cada uno recibe
## uno de los regalos recuperados (o dice algo amable si ya no queda ninguno).

signal regalos_dejados
signal regalo_robado(indice: int)
signal regalo_recuperado(indice: int)
signal amanecio
signal elfos_entregaron

const FORMATO_CONTADOR: String = "Regalos recuperados: %s"
const ALTURA_DE_LA_MANO: Vector2 = Vector2(0, -8)
const DURACION_ENTREGA: float = 0.7

@export var datos: DatosNochebuena
@export var escena_papa_noel: PackedScene
@export var escena_regalo: PackedScene
@export var escena_grunon: PackedScene
## Sitio de cada regalo junto a la casa, relativo al evento.
@export var puntos_regalos: PackedVector2Array = PackedVector2Array()
@export var origen_trineo: Vector2 = Vector2(-420, -260)
@export var aterrizaje_trineo: Vector2 = Vector2(-118, 70)
@export var salida_trineo: Vector2 = Vector2(420, -300)
@export var duracion_vuelo: float = 3.5
@export var intervalo_regalos: float = 0.7
@export var pausa_antes_de_saludar: float = 0.8
@export var duracion_saludo: float = 2.6
@export var puntos_entrada_grunones: PackedVector2Array = PackedVector2Array()
@export var intervalo_entrada_grunones: float = 1.4
## Rectángulo por el que huyen los Gruñones (dentro de la cerca de la granja).
@export var zona_grunones: Rect2 = Rect2()
@export var entrada_elfos: Vector2 = Vector2(-300, 90)
@export var velocidad_elfos: float = 42.0
@export var pausa_antes_de_elfos: float = 5.0
@export var pausa_tras_entregar: float = 1.5
@export var duracion_mensaje: float = 7.0
@export var accion_despedida: StringName = &"cantar"

var persecucion: PersecucionRegalos
var papa_noel: TrineoPapaNoel = null
var regalos: Array[Regalo] = []
var grunones: Array[Grunon] = []

var _ritmo: float = 1.0
var _amanecio: bool = false
var _secuencias: Array[Tween] = []
var _tween_mensaje: Tween = null

@onready var _marcador: CanvasLayer = $Marcador
@onready var _contador: Label = %Contador
@onready var _mensaje: Label = %Mensaje


func iniciar() -> void:
	persecucion = PersecucionRegalos.new(datos.cantidad_regalos)
	_marcador.visible = false
	_actualizar_contador()
	_llamar_a_papa_noel()


func _process(_delta: float) -> void:
	if _amanecio or persecucion == null:
		return
	if PersecucionRegalos.es_amanecer(EstadoJuego.calendario.minutos_del_dia):
		amanecer()


func finalizar() -> void:
	_cortar_secuencias()
	_marcador.visible = false
	super.finalizar()


func ritmo() -> float:
	return _ritmo


## Hace que todo ocurra `factor` veces más rápido (las demostraciones lo usan para ir al grano).
func acelerar(factor: float) -> void:
	_ritmo *= factor
	if papa_noel != null:
		papa_noel.acelerar(factor)
	for grunon: Grunon in grunones:
		grunon.acelerar(factor)
	for secuencia: Tween in _secuencias:
		if secuencia.is_valid():
			secuencia.set_speed_scale(_ritmo)


func esta_amanecido() -> bool:
	return _amanecio


func marcador_visible() -> bool:
	return _marcador.visible


func texto_contador() -> String:
	return _contador.text


func texto_mensaje() -> String:
	return _mensaje.text if _mensaje.visible else ""


## Papá Noel ya aterrizó: deja los regalos uno a uno y se despide.
func dejar_regalos() -> void:
	var secuencia: Tween = _nueva_secuencia()
	for indice in datos.cantidad_regalos:
		secuencia.tween_interval(intervalo_regalos)
		secuencia.tween_callback(_poner_regalo.bind(indice))
	secuencia.tween_interval(pausa_antes_de_saludar)
	secuencia.tween_callback(_saludar_y_despegar)


## Los Gruñones entran por la cerca, uno tras otro, cada uno por su regalo.
func soltar_grunones() -> void:
	var secuencia: Tween = _nueva_secuencia()
	for indice in datos.cantidad_regalos:
		secuencia.tween_callback(_crear_grunon.bind(indice))
		secuencia.tween_interval(intervalo_entrada_grunones)


## Llega el día: los Gruñones escapan con lo que lleven y, poco después, llegan los elfos.
func amanecer() -> void:
	if _amanecio:
		return
	_amanecio = true
	_cortar_secuencias()
	persecucion.amanecer()
	if papa_noel != null:
		papa_noel.queue_free()
		papa_noel = null
	for grunon: Grunon in grunones.duplicate():
		grunon.escapar_con_el_regalo()
	if persecucion.resultado() == PersecucionRegalos.Resultado.DERROTA:
		_mostrar_mensaje(datos.mensaje_derrota)
	amanecio.emit()
	var secuencia: Tween = _nueva_secuencia()
	secuencia.tween_interval(pausa_antes_de_elfos)
	secuencia.tween_callback(_llegan_los_elfos)


func _llamar_a_papa_noel() -> void:
	papa_noel = escena_papa_noel.instantiate() as TrineoPapaNoel
	papa_noel.position = origen_trineo
	add_child(papa_noel)
	papa_noel.acelerar(_ritmo)
	papa_noel.aterrizado.connect(dejar_regalos)
	papa_noel.se_fue.connect(_al_irse_papa_noel)
	papa_noel.aterrizar(aterrizaje_trineo, duracion_vuelo)


func _poner_regalo(indice: int) -> void:
	var regalo := escena_regalo.instantiate() as Regalo
	regalo.indice = indice
	regalo.posicion_casa = puntos_regalos[indice]
	add_child(regalo)
	regalo.aparecer()
	regalos.append(regalo)
	persecucion.dejar_regalo(indice)
	if regalos.size() == datos.cantidad_regalos:
		regalos_dejados.emit()


func _saludar_y_despegar() -> void:
	if papa_noel == null:
		return
	papa_noel.decir(datos.saludo_papa_noel, duracion_saludo / _ritmo)
	var secuencia: Tween = _nueva_secuencia()
	secuencia.tween_interval(duracion_saludo)
	secuencia.tween_callback(papa_noel.despegar.bind(salida_trineo, duracion_vuelo))


func _al_irse_papa_noel() -> void:
	papa_noel.queue_free()
	papa_noel = null
	soltar_grunones()


func _crear_grunon(indice: int) -> void:
	var grunon := escena_grunon.instantiate() as Grunon
	grunon.variante = indice
	grunon.zona = zona_grunones
	grunon.position = puntos_entrada_grunones[indice % puntos_entrada_grunones.size()]
	add_child(grunon)
	grunon.acelerar(_ritmo)
	grunon.regalo_robado.connect(_al_robar)
	grunon.atrapado.connect(_al_atrapar)
	grunon.desaparecido.connect(_al_desaparecer)
	grunones.append(grunon)
	grunon.ir_por(regalos[indice])


func _al_robar(grunon: Grunon) -> void:
	var indice: int = grunon.regalo_llevado().indice
	persecucion.robar(indice)
	if not _marcador.visible:
		_marcador.visible = true
		_mostrar_mensaje(datos.mensaje_mision)
	_actualizar_contador()
	regalo_robado.emit(indice)


func _al_atrapar(_grunon: Grunon, regalo: Regalo) -> void:
	if not persecucion.recuperar(regalo.indice):
		return
	regalo.volver_a_la_casa()
	_actualizar_contador()
	regalo_recuperado.emit(regalo.indice)
	if persecucion.resultado() == PersecucionRegalos.Resultado.VICTORIA:
		_mostrar_mensaje(datos.mensaje_victoria)


func _al_desaparecer(grunon: Grunon) -> void:
	grunones.erase(grunon)


func _llegan_los_elfos() -> void:
	_crear_elfos()
	var llegada: float = 0.0
	for indice in elfos.size():
		elfos[indice].position = entrada_elfos
		llegada = maxf(llegada, _caminar(elfos[indice], celebracion.posiciones[indice]))
	var secuencia: Tween = _nueva_secuencia()
	secuencia.tween_interval(llegada)
	secuencia.tween_callback(_entregar_regalos)
	secuencia.tween_interval(celebracion.duracion_globo + pausa_tras_entregar)
	secuencia.tween_callback(_despedir_elfos)


func _entregar_regalos() -> void:
	for indice in elfos.size():
		var regalo: int = persecucion.regalo_para_elfo(indice)
		elfos[indice].decir(
			datos.frase_del_elfo(indice, regalo), celebracion.duracion_globo / _ritmo
		)
		if regalo != PersecucionRegalos.SIN_REGALO:
			_dar_regalo_al_elfo(regalos[regalo], elfos[indice])
	elfos_entregaron.emit()


func _dar_regalo_al_elfo(regalo: Regalo, elfo: Elfo) -> void:
	elfo.actuar(&"aplaudir")
	var tween: Tween = regalo.create_tween().set_parallel()
	tween.tween_property(regalo, "position", elfo.position + ALTURA_DE_LA_MANO, DURACION_ENTREGA)
	tween.chain().tween_callback(regalo.queue_free)


func _despedir_elfos() -> void:
	var salida: float = 0.0
	for elfo: Elfo in elfos:
		elfo.actuar(accion_despedida)
		salida = maxf(salida, _caminar(elfo, entrada_elfos))
	var secuencia: Tween = _nueva_secuencia()
	secuencia.tween_interval(salida)
	secuencia.tween_callback(finalizar)


## Hace caminar a un elfo hasta `destino`; devuelve cuánto tarda (en segundos de juego).
func _caminar(elfo: Elfo, destino: Vector2) -> float:
	var duracion: float = elfo.position.distance_to(destino) / velocidad_elfos
	var tween: Tween = elfo.create_tween()
	tween.set_speed_scale(_ritmo)
	_secuencias.append(tween)
	tween.tween_property(elfo, "position", destino, duracion)
	return duracion


func _actualizar_contador() -> void:
	_contador.text = FORMATO_CONTADOR % persecucion.texto_contador()


func _mostrar_mensaje(texto: String) -> void:
	_mensaje.text = texto
	_mensaje.visible = true
	if _tween_mensaje != null:
		_tween_mensaje.kill()
	_tween_mensaje = create_tween()
	_tween_mensaje.tween_interval(duracion_mensaje)
	_tween_mensaje.tween_callback(_mensaje.hide)


func _nueva_secuencia() -> Tween:
	var secuencia: Tween = create_tween()
	secuencia.set_speed_scale(_ritmo)
	_secuencias.append(secuencia)
	return secuencia


func _cortar_secuencias() -> void:
	for secuencia: Tween in _secuencias:
		secuencia.kill()
	_secuencias.clear()
