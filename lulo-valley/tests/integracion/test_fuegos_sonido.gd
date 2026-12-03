extends GutTest

const ESCENA: PackedScene = preload("res://scenes/efectos/fuegos_artificiales.tscn")
const DATOS_BASE: DatosFuegos = preload("res://datos/fuegos/fuegos_estandar.tres")

var _fuegos: FuegosArtificiales


func before_each() -> void:
	Sonido.detener_todo()
	_fuegos = ESCENA.instantiate() as FuegosArtificiales
	_fuegos.datos = DATOS_BASE.duplicate() as DatosFuegos
	add_child_autofree(_fuegos)


func after_each() -> void:
	Sonido.detener_todo()


func test_al_lanzar_un_cohete_suena_el_silbido() -> void:
	_fuegos.lanzar_cohete()
	assert_eq(Sonido.ultimo_efecto, &"silbido_cohete")
	assert_eq(Sonido.voces_activas(), 1)


func test_al_explotar_suena_el_estallido() -> void:
	_fuegos.explotar_en(Vector2(50, 50), Color.RED)
	assert_eq(Sonido.ultimo_efecto, &"estallido")


func test_muchos_cohetes_no_pasan_del_limite_de_voces() -> void:
	for i in Sonido.MAX_VOCES * 3:
		_fuegos.lanzar_cohete()
	assert_lte(Sonido.voces_activas(), Sonido.MAX_VOCES)
