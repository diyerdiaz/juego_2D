extends GutTest
## El coro canta un verso a la vez: cada verso lo canta una voz distinta por turnos.

var _coro: CoroNovena


func before_each() -> void:
	_coro = CoroNovena.new(3, PackedStringArray(["uno", "dos", "tres", "cuatro"]))


func test_empieza_en_el_primer_verso_con_la_primera_voz() -> void:
	assert_eq(_coro.total(), 4)
	assert_eq(_coro.indice(), 0)
	assert_eq(_coro.verso_actual(), "uno")
	assert_eq(_coro.cantante_actual(), 0)
	assert_false(_coro.terminado())


func test_avanzar_pasa_al_siguiente_verso_y_a_la_siguiente_voz() -> void:
	_coro.avanzar()
	assert_eq(_coro.verso_actual(), "dos")
	assert_eq(_coro.cantante_actual(), 1)


func test_las_voces_dan_la_vuelta() -> void:
	for _vuelta in 3:
		_coro.avanzar()
	assert_eq(_coro.verso_actual(), "cuatro")
	assert_eq(_coro.cantante_actual(), 0)


func test_al_pasar_el_ultimo_verso_termina() -> void:
	for _vuelta in 4:
		_coro.avanzar()
	assert_true(_coro.terminado())
	assert_eq(_coro.verso_actual(), "")
	assert_eq(_coro.cantante_actual(), CoroNovena.NINGUNA)


func test_avanzar_de_mas_no_pasa_del_final() -> void:
	for _vuelta in 10:
		_coro.avanzar()
	assert_eq(_coro.indice(), 4)


func test_sin_cantantes_o_sin_versos_no_es_valido_y_ya_termino() -> void:
	var sin_voces := CoroNovena.new(0, PackedStringArray(["uno"]))
	var sin_versos := CoroNovena.new(2, PackedStringArray())
	assert_true(_coro.es_valido())
	assert_false(sin_voces.es_valido())
	assert_false(sin_versos.es_valido())
	assert_true(sin_voces.terminado())
	assert_true(sin_versos.terminado())
	assert_eq(sin_voces.cantante_actual(), CoroNovena.NINGUNA)
