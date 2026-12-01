extends GutTest

const ESCENA_HUD: PackedScene = preload("res://scenes/ui/hud.tscn")

var _hud: Hud
var _calendario: Calendario


func before_each() -> void:
	_calendario = Calendario.new()
	_hud = ESCENA_HUD.instantiate() as Hud
	add_child_autofree(_hud)
	_hud.configurar_calendario(_calendario)


func _texto() -> String:
	return (_hud.get_node("%EtiquetaCalendario") as Label).text


func test_muestra_dia_hora_y_temporada() -> void:
	assert_eq(_texto(), "Día 1 · 06:00 · Lluvias")


func test_se_actualiza_cuando_cambia_el_minuto() -> void:
	_calendario.avanzar(85.0)
	assert_eq(_texto(), "Día 1 · 07:25 · Lluvias")


func test_se_actualiza_al_cambiar_el_dia() -> void:
	_calendario.avanzar(300.0)
	_calendario.dormir()
	assert_eq(_texto(), "Día 2 · 06:00 · Lluvias")


func test_muestra_la_temporada_seca() -> void:
	for i in 14:
		_calendario.dormir()
	assert_eq(_texto(), "Día 15 · 06:00 · Seca")


func test_reconfigurar_con_otro_calendario_deja_de_escuchar_al_anterior() -> void:
	var nuevo := Calendario.new()
	_hud.configurar_calendario(nuevo)
	_calendario.dormir()
	assert_eq(_texto(), "Día 1 · 06:00 · Lluvias")
	nuevo.dormir()
	assert_eq(_texto(), "Día 2 · 06:00 · Lluvias")
