extends BaseTestNochebuena

const LADO_BALDOSA: int = 32
const MARGEN_PORTON: float = 8.0

var _cerramiento: Cerramiento
var _corral: Rect2
var _porton: Rect2
var _paso_libre: Rect2
var _datos_ficha: DatosEventoFestivo


func before_each() -> void:
	super.before_each()
	var granja := (load("res://scenes/mundo/granja.tscn") as PackedScene).instantiate()
	add_child_autofree(granja)
	_cerramiento = granja.get_node("Cerramiento") as Cerramiento
	_datos_ficha = RegistroEventos.buscar(&"nochebuena")
	var area: Rect2i = _cerramiento.area
	_corral = Rect2(Vector2(area.position * LADO_BALDOSA), Vector2(area.size * LADO_BALDOSA))
	_porton = _rectangulo_del_porton()
	_paso_libre = _porton.grow(-MARGEN_PORTON)
	evento.position = _datos_ficha.posicion


func _rectangulo_del_porton() -> Rect2:
	var rectangulo := Rect2()
	for baldosa: Vector2i in _cerramiento.baldosas_porton():
		var celda := Rect2(Vector2(baldosa * LADO_BALDOSA), Vector2(LADO_BALDOSA, LADO_BALDOSA))
		rectangulo = celda if rectangulo.size == Vector2.ZERO else rectangulo.merge(celda)
	return rectangulo


func _a_global(punto: Vector2) -> Vector2:
	return _datos_ficha.posicion + punto


func test_la_ruta_empieza_fuera_de_la_cerca_y_va_derecha_al_porton() -> void:
	var ruta: PackedVector2Array = evento.ruta_elfos
	assert_gte(ruta.size(), 2)
	assert_false(_corral.has_point(_a_global(ruta[0])), "empieza fuera del corral")
	assert_gt(_a_global(ruta[0]).x, _corral.end.x, "llegan por el lado derecho")
	assert_true(_corral.has_point(_a_global(ruta[1])), "el segundo punto ya está dentro")
	var tramo: Array[Vector2] = [_a_global(ruta[0]), _a_global(ruta[1])]
	for punto: Vector2 in tramo:
		assert_between(punto.y, _paso_libre.position.y, _paso_libre.end.y, "por el portón")


func test_los_destinos_de_los_elfos_estan_dentro_del_corral() -> void:
	for punto: Vector2 in evento.celebracion.posiciones:
		assert_true(_corral.has_point(_a_global(punto)), "%s" % punto)


func test_los_elfos_no_cruzan_la_cerca_al_entrar_ni_al_salir() -> void:
	await llegar_a_la_persecucion()
	recuperar(TEXTOS.cantidad_regalos)
	llegar_el_amanecer()
	var fuera_de_ruta: Array[Vector2] = []
	await wait_until(func() -> bool: return _muestrear(fuera_de_ruta), ESPERA)
	assert_true(fuera_de_ruta.is_empty(), "cruzaron la cerca en %s" % [fuera_de_ruta])


func _muestrear(infracciones: Array[Vector2]) -> bool:
	for elfo: Elfo in evento.elfos:
		var global: Vector2 = _a_global(elfo.position)
		var fuera: bool = global.x > _corral.end.x
		if fuera and (global.y < _paso_libre.position.y or global.y > _paso_libre.end.y):
			infracciones.append(global)
		if global.x < _corral.position.x:
			infracciones.append(global)
	return evento.esta_terminando()


func test_la_zona_de_los_grunones_queda_dentro_del_corral() -> void:
	var zona: Rect2 = evento.zona_grunones
	var global := Rect2(_a_global(zona.position), zona.size)
	assert_true(_corral.encloses(global), "zona %s fuera del corral %s" % [global, _corral])


func test_los_grunones_entran_por_el_porton_sin_cruzar_la_cerca() -> void:
	for entrada: Vector2 in evento.puntos_entrada_grunones:
		assert_gt(_a_global(entrada).x, _corral.end.x, "entran por el lado derecho")
		for regalo: Vector2 in evento.puntos_regalos:
			var y_en_la_cerca: float = _y_al_cruzar_la_cerca(entrada, regalo)
			assert_between(y_en_la_cerca, _paso_libre.position.y, _paso_libre.end.y, "%s" % entrada)


func test_los_grunones_escapan_por_el_porton_sin_cruzar_la_cerca() -> void:
	var ruta: PackedVector2Array = evento.ruta_escape_grunones
	assert_gte(ruta.size(), 2)
	assert_true(_corral.has_point(_a_global(ruta[0])), "primero hacia el portón, por dentro")
	assert_false(_corral.has_point(_a_global(ruta[ruta.size() - 1])), "y sale por el lado derecho")
	for punto: Vector2 in ruta:
		assert_between(_a_global(punto).y, _paso_libre.position.y, _paso_libre.end.y, "%s" % punto)


## Altura global a la que el tramo (local) de `desde` a `hasta` pasa por la línea de la cerca.
func _y_al_cruzar_la_cerca(desde: Vector2, hasta: Vector2) -> float:
	var a: Vector2 = _a_global(desde)
	var b: Vector2 = _a_global(hasta)
	var avance: float = (_corral.end.x - a.x) / (b.x - a.x)
	return lerpf(a.y, b.y, avance)
