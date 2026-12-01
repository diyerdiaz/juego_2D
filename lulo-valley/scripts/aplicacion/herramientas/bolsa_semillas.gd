class_name BolsaSemillas
extends Herramienta
## Siembra solo si el inventario tiene una semilla del cultivo, y la descuenta.

var cultivo: DatosCultivo
var _inventario: Inventario


func _init(datos_cultivo: DatosCultivo, inventario: Inventario) -> void:
	cultivo = datos_cultivo
	_inventario = inventario
	nombre = "Semillas de %s" % datos_cultivo.nombre.to_lower()
	icono = datos_cultivo.item_semilla.icono


func usar(parcela: Parcela) -> bool:
	if _inventario.cantidad_de(cultivo.item_semilla) < 1:
		return false
	if not parcela.sembrar(cultivo):
		return false
	_inventario.quitar(cultivo.item_semilla, 1)
	return true
