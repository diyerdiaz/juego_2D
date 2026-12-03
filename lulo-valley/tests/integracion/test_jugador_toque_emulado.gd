extends GutTest
## El ratón emulado por un toque en el mundo no debe usar la herramienta; el ratón real sí.

const ESCENA_JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")
const ESCENA_PARCELA: PackedScene = preload("res://scenes/agricultura/parcela.tscn")

var _jugador: Jugador
var _vista: ParcelaVista


func before_each() -> void:
	_vista = ESCENA_PARCELA.instantiate() as ParcelaVista
	_vista.position = Vector2(16, 16)
	add_child_autofree(_vista)
	_jugador = ESCENA_JUGADOR.instantiate() as Jugador
	_jugador.position = Vector2(-8, 16)
	add_child_autofree(_jugador)
	_jugador.configurar_selector(
		FabricaSelectorHerramientas.crear(InventarioDePrueba.con_semillas())
	)
	_jugador.mirar_hacia(Vector2.RIGHT)
	await wait_physics_frames(3)


func after_each() -> void:
	Input.action_release("usar_herramienta")


func _clic(dispositivo: int) -> void:
	var evento := InputEventMouseButton.new()
	evento.button_index = MOUSE_BUTTON_LEFT
	evento.pressed = true
	evento.device = dispositivo
	Input.parse_input_event(evento)
	await wait_physics_frames(2)


func test_un_clic_emulado_por_toque_no_usa_la_herramienta() -> void:
	await _clic(InputEvent.DEVICE_ID_EMULATION)
	assert_eq(_vista.parcela.suelo, Parcela.Suelo.SIN_PREPARAR)


func test_un_clic_real_del_raton_usa_la_herramienta() -> void:
	await _clic(0)
	assert_eq(_vista.parcela.suelo, Parcela.Suelo.PREPARADA)
