class_name CatalogoSonidos
extends Resource
## Catálogo de sonidos por nombre: cualquier escena o evento pide `Sonido.efecto(&"estallido")`
## o `Sonido.musica(&"villancico")` sin conocer los archivos. Un sonido nuevo se agrega aquí.

## Nombre (StringName) -> AudioStream de efectos cortos (WAV).
@export var efectos: Dictionary = {}
## Nombre (StringName) -> AudioStream de música en bucle (OGG).
@export var musicas: Dictionary = {}


func efecto(nombre: StringName) -> AudioStream:
	return efectos.get(nombre) as AudioStream


func musica(nombre: StringName) -> AudioStream:
	return musicas.get(nombre) as AudioStream
