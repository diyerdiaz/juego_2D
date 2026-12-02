class_name PasoNovena
extends Resource
## Un paso del guion de la novena: quién actúa, qué hace, qué dice y cuánto dura.

const TODOS: int = -1
const ETAPA_ORACION: StringName = &"oracion"
const ETAPA_GOZOS: StringName = &"gozos"
const ETAPA_VILLANCICOS: StringName = &"villancicos"
const ETAPA_PAUSA: StringName = &"pausa"
const ETAPAS: Array[StringName] = [ETAPA_ORACION, ETAPA_GOZOS, ETAPA_VILLANCICOS, ETAPA_PAUSA]
const ACCIONES: Array[StringName] = [
	&"quieto", &"rezar", &"cantar", &"aplaudir", &"tocar_instrumento"
]

@export var elfo: int = TODOS
@export var accion: StringName = &"quieto"
@export_multiline var frase: String = ""
@export var duracion: float = 1.0
@export var etapa: StringName = ETAPA_ORACION


func es_valido(cantidad_elfos: int) -> bool:
	var elfo_existe: bool = elfo >= TODOS and elfo < cantidad_elfos
	return duracion > 0.0 and elfo_existe and ACCIONES.has(accion)
