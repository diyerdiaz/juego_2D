extends GutTest

const MESES_ESPERADOS: Array[String] = [
	"enero",
	"febrero",
	"marzo",
	"abril",
	"mayo",
	"junio",
	"julio",
	"agosto",
	"septiembre",
	"octubre",
	"noviembre",
	"diciembre",
]


func test_da_el_dia_y_el_mes_en_espanol() -> void:
	assert_eq(FormatoFecha.dia_y_mes(7, 12), "7 de diciembre")
	assert_eq(FormatoFecha.dia_y_mes(1, 1), "1 de enero")


func test_conoce_los_doce_meses() -> void:
	for indice in MESES_ESPERADOS.size():
		assert_eq(FormatoFecha.dia_y_mes(3, indice + 1), "3 de %s" % MESES_ESPERADOS[indice])


func test_un_mes_inexistente_da_texto_vacio() -> void:
	assert_eq(FormatoFecha.dia_y_mes(3, 0), "")
	assert_eq(FormatoFecha.dia_y_mes(3, 13), "")


func test_un_rango_se_dice_del_primero_al_ultimo_dia() -> void:
	assert_eq(FormatoFecha.rango(16, 24, 12), "16 al 24 de diciembre")


func test_sin_dia_final_o_igual_al_inicial_es_un_solo_dia() -> void:
	assert_eq(FormatoFecha.rango(24, 0, 12), "24 de diciembre")
	assert_eq(FormatoFecha.rango(24, 24, 12), "24 de diciembre")


func test_la_ficha_dice_su_fecha() -> void:
	var datos := DatosEventoFestivo.new()
	datos.mes = 12
	datos.dia = 7
	assert_eq(datos.texto_fecha(), "7 de diciembre")
	datos.dia = 16
	datos.dia_fin = 24
	assert_eq(datos.texto_fecha(), "16 al 24 de diciembre")
