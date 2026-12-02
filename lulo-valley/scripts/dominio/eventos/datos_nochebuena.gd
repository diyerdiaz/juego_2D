class_name DatosNochebuena
extends Resource
## Textos de la noche del 24 de diciembre: lo que dice Papá Noel, los mensajes de la misión y
## el comentario de cada elfo al recibir su regalo (uno distinto por regalo).

@export_range(1, 8) var cantidad_regalos: int = 4
@export var saludo_papa_noel: String = ""
@export var mensaje_mision: String = ""
@export var mensaje_victoria: String = ""
@export var mensaje_derrota: String = ""
## Comentario del elfo que recibe el regalo `i` (indexado por regalo).
@export var frases_regalo: PackedStringArray = PackedStringArray()
## Frase amable del elfo `k` cuando ya no hay regalo para él (indexado por elfo).
@export var frases_sin_regalo: PackedStringArray = PackedStringArray()


func es_valido() -> bool:
	return (
		_textos_completos() and _sin_repetidas(frases_regalo) and _sin_repetidas(frases_sin_regalo)
	)


## Lo que dice el elfo `elfo` al amanecer: el comentario de su regalo o su frase amable.
func frase_del_elfo(elfo: int, regalo: int) -> String:
	if regalo == PersecucionRegalos.SIN_REGALO:
		return frases_sin_regalo[elfo % frases_sin_regalo.size()]
	return frases_regalo[regalo]


func _textos_completos() -> bool:
	var mensajes: Array[String] = [
		saludo_papa_noel, mensaje_mision, mensaje_victoria, mensaje_derrota
	]
	if mensajes.any(func(texto: String) -> bool: return texto.is_empty()):
		return false
	return frases_regalo.size() == cantidad_regalos and frases_sin_regalo.size() == cantidad_regalos


func _sin_repetidas(frases: PackedStringArray) -> bool:
	var vistos: Dictionary = {}
	for frase: String in frases:
		if frase.is_empty() or vistos.has(frase):
			return false
		vistos[frase] = true
	return true
