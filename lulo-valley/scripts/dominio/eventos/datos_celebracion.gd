class_name DatosCelebracion
extends Resource
## Textos y colocación de los elfos de una celebración. Las frases pueden llevar `{anio}`.

const MARCA_ANIO: String = "{anio}"

## Dónde se ponen los elfos, relativo a la escena del evento.
@export var posiciones: PackedVector2Array = PackedVector2Array()
@export var accion: StringName = &"aplaudir"
@export var frases: PackedStringArray = PackedStringArray()
## Lo que comenta cada elfo al recibir su cerveza (la alborada), por índice de cerveza.
@export var frases_entrega: PackedStringArray = PackedStringArray()
@export var intervalo_frases: float = 2.4
@export var duracion_globo: float = 2.2


func es_valido() -> bool:
	return not posiciones.is_empty() and not frases.is_empty() and intervalo_frases > 0.0


func frase_con_anio(frase: String, anio: int) -> String:
	return frase.replace(MARCA_ANIO, str(anio))
