class_name DatosItem
extends Resource
## Datos de un ítem del inventario. Los ítems se comparan por `id`.

@export var id: String = ""
@export var nombre: String = ""
@export var icono: Texture2D
@export var max_pila: int = 99
