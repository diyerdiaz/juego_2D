class_name Novena
extends Node2D
## La novena de aguinaldos: un pesebre con elfos en semicírculo que ejecutan un guion en bucle.
## Solo aparece en su temporada (16 al 24 de diciembre), salvo que se fuerce.

signal paso_iniciado(indice: int)
signal ciclo_completado
signal bienvenida_dada

const ARCO_INICIO_GRADOS: float = 160.0
const ARCO_FIN_GRADOS: float = 20.0

@export var guion: GuionNovena
@export var escena_elfo: PackedScene
@export var cantidad_elfos: int = 6
@export var centro_arco: Vector2 = Vector2(0, -10)
@export var radio_arco: Vector2 = Vector2(76, 40)
@export var indice_portavoz: int = 0
@export var activa_por_fecha: bool = true
@export var forzar_activa: bool = false
## Fecha a usar para decidir la temporada; vacía significa la fecha del sistema.
@export var fecha: Dictionary = {}
@export var ejecutar_al_iniciar: bool = true
@export var velocidad: float = 1.0

var elfos: Array[Elfo] = []

var _activa: bool = false
var _en_espera: bool = false
var _preparada: bool = false
var _corriendo: bool = false
var _indice: int = -1
var _restante: float = 0.0

@onready var _zona: ZonaNovena = $ZonaNovena
@onready var _pesebre: Pesebre = $Pesebre


static func es_temporada_novena(fecha_a_revisar: Dictionary) -> bool:
	return TemporadaNovena.es_temporada_novena(fecha_a_revisar)


func _ready() -> void:
	reevaluar()


## Decide si la novena toca hoy (fecha del sistema o forzada) y se enciende o apaga en
## consecuencia. Es idempotente: el GestorEventos la llama al previsualizar el evento.
func reevaluar() -> void:
	var toca: bool = (
		_guion_utilizable()
		and (not activa_por_fecha or TemporadaNovena.esta_activa(fecha, forzar_activa))
	)
	if toca == _activa and _preparada:
		return
	_preparada = true
	_activa = toca
	if _activa:
		_activar()
	else:
		_desactivar()


func _process(delta: float) -> void:
	avanzar(delta * velocidad)


func esta_activa() -> bool:
	return _activa


func corriendo() -> bool:
	return _corriendo


func indice_actual() -> int:
	return _indice


func portavoz() -> Elfo:
	return elfos[clampi(indice_portavoz, 0, elfos.size() - 1)]


## True mientras otro evento (José y María) tiene callados a los elfos.
func en_espera() -> bool:
	return _en_espera


## Calla a los elfos (sin globos ni guion) para que otro evento los use. Solo la pide un evento.
func pausar_guion() -> void:
	if not _corriendo:
		return
	_corriendo = false
	_en_espera = true
	for elfo: Elfo in elfos:
		elfo.cerrar_globo()


## Devuelve a los elfos a su guion si estaban en espera (si no, no toca nada).
func reanudar_guion() -> void:
	if not _en_espera:
		return
	_en_espera = false
	if _activa:
		iniciar()


func en_pausa() -> bool:
	return _indice >= 0 and guion.pasos[_indice].etapa == PasoNovena.ETAPA_PAUSA


func elfo_de_bienvenida() -> Elfo:
	var indice: int = clampi(guion.elfo_bienvenida, 0, elfos.size() - 1)
	if _indice >= 0 and elfos[indice] == _voz_del_paso(guion.pasos[_indice]):
		indice = (indice + 1) % elfos.size()
	return elfos[indice]


func iniciar() -> void:
	_corriendo = true
	_restante = 0.0
	_ir_al_paso(0)


func avanzar(segundos: float) -> void:
	if not _corriendo:
		return
	_restante -= segundos
	if _restante > 0.0:
		return
	var siguiente: int = (_indice + 1) % guion.pasos.size()
	if siguiente == 0:
		ciclo_completado.emit()
	_ir_al_paso(siguiente)


func saludar() -> void:
	if not _corriendo:
		return
	if en_pausa():
		_restante = 0.0
		_ir_al_paso(guion.indice_siguiente_villancico(_indice))
	elfo_de_bienvenida().decir(guion.bienvenida, _en_tiempo_real(guion.duracion_bienvenida))
	bienvenida_dada.emit()


func _ir_al_paso(indice: int) -> void:
	_indice = indice
	var paso: PasoNovena = guion.pasos[indice]
	_restante += paso.duracion
	_aplicar(paso)
	paso_iniciado.emit(indice)


func _aplicar(paso: PasoNovena) -> void:
	for elfo: Elfo in _elfos_del_paso(paso):
		elfo.actuar(paso.accion)
	_voz_del_paso(paso).decir(paso.frase, _en_tiempo_real(paso.duracion))


func _voz_del_paso(paso: PasoNovena) -> Elfo:
	return portavoz() if paso.elfo == PasoNovena.TODOS else elfos[paso.elfo]


func _guion_utilizable() -> bool:
	return guion != null and escena_elfo != null and guion.es_valido(cantidad_elfos)


func _elfos_del_paso(paso: PasoNovena) -> Array[Elfo]:
	if paso.elfo == PasoNovena.TODOS:
		return elfos
	return [elfos[paso.elfo]]


func _en_tiempo_real(segundos_de_guion: float) -> float:
	return segundos_de_guion / maxf(velocidad, 0.01)


func _crear_elfos() -> void:
	for indice in cantidad_elfos:
		var elfo := escena_elfo.instantiate() as Elfo
		elfo.variante = indice
		elfo.position = _posicion_en_el_arco(indice)
		add_child(elfo)
		elfos.append(elfo)


func _posicion_en_el_arco(indice: int) -> Vector2:
	var avance: float = float(indice) / maxf(cantidad_elfos - 1, 1)
	var grados: float = lerpf(ARCO_INICIO_GRADOS, ARCO_FIN_GRADOS, avance)
	var angulo: float = deg_to_rad(grados)
	return centro_arco + Vector2(radio_arco.x * cos(angulo), radio_arco.y * sin(angulo))


func _activar() -> void:
	visible = true
	set_process(true)
	_pesebre.reanudar_titileo()
	_zona.add_to_group(&"interactuables")
	_zona.set_deferred("monitorable", true)
	for forma: Node in find_children("*", "CollisionShape2D", true, false):
		forma.set_deferred("disabled", false)
	if elfos.is_empty():
		_crear_elfos()
		_zona.interactuada.connect(saludar)
	if ejecutar_al_iniciar:
		iniciar()


func _desactivar() -> void:
	visible = false
	set_process(false)
	_pesebre.pausar_titileo()
	_zona.remove_from_group(&"interactuables")
	_zona.set_deferred("monitorable", false)
	for forma: Node in find_children("*", "CollisionShape2D", true, false):
		forma.set_deferred("disabled", true)
