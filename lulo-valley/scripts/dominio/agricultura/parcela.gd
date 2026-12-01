class_name Parcela
extends RefCounted
## Suelo de una parcela de cultivo: preparación, agua, nutrientes y la planta que contiene.
## No conoce nodos ni al jugador.

signal cambiada
signal cosechada(cultivo: DatosCultivo, cantidad: int)

enum Suelo { SIN_PREPARAR, PREPARADA }

const SUELO_BASE: DatosSuelo = preload("res://datos/agricultura/suelo_base.tres")
const LLENO: float = 1.0
const VACIO: float = 0.0

var suelo: Suelo = Suelo.SIN_PREPARAR
var agua: float = VACIO
var nutrientes: float = VACIO
var planta: Planta = null

var cultivo: DatosCultivo:
	get:
		return planta.cultivo if planta != null else null

var _datos_suelo: DatosSuelo


func _init(datos_suelo: DatosSuelo = SUELO_BASE) -> void:
	_datos_suelo = datos_suelo


func preparar() -> bool:
	if suelo == Suelo.SIN_PREPARAR:
		suelo = Suelo.PREPARADA
		nutrientes = _datos_suelo.nutrientes_iniciales_suelo
	elif planta != null and not planta.esta_viva():
		planta = null
	else:
		return false
	cambiada.emit()
	return true


func sembrar(nuevo_cultivo: DatosCultivo) -> bool:
	if suelo != Suelo.PREPARADA or planta != null:
		return false
	if nuevo_cultivo == null or not nuevo_cultivo.es_valido():
		return false
	planta = Planta.new(nuevo_cultivo)
	cambiada.emit()
	return true


func regar() -> bool:
	if suelo == Suelo.SIN_PREPARAR or agua >= LLENO:
		return false
	agua = LLENO
	cambiada.emit()
	return true


func abonar(cantidad: float) -> bool:
	if suelo == Suelo.SIN_PREPARAR or cantidad <= VACIO or nutrientes >= LLENO:
		return false
	nutrientes = minf(LLENO, nutrientes + cantidad)
	cambiada.emit()
	return true


func esta_humeda() -> bool:
	if planta == null:
		return agua > VACIO
	return agua >= planta.etapa().agua_minima_para_crecer


func puede_cosechar() -> bool:
	return planta != null and planta.puede_cosechar()


func cosechar() -> int:
	if not puede_cosechar():
		return 0
	var cantidad: int = planta.cultivo.rendimiento
	planta.reiniciar_tras_cosecha()
	cambiada.emit()
	cosechada.emit(planta.cultivo, cantidad)
	return cantidad


func avanzar_dia() -> void:
	if planta == null:
		return
	var antes: Array[float] = _instantanea()
	var consumo: ConsumoDiario = planta.avanzar_dia(agua, nutrientes)
	agua = maxf(VACIO, agua - consumo.agua)
	nutrientes = maxf(VACIO, nutrientes - consumo.nutrientes)
	if antes != _instantanea():
		cambiada.emit()


func _instantanea() -> Array[float]:
	return [
		agua,
		nutrientes,
		planta.salud,
		float(planta.indice_etapa),
		float(planta.dias_en_etapa),
		float(planta.estado),
	]
