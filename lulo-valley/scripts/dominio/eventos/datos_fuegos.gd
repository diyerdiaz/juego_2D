class_name DatosFuegos
extends Resource
## Ajustes de un espectáculo de pólvora: ritmo, colores, tamaño y área.

@export_group("Cohetes")
@export var cohetes_por_segundo: float = 1.5
@export var colores: PackedColorArray = PackedColorArray(
	[
		Color("ff4d4d"),
		Color("ffd24d"),
		Color("5ee06a"),
		Color("4dc3ff"),
		Color("c86bff"),
		Color("ff8a3d"),
		Color("ffffff"),
	]
)
@export var duracion_vuelo: float = 0.9
@export var velocidad_estela: float = 0.35

@export_group("Explosión")
@export var chispas_por_explosion: int = 48
@export var vida_chispas: float = 1.3
@export var velocidad_chispas_min: float = 40.0
@export var velocidad_chispas_max: float = 95.0
@export var gravedad: float = 55.0
@export var escala_chispas: float = 4.5
@export var intensidad_destello: float = 0.14
@export var duracion_destello: float = 0.3

@export_group("Volcanes")
@export var volcanes: int = 2
@export var chispas_por_volcan: int = 36

@export_group("Área")
## Si es true, el cielo es lo que se ve en pantalla; si no, `ancho_area` x `alto_area` px.
@export var usar_vista: bool = true
@export var ancho_area: float = 320.0
@export var alto_area: float = 200.0
## Fracción superior del área donde explotan los cohetes.
@export_range(0.1, 1.0) var fraccion_cielo: float = 0.55

@export_group("Texto en el cielo")
@export var tamano_texto: int = 56
@export var color_texto: Color = Color("ffe08a")
@export var color_brillo_texto: Color = Color(1.0, 0.55, 0.15, 0.55)
@export var duracion_formacion_texto: float = 1.4
@export var duracion_texto: float = 4.0
@export var duracion_desvanecido_texto: float = 1.6


func es_valido() -> bool:
	return (
		not colores.is_empty()
		and cohetes_por_segundo > 0.0
		and chispas_por_explosion > 0
		and vida_chispas > 0.0
		and duracion_vuelo > 0.0
	)
