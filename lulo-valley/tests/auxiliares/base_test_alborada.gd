class_name BaseTestAlborada
extends GutTest
## Base de los tests del reto de la alborada: el evento suelto en la posición de su ficha, con la
## fecha del 1 de diciembre, y atajos para recoger, cruzar la línea del bosque y atrapar.

const ESCENA: PackedScene = preload("res://scenes/eventos/alborada_diciembre.tscn")
const FICHA: DatosEventoFestivo = preload("res://datos/eventos/alborada_diciembre.tres")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 1}
const ESPERA: float = 8.0
const VELOCIDAD_INSTANTANEA: float = 100000.0

var alborada: AlboradaDiciembre


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = FECHA
	alborada = ESCENA.instantiate() as AlboradaDiciembre
	alborada.fecha = FECHA
	alborada.position = FICHA.posicion
	add_child_autofree(alborada)
	alborada.iniciar()


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func esperar_a(condicion: Callable) -> void:
	await wait_until(condicion, ESPERA)


func recoger(cantidad: int) -> void:
	for _vuelta in cantidad:
		alborada.recoger_cerveza()


## Punto global donde el jugador cruza la línea del bosque.
func punto_de_cruce() -> Vector2:
	return (alborada.get_node("LineaEmboscada") as Node2D).global_position


## Recoge `cantidad`, sufre la emboscada y espera a que cada Gruñón tenga su cerveza.
func llegar_a_la_persecucion(cantidad: int) -> void:
	recoger(cantidad)
	alborada.emboscar(punto_de_cruce())
	for grunon: Grunon in alborada.grunones:
		grunon.velocidad_ir = VELOCIDAD_INSTANTANEA
	await esperar_a(func() -> bool: return grunones_que_huyen().size() == cantidad)


func grunones_que_huyen() -> Array[Grunon]:
	var huyendo: Array[Grunon] = []
	for grunon: Grunon in alborada.grunones:
		if is_instance_valid(grunon) and grunon.estado() == Grunon.Estado.HUYENDO:
			huyendo.append(grunon)
	return huyendo


func atrapar_a_todos() -> void:
	for grunon: Grunon in grunones_que_huyen():
		grunon.atrapar()
