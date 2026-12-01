class_name Planta
extends RefCounted
## Una planta con su propia información. Las reglas salen de los datos del cultivo.

enum Estado { SANA, MARCHITA, MUERTA }

const SALUD_MINIMA: float = 0.0

var cultivo: DatosCultivo
var edad_dias: int = 0
var indice_etapa: int = 0
var dias_en_etapa: int = 0
var salud: float
var estado: Estado = Estado.SANA


func _init(datos: DatosCultivo) -> void:
	cultivo = datos
	salud = datos.reglas_salud.salud_maxima


func etapa() -> DatosEtapaCultivo:
	return cultivo.etapas[indice_etapa]


func esta_viva() -> bool:
	return estado != Estado.MUERTA


func es_madura() -> bool:
	return indice_etapa == cultivo.etapas.size() - 1


func puede_cosechar() -> bool:
	return esta_viva() and es_madura()


func textura() -> Texture2D:
	match estado:
		Estado.MARCHITA:
			return cultivo.textura_marchita
		Estado.MUERTA:
			return cultivo.textura_muerta
	return etapa().textura


func avanzar_dia(agua: float, nutrientes: float) -> ConsumoDiario:
	if not esta_viva():
		return ConsumoDiario.new()
	edad_dias += 1
	var datos: DatosEtapaCultivo = etapa()
	var con_agua: bool = agua >= datos.agua_minima_para_crecer
	var bien_nutrida: bool = nutrientes >= cultivo.reglas_salud.umbral_nutrientes_bajos
	_actualizar_salud(con_agua, bien_nutrida)
	if estado == Estado.SANA and con_agua:
		_sumar_dia_de_crecimiento()
	return ConsumoDiario.new(datos.consumo_agua_diario, datos.consumo_nutrientes_diario)


func reiniciar_tras_cosecha() -> void:
	indice_etapa = cultivo.indice_etapa_tras_cosecha
	dias_en_etapa = 0


func _actualizar_salud(con_agua: bool, bien_nutrida: bool) -> void:
	var reglas: ReglasSalud = cultivo.reglas_salud
	if con_agua and bien_nutrida:
		salud += reglas.recuperacion_diaria_bien_cuidada
	if not con_agua:
		salud -= reglas.dano_por_dia_sin_agua
	if not bien_nutrida:
		salud -= reglas.dano_por_dia_sin_nutrientes
	salud = clampf(salud, SALUD_MINIMA, reglas.salud_maxima)
	estado = _estado_segun_salud()


func _estado_segun_salud() -> Estado:
	if salud <= SALUD_MINIMA:
		return Estado.MUERTA
	if salud < cultivo.reglas_salud.umbral_marchita:
		return Estado.MARCHITA
	return Estado.SANA


func _sumar_dia_de_crecimiento() -> void:
	if es_madura():
		return
	dias_en_etapa += 1
	if dias_en_etapa >= etapa().duracion_dias:
		indice_etapa += 1
		dias_en_etapa = 0
