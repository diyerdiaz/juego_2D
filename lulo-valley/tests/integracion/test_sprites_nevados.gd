extends GutTest

const CARPETA: String = "res://assets/sprites/navidad/"
const ORIGINALES: Dictionary = {
	"pasto_nevado.png": "res://assets/sprites/pasto.png",
	"sendero_nevado.png": "res://assets/sprites/sendero.png",
	"arbol_nevado.png": "res://assets/sprites/arbol.png",
	"arbol_2_nevado.png": "res://assets/sprites/arbol_2.png",
	"arbusto_nevado.png": "res://assets/sprites/arbusto.png",
}
const BLANCURA_MINIMA_PASTO: float = 0.8
const BLANCURA_MAXIMA_PASTO: float = 0.97
const LUMINANCIA_NIEVE: float = 0.75


func _imagen(ruta: String) -> Image:
	return (load(ruta) as Texture2D).get_image()


func _es_nieve(color: Color) -> bool:
	return color.a > 0.5 and color.get_luminance() > LUMINANCIA_NIEVE and color.b >= color.r


func _fraccion_clara(imagen: Image) -> float:
	var claros: int = 0
	var opacos: int = 0
	for y: int in imagen.get_height():
		for x: int in imagen.get_width():
			var color: Color = imagen.get_pixel(x, y)
			if color.a > 0.5:
				opacos += 1
			if _es_nieve(color):
				claros += 1
	return float(claros) / maxf(opacos, 1)


func _fraccion_verde(imagen: Image) -> float:
	var verdes: int = 0
	for y: int in imagen.get_height():
		for x: int in imagen.get_width():
			var color: Color = imagen.get_pixel(x, y)
			if color.a > 0.5 and color.g > color.r + 0.1 and color.g > color.b + 0.1:
				verdes += 1
	return float(verdes) / (imagen.get_width() * imagen.get_height())


func test_cada_variante_nevada_mide_lo_mismo_que_su_original() -> void:
	for nombre: String in ORIGINALES:
		var nevada: Image = _imagen(CARPETA + nombre)
		var original: Image = _imagen(ORIGINALES[nombre] as String)
		assert_eq(nevada.get_size(), original.get_size(), nombre)


func test_el_pasto_nevado_es_mayormente_blanco_con_brotes_de_pasto() -> void:
	var nevado: Image = _imagen(CARPETA + "pasto_nevado.png")
	var claro: float = _fraccion_clara(nevado)
	assert_gt(claro, BLANCURA_MINIMA_PASTO, "casi todo es nieve")
	assert_lt(claro, BLANCURA_MAXIMA_PASTO, "pero asoman brotes y sombras")
	assert_gt(_fraccion_verde(nevado), 0.01, "hay brotes verdes")


func test_el_pasto_nevado_tiene_sombras_azuladas() -> void:
	var nevado: Image = _imagen(CARPETA + "pasto_nevado.png")
	var azuladas: int = 0
	for y: int in nevado.get_height():
		for x: int in nevado.get_width():
			var color: Color = nevado.get_pixel(x, y)
			if color.b > color.r + 0.05 and color.get_luminance() > 0.7:
				azuladas += 1
	assert_gt(azuladas, 20)


func test_el_sendero_nevado_sigue_siendo_de_tierra_con_algo_de_nieve() -> void:
	var nevado: Image = _imagen(CARPETA + "sendero_nevado.png")
	var claro: float = _fraccion_clara(nevado)
	assert_gt(claro, 0.0)
	assert_lt(claro, 0.3, "el camino sigue visible")


func test_el_borde_de_nieve_del_sendero_solo_cubre_un_lado() -> void:
	var borde: Image = _imagen(CARPETA + "sendero_borde_nieve.png")
	var arriba: int = 0
	var abajo: int = 0
	for x: int in borde.get_width():
		if borde.get_pixel(x, 1).a > 0.5:
			arriba += 1
		if borde.get_pixel(x, borde.get_height() - 2).a > 0.5:
			abajo += 1
	assert_gt(arriba, borde.get_width() / 2, "nieve pegada al lado superior")
	assert_eq(abajo, 0, "el resto de la baldosa queda libre")


func test_los_arboles_y_el_arbusto_nevados_llevan_nieve_en_la_copa() -> void:
	for nombre: String in ["arbol_nevado.png", "arbol_2_nevado.png", "arbusto_nevado.png"]:
		var nevada: Image = _imagen(CARPETA + nombre)
		var original: Image = _imagen(ORIGINALES[nombre] as String)
		assert_gt(_fraccion_clara(nevada), _fraccion_clara(original) + 0.03, nombre)
		assert_gt(_fraccion_verde(nevada), 0.05, "%s sigue siendo verde" % nombre)


func test_los_nevados_conservan_la_silueta_del_original() -> void:
	for nombre: String in ["arbol_nevado.png", "arbol_2_nevado.png", "arbusto_nevado.png"]:
		var nevada: Image = _imagen(CARPETA + nombre)
		var original: Image = _imagen(ORIGINALES[nombre] as String)
		var distintos: int = 0
		for y: int in nevada.get_height():
			for x: int in nevada.get_width():
				if (nevada.get_pixel(x, y).a > 0.5) != (original.get_pixel(x, y).a > 0.5):
					distintos += 1
		assert_eq(distintos, 0, nombre)
