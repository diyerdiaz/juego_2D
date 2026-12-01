class_name FabricaSelectorHerramientas
extends RefCounted
## Arma el selector con las herramientas iniciales del jugador.

const CULTIVO_INICIAL: DatosCultivo = preload("res://datos/cultivos/lulo.tres")


static func crear(inventario: Inventario) -> SelectorHerramientas:
	var herramientas: Array[Herramienta] = [
		Azada.new(),
		BolsaSemillas.new(CULTIVO_INICIAL, inventario),
		Regadera.new(),
		Canasta.new(inventario),
	]
	return SelectorHerramientas.new(herramientas)
