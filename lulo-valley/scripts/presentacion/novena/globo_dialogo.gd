class_name GloboDialogo
extends Node2D
## Globo de texto sobre un personaje: aparece, muestra una frase unos segundos y se desvanece.

signal desaparecido

const ANCHO_MAXIMO: float = 104.0
const FUNDIDO_ENTRADA: float = 0.25
const FUNDIDO_SALIDA: float = 0.35
const SEPARACION: float = 4.0

@onready var _panel: PanelContainer = $Panel
@onready var _etiqueta: Label = $Panel/Etiqueta


func _ready() -> void:
	modulate.a = 0.0
	_panel.resized.connect(_centrar)


func mostrar(texto_a_mostrar: String, duracion: float) -> void:
	_etiqueta.text = texto_a_mostrar
	_etiqueta.custom_minimum_size.x = minf(_ancho_del_texto(texto_a_mostrar), ANCHO_MAXIMO)
	_panel.size = Vector2.ZERO
	_centrar()
	var espera: float = maxf(duracion - FUNDIDO_ENTRADA - FUNDIDO_SALIDA, 0.0)
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, FUNDIDO_ENTRADA)
	tween.tween_interval(espera)
	tween.tween_property(self, "modulate:a", 0.0, FUNDIDO_SALIDA)
	tween.tween_callback(_terminar)


func texto() -> String:
	return _etiqueta.text


func esta_visible_ahora() -> bool:
	return modulate.a > 0.0


func _ancho_del_texto(texto_medido: String) -> float:
	var fuente: Font = _etiqueta.get_theme_default_font()
	var tamano: int = _etiqueta.get_theme_font_size("font_size")
	return fuente.get_string_size(texto_medido, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano).x


func _centrar() -> void:
	_panel.position = Vector2(-_panel.size.x / 2.0, -_panel.size.y - SEPARACION)


func _terminar() -> void:
	desaparecido.emit()
	queue_free()
