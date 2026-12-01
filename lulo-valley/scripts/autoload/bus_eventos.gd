extends Node
## Bus de señales globales. Solo declara señales; no tiene lógica.

@warning_ignore("unused_signal")
signal dia_cambiado
@warning_ignore("unused_signal")
signal dormir_solicitado
@warning_ignore("unused_signal")
signal traslado_solicitado(destino: Vector2)
