class_name Herramienta
extends RefCounted
## Estrategia base: cada herramienta decide qué hace sobre una parcela.

var nombre: String = ""
var icono: Texture2D = null


func usar(_parcela: Parcela) -> bool:
	return false
