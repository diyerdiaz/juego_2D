extends GutTest

const ESCENA: PackedScene = preload("res://scenes/ui/inventario_ui.tscn")
const LULO: DatosCultivo = preload("res://datos/cultivos/lulo.tres")

var _ui: InventarioUi
var _inventario: Inventario


func before_each() -> void:
	_inventario = InventarioDePrueba.con_semillas()
	_ui = ESCENA.instantiate() as InventarioUi
	add_child_autofree(_ui)
	_ui.configurar(_inventario)


func after_each() -> void:
	get_tree().paused = false


func _casilla(indice: int) -> CasillaInventario:
	return _ui.get_node("%Rejilla").get_child(indice) as CasillaInventario


func _pulsar_accion(accion: String) -> void:
	for presionada: bool in [true, false]:
		var evento := InputEventAction.new()
		evento.action = accion
		evento.pressed = presionada
		Input.parse_input_event(evento)
		await wait_process_frames(2)


func test_tiene_una_casilla_por_espacio() -> void:
	assert_eq(_ui.get_node("%Rejilla").get_child_count(), 12)


func test_empieza_cerrado() -> void:
	assert_false(_ui.esta_abierto())


func test_la_accion_abrir_inventario_lo_abre_y_lo_cierra() -> void:
	await _pulsar_accion("abrir_inventario")
	assert_true(_ui.esta_abierto())
	await _pulsar_accion("abrir_inventario")
	assert_false(_ui.esta_abierto())


func test_abierto_no_pausa_el_juego() -> void:
	_ui.abrir()
	assert_false(get_tree().paused)


func test_muestra_las_semillas_iniciales() -> void:
	var casilla := _casilla(0)
	assert_eq((casilla.get_node("%Cantidad") as Label).text, "10")
	assert_eq((casilla.get_node("%Icono") as TextureRect).texture, LULO.item_semilla.icono)


func test_se_actualiza_con_la_senal_cambiado() -> void:
	_inventario.agregar(LULO.item_cosecha, 3)
	var casilla := _casilla(1)
	assert_eq((casilla.get_node("%Cantidad") as Label).text, "3")
	assert_eq((casilla.get_node("%Icono") as TextureRect).texture, LULO.item_cosecha.icono)
	_inventario.quitar(LULO.item_cosecha, 3)
	assert_false((casilla.get_node("%Icono") as TextureRect).visible)


func test_al_reconfigurar_deja_de_escuchar_el_inventario_anterior() -> void:
	var otro := Inventario.new()
	_ui.configurar(otro)
	_inventario.agregar(LULO.item_cosecha, 3)
	assert_false((_casilla(1).get_node("%Icono") as TextureRect).visible)
	otro.agregar(LULO.item_cosecha, 2)
	assert_eq((_casilla(0).get_node("%Cantidad") as Label).text, "2")


func test_no_bloquea_el_raton() -> void:
	assert_eq(_ui.mouse_filter, Control.MOUSE_FILTER_IGNORE)
