extends GutTest

const ESCENA: PackedScene = preload("res://scenes/agricultura/parcela.tscn")
const SECA: Texture2D = preload("res://assets/sprites/tierra_preparada_seca.png")
const HUMEDA: Texture2D = preload("res://assets/sprites/tierra_preparada_humeda.png")
const LULO: DatosCultivo = preload("res://datos/cultivos/lulo.tres")
const SIN_PREPARAR: Texture2D = preload("res://assets/sprites/tierra_sin_preparar.png")

var _vista: ParcelaVista
var _suelo: Sprite2D
var _planta: Sprite2D


func before_each() -> void:
	_vista = ESCENA.instantiate() as ParcelaVista
	add_child_autofree(_vista)
	_suelo = _vista.get_node("Suelo") as Sprite2D
	_planta = _vista.get_node("Planta") as Sprite2D


func _lista_para_regar() -> void:
	_vista.recibir_herramienta(Azada.new())


func test_configuracion_de_fisica_y_grupo() -> void:
	assert_true(_vista.is_in_group("parcelas"))
	assert_true(_vista.get_collision_layer_value(3))
	var forma := _vista.get_node("CollisionShape2D") as CollisionShape2D
	assert_eq((forma.shape as RectangleShape2D).size, Vector2(32, 32))


func test_empieza_sin_preparar() -> void:
	assert_eq(_suelo.texture, SIN_PREPARAR)
	assert_false(_planta.visible)


func test_el_resaltado_empieza_oculto_y_se_activa() -> void:
	var resaltado := _vista.get_node("Resaltado") as Sprite2D
	assert_false(resaltado.visible)
	_vista.resaltar(true)
	assert_true(resaltado.visible)
	_vista.resaltar(false)
	assert_false(resaltado.visible)


func test_preparar_muestra_tierra_seca() -> void:
	_lista_para_regar()
	assert_eq(_suelo.texture, SECA)


func test_regar_cambia_la_textura_del_suelo_a_humeda() -> void:
	_lista_para_regar()
	assert_true(_vista.recibir_herramienta(Regadera.new()))
	assert_eq(_suelo.texture, HUMEDA)


func test_avanzar_el_dia_vuelve_a_secar_el_suelo() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(Regadera.new())
	BusEventos.dia_cambiado.emit()
	assert_eq(_suelo.texture, SECA)


func test_recibir_herramienta_invalida_devuelve_false() -> void:
	assert_false(_vista.recibir_herramienta(Regadera.new()))


func test_la_planta_cambia_de_sprite_segun_la_etapa() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(BolsaSemillas.new(LULO, InventarioDePrueba.con_semillas()))
	assert_true(_planta.visible)
	var textura_semilla: Texture2D = _planta.texture
	_vista.recibir_herramienta(Regadera.new())
	BusEventos.dia_cambiado.emit()
	assert_ne(_planta.texture, textura_semilla, "germinación distinta de semilla")


func test_el_dia_avanza_solo_en_parcelas_regadas() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(BolsaSemillas.new(LULO, InventarioDePrueba.con_semillas()))
	BusEventos.dia_cambiado.emit()
	assert_eq(_vista.parcela.etapa, Parcela.Etapa.SEMBRADA)
	_vista.recibir_herramienta(Regadera.new())
	BusEventos.dia_cambiado.emit()
	assert_eq(_vista.parcela.etapa, Parcela.Etapa.GERMINACION)


func test_fuera_del_arbol_ya_no_avanza_con_el_dia() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(BolsaSemillas.new(LULO, InventarioDePrueba.con_semillas()))
	_vista.recibir_herramienta(Regadera.new())
	remove_child(_vista)
	BusEventos.dia_cambiado.emit()
	assert_eq(_vista.parcela.etapa, Parcela.Etapa.SEMBRADA)
	add_child(_vista)
	BusEventos.dia_cambiado.emit()
	assert_eq(_vista.parcela.etapa, Parcela.Etapa.GERMINACION)


func _textos_flotantes() -> Array[TextoFlotante]:
	var textos: Array[TextoFlotante] = []
	for hijo in _vista.get_children():
		if hijo is TextoFlotante:
			textos.append(hijo as TextoFlotante)
	return textos


func _madurar() -> void:
	_vista.parcela.etapa = Parcela.Etapa.LISTA_PARA_COSECHA
	_vista.parcela.cultivo = LULO


func test_al_cosechar_aparece_el_texto_flotante_sobre_la_parcela() -> void:
	_madurar()
	assert_true(_vista.recibir_herramienta(Canasta.new(InventarioDePrueba.con_semillas())))
	var textos := _textos_flotantes()
	assert_eq(textos.size(), 1)
	assert_eq(textos[0].texto(), "+3 lulo")


func test_sin_cosecha_no_hay_texto_flotante() -> void:
	_madurar()
	var lleno := Inventario.new(1)
	lleno.agregar(LULO.item_semilla, 1)
	_vista.recibir_herramienta(Canasta.new(lleno))
	assert_eq(_textos_flotantes().size(), 0)


func test_la_planta_cosechada_muestra_el_sprite_de_fructificacion() -> void:
	_madurar()
	_vista.recibir_herramienta(Canasta.new(InventarioDePrueba.con_semillas()))
	assert_eq(_planta.texture, load("res://assets/sprites/lulo_fructificacion.png"))
