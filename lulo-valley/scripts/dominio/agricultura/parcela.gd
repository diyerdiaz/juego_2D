class_name Parcela
extends RefCounted
## Estado y reglas de una parcela de cultivo. No conoce nodos ni al jugador.

signal cambiada
signal cosechada(cultivo: DatosCultivo, cantidad: int)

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

const ETAPAS_DE_CULTIVO: int = 5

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
	if etapa != Etapa.PREPARADA or not _es_cultivo_valido(nuevo_cultivo):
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


func puede_cosechar() -> bool:
	return etapa == Etapa.LISTA_PARA_COSECHA and cultivo != null


func cosechar() -> int:
	if not puede_cosechar():
		return 0
	var cantidad: int = cultivo.rendimiento
	etapa = cultivo.etapa_tras_cosecha
	dias_en_etapa = 0
	cambiada.emit()
	cosechada.emit(cultivo, cantidad)
	return cantidad


func avanzar_dia() -> void:
	var antes: Array[int] = [etapa, dias_en_etapa, int(humeda)]
	if humeda and cultivo != null:
		_sumar_dia()
	humeda = false
	if antes != [etapa, dias_en_etapa, int(humeda)]:
		cambiada.emit()


func _es_cultivo_valido(candidato: DatosCultivo) -> bool:
	return (
		candidato != null
		and candidato.dias_por_etapa.size() == ETAPAS_DE_CULTIVO
		and candidato.etapa_tras_cosecha >= Etapa.SEMBRADA
		and candidato.etapa_tras_cosecha <= Etapa.FRUCTIFICACION
	)


func _sumar_dia() -> void:
	if etapa == Etapa.LISTA_PARA_COSECHA:
		return
	dias_en_etapa += 1
	if dias_en_etapa >= _dias_de_etapa_actual():
		etapa = (etapa + 1) as Etapa
		dias_en_etapa = 0


func _dias_de_etapa_actual() -> int:
	return cultivo.dias_por_etapa[etapa - Etapa.SEMBRADA]
