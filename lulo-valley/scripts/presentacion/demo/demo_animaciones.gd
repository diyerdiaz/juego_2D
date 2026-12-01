class_name DemoAnimaciones
extends DemoAgricultura
## Demostración guionizada de las animaciones del jugador. Hereda las piezas de la demo
## de agricultura (jugador, campo, narración) y solo cambia el guion.

const TRAMO_HORIZONTAL: float = 0.8
const TRAMO_VERTICAL: float = 0.4
const PAUSA_QUIETO: float = 1.4


func _ejecutar() -> void:
	await _narrar("1. Caminar a la derecha", 0.2)
	await _caminar(Vector2.RIGHT, TRAMO_HORIZONTAL)
	await _narrar("2. Caminar a la izquierda", 0.2)
	await _caminar(Vector2.LEFT, TRAMO_HORIZONTAL)
	await _narrar("3. Caminar hacia arriba", 0.2)
	await _caminar(Vector2.UP, TRAMO_VERTICAL)
	await _narrar("4. Caminar hacia abajo", 0.2)
	await _caminar(Vector2.DOWN, TRAMO_VERTICAL)
	await _narrar("5. Quieto: respira suavemente", PAUSA_QUIETO)
	await _narrar("6. Llega a la parcela", 0.1)
	await _caminar_hasta_la_parcela()
	await _usar(HERRAMIENTA_AZADA, "7. Usa la azada: brazo hacia adelante")
	await _narrar("Fin de la demostración", 0.8)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _caminar(direccion: Vector2, segundos: float) -> void:
	_jugador.entrada_externa = direccion
	await _esperar(segundos)
	_jugador.entrada_externa = Vector2.ZERO
	await _esperar(0.2)
