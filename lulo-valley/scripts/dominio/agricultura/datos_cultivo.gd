class_name DatosCultivo
extends Resource
## Datos de un cultivo. `dias_por_etapa` guarda los días que dura cada etapa,
## desde SEMBRADA hasta FRUCTIFICACION, antes de pasar a la siguiente.
## `etapa_tras_cosecha` es la etapa a la que vuelve la parcela al cosechar
## (una planta perenne regresa a FRUCTIFICACION).

@export var id: String = ""
@export var nombre: String = ""
@export var dias_por_etapa: Array[int] = []
@export var item_cosecha: DatosItem
@export var item_semilla: DatosItem
@export var rendimiento: int = 1
@export var etapa_tras_cosecha: Parcela.Etapa = Parcela.Etapa.FRUCTIFICACION
