extends GutTest

const RUTA: String = "res://datos/audio/catalogo_sonidos.tres"
const ARCHIVOS: Array[String] = [
	"res://assets/audio/efectos/silbido_cohete.wav",
	"res://assets/audio/efectos/estallido.wav",
	"res://assets/audio/musica/villancico.ogg",
]


func test_los_archivos_de_audio_existen() -> void:
	for ruta: String in ARCHIVOS:
		assert_true(ResourceLoader.exists(ruta), ruta)


func test_el_catalogo_conoce_los_efectos_y_la_musica() -> void:
	var catalogo := load(RUTA) as CatalogoSonidos
	assert_not_null(catalogo.efecto(&"silbido_cohete"))
	assert_not_null(catalogo.efecto(&"estallido"))
	assert_not_null(catalogo.musica(&"villancico"))


func test_un_nombre_desconocido_devuelve_nulo() -> void:
	var catalogo := load(RUTA) as CatalogoSonidos
	assert_null(catalogo.efecto(&"no_existe"))
	assert_null(catalogo.musica(&"no_existe"))


func test_los_efectos_y_la_musica_no_se_mezclan() -> void:
	var catalogo := load(RUTA) as CatalogoSonidos
	assert_null(catalogo.efecto(&"villancico"))
	assert_null(catalogo.musica(&"estallido"))
