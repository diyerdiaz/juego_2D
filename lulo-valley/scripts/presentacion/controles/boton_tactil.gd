class_name BotonTactil
extends ControlTactil
## Botón redondo en pantalla: mantiene pulsada una acción del InputMap mientras el dedo esté encima.

var accion: StringName = &""
var etiqueta: String = ""
var tamano_fuente: int = 14
var _pulsado: bool = false


func configurar(accion_nueva: StringName, etiqueta_nueva: String, lado: float, fuente: int) -> void:
	accion = accion_nueva
	etiqueta = etiqueta_nueva
	tamano_fuente = fuente
	custom_minimum_size = Vector2(lado, lado)
	size = custom_minimum_size


func contiene(posicion: Vector2) -> bool:
	return posicion.distance_to(get_global_rect().get_center()) <= minf(size.x, size.y) / 2.0


func esta_pulsado() -> bool:
	return _pulsado


func tocar(_posicion: Vector2) -> void:
	_cambiar(true)


func soltar() -> void:
	_cambiar(false)


func _exit_tree() -> void:
	soltar()


func _cambiar(pulsado: bool) -> void:
	if _pulsado == pulsado:
		return
	_pulsado = pulsado
	EmisorAccion.emitir(accion, pulsado)
	queue_redraw()


func _draw() -> void:
	var centro: Vector2 = size / 2.0
	var radio: float = minf(size.x, size.y) / 2.0 - GROSOR_BORDE
	draw_circle(centro, radio, COLOR_FONDO_PULSADO if _pulsado else COLOR_FONDO)
	draw_arc(centro, radio, 0.0, TAU, 48, COLOR_BORDE, GROSOR_BORDE, true)
	_dibujar_texto(etiqueta, tamano_fuente, centro)
