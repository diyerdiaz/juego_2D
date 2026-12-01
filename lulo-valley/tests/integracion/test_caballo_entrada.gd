extends GutTest

const ESCENA_CABALLO: PackedScene = preload("res://scenes/entidades/caballo.tscn")
const ESCENA_JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")

var _caballo: Caballo
var _jugador: Jugador


func _preparar(caballo_primero: bool) -> void:
	_caballo = ESCENA_CABALLO.instantiate() as Caballo
	_caballo.vagar = false
	_jugador = ESCENA_JUGADOR.instantiate() as Jugador
	_jugador.position = Vector2(-40, 0)
	if caballo_primero:
		add_child_autofree(_caballo)
		add_child_autofree(_jugador)
	else:
		add_child_autofree(_jugador)
		add_child_autofree(_caballo)
	_jugador.mirar_hacia(Vector2.RIGHT)
	await wait_physics_frames(3)


func _pulsar_interactuar() -> void:
	var evento := InputEventAction.new()
	evento.action = &"interactuar"
	evento.pressed = true
	get_viewport().push_input(evento)
	await wait_physics_frames(2)


func _comprobar_ciclo() -> void:
	await _pulsar_interactuar()
	assert_true(_caballo.tiene_jinete(), "E monta y no desmonta en el mismo evento")
	await wait_physics_frames(2)
	await _pulsar_interactuar()
	assert_false(_caballo.tiene_jinete(), "E desmonta y no vuelve a montar")
	assert_false(_jugador.esta_entregado())


func test_e_monta_y_desmonta_con_el_caballo_antes_en_el_arbol() -> void:
	await _preparar(true)
	await _comprobar_ciclo()


func test_e_monta_y_desmonta_con_el_jugador_antes_en_el_arbol() -> void:
	await _preparar(false)
	await _comprobar_ciclo()
