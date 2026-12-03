class_name DatosNovenaJoseMaria
extends Resource
## Textos de la primera noche de la novena: José y María huyen de Los Gruñones hacia la novena y
## allí cantan con los elfos, un verso a la vez.

@export var mensaje_inicio: String = ""
@export var frases_susto: PackedStringArray = PackedStringArray()
@export var frases_alivio: PackedStringArray = PackedStringArray()
@export var versos: PackedStringArray = PackedStringArray()
@export var mensaje_llegada: String = ""
## Segundos que dura cada globo (y cada verso).
@export var duracion_globo: float = 3.5
## Silencio entre un verso y el siguiente, para que nunca se superpongan.
@export var pausa_entre_versos: float = 0.6


func es_valido() -> bool:
	return (
		not mensaje_inicio.is_empty()
		and not mensaje_llegada.is_empty()
		and not frases_susto.is_empty()
		and not frases_alivio.is_empty()
		and not versos.is_empty()
		and duracion_globo > 0.0
		and pausa_entre_versos >= 0.0
	)


func frase_de_susto(turno: int) -> String:
	return frases_susto[turno % frases_susto.size()]


func frase_de_alivio(turno: int) -> String:
	return frases_alivio[turno % frases_alivio.size()]
