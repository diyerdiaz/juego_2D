class_name Canasta
extends Herramienta
## Cosecha una parcela madura y guarda el fruto, solo si el inventario tiene espacio.

const ICONO: Texture2D = preload("res://assets/sprites/icono_canasta.png")

var _inventario: Inventario


func _init(inventario: Inventario) -> void:
	_inventario = inventario
	nombre = "Canasta"
	icono = ICONO


func usar(parcela: Parcela) -> bool:
	if not parcela.puede_cosechar():
		return false
	var cultivo: DatosCultivo = parcela.cultivo
	if not _inventario.puede_agregar(cultivo.item_cosecha, cultivo.rendimiento):
		return false
	_inventario.agregar(cultivo.item_cosecha, parcela.cosechar())
	return true
