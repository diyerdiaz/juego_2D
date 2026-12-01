class_name DatosEtapaCultivo
extends Resource
## Datos de una etapa del ciclo de un cultivo. Todos los valores se ajustan en el `.tres`.

@export var id: StringName = &""
@export var nombre: String = ""
## Días de buen cuidado que la planta pasa en esta etapa antes de avanzar a la siguiente.
@export var duracion_dias: int = 1
@export var textura: Texture2D
## Agua del suelo (0 a 1) por debajo de la cual la planta no crece y sufre.
@export_range(0.0, 1.0) var agua_minima_para_crecer: float = 0.0
## Agua (0 a 1) que la planta gasta del suelo cada día.
@export_range(0.0, 1.0) var consumo_agua_diario: float = 0.0
## Nutrientes (0 a 1) que la planta gasta del suelo cada día.
@export_range(0.0, 1.0) var consumo_nutrientes_diario: float = 0.0
