class_name ParcelaDePrueba
extends RefCounted
## Atajos para armar parcelas y plantas en los tests, siempre a partir de los datos.

const LULO: DatosCultivo = preload("res://datos/cultivos/lulo.tres")


static func sembrada(cultivo: DatosCultivo = LULO) -> Parcela:
	var parcela := Parcela.new()
	parcela.preparar()
	parcela.sembrar(cultivo)
	return parcela


static func madura(cultivo: DatosCultivo = LULO) -> Parcela:
	var parcela := sembrada(cultivo)
	parcela.planta.indice_etapa = cultivo.etapas.size() - 1
	return parcela


static func cuidar_un_dia(parcela: Parcela) -> void:
	parcela.regar()
	parcela.nutrientes = 1.0
	parcela.avanzar_dia()


static func dias_hasta_madurar(cultivo: DatosCultivo = LULO, desde: int = 0) -> int:
	var total: int = 0
	for indice in range(desde, cultivo.etapas.size() - 1):
		total += cultivo.etapas[indice].duracion_dias
	return total
