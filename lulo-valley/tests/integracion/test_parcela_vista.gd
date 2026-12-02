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


func test_el_suelo_vuelve_a_verse_seco_al_bajar_el_agua_del_minimo() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(BolsaSemillas.new(LULO, InventarioDePrueba.con_semillas()))
	_vista.recibir_herramienta(Regadera.new())
	assert_eq(_suelo.texture, HUMEDA)
	_vista.parcela.agua = _vista.parcela.planta.etapa().agua_minima_para_crecer - 0.01
	_vista.parcela.cambiada.emit()
	assert_eq(_suelo.texture, SECA)


func test_recibir_herramienta_invalida_devuelve_false() -> void:
	assert_false(_vista.recibir_herramienta(Regadera.new()))


func test_la_planta_muestra_la_textura_de_su_etapa_segun_los_datos() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(BolsaSemillas.new(LULO, InventarioDePrueba.con_semillas()))
	assert_true(_planta.visible)
	for indice in LULO.etapas.size():
		_vista.parcela.planta.indice_etapa = indice
		_vista.parcela.cambiada.emit()
		assert_eq(_planta.texture, LULO.etapas[indice].textura, "etapa %d" % indice)


func test_la_planta_marchita_y_la_muerta_tienen_su_propio_aspecto() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(BolsaSemillas.new(LULO, InventarioDePrueba.con_semillas()))
	var etapa: Texture2D = _planta.texture
	_vista.parcela.planta.estado = Planta.Estado.MARCHITA
	_vista.parcela.cambiada.emit()
	assert_eq(_planta.texture, LULO.textura_marchita)
	assert_ne(_planta.texture, etapa)
	_vista.parcela.planta.estado = Planta.Estado.MUERTA
	_vista.parcela.cambiada.emit()
	assert_eq(_planta.texture, LULO.textura_muerta)


func test_el_dia_hace_crecer_la_planta_regada_y_marchita_la_descuidada() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(BolsaSemillas.new(LULO, InventarioDePrueba.con_semillas()))
	BusEventos.dia_cambiado.emit()
	assert_eq(_vista.parcela.planta.dias_en_etapa, 0)
	assert_lt(_vista.parcela.planta.salud, LULO.reglas_salud.salud_maxima)
	_vista.recibir_herramienta(Regadera.new())
	BusEventos.dia_cambiado.emit()
	assert_gt(_vista.parcela.planta.indice_etapa + _vista.parcela.planta.dias_en_etapa, 0)


func test_fuera_del_arbol_ya_no_avanza_con_el_dia() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(BolsaSemillas.new(LULO, InventarioDePrueba.con_semillas()))
	_vista.recibir_herramienta(Regadera.new())
	remove_child(_vista)
	BusEventos.dia_cambiado.emit()
	assert_eq(_vista.parcela.planta.edad_dias, 0)
	add_child(_vista)
	BusEventos.dia_cambiado.emit()
	assert_eq(_vista.parcela.planta.edad_dias, 1)


func test_una_parcela_bajo_un_campo_desactivado_tampoco_avanza() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(BolsaSemillas.new(LULO, InventarioDePrueba.con_semillas()))
	_vista.recibir_herramienta(Regadera.new())
	var campo := Node2D.new()
	add_child_autofree(campo)
	remove_child(_vista)
	campo.add_child(_vista)
	campo.process_mode = Node.PROCESS_MODE_DISABLED
	BusEventos.dia_cambiado.emit()
	assert_eq(_vista.parcela.planta.edad_dias, 0)


func test_una_parcela_desactivada_no_avanza_con_el_dia_y_conserva_su_estado() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(BolsaSemillas.new(LULO, InventarioDePrueba.con_semillas()))
	_vista.recibir_herramienta(Regadera.new())
	var agua: float = _vista.parcela.agua
	_vista.process_mode = Node.PROCESS_MODE_DISABLED
	BusEventos.dia_cambiado.emit()
	assert_eq(_vista.parcela.planta.edad_dias, 0, "no envejece mientras está oculta")
	assert_eq(_vista.parcela.agua, agua, "no gasta agua mientras está oculta")
	_vista.process_mode = Node.PROCESS_MODE_INHERIT
	BusEventos.dia_cambiado.emit()
	assert_eq(_vista.parcela.planta.edad_dias, 1)


func _textos_flotantes() -> Array[TextoFlotante]:
	var textos: Array[TextoFlotante] = []
	for hijo in _vista.get_children():
		if hijo is TextoFlotante:
			textos.append(hijo as TextoFlotante)
	return textos


func _madurar() -> void:
	_vista.parcela.preparar()
	_vista.parcela.sembrar(LULO)
	_vista.parcela.planta.indice_etapa = LULO.etapas.size() - 1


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


func test_la_planta_cosechada_muestra_la_textura_de_la_etapa_tras_la_cosecha() -> void:
	_madurar()
	_vista.recibir_herramienta(Canasta.new(InventarioDePrueba.con_semillas()))
	assert_eq(_planta.texture, LULO.etapas[LULO.indice_etapa_tras_cosecha].textura)


func test_azada_sobre_planta_muerta_la_quita_de_la_vista() -> void:
	_lista_para_regar()
	_vista.recibir_herramienta(BolsaSemillas.new(LULO, InventarioDePrueba.con_semillas()))
	_vista.parcela.planta.estado = Planta.Estado.MUERTA
	_vista.parcela.cambiada.emit()
	assert_true(_planta.visible)
	assert_true(_vista.recibir_herramienta(Azada.new()))
	assert_false(_planta.visible)
