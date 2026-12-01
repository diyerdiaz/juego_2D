class_name DatosCultivo
extends Resource
## Datos de un cultivo. `dias_por_etapa` guarda los días que dura cada etapa,
## desde SEMBRADA hasta FRUCTIFICACION, antes de pasar a la siguiente.

@export var id: String = ""
@export var nombre: String = ""
@export var dias_por_etapa: Array[int] = []
