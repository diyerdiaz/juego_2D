extends GutTest

var _lulo: DatosCultivo


func before_each() -> void:
	_lulo = load("res://datos/cultivos/lulo.tres") as DatosCultivo


func _madura() -> Parcela:
	var p := Parcela.new()
	p.preparar()
	p.sembrar(_lulo)
	var dias: int = 0
	while p.etapa != Parcela.Etapa.LISTA_PARA_COSECHA and dias < 50:
		p.regar()
		p.avanzar_dia()
		dias += 1
	return p


func test_cosechar_en_lista_para_cosecha_devuelve_el_rendimiento() -> void:
	var p := _madura()
	assert_true(p.puede_cosechar())
	assert_eq(p.cosechar(), 3)


func test_tras_cosechar_vuelve_a_fructificacion_con_dias_en_cero() -> void:
	var p := _madura()
	p.cosechar()
	assert_eq(p.etapa, Parcela.Etapa.FRUCTIFICACION)
	assert_eq(p.dias_en_etapa, 0)
	assert_eq(p.cultivo, _lulo, "la planta sigue en la parcela")
	assert_false(p.puede_cosechar())


func test_cosechar_sin_madurar_devuelve_0_y_no_cambia_nada() -> void:
	var etapas_inmaduras: Array[Parcela.Etapa] = [
		Parcela.Etapa.SIN_PREPARAR,
		Parcela.Etapa.PREPARADA,
		Parcela.Etapa.SEMBRADA,
		Parcela.Etapa.FRUCTIFICACION,
	]
	for etapa in etapas_inmaduras:
		var p := Parcela.new()
		p.etapa = etapa
		p.cultivo = _lulo
		p.dias_en_etapa = 1
		watch_signals(p)
		assert_false(p.puede_cosechar())
		assert_eq(p.cosechar(), 0)
		assert_eq(p.etapa, etapa)
		assert_eq(p.dias_en_etapa, 1)
		assert_signal_not_emitted(p, "cambiada")


func test_cosechar_emite_cambiada() -> void:
	var p := _madura()
	watch_signals(p)
	p.cosechar()
	assert_signal_emit_count(p, "cambiada", 1)


func test_la_planta_vuelve_a_dar_fruto_con_riego() -> void:
	var p := _madura()
	p.cosechar()
	var dias_de_fructificacion: int = _lulo.dias_por_etapa[4]
	for i in dias_de_fructificacion:
		assert_ne(p.etapa, Parcela.Etapa.LISTA_PARA_COSECHA)
		p.regar()
		p.avanzar_dia()
	assert_eq(p.etapa, Parcela.Etapa.LISTA_PARA_COSECHA)
	assert_eq(p.cosechar(), 3, "segunda cosecha")


func test_sin_riego_no_vuelve_a_dar_fruto() -> void:
	var p := _madura()
	p.cosechar()
	for i in 10:
		p.avanzar_dia()
	assert_eq(p.etapa, Parcela.Etapa.FRUCTIFICACION)


func test_cosechar_emite_cosechada_con_el_cultivo_y_la_cantidad() -> void:
	var p := _madura()
	watch_signals(p)
	p.cosechar()
	assert_signal_emitted_with_parameters(p, "cosechada", [_lulo, 3])


func test_cosechar_sin_madurar_no_emite_cosechada() -> void:
	var p := Parcela.new()
	watch_signals(p)
	p.cosechar()
	assert_signal_not_emitted(p, "cosechada")


func test_no_siembra_un_cultivo_con_etapa_tras_cosecha_fuera_de_rango() -> void:
	var fuera_de_rango: Array[int] = [
		Parcela.Etapa.PREPARADA,
		Parcela.Etapa.LISTA_PARA_COSECHA,
		99,
	]
	for etapa in fuera_de_rango:
		var cultivo := _lulo.duplicate() as DatosCultivo
		cultivo.etapa_tras_cosecha = etapa as Parcela.Etapa
		var p := Parcela.new()
		p.preparar()
		assert_false(p.sembrar(cultivo), "etapa %d" % etapa)
		assert_eq(p.etapa, Parcela.Etapa.PREPARADA)
