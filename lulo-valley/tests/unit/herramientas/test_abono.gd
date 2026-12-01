extends GutTest

const ABONO: DatosAbono = preload("res://datos/items/abono.tres")
const ABONOS_DISPONIBLES: int = 2

var _inventario: Inventario
var _parcela: Parcela
var _herramienta: Abono


func before_each() -> void:
	_inventario = Inventario.new()
	_inventario.agregar(ABONO, ABONOS_DISPONIBLES)
	_parcela = Parcela.new()
	_parcela.preparar()
	_parcela.nutrientes = 0.0
	_herramienta = Abono.new(_inventario, ABONO)


func test_el_abono_es_un_item_con_valor_nutritivo_de_los_datos() -> void:
	assert_eq(ABONO.id, "abono")
	assert_not_null(ABONO.icono)
	assert_between(ABONO.nutrientes_aportados, 0.0, 1.0)
	assert_gt(ABONO.nutrientes_aportados, 0.0)


func test_tiene_nombre_e_icono() -> void:
	assert_eq(_herramienta.nombre, "Abono")
	assert_not_null(_herramienta.icono)


func test_abonar_sube_los_nutrientes_segun_los_datos_y_gasta_un_abono() -> void:
	assert_true(_herramienta.usar(_parcela))
	assert_almost_eq(_parcela.nutrientes, ABONO.nutrientes_aportados, 0.001)
	assert_eq(_inventario.cantidad_de(ABONO), ABONOS_DISPONIBLES - Abono.ABONOS_POR_USO)


func test_sin_abonos_en_el_inventario_no_hace_nada() -> void:
	var vacia := Abono.new(Inventario.new(), ABONO)
	assert_false(vacia.usar(_parcela))
	assert_eq(_parcela.nutrientes, 0.0)


func test_en_una_parcela_sin_preparar_no_gasta_el_abono() -> void:
	assert_false(_herramienta.usar(Parcela.new()))
	assert_eq(_inventario.cantidad_de(ABONO), ABONOS_DISPONIBLES)


func test_con_los_nutrientes_llenos_no_gasta_el_abono() -> void:
	_parcela.nutrientes = 1.0
	assert_false(_herramienta.usar(_parcela))
	assert_eq(_inventario.cantidad_de(ABONO), ABONOS_DISPONIBLES)


func test_los_nutrientes_no_pasan_de_uno() -> void:
	_herramienta.usar(_parcela)
	_herramienta.usar(_parcela)
	assert_lte(_parcela.nutrientes, 1.0)


func test_la_tecla_5_selecciona_la_quinta_herramienta() -> void:
	assert_true(InputMap.has_action("herramienta_5"))
	var teclas: Array[int] = []
	for evento in InputMap.action_get_events("herramienta_5"):
		if evento is InputEventKey:
			teclas.append((evento as InputEventKey).physical_keycode)
	assert_true(teclas.has(KEY_5))


func test_la_partida_nueva_empieza_con_los_abonos_iniciales() -> void:
	EstadoJuego.nueva_partida()
	assert_eq(EstadoJuego.inventario.cantidad_de(ABONO), EstadoJuego.ABONOS_INICIALES)
