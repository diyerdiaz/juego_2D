class_name Abono
extends Herramienta
## Gasta un abono del inventario y sube los nutrientes de la parcela según los datos del ítem.

const ABONOS_POR_USO: int = 1

var _inventario: Inventario
var _item: DatosAbono


func _init(inventario: Inventario, item_abono: DatosAbono) -> void:
	_inventario = inventario
	_item = item_abono
	nombre = "Abono"
	icono = item_abono.icono


func usar(parcela: Parcela) -> bool:
	if _inventario.cantidad_de(_item) < ABONOS_POR_USO:
		return false
	if not parcela.abonar(_item.nutrientes_aportados):
		return false
	_inventario.quitar(_item, ABONOS_POR_USO)
	return true
