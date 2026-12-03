extends GutTest
## Avance de José y María por la ruta: se detienen mientras un Gruñón los amenaza y siguen
## cuando ya no queda ninguno. Los Gruñones salen en hitos del recorrido.

const LONGITUD: float = 100.0
const VELOCIDAD: float = 10.0
const REZAGO: float = 20.0

var _escolta: EscoltaNovena


func before_each() -> void:
	_escolta = EscoltaNovena.new(LONGITUD, VELOCIDAD, REZAGO, PackedFloat32Array([0.25, 0.5]))


func test_al_empezar_caminan_sin_amenazas() -> void:
	assert_eq(_escolta.fase(), EscoltaNovena.Fase.CAMINANDO)
	assert_eq(_escolta.distancia_de_jose(), 0.0)
	assert_eq(_escolta.distancia_de_maria(), 0.0)
	assert_eq(_escolta.amenazas(), 0)
	assert_false(_escolta.llegaron())


func test_avanzar_mueve_segun_velocidad_y_tiempo() -> void:
	assert_eq(_escolta.avanzar(2.0), 20.0)
	assert_eq(_escolta.distancia_de_jose(), 20.0)


func test_maria_va_detras_de_jose_por_el_rezago() -> void:
	_escolta.avanzar(5.0)
	assert_eq(_escolta.distancia_de_jose(), 50.0)
	assert_eq(_escolta.distancia_de_maria(), 30.0)


func test_maria_no_sale_del_inicio_hasta_pasar_el_rezago() -> void:
	_escolta.avanzar(1.0)
	assert_eq(_escolta.distancia_de_maria(), 0.0)


func test_un_grunon_que_los_alcanza_los_detiene_y_los_asusta() -> void:
	_escolta.avanzar(1.0)
	_escolta.amenazar()
	assert_eq(_escolta.fase(), EscoltaNovena.Fase.ASUSTADOS)
	assert_eq(_escolta.avanzar(3.0), 0.0)
	assert_eq(_escolta.distancia_de_jose(), 10.0)


func test_siguen_asustados_mientras_quede_algun_grunon() -> void:
	_escolta.amenazar()
	_escolta.amenazar()
	_escolta.amenaza_terminada()
	assert_eq(_escolta.amenazas(), 1)
	assert_eq(_escolta.fase(), EscoltaNovena.Fase.ASUSTADOS)
	assert_eq(_escolta.avanzar(1.0), 0.0)


func test_al_atrapar_al_ultimo_grunon_siguen_caminando() -> void:
	_escolta.amenazar()
	_escolta.amenaza_terminada()
	assert_eq(_escolta.fase(), EscoltaNovena.Fase.CAMINANDO)
	assert_eq(_escolta.avanzar(1.0), 10.0)


func test_las_amenazas_terminadas_de_mas_no_bajan_de_cero() -> void:
	_escolta.amenaza_terminada()
	assert_eq(_escolta.amenazas(), 0)
	_escolta.amenazar()
	assert_eq(_escolta.amenazas(), 1)


func test_llegan_cuando_maria_alcanza_el_final() -> void:
	_escolta.avanzar(11.9)
	assert_false(_escolta.llegaron())
	_escolta.avanzar(0.2)
	assert_true(_escolta.llegaron())
	assert_eq(_escolta.fase(), EscoltaNovena.Fase.LLEGARON)
	assert_eq(_escolta.distancia_de_jose(), LONGITUD)
	assert_eq(_escolta.distancia_de_maria(), LONGITUD)


func test_al_llegar_ya_no_avanzan_ni_se_asustan() -> void:
	_escolta.avanzar(100.0)
	assert_eq(_escolta.avanzar(5.0), 0.0)
	_escolta.amenazar()
	assert_eq(_escolta.amenazas(), 0)
	assert_eq(_escolta.fase(), EscoltaNovena.Fase.LLEGARON)


func test_el_avance_no_pasa_del_final_de_maria() -> void:
	assert_eq(_escolta.avanzar(100.0), LONGITUD + REZAGO)


func test_un_tiempo_negativo_no_hace_retroceder() -> void:
	_escolta.avanzar(2.0)
	assert_eq(_escolta.avanzar(-5.0), 0.0)
	assert_eq(_escolta.distancia_de_jose(), 20.0)


func test_el_progreso_va_de_cero_a_uno_segun_jose() -> void:
	assert_eq(_escolta.progreso(), 0.0)
	_escolta.avanzar(5.0)
	assert_eq(_escolta.progreso(), 0.5)
	_escolta.avanzar(100.0)
	assert_eq(_escolta.progreso(), 1.0)


func test_los_hitos_se_toman_una_sola_vez_al_cruzarlos() -> void:
	assert_eq(_escolta.tomar_hitos(), 0)
	_escolta.avanzar(2.6)
	assert_eq(_escolta.tomar_hitos(), 1)
	assert_eq(_escolta.tomar_hitos(), 0)
	_escolta.avanzar(2.5)
	assert_eq(_escolta.tomar_hitos(), 1)
	assert_eq(_escolta.hitos_totales(), 2)


func test_un_salto_grande_toma_varios_hitos_juntos() -> void:
	_escolta.avanzar(9.0)
	assert_eq(_escolta.tomar_hitos(), 2)


func test_sin_hitos_nunca_salen_grunones() -> void:
	var sin_hitos := EscoltaNovena.new(LONGITUD, VELOCIDAD, 0.0, PackedFloat32Array())
	sin_hitos.avanzar(50.0)
	assert_eq(sin_hitos.tomar_hitos(), 0)
	assert_eq(sin_hitos.hitos_totales(), 0)


func test_una_longitud_o_velocidad_invalida_no_es_valida() -> void:
	assert_true(_escolta.es_valida())
	assert_false(EscoltaNovena.new(0.0, VELOCIDAD, 0.0, PackedFloat32Array()).es_valida())
	assert_false(EscoltaNovena.new(LONGITUD, 0.0, 0.0, PackedFloat32Array()).es_valida())
	assert_false(EscoltaNovena.new(LONGITUD, VELOCIDAD, -1.0, PackedFloat32Array()).es_valida())
	assert_false(EscoltaNovena.new(LONGITUD, VELOCIDAD, 0.0, PackedFloat32Array([1.5])).es_valida())
