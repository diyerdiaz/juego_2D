class_name CasillaInventario
extends Control
## Una casilla del inventario: icono y cantidad de la pila que se le indique.

@onready var _icono: TextureRect = %Icono
@onready var _cantidad: Label = %Cantidad


func mostrar(pila: PilaItem) -> void:
	_icono.visible = pila != null
	_cantidad.visible = pila != null and pila.cantidad > 1
	if pila == null:
		return
	_icono.texture = pila.item.icono
	_cantidad.text = str(pila.cantidad)
