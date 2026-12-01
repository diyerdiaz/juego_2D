class_name DatosCultivo
extends Resource
## Datos de un cultivo: etapas en orden, reglas de salud y qué se cosecha.
## `indice_etapa_tras_cosecha` es la etapa a la que vuelve una planta perenne al cosechar.

@export var id: String = ""
@export var nombre: String = ""
@export var etapas: Array[DatosEtapaCultivo] = []
@export var indice_etapa_tras_cosecha: int = 0
@export var reglas_salud: ReglasSalud
@export var textura_marchita: Texture2D
@export var textura_muerta: Texture2D
@export var item_cosecha: DatosItem
@export var item_semilla: DatosItem
@export var rendimiento: int = 1


func es_valido() -> bool:
	return (
		reglas_salud != null
		and item_cosecha != null
		and reglas_salud.salud_maxima > 0.0
		and reglas_salud.umbral_marchita < reglas_salud.salud_maxima
		and etapas.size() > 1
		and indice_etapa_tras_cosecha >= 0
		and indice_etapa_tras_cosecha < etapas.size() - 1
		and etapas.all(_etapa_es_valida)
	)


func _etapa_es_valida(etapa: DatosEtapaCultivo) -> bool:
	return etapa != null and etapa.duracion_dias > 0
