class_name FabricaSelectorHerramientas
extends RefCounted
## Arma el selector con las herramientas iniciales del jugador.

const CULTIVO_INICIAL: DatosCultivo = preload("res://datos/cultivos/lulo.tres")
const ABONO: DatosAbono = preload("res://datos/items/abono.tres")


static func crear(inventario: Inventario) -> SelectorHerramientas:
	var herramientas: Array[Herramienta] = [
		Azada.new(),
		BolsaSemillas.new(CULTIVO_INICIAL, inventario),
		Regadera.new(),
		Canasta.new(inventario),
		Abono.new(inventario, ABONO),
	]
	return SelectorHerramientas.new(herramientas)
