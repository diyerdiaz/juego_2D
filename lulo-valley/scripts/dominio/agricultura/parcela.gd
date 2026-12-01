class_name Parcela
extends RefCounted
## Estado y reglas de una parcela de cultivo. No conoce nodos ni al jugador.

signal cambiada

enum Etapa {
	SIN_PREPARAR,
	PREPARADA,
	SEMBRADA,
	GERMINACION,
	CRECIMIENTO,
	FLORACION,
	FRUCTIFICACION,
	LISTA_PARA_COSECHA,
}

var etapa: Etapa = Etapa.SIN_PREPARAR
var humeda: bool = false
var dias_en_etapa: int = 0
var cultivo: DatosCultivo = null


func preparar() -> bool:
	if etapa != Etapa.SIN_PREPARAR:
		return false
	etapa = Etapa.PREPARADA
	cambiada.emit()
	return true


func sembrar(nuevo_cultivo: DatosCultivo) -> bool:
	if etapa != Etapa.PREPARADA or nuevo_cultivo == null:
		return false
	cultivo = nuevo_cultivo
	etapa = Etapa.SEMBRADA
	dias_en_etapa = 0
	cambiada.emit()
	return true


func regar() -> bool:
	if etapa == Etapa.SIN_PREPARAR or humeda:
		return false
	humeda = true
	cambiada.emit()
	return true


func avanzar_dia() -> void:
	if humeda and cultivo != null:
		_sumar_dia()
	humeda = false
	cambiada.emit()


func _sumar_dia() -> void:
	if etapa == Etapa.LISTA_PARA_COSECHA:
		return
	dias_en_etapa += 1
	if dias_en_etapa >= _dias_de_etapa_actual():
		etapa = (etapa + 1) as Etapa
		dias_en_etapa = 0


func _dias_de_etapa_actual() -> int:
	return cultivo.dias_por_etapa[etapa - Etapa.SEMBRADA]
