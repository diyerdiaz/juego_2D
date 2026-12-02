class_name AnioNuevo
extends EventoConElfos
## Año nuevo: gran despliegue de pólvora, el año que empieza escrito en el cielo (calculado de
## la fecha) y elfos junto a la casa que aplauden y felicitan con ese mismo año.

var anio: int = 0


func iniciar() -> void:
	anio = CalculoAnioNuevo.anio_que_empieza(fecha)
	super.iniciar()
	_fuegos.lanzar_texto_en_el_cielo(str(anio))


func texto_de(frase: String) -> String:
	return celebracion.frase_con_anio(frase, anio)
