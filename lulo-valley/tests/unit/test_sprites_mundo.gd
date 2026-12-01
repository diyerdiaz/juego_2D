extends GutTest

const CARPETA: String = "res://assets/sprites/"
const TAMANOS: Dictionary[String, Vector2] = {
	"cerca_horizontal": Vector2(32, 32),
	"cerca_vertical": Vector2(32, 32),
	"cerca_esquina": Vector2(32, 32),
	"porton_abierto": Vector2(32, 32),
	"sendero": Vector2(32, 32),
	"arbol": Vector2(32, 64),
	"arbol_2": Vector2(32, 64),
	"arbusto": Vector2(32, 32),
	"roca": Vector2(32, 32),
}


func _imagen(nombre: String) -> Image:
	return (load(CARPETA + nombre + ".png") as Texture2D).get_image()


func test_existen_los_sprites_del_mundo_con_su_tamano() -> void:
	for nombre: String in TAMANOS:
		var textura := load(CARPETA + nombre + ".png") as Texture2D
		assert_not_null(textura, "falta %s.png" % nombre)
		if textura != null:
			assert_eq(textura.get_size(), TAMANOS[nombre], nombre)


func test_los_arboles_tienen_tronco_abajo_y_esquinas_transparentes() -> void:
	for nombre: String in ["arbol", "arbol_2"]:
		var imagen: Image = _imagen(nombre)
		assert_eq(imagen.get_pixel(0, 0).a, 0.0, "%s esquina" % nombre)
		assert_gt(imagen.get_pixel(15, 60).a, 0.0, "%s tronco" % nombre)
		assert_gt(imagen.get_pixel(16, 10).a, 0.0, "%s copa" % nombre)


func test_el_sendero_es_opaco_y_la_cerca_tiene_madera() -> void:
	assert_gt(_imagen("sendero").get_pixel(5, 5).a, 0.99)
	assert_gt(_imagen("cerca_horizontal").get_pixel(16, 14).a, 0.0)
	assert_gt(_imagen("cerca_vertical").get_pixel(16, 16).a, 0.0)
