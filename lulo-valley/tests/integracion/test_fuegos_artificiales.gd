extends GutTest

const ESCENA: PackedScene = preload("res://scenes/efectos/fuegos_artificiales.tscn")
const DATOS_BASE: DatosFuegos = preload("res://datos/fuegos/fuegos_estandar.tres")
const ROJO: Color = Color(1, 0, 0, 1)

var _fuegos: FuegosArtificiales


func before_each() -> void:
	_fuegos = ESCENA.instantiate() as FuegosArtificiales
	_fuegos.datos = DATOS_BASE.duplicate() as DatosFuegos
	add_child_autofree(_fuegos)


func _chispas() -> Array[CPUParticles2D]:
	var encontradas: Array[CPUParticles2D] = []
	for nodo: Node in _fuegos.find_children("*", "CPUParticles2D", true, false):
		var particulas := nodo as CPUParticles2D
		if particulas.is_in_group(FuegosArtificiales.GRUPO_EXPLOSIONES):
			encontradas.append(particulas)
	return encontradas


func test_los_datos_por_defecto_son_validos() -> void:
	assert_true(DATOS_BASE.es_valido())


func test_unos_datos_sin_colores_o_sin_frecuencia_no_son_validos() -> void:
	var datos := DatosFuegos.new()
	datos.colores = PackedColorArray()
	assert_false(datos.es_valido())
	datos = DatosFuegos.new()
	datos.cohetes_por_segundo = 0.0
	assert_false(datos.es_valido())


func test_una_explosion_emite_chispas_del_color_y_cantidad_de_los_datos() -> void:
	_fuegos.explotar_en(Vector2(10, -40), ROJO)
	var chispas: Array[CPUParticles2D] = _chispas()
	assert_eq(chispas.size(), 1)
	assert_true(chispas[0].emitting, "las chispas están saliendo")
	assert_true(chispas[0].one_shot)
	assert_eq(chispas[0].amount, _fuegos.datos.chispas_por_explosion)
	assert_eq(chispas[0].color, ROJO)
	assert_eq(_fuegos.explosiones, 1)


func test_la_explosion_ocurre_donde_se_pidio() -> void:
	_fuegos.explotar_en(Vector2(33, -44), ROJO)
	assert_eq(_chispas()[0].global_position, Vector2(33, -44))


func test_las_chispas_se_liberan_cuando_terminan() -> void:
	_fuegos.datos.vida_chispas = 0.1
	_fuegos.explotar_en(Vector2.ZERO, ROJO)
	var chispas: CPUParticles2D = _chispas()[0]
	await wait_for_signal(chispas.finished, 3.0)
	await wait_process_frames(2)
	assert_eq(_chispas().size(), 0)


func test_una_explosion_da_un_destello_breve() -> void:
	assert_eq(_fuegos.alfa_destello(), 0.0)
	_fuegos.explotar_en(Vector2.ZERO, ROJO)
	await wait_seconds(0.05)
	assert_gt(_fuegos.alfa_destello(), 0.0)
	await wait_seconds(_fuegos.datos.duracion_destello + 0.2)
	assert_eq(_fuegos.alfa_destello(), 0.0)


func test_un_cohete_sube_con_estela_y_explota_al_llegar() -> void:
	_fuegos.datos.duracion_vuelo = 0.1
	var cohete: Node2D = _fuegos.lanzar_cohete()
	assert_not_null(cohete)
	assert_eq(_fuegos.cohetes_lanzados, 1)
	var estela := cohete.get_node("Estela") as CPUParticles2D
	assert_true(estela.emitting)
	await wait_seconds(0.3)
	assert_eq(_fuegos.explosiones, 1)


func test_el_espectaculo_lanza_cohetes_segun_la_frecuencia() -> void:
	_fuegos.datos.cohetes_por_segundo = 2.0
	_fuegos.iniciar_espectaculo()
	_fuegos.avanzar(1.0)
	assert_eq(_fuegos.cohetes_lanzados, 2)
	_fuegos.avanzar(0.25)
	assert_eq(_fuegos.cohetes_lanzados, 2, "aún no toca el siguiente")
	_fuegos.avanzar(0.25)
	assert_eq(_fuegos.cohetes_lanzados, 3)


func test_sin_iniciar_o_tras_detener_no_se_lanza_nada() -> void:
	_fuegos.avanzar(5.0)
	assert_eq(_fuegos.cohetes_lanzados, 0)
	_fuegos.iniciar_espectaculo()
	_fuegos.detener()
	_fuegos.avanzar(5.0)
	assert_eq(_fuegos.cohetes_lanzados, 0)
	assert_false(_fuegos.activo)


func test_los_volcanes_echan_chispas_continuas_desde_el_suelo() -> void:
	var volcan: CPUParticles2D = _fuegos.lanzar_volcan(Vector2(0, 30))
	assert_true(volcan.emitting)
	assert_false(volcan.one_shot)
	assert_lt(volcan.direction.y, 0.0, "las chispas suben")


func test_al_iniciar_el_espectaculo_salen_los_volcanes_de_los_datos() -> void:
	_fuegos.datos.volcanes = 3
	_fuegos.iniciar_espectaculo()
	assert_eq(_fuegos.volcanes_encendidos, 3)


func test_los_colores_de_los_cohetes_salen_de_la_paleta() -> void:
	_fuegos.datos.colores = PackedColorArray([ROJO])
	_fuegos.datos.duracion_vuelo = 0.05
	_fuegos.lanzar_cohete()
	await wait_seconds(0.2)
	assert_eq(_chispas()[0].color, ROJO)


func test_el_texto_en_el_cielo_se_forma_y_se_desvanece() -> void:
	_fuegos.datos.duracion_texto = 0.2
	_fuegos.datos.duracion_formacion_texto = 0.1
	_fuegos.datos.duracion_desvanecido_texto = 0.1
	watch_signals(_fuegos)
	_fuegos.lanzar_texto_en_el_cielo("2027")
	assert_eq(_fuegos.texto_en_el_cielo(), "2027")
	await wait_seconds(0.15)
	assert_gt(_fuegos.alfa_texto(), 0.0, "el texto es visible")
	assert_true(_fuegos.chispas_del_texto_emitiendo(), "brilla con chispas")
	await wait_for_signal(_fuegos.texto_terminado, 3.0)
	assert_eq(_fuegos.alfa_texto(), 0.0, "se desvaneció")
	assert_false(_fuegos.chispas_del_texto_emitiendo())


func test_el_texto_va_en_una_capa_aparte_para_que_no_lo_oscurezca_la_noche() -> void:
	var etiqueta: Node = _fuegos.get_node("CapaPantalla/Cielo/TextoCielo")
	assert_true(etiqueta.get_parent().get_parent() is CanvasLayer)
	var capa_mundo: CanvasLayer = _fuegos.get_node("CapaMundo") as CanvasLayer
	assert_true(capa_mundo.follow_viewport_enabled, "las chispas siguen al mundo, sin tinte")


func test_las_particulas_del_cohete_y_las_explosiones_viven_en_la_capa_del_mundo() -> void:
	_fuegos.explotar_en(Vector2.ZERO, ROJO)
	assert_eq(_chispas()[0].get_parent(), _fuegos.get_node("CapaMundo"))
