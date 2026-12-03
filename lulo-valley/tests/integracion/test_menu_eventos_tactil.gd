extends GutTest

const ESCENA: PackedScene = preload("res://scenes/ui/menu_eventos.tscn")

var _menu: MenuEventos


func before_each() -> void:
	_menu = ESCENA.instantiate() as MenuEventos
	add_child_autofree(_menu)


func after_each() -> void:
	get_tree().paused = false


func test_tiene_un_boton_cerrar_grande_para_el_dedo() -> void:
	var cerrar: Button = _menu.boton_cerrar()
	assert_not_null(cerrar)
	assert_gte(cerrar.custom_minimum_size.y, 48.0)


func test_el_boton_cerrar_cierra_el_menu_y_reanuda_el_juego() -> void:
	_menu.abrir()
	assert_true(get_tree().paused)
	_menu.boton_cerrar().pressed.emit()
	assert_false(_menu.esta_abierto())
	assert_false(get_tree().paused)


func test_el_boton_cerrar_no_cuenta_como_evento() -> void:
	_menu.configurar([] as Array[DatosEventoFestivo])
	_menu.abrir()
	assert_eq(_menu.botones().size(), 0)
