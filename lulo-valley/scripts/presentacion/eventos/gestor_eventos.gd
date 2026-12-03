class_name GestorEventos
extends Node
## Lanza los eventos festivos: si hoy (fecha del sistema) es el día de un evento y el reloj del
## juego llega a su hora, instancia su escena en su posición. Un evento ocurre una vez por día
## de juego y su escena se libera al terminar. La vista previa (menú F9) los lanza a demanda.

signal evento_iniciado(datos: DatosEventoFestivo)
signal evento_finalizado(datos: DatosEventoFestivo)

const GRUPO_ESTACIONALES: StringName = &"estacionales"

## Eventos a gestionar; si queda vacío se cargan los del índice de `datos/eventos/`.
@export var eventos: Array[DatosEventoFestivo] = []
## Dónde se instancian las escenas (por defecto, el padre del gestor).
@export var contenedor: Node2D
@export var menu: MenuEventos
## Cartel que anuncia cada evento al empezar (por su fecha real o por vista previa).
@export var cartel: CartelEvento

var _dia_de_ultimo_lanzamiento: Dictionary = {}
var _activos: Dictionary = {}
var _minuto_de_inicio: Dictionary = {}
var _dia_de_inicio: Dictionary = {}
## Vistas previas con escena en marcha (id -> true) y de eventos residentes (id -> ficha).
var _previas: Dictionary = {}
var _residentes_en_previa: Dictionary = {}
## Evento que mantiene aplazada la hora límite (la noche larga), o vacío.
var _extiende_noche: StringName = &""
var _musica := MusicaDeEventos.new()


func _ready() -> void:
	if eventos.is_empty():
		eventos = RegistroEventos.cargar_todos()
	if contenedor == null:
		contenedor = get_parent() as Node2D
	conectar_menu()
	conectar_cartel()
	evento_iniciado.connect(_musica.al_iniciar)
	evento_finalizado.connect(_musica.al_terminar)


func _exit_tree() -> void:
	_musica.detener()
	_soltar_noche(_extiende_noche)
	if _vistas_previas_activas() > 0:
		TemporadaNavidad.fecha_forzada = {}
	_previas.clear()
	_residentes_en_previa.clear()


func _process(_delta: float) -> void:
	evaluar()


func conectar_menu() -> void:
	if menu == null:
		return
	menu.configurar(eventos)
	if not menu.evento_elegido.is_connected(lanzar_vista_previa):
		menu.evento_elegido.connect(lanzar_vista_previa)


func conectar_cartel() -> void:
	if cartel != null and not evento_iniciado.is_connected(cartel.mostrar):
		evento_iniciado.connect(cartel.mostrar)


func esta_activo(id: StringName) -> bool:
	return _activos.has(id)


func evaluar() -> void:
	var calendario: Calendario = EstadoJuego.calendario
	_cerrar_previas_residentes_vencidas(calendario)
	var hay_previa: bool = _vistas_previas_activas() > 0
	for datos: DatosEventoFestivo in eventos:
		if _activos.has(datos.id):
			_cerrar_si_cumplio(datos, calendario)
		elif hay_previa:
			continue
		elif datos.es_residente():
			_anunciar_residente(datos, calendario)
		elif _toca_lanzar(datos, calendario):
			_lanzar(datos, TemporadaNavidad.fecha_o_sistema(), false)


## Lanza el evento ya y solo él: retira los demás, adelanta el reloj a su hora y fuerza la
## fecha de su próxima ocurrencia (los residentes de otra fecha se apagan al reevaluarse).
func lanzar_vista_previa(datos: DatosEventoFestivo) -> void:
	_retirar_todos()
	TemporadaNavidad.fecha_forzada = datos.proxima_fecha(Time.get_date_dict_from_system())
	EstadoJuego.calendario.adelantar_a(datos.hora_inicio_juego)
	_reevaluar_residentes()
	if datos.es_residente():
		_iniciar_previa_residente(datos)
	else:
		_lanzar(datos, TemporadaNavidad.fecha_forzada, true)


func _retirar_todos() -> void:
	for id: StringName in _activos.keys():
		_retirar(id)
	for id: StringName in _residentes_en_previa.keys():
		_musica.soltar(id)
	_residentes_en_previa.clear()


func _toca_lanzar(datos: DatosEventoFestivo, calendario: Calendario) -> bool:
	if datos.es_residente() or not datos.ocurre_en(TemporadaNavidad.fecha_o_sistema()):
		return false
	if _dia_de_ultimo_lanzamiento.get(datos.id, -1) == calendario.dia:
		return false
	return _en_ventana(datos, calendario.minutos_del_dia)


## Un residente ya vive en la granja: en su fecha y hora solo se anuncia (una vez por día de juego).
func _anunciar_residente(datos: DatosEventoFestivo, calendario: Calendario) -> void:
	var ya_anunciado: bool = _dia_de_ultimo_lanzamiento.get(datos.id, -1) == calendario.dia
	if ya_anunciado or not datos.ocurre_en(TemporadaNavidad.fecha_o_sistema()):
		return
	if calendario.minutos_del_dia < datos.hora_inicio_juego:
		return
	_dia_de_ultimo_lanzamiento[datos.id] = calendario.dia
	evento_iniciado.emit(datos)


func _en_ventana(datos: DatosEventoFestivo, minutos: int) -> bool:
	if minutos < datos.hora_inicio_juego:
		return false
	return datos.duracion_minutos == 0 or minutos < datos.hora_inicio_juego + datos.duracion_minutos


func _cerrar_si_cumplio(datos: DatosEventoFestivo, calendario: Calendario) -> void:
	if _vencio(datos, calendario):
		(_activos[datos.id] as EventoFestivo).finalizar()


func _vencio(datos: DatosEventoFestivo, calendario: Calendario) -> bool:
	var cambio_el_dia: bool = calendario.dia != _dia_de_inicio[datos.id]
	var cumplio_duracion: bool = (
		datos.duracion_minutos > 0
		and calendario.minutos_del_dia >= _minuto_de_inicio[datos.id] + datos.duracion_minutos
	)
	return cambio_el_dia or cumplio_duracion


func _lanzar(datos: DatosEventoFestivo, fecha: Dictionary, es_previa: bool) -> void:
	var evento := datos.escena.instantiate() as EventoFestivo
	evento.fecha = fecha
	evento.position = datos.posicion
	evento.cartel = cartel
	if datos.tiene_anfitrion():
		evento.anfitrion = contenedor.get_node_or_null(NodePath(datos.nodo_anfitrion))
	evento.evento_terminado.connect(_al_terminar.bind(datos, evento))
	contenedor.add_child(evento)
	_registrar(datos, evento)
	_extender_noche(datos)
	if es_previa:
		_previas[datos.id] = true
	evento_iniciado.emit(datos)
	evento.iniciar()


func _registrar(datos: DatosEventoFestivo, evento: EventoFestivo) -> void:
	_activos[datos.id] = evento
	_dia_de_ultimo_lanzamiento[datos.id] = EstadoJuego.calendario.dia
	_anotar_inicio(datos.id)


func _anotar_inicio(id: StringName) -> void:
	_minuto_de_inicio[id] = EstadoJuego.calendario.minutos_del_dia
	_dia_de_inicio[id] = EstadoJuego.calendario.dia


func _extender_noche(datos: DatosEventoFestivo) -> void:
	if not datos.extiende_la_noche():
		return
	_extiende_noche = datos.id
	EstadoJuego.calendario.postergar_hora_limite(datos.extiende_noche_hasta)


func _soltar_noche(id: StringName) -> void:
	if id == &"" or id != _extiende_noche:
		return
	_extiende_noche = &""
	EstadoJuego.calendario.restaurar_hora_limite()


func _retirar(id: StringName) -> void:
	_soltar_noche(id)
	_musica.soltar(id)
	var evento := _activos.get(id) as EventoFestivo
	_activos.erase(id)
	_previas.erase(id)
	if is_instance_valid(evento):
		evento.queue_free()


func _al_terminar(datos: DatosEventoFestivo, evento: EventoFestivo) -> void:
	if _activos.get(datos.id) == evento:
		_soltar_noche(datos.id)
		_activos.erase(datos.id)
		if _previas.erase(datos.id):
			_soltar_fecha_si_no_hay_previas()
	evento.queue_free()
	evento_finalizado.emit(datos)


func _iniciar_previa_residente(datos: DatosEventoFestivo) -> void:
	_residentes_en_previa[datos.id] = datos
	_anotar_inicio(datos.id)
	evento_iniciado.emit(datos)


func _cerrar_previas_residentes_vencidas(calendario: Calendario) -> void:
	for id: StringName in _residentes_en_previa.keys():
		var datos := _residentes_en_previa[id] as DatosEventoFestivo
		if _vencio(datos, calendario):
			_residentes_en_previa.erase(id)
			_soltar_fecha_si_no_hay_previas()
			evento_finalizado.emit(datos)


func _vistas_previas_activas() -> int:
	return _previas.size() + _residentes_en_previa.size()


func _soltar_fecha_si_no_hay_previas() -> void:
	if _vistas_previas_activas() == 0 and not TemporadaNavidad.fecha_forzada.is_empty():
		TemporadaNavidad.fecha_forzada = {}
		_reevaluar_residentes()


func _reevaluar_residentes() -> void:
	get_tree().call_group(GRUPO_ESTACIONALES, &"aplicar")
	for datos: DatosEventoFestivo in eventos:
		if datos.es_residente():
			_reevaluar_residente(datos)


func _reevaluar_residente(datos: DatosEventoFestivo) -> void:
	var residente: Node = contenedor.get_node_or_null(NodePath(datos.nodo_residente))
	if residente != null and residente.has_method(&"reevaluar"):
		residente.call(&"reevaluar")
