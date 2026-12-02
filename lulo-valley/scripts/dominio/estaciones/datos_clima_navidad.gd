class_name DatosClimaNavidad
extends Resource
## Valores de ajuste del clima navideño: bolas que caen, ráfagas de viento e hilos de viento.

@export_group("Área cubierta (px del mundo)")
@export var ancho_area: float = 420.0
@export var alto_area: float = 200.0
@export var margen_superior: float = 12.0

@export_group("Bolas de Navidad")
@export var cantidad_bolas: int = 70
@export var vida_bolas: float = 9.0
@export var velocidad_caida: float = 30.0
@export_range(0.0, 1.0) var proporcion_velocidad_caida_min: float = 0.6
@export var amortiguacion_min: float = 0.8
@export var amortiguacion_max: float = 1.3
@export var giro_max_grados: float = 140.0
@export var escala_min: float = 1.0
@export var escala_max: float = 1.4

@export_group("Viento")
@export var viento_base: Vector2 = Vector2(6, 0)
@export var fuerza_rafaga_min: float = 45.0
@export var fuerza_rafaga_max: float = 95.0
@export var desvio_vertical_rafaga: float = 0.2
@export var intervalo_rafaga_min: float = 3.0
@export var intervalo_rafaga_max: float = 7.0
@export var duracion_subida: float = 1.0
@export var duracion_sostenida: float = 1.5
@export var duracion_bajada: float = 2.5

@export_group("Hilos de viento")
@export var cantidad_hilos: int = 36
@export var vida_hilos: float = 1.4
@export var umbral_hilos: float = 25.0
@export var factor_velocidad_hilos: float = 2.5
@export_range(0.0, 1.0) var proporcion_rapidez_hilos_min: float = 0.7
@export var opacidad_hilos: float = 0.65
