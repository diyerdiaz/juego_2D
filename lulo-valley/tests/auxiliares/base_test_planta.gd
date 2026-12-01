class_name BaseTestPlanta
extends GutTest
## Base común de los tests de `Planta`: una planta de lulo recién sembrada y atajos de cuidado.

const LULO: DatosCultivo = preload("res://datos/cultivos/lulo.tres")
const SIN_AGUA: float = 0.0
const SIN_NUTRIENTES: float = 0.0
const LLENO: float = 1.0

var _reglas: ReglasSalud
var _planta: Planta


func before_each() -> void:
	_reglas = LULO.reglas_salud
	_planta = Planta.new(LULO)


func _progreso(planta: Planta) -> int:
	return planta.indice_etapa * 1000 + planta.dias_en_etapa


func _cuidar(planta: Planta, dias: int) -> void:
	for i in dias:
		planta.avanzar_dia(LLENO, LLENO)


func _descuidar_hasta(planta: Planta, estado: Planta.Estado) -> void:
	var tope: int = 100
	while planta.estado != estado and tope > 0:
		planta.avanzar_dia(SIN_AGUA, LLENO)
		tope -= 1
