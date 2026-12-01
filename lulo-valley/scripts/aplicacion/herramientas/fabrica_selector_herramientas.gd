class_name FabricaSelectorHerramientas
extends RefCounted
## Arma el selector con las herramientas iniciales del jugador.

const CULTIVO_INICIAL: DatosCultivo = preload("res://datos/cultivos/lulo.tres")


static func crear() -> SelectorHerramientas:
	var herramientas: Array[Herramienta] = [
		Azada.new(), BolsaSemillas.new(CULTIVO_INICIAL), Regadera.new()
	]
	return SelectorHerramientas.new(herramientas)
