class_name CartelEvento
extends CanvasLayer
## Cartel que anuncia un evento festivo: la fecha, el nombre y un mensaje corto sobre lo que
## significa en la tradición colombiana. Aparece y se desvanece suave, sin bloquear el juego.
## Un cartel nuevo reemplaza al que esté visible.

## Se emite cuando el cartel ya se quitó del todo (el desvanecido terminó).
signal ocultado

const DURACION_TOTAL: float = 6.0
const DURACION_APARICION: float = 0.6
const DURACION_DESVANECIDO: float = 0.8

## Segundos que el cartel está en pantalla, aparición y desvanecido incluidos.
@export var duracion_total: float = DURACION_TOTAL

var _tween: Tween = null

@onready var _panel: PanelContainer = %Panel
@onready var _fecha: Label = %Fecha
@onready var _nombre: Label = %Nombre
@onready var _descripcion: Label = %Descripcion


func mostrar(datos: DatosEventoFestivo) -> void:
	_fecha.text = datos.texto_fecha()
	_nombre.text = datos.nombre
	_descripcion.text = datos.descripcion
	_panel.modulate.a = 0.0
	visible = true
	_animar()


func ocultar() -> void:
	_detener()
	var estaba_visible: bool = visible
	visible = false
	if estaba_visible:
		ocultado.emit()


func esta_visible() -> bool:
	return visible


func texto_fecha() -> String:
	return _fecha.text


func texto_nombre() -> String:
	return _nombre.text


func texto_descripcion() -> String:
	return _descripcion.text


func opacidad() -> float:
	return _panel.modulate.a


func filtro_de_raton() -> Control.MouseFilter:
	return _panel.mouse_filter


func opacidad_del_fondo() -> float:
	var fondo := _panel.get_theme_stylebox(&"panel") as StyleBoxFlat
	return fondo.bg_color.a if fondo != null else 0.0


func borde_superior() -> float:
	return _panel.offset_top


func _animar() -> void:
	_detener()
	var visible_pleno: float = maxf(duracion_total - DURACION_APARICION - DURACION_DESVANECIDO, 0.0)
	_tween = create_tween()
	_tween.tween_property(_panel, "modulate:a", 1.0, DURACION_APARICION)
	_tween.tween_interval(visible_pleno)
	_tween.tween_property(_panel, "modulate:a", 0.0, DURACION_DESVANECIDO)
	_tween.tween_callback(ocultar)


func _detener() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
