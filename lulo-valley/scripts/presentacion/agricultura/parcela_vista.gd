class_name ParcelaVista
extends Area2D
## Vista de una parcela: posee su `Parcela` y solo dibuja su estado.

const SUELO_SIN_PREPARAR: Texture2D = preload("res://assets/sprites/tierra_sin_preparar.png")
const SUELO_SECO: Texture2D = preload("res://assets/sprites/tierra_preparada_seca.png")
const SUELO_HUMEDO: Texture2D = preload("res://assets/sprites/tierra_preparada_humeda.png")
const PLANTAS: Dictionary[int, Texture2D] = {
	Parcela.Etapa.SEMBRADA: preload("res://assets/sprites/lulo_semilla.png"),
	Parcela.Etapa.GERMINACION: preload("res://assets/sprites/lulo_germinacion.png"),
	Parcela.Etapa.CRECIMIENTO: preload("res://assets/sprites/lulo_crecimiento.png"),
	Parcela.Etapa.FLORACION: preload("res://assets/sprites/lulo_floracion.png"),
	Parcela.Etapa.FRUCTIFICACION: preload("res://assets/sprites/lulo_fructificacion.png"),
	Parcela.Etapa.LISTA_PARA_COSECHA: preload("res://assets/sprites/lulo_cosecha.png"),
}

const ESCENA_TEXTO: PackedScene = preload("res://scenes/ui/texto_flotante.tscn")
const DESPLAZAMIENTO_TEXTO: Vector2 = Vector2(0, -12)

var parcela: Parcela = Parcela.new()

@onready var _suelo: Sprite2D = $Suelo
@onready var _planta: Sprite2D = $Planta
@onready var _resaltado: Sprite2D = $Resaltado


func _enter_tree() -> void:
	if not BusEventos.dia_cambiado.is_connected(parcela.avanzar_dia):
		BusEventos.dia_cambiado.connect(parcela.avanzar_dia)


func _exit_tree() -> void:
	if BusEventos.dia_cambiado.is_connected(parcela.avanzar_dia):
		BusEventos.dia_cambiado.disconnect(parcela.avanzar_dia)


func _ready() -> void:
	parcela.cambiada.connect(_actualizar_sprites)
	parcela.cosechada.connect(_mostrar_cosecha)
	_actualizar_sprites()


func recibir_herramienta(herramienta: Herramienta) -> bool:
	return herramienta.usar(parcela)


func resaltar(activo: bool) -> void:
	_resaltado.visible = activo


func _mostrar_cosecha(cultivo: DatosCultivo, cantidad: int) -> void:
	var texto := ESCENA_TEXTO.instantiate() as TextoFlotante
	texto.position = DESPLAZAMIENTO_TEXTO
	add_child(texto)
	texto.mostrar("+%d %s" % [cantidad, cultivo.item_cosecha.nombre.to_lower()])


func _actualizar_sprites() -> void:
	_suelo.texture = _textura_suelo()
	_planta.texture = PLANTAS.get(parcela.etapa) as Texture2D
	_planta.visible = _planta.texture != null


func _textura_suelo() -> Texture2D:
	if parcela.etapa == Parcela.Etapa.SIN_PREPARAR:
		return SUELO_SIN_PREPARAR
	return SUELO_HUMEDO if parcela.humeda else SUELO_SECO
