extends Node

const ESCENA_INICIAL: String = "res://scenes/mundo/granja.tscn"


func _ready() -> void:
	get_tree().change_scene_to_file.call_deferred(ESCENA_INICIAL)
