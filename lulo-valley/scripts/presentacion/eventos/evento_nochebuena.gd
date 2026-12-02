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
## Un elfo acaba de decir su frase (en su turno).
signal elfo_hablo(frase: String)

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
@export var aterrizaje_trineo: Vector2 = Vector2(150, 100)
@export var salida_trineo: Vector2 = Vector2(420, -300)
@export var duracion_vuelo: float = 3.5
@export var intervalo_regalos: float = 0.7
@export var pausa_antes_de_saludar: float = 0.8
@export var duracion_saludo: float = 2.6
@export var puntos_entrada_grunones: PackedVector2Array = PackedVector2Array()
@export var intervalo_entrada_grunones: float = 1.4
## Rectángulo por el que huyen los Gruñones (dentro de la cerca de la granja).
@export var zona_grunones: Rect2 = Rect2()
## Camino de los Gruñones al escapar: primero el portón, por dentro, y luego fuera de la cerca.
@export var ruta_escape_grunones: PackedVector2Array = PackedVector2Array()
## Camino de los elfos: de fuera de la cerca (lado derecho) al portón; al irse lo recorren al revés.
@export var ruta_elfos: PackedVector2Array = PackedVector2Array()
@export var velocidad_elfos: float = 42.0
@export var pausa_antes_de_elfos: float = 5.0
## Si se recuperaron los 4 regalos, el reloj corre hasta el amanecer en estos segundos reales...
@export var duracion_amanecer_rapido: float = 2.5
## ...y los elfos llegan tras esta pausa (en lugar de la de arriba).
@export var pausa_elfos_tras_victoria: float = 1.0
@export var pausa_tras_entregar: float = 1.5
## Cada elfo habla en su turno: su globo dura al menos esto (segundos reales) para poder leerlo.
@export var duracion_minima_globo: float = 2.5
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
	_esperar_al_cartel_y_llamar_a_papa_noel()


func _process(_delta: float) -> void:
	if _amanecio or persecucion == null:
		return
	if PersecucionRegalos.es_amanecer(EstadoJuego.calendario.minutos_del_dia):
		amanecer()


func finalizar() -> void:
	_cortar_secuencias()
	_marcador.visible = false
	super.finalizar()


## Segundos que dura la ceremonia de los elfos a ritmo normal: espera, llegada, un turno de
## lectura por elfo, la pausa final y la salida.
func duracion_nominal_ceremonia() -> float:
	var turnos: float = (
		datos.cantidad_regalos * maxf(celebracion.duracion_globo, duracion_minima_globo)
	)
	var llegada: float = 0.0
	var salida: float = 0.0
	for destino: Vector2 in celebracion.posiciones:
		llegada = maxf(llegada, _duracion_del_camino(ruta_elfos[0], _ruta_de_entrada(destino)))
		salida = maxf(salida, _duracion_del_camino(destino, _ruta_de_salida()))
	return pausa_antes_de_elfos + llegada + turnos + pausa_tras_entregar + salida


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
	secuencia.tween_interval(_pausa_de_los_elfos())
	secuencia.tween_callback(_llegan_los_elfos)


## El cartel de la fecha va primero: Papá Noel llega cuando el cartel ya se quitó del todo.
## Sin cartel (pruebas aisladas) llega enseguida.
func _esperar_al_cartel_y_llamar_a_papa_noel() -> void:
	if cartel == null or not cartel.esta_visible():
		_llamar_a_papa_noel()
	else:
		cartel.ocultado.connect(_llamar_a_papa_noel, CONNECT_ONE_SHOT)


func _llamar_a_papa_noel() -> void:
	if esta_terminando() or papa_noel != null:
		return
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
	if papa_noel == null:
		return
	papa_noel.queue_free()
	papa_noel = null
	soltar_grunones()


func _crear_grunon(indice: int) -> void:
	var grunon := escena_grunon.instantiate() as Grunon
	grunon.variante = indice
	grunon.zona = zona_grunones
	grunon.ruta_de_escape = ruta_escape_grunones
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
		_acelerar_hasta_el_amanecer()


## Con los 4 regalos de vuelta no hay nada que esperar: el reloj corre hasta el amanecer.
func _acelerar_hasta_el_amanecer() -> void:
	var desde: int = EstadoJuego.calendario.minutos_del_dia
	if _amanecio or PersecucionRegalos.es_amanecer(desde):
		return
	var secuencia: Tween = _nueva_secuencia()
	secuencia.tween_method(
		_poner_la_hora,
		float(desde),
		float(PersecucionRegalos.MINUTO_AMANECER),
		duracion_amanecer_rapido
	)


func _poner_la_hora(minutos: float) -> void:
	EstadoJuego.calendario.adelantar_a(roundi(minutos))


func _pausa_de_los_elfos() -> float:
	var victoria: bool = persecucion.resultado() == PersecucionRegalos.Resultado.VICTORIA
	return pausa_elfos_tras_victoria if victoria else pausa_antes_de_elfos


func _al_desaparecer(grunon: Grunon) -> void:
	grunones.erase(grunon)


func _llegan_los_elfos() -> void:
	_crear_elfos()
	var llegada: float = 0.0
	for indice in elfos.size():
		elfos[indice].position = ruta_elfos[0]
		var camino: Array[Vector2] = _ruta_de_entrada(celebracion.posiciones[indice])
		llegada = maxf(llegada, _caminar(elfos[indice], camino))
	var secuencia: Tween = _nueva_secuencia()
	secuencia.tween_interval(llegada)
	secuencia.tween_callback(_entregar_regalos)


func _entregar_regalos() -> void:
	for indice in elfos.size():
		var regalo: int = persecucion.regalo_para_elfo(indice)
		if regalo != PersecucionRegalos.SIN_REGALO:
			_dar_regalo_al_elfo(regalos[regalo], elfos[indice])
	elfos_entregaron.emit()
	_hablar_el_turno(0)


## Los elfos hablan uno por uno: el siguiente empieza cuando se cierra el globo del anterior.
func _hablar_el_turno(indice: int) -> void:
	if indice >= elfos.size():
		var secuencia: Tween = _nueva_secuencia()
		secuencia.tween_interval(pausa_tras_entregar)
		secuencia.tween_callback(_despedir_elfos)
		return
	var regalo: int = persecucion.regalo_para_elfo(indice)
	var duracion: float = maxf(celebracion.duracion_globo / _ritmo, duracion_minima_globo)
	var frase: String = datos.frase_del_elfo(indice, regalo)
	var globo: GloboDialogo = elfos[indice].decir(frase, duracion)
	elfo_hablo.emit(frase)
	globo.desaparecido.connect(_hablar_el_turno.bind(indice + 1), CONNECT_ONE_SHOT)


func _dar_regalo_al_elfo(regalo: Regalo, elfo: Elfo) -> void:
	elfo.actuar(&"aplaudir")
	var tween: Tween = regalo.create_tween().set_parallel()
	tween.tween_property(regalo, "position", elfo.position + ALTURA_DE_LA_MANO, DURACION_ENTREGA)
	tween.chain().tween_callback(regalo.queue_free)


func _despedir_elfos() -> void:
	var salida: float = 0.0
	for elfo: Elfo in elfos:
		elfo.actuar(accion_despedida)
		salida = maxf(salida, _caminar(elfo, _ruta_de_salida()))
	var secuencia: Tween = _nueva_secuencia()
	secuencia.tween_interval(salida)
	secuencia.tween_callback(finalizar)


func _ruta_de_entrada(destino: Vector2) -> Array[Vector2]:
	var camino: Array[Vector2] = []
	for indice in range(1, ruta_elfos.size()):
		camino.append(ruta_elfos[indice])
	camino.append(destino)
	return camino


func _ruta_de_salida() -> Array[Vector2]:
	var camino: Array[Vector2] = []
	for indice in range(ruta_elfos.size() - 1, -1, -1):
		camino.append(ruta_elfos[indice])
	return camino


## Hace caminar a un elfo por los puntos del camino; devuelve cuánto tarda (segundos de juego).
func _caminar(elfo: Elfo, camino: Array[Vector2]) -> float:
	var tween: Tween = elfo.create_tween()
	tween.set_speed_scale(_ritmo)
	_secuencias.append(tween)
	var desde: Vector2 = elfo.position
	for punto in camino:
		tween.tween_property(elfo, "position", punto, desde.distance_to(punto) / velocidad_elfos)
		desde = punto
	return _duracion_del_camino(elfo.position, camino)


func _duracion_del_camino(desde: Vector2, camino: Array[Vector2]) -> float:
	var total: float = 0.0
	var actual: Vector2 = desde
	for punto in camino:
		total += actual.distance_to(punto) / velocidad_elfos
		actual = punto
	return total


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
