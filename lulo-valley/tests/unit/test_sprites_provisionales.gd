extends GutTest

const CARPETA: String = "res://assets/sprites/"
const ARCHIVOS: Array[String] = [
	"pasto",
	"tierra_sin_preparar",
	"tierra_preparada_seca",
	"tierra_preparada_humeda",
	"lulo_semilla",
	"lulo_germinacion",
	"lulo_plantula",
	"lulo_vegetativo",
	"lulo_floracion",
	"lulo_fructificacion",
	"lulo_maduracion",
	"lulo_marchito",
	"lulo_muerto",
	"jugador",
	"resaltado",
	"icono_lulo",
	"icono_semilla_lulo",
	"icono_canasta",
	"icono_azada",
	"icono_regadera",
	"icono_abono",
	"casilla",
]


func test_existen_todos_los_sprites_de_32x32() -> void:
	for nombre in ARCHIVOS:
		var textura := load(CARPETA + nombre + ".png") as Texture2D
		assert_not_null(textura, "falta %s.png" % nombre)
		if textura != null:
			assert_eq(textura.get_size(), Vector2(32, 32), nombre)


func test_la_tierra_seca_y_la_humeda_se_distinguen() -> void:
	var seca := (load(CARPETA + "tierra_preparada_seca.png") as Texture2D).get_image()
	var humeda := (load(CARPETA + "tierra_preparada_humeda.png") as Texture2D).get_image()
	assert_gt(humeda.get_pixel(16, 16).get_luminance(), 0.0)
	assert_lt(humeda.get_pixel(16, 16).get_luminance(), seca.get_pixel(16, 16).get_luminance())


func test_el_resaltado_es_un_contorno_de_un_pixel() -> void:
	var imagen := (load(CARPETA + "resaltado.png") as Texture2D).get_image()
	assert_gt(imagen.get_pixel(0, 10).a, 0.0, "borde visible")
	assert_gt(imagen.get_pixel(31, 10).a, 0.0, "borde visible")
	assert_eq(imagen.get_pixel(1, 10).a, 0.0, "interior transparente")
	assert_eq(imagen.get_pixel(16, 16).a, 0.0, "centro transparente")
