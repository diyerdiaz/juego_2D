extends GutTest
## Colocación de las velitas: colores en ciclo y reloj de colocación.

const ESCENA: PackedScene = preload("res://scenes/eventos/velitas.tscn")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 7}

var _evento: EventoVelitas


func before_each() -> void:
	EstadoJuego.nueva_partida()
	_evento = ESCENA.instantiate() as EventoVelitas
	_evento.fecha = FECHA
	add_child_autofree(_evento)
	_evento.iniciar()


func after_each() -> void:
	EstadoJuego.nueva_partida()


func _colocar_todas() -> Array[Velita]:
	var colocadas: Array[Velita] = []
	var velita: Velita = _evento.colocar_siguiente()
	while velita != null:
		colocadas.append(velita)
		velita = _evento.colocar_siguiente()
	return colocadas


func test_los_colores_de_las_velitas_se_repiten_en_ciclo() -> void:
	var colocadas: Array[Velita] = _colocar_todas()
	for indice: int in colocadas.size():
		assert_eq(colocadas[indice].color_indice, indice % Velita.CANTIDAD_COLORES)


func test_al_colocar_la_ultima_se_detiene_el_reloj_de_colocacion() -> void:
	_colocar_todas()
	assert_true((_evento.get_node("TemporizadorVelitas") as Timer).is_stopped())
