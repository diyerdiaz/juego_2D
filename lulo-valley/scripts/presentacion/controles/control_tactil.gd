class_name ControlTactil
extends Control
## Base de los controles en pantalla. Cada dedo (índice de toque) se asigna a un solo control.

const COLOR_FONDO: Color = Color(1.0, 1.0, 1.0, 0.22)
const COLOR_FONDO_PULSADO: Color = Color(1.0, 1.0, 1.0, 0.5)
const COLOR_BORDE: Color = Color(1.0, 1.0, 1.0, 0.55)
const COLOR_TEXTO: Color = Color(1.0, 1.0, 1.0, 0.95)
const COLOR_SOMBRA: Color = Color(0.0, 0.0, 0.0, 0.8)
const GROSOR_BORDE: float = 3.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func tocar(_posicion: Vector2) -> void:
	pass


func arrastrar(_posicion: Vector2) -> void:
	pass


func soltar() -> void:
	pass


func contiene(posicion: Vector2) -> bool:
	return get_global_rect().has_point(posicion)


func _dibujar_texto(texto: String, tamano_fuente: int, centro: Vector2) -> void:
	var fuente: Font = ThemeDB.fallback_font
	var medida: Vector2 = fuente.get_string_size(
		texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano_fuente
	)
	var origen := Vector2(
		centro.x - medida.x / 2.0, centro.y + fuente.get_ascent(tamano_fuente) / 2.0
	)
	draw_string(
		fuente,
		origen + Vector2.ONE,
		texto,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		tamano_fuente,
		COLOR_SOMBRA
	)
	draw_string(fuente, origen, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano_fuente, COLOR_TEXTO)
