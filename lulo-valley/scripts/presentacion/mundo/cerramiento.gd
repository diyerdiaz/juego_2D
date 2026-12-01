class_name Cerramiento
extends Node2D
## Levanta una cerca en el perímetro de un rectángulo de baldosas y deja un portón abierto.

@export var area: Rect2i
@export var lado_porton: PlanoCerramiento.Lado = PlanoCerramiento.Lado.ABAJO
@export var inicio_porton: int = 1
@export var ancho_porton: int = 2
@export var escena_cerca: PackedScene
@export var textura_porton: Texture2D

var _plano: PlanoCerramiento


func _ready() -> void:
	y_sort_enabled = true
	_plano = PlanoCerramiento.new(area, lado_porton, inicio_porton, ancho_porton)
	for tramo: TramoCerca in _plano.tramos():
		_crear_cerca(tramo)
	_dibujar_porton()


func cantidad_de_tramos() -> int:
	return _plano.tramos().size()


func baldosas_porton() -> Array[Vector2i]:
	return _plano.baldosas_porton()


func _crear_cerca(tramo: TramoCerca) -> void:
	var cerca := escena_cerca.instantiate() as Cerca
	cerca.position = MedidasMundo.centro_de(tramo.baldosa)
	add_child(cerca)
	cerca.configurar(tramo)


func _dibujar_porton() -> void:
	var baldosas: Array[Vector2i] = _plano.baldosas_porton()
	for indice in baldosas.size():
		var hoja := Sprite2D.new()
		hoja.texture = textura_porton
		hoja.position = MedidasMundo.centro_de(baldosas[indice])
		hoja.flip_v = indice == baldosas.size() - 1 and baldosas.size() > 1
		hoja.rotation = _giro_del_porton()
		add_child(hoja)


func _giro_del_porton() -> float:
	var horizontal: bool = (
		lado_porton in [PlanoCerramiento.Lado.ARRIBA, PlanoCerramiento.Lado.ABAJO]
	)
	return -PI / 2.0 if horizontal else 0.0
