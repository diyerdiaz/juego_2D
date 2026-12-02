class_name DemoCartelAmanecer
extends DemoNochebuena
## Demostración de dos mejoras: con F9 se eligen eventos y cada uno anuncia su cartel con la
## fecha y su significado; después, en Nochebuena, al recuperar los 4 regalos el reloj corre
## hasta el amanecer y los elfos llegan enseguida.

const EVENTOS_CON_CARTEL: Array[StringName] = [&"velitas", &"novena"]
const PREFIJO_VISTA_PREVIA: String = "F9, vista previa: "
const TEXTO_NOCHEBUENA: String = "F9, vista previa: Nochebuena"
const PAUSA_CARTEL: float = 5.5

var carteles_vistos: Array[String] = []

@onready var _cartel: CartelEvento = $Granja/CartelEvento


func _ejecutar() -> void:
	for id in EVENTOS_CON_CARTEL:
		await _anunciar_con_f9(RegistroEventos.buscar(id))
	await _anunciar_con_f9(RegistroEventos.buscar(NOMBRE_DEL_EVENTO))
	await super()


func _anunciar_con_f9(datos: DatosEventoFestivo) -> void:
	_texto.text = PREFIJO_VISTA_PREVIA + datos.nombre
	_gestor.lanzar_vista_previa(datos)
	await _esperar_hasta(_cartel.esta_visible)
	carteles_vistos.append(_cartel.texto_fecha() + " - " + _cartel.texto_nombre())
	if datos.id != NOMBRE_DEL_EVENTO:
		await _esperar(PAUSA_CARTEL)
	else:
		await _esperar(PAUSA_CORTA)
