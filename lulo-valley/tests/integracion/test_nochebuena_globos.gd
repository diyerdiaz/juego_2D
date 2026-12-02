extends BaseTestNochebuena

const VISIBLE: float = 0.05
const TIEMPO_MINIMO_PARA_LEER: float = 2.5

var _vistas: Dictionary = {}


func before_each() -> void:
	super.before_each()
	_vistas = {}


func _rectangulos_visibles() -> Array[Rect2]:
	var rectangulos: Array[Rect2] = []
	for elfo: Elfo in evento.elfos:
		var globo: GloboDialogo = elfo.globo_actual()
		if globo != null and globo.modulate.a > VISIBLE:
			rectangulos.append((globo.get_node("Panel") as Control).get_global_rect())
	return rectangulos


func _hay_globos_cruzados() -> bool:
	var rectangulos: Array[Rect2] = _rectangulos_visibles()
	for i in rectangulos.size():
		for j in range(i + 1, rectangulos.size()):
			if rectangulos[i].intersects(rectangulos[j]):
				return true
	return false


func test_el_tiempo_para_leer_cada_frase_es_de_2_5_segundos_o_mas() -> void:
	var nuevo := ESCENA.instantiate() as EventoNochebuena
	assert_gte(nuevo.duracion_minima_globo, TIEMPO_MINIMO_PARA_LEER)
	nuevo.free()


func test_nunca_hay_dos_globos_de_elfos_visibles_que_se_tapen() -> void:
	await llegar_a_la_persecucion()
	recuperar(TEXTOS.cantidad_regalos)
	llegar_el_amanecer()
	var cruces: Array[int] = [0]
	var vistos: Array[int] = [0]
	await wait_until(func() -> bool: return _muestrear(cruces, vistos), ESPERA)
	assert_eq(cruces[0], 0, "hubo globos que se tapaban")
	assert_gte(vistos[0], 4, "se vieron las cuatro frases")


func _muestrear(cruces: Array[int], vistos: Array[int]) -> bool:
	if _hay_globos_cruzados():
		cruces[0] += 1
	vistos[0] = maxi(vistos[0], _frases_distintas_vistas())
	return evento.esta_terminando()


func _frases_distintas_vistas() -> int:
	for elfo: Elfo in evento.elfos:
		var globo: GloboDialogo = elfo.globo_actual()
		if globo != null:
			_vistas[globo.texto()] = true
	return _vistas.size()
