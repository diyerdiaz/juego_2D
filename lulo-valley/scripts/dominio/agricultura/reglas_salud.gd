class_name ReglasSalud
extends Resource
## Reglas de salud de un cultivo. La salud va de 0 (muerta) a `salud_maxima`.

@export var salud_maxima: float = 1.0
@export var dano_por_dia_sin_agua: float = 0.0
@export var dano_por_dia_sin_nutrientes: float = 0.0
## Nutrientes (0 a 1) por debajo de los cuales la planta se considera mal nutrida.
@export_range(0.0, 1.0) var umbral_nutrientes_bajos: float = 0.0
@export var recuperacion_diaria_bien_cuidada: float = 0.0
## Con salud por debajo de este valor la planta se ve marchita y no crece.
@export var umbral_marchita: float = 0.0
