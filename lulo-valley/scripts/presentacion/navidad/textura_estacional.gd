class_name TexturaEstacional
extends Node
## Cambia una textura según la temporada navideña sin duplicar escenas. Va como hijo de un nodo
## (el `objetivo`, por defecto su padre) y alterna `propiedad` entre `textura_normal` y
## `textura_navidad`. Solo toca el objetivo si hoy usa una de las dos de su pareja; así varios
## componentes pueden convivir en un mismo nodo con variantes distintas. Si otro script cambia
## la textura (p. ej. la variante de un árbol), se reaplica la temporada. Una `textura_normal`
## nula sirve para activar un extra solo en Navidad. Reevalúa como `InterruptorTemporada`.

signal temporada_aplicada(activa: bool)

const INTERVALO_REEVALUACION_POR_DEFECTO: float = 60.0
const GRUPO: StringName = &"estacionales"
const SENAL_TEXTURA_CAMBIADA: StringName = &"texture_changed"

@export var objetivo: Node
@export var propiedad: StringName = &"texture"
@export var textura_normal: Texture2D
@export var textura_navidad: Texture2D
@export var intervalo_reevaluacion: float = INTERVALO_REEVALUACION_POR_DEFECTO


func _ready() -> void:
	add_to_group(GRUPO)
	if objetivo == null:
		objetivo = get_parent()
	if objetivo.has_signal(SENAL_TEXTURA_CAMBIADA):
		objetivo.connect(SENAL_TEXTURA_CAMBIADA, aplicar)
	aplicar()
	var temporizador := Timer.new()
	temporizador.wait_time = intervalo_reevaluacion
	temporizador.autostart = true
	temporizador.process_mode = Node.PROCESS_MODE_ALWAYS
	temporizador.timeout.connect(aplicar)
	add_child(temporizador)


func aplicar() -> void:
	var activa: bool = TemporadaNavidad.esta_activa()
	var actual: Texture2D = objetivo.get(propiedad) as Texture2D
	if actual == textura_normal or actual == textura_navidad:
		var deseada: Texture2D = textura_navidad if activa else textura_normal
		if actual != deseada:
			objetivo.set(propiedad, deseada)
	temporada_aplicada.emit(activa)
