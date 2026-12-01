class_name DemoCrecimiento
extends Node2D
## Demostración guionizada del crecimiento: dos parcelas lado a lado, una bien cuidada que
## recorre todas las etapas y otra descuidada que se marchita y muere. Reutiliza `ParcelaVista`,
## las herramientas del juego y el calendario real (`dormir()` avanza el día por el bus).

signal demo_terminada

const MAX_DIAS: int = 60
const PAUSA_INTRO: float = 1.4
const PAUSA_DIA: float = 0.45
const PAUSA_FINAL: float = 1.6

@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var _azada := Azada.new()
var _regadera := Regadera.new()
var _bolsa: BolsaSemillas
var _abono: Abono
var _etapas_vistas: Array[int] = []

@onready var _cuidada: ParcelaVista = $ParcelaBienCuidada
@onready var _descuidada: ParcelaVista = $ParcelaDescuidada
@onready var _estado_cuidada: Label = $Interfaz/EstadoBienCuidada
@onready var _estado_descuidada: Label = $Interfaz/EstadoDescuidada
@onready var _narracion: Label = $Interfaz/Narracion


func _ready() -> void:
	var cultivo: DatosCultivo = FabricaSelectorHerramientas.CULTIVO_INICIAL
	_bolsa = BolsaSemillas.new(cultivo, EstadoJuego.inventario)
	_abono = Abono.new(EstadoJuego.inventario, FabricaSelectorHerramientas.ABONO)
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func etapas_vistas_en_la_cuidada() -> int:
	return _etapas_vistas.size()


func _ejecutar() -> void:
	await _narrar("Dos plantas de lulo: la misma semilla, distinto cuidado", PAUSA_INTRO)
	_sembrar(_cuidada)
	_sembrar(_descuidada)
	_regadera.usar(_cuidada.parcela)
	_abono.usar(_cuidada.parcela)
	_mostrar_estados(0)
	await _narrar("Izquierda: riego y abono. Derecha: nada", PAUSA_INTRO)
	await _pasar_los_dias()
	await _narrar("Maduración lista para cosechar. La descuidada murió", PAUSA_FINAL)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _sembrar(vista: ParcelaVista) -> void:
	_azada.usar(vista.parcela)
	_bolsa.usar(vista.parcela)


func _pasar_los_dias() -> void:
	var dia: int = 0
	while not _termino() and dia < MAX_DIAS:
		dia += 1
		_cuidar_la_bien_cuidada()
		EstadoJuego.calendario.dormir()
		_mostrar_estados(dia)
		await _narrar("Pasa el día %d" % dia, PAUSA_DIA)


func _termino() -> bool:
	return _cuidada.parcela.puede_cosechar() and not _descuidada.parcela.planta.esta_viva()


func _cuidar_la_bien_cuidada() -> void:
	var parcela: Parcela = _cuidada.parcela
	_regadera.usar(parcela)
	if parcela.nutrientes < parcela.cultivo.reglas_salud.umbral_nutrientes_bajos:
		_abono.usar(parcela)


func _mostrar_estados(dia: int) -> void:
	_estado_cuidada.text = _describir(_cuidada.parcela.planta, dia)
	_estado_descuidada.text = _describir(_descuidada.parcela.planta, dia)
	var indice: int = _cuidada.parcela.planta.indice_etapa
	if not _etapas_vistas.has(indice):
		_etapas_vistas.append(indice)


func _describir(planta: Planta, dia: int) -> String:
	var etapa: String = planta.etapa().nombre
	match planta.estado:
		Planta.Estado.MARCHITA:
			etapa = "Marchita (%s)" % etapa
		Planta.Estado.MUERTA:
			etapa = "Muerta"
	return "Día %d\n%s\nSalud %d" % [dia, etapa, roundi(planta.salud)]


func _narrar(mensaje: String, pausa: float) -> void:
	_narracion.text = mensaje
	await get_tree().create_timer(pausa * ritmo).timeout
