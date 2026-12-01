class_name BolsaSemillas
extends Herramienta

var cultivo: DatosCultivo


func _init(datos_cultivo: DatosCultivo) -> void:
	cultivo = datos_cultivo
	nombre = "Semillas de %s" % datos_cultivo.nombre.to_lower()


func usar(parcela: Parcela) -> bool:
	return parcela.sembrar(cultivo)
