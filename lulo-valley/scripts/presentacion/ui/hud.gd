class_name Hud
extends CanvasLayer
## Muestra la herramienta activa y los contadores de semillas y lulos.

const AYUDA: String = (
	"[1-4] Herramienta  Rueda  Espacio: usar  I: inventario  E: interactuar\n"
	+ "F11: pantalla completa"
)

var _calendario: Calendario = null
var _inventario: Inventario = null
var _item_semilla: DatosItem = null
var _item_cosecha: DatosItem = null

@onready var _etiqueta: Label = $EtiquetaHerramienta
@onready var _etiqueta_calendario: Label = %EtiquetaCalendario
@onready var _icono_herramienta: TextureRect = %IconoHerramienta
@onready var _icono_semillas: TextureRect = %IconoSemillas
@onready var _cantidad_semillas: Label = %CantidadSemillas
@onready var _icono_lulos: TextureRect = %IconoLulos
@onready var _cantidad_lulos: Label = %CantidadLulos


func mostrar_herramienta(herramienta: Herramienta) -> void:
	_etiqueta.text = "Herramienta: %s\n%s" % [herramienta.nombre, AYUDA]
	_icono_herramienta.texture = herramienta.icono


func configurar_calendario(calendario: Calendario) -> void:
	if _calendario != null:
		_calendario.minuto_cambiado.disconnect(_actualizar_calendario)
		_calendario.dia_terminado.disconnect(_actualizar_calendario)
	_calendario = calendario
	_calendario.minuto_cambiado.connect(_actualizar_calendario)
	_calendario.dia_terminado.connect(_actualizar_calendario)
	_actualizar_calendario()


func configurar_contadores(
	inventario: Inventario, item_semilla: DatosItem, item_cosecha: DatosItem
) -> void:
	if _inventario != null:
		_inventario.cambiado.disconnect(_actualizar_contadores)
	_inventario = inventario
	_item_semilla = item_semilla
	_item_cosecha = item_cosecha
	_icono_semillas.texture = item_semilla.icono
	_icono_lulos.texture = item_cosecha.icono
	_inventario.cambiado.connect(_actualizar_contadores)
	_actualizar_contadores()


func _actualizar_calendario(_dia_que_termina: int = 0) -> void:
	_etiqueta_calendario.text = (
		"Día %d · %s · %s"
		% [_calendario.dia, _calendario.texto_hora(), _calendario.nombre_temporada()]
	)


func _actualizar_contadores() -> void:
	_cantidad_semillas.text = str(_inventario.cantidad_de(_item_semilla))
	_cantidad_lulos.text = str(_inventario.cantidad_de(_item_cosecha))
