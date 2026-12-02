class_name GuionNovena
extends Resource
## Guion de la novena: la lista de pasos que se repite en bucle y la bienvenida al visitante.

@export var pasos: Array[PasoNovena] = []
@export var bienvenida: String = ""
@export var elfo_bienvenida: int = 0
@export var duracion_bienvenida: float = 3.0


func es_valido(cantidad_elfos: int) -> bool:
	if pasos.is_empty():
		return false
	for paso: PasoNovena in pasos:
		if not paso.es_valido(cantidad_elfos):
			return false
	return true


## Primer paso de villancicos posterior a `desde`, dando la vuelta al guion si hace falta.
func indice_siguiente_villancico(desde: int) -> int:
	for desplazamiento in range(1, pasos.size() + 1):
		var indice: int = (desde + desplazamiento) % pasos.size()
		if pasos[indice].etapa == PasoNovena.ETAPA_VILLANCICOS:
			return indice
	return desde
