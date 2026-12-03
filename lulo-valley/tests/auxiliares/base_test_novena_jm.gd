class_name BaseTestNovenaJM
extends GutTest
## Base de los tests de la primera noche de la novena: la novena residente y el evento de José y
## María lado a lado (como en la granja), con la fecha del 16 de diciembre fija y textos cortos.

const ESCENA: PackedScene = preload("res://scenes/eventos/novena_jose_maria.tscn")
const ESCENA_NOVENA: PackedScene = preload("res://scenes/mundo/novena.tscn")
const FICHA: DatosEventoFestivo = preload("res://datos/eventos/novena_jose_maria.tres")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 16}
const ESPERA: float = 10.0
const DURACION_GLOBO_CORTA: float = 0.3
const PAUSA_CORTA: float = 0.1
const HITOS_DE_PRUEBA: PackedFloat32Array = [0.05, 0.1]
const DISTANCIA_MINIMA_A_LA_NOVENA: float = 900.0

var escenario: Node2D
var novena: Novena
var evento: NovenaJoseMaria


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = FECHA
	escenario = Node2D.new()
	add_child_autofree(escenario)
	novena = ESCENA_NOVENA.instantiate() as Novena
	novena.fecha = FECHA
	novena.position = FICHA.posicion
	escenario.add_child(novena)


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	get_tree().paused = false
	EstadoJuego.nueva_partida()


## Crea el evento suelto. Sin `hitos` no sale ningún Gruñón (la ruta se recorre sin sobresaltos).
func crear_evento(
	con_anfitrion: bool = true, con_grunones: bool = false, en_marcha: bool = true
) -> NovenaJoseMaria:
	evento = ESCENA.instantiate() as NovenaJoseMaria
	evento.fecha = FECHA
	evento.position = FICHA.posicion
	evento.datos = evento.datos.duplicate() as DatosNovenaJoseMaria
	evento.datos.duracion_globo = DURACION_GLOBO_CORTA
	evento.datos.pausa_entre_versos = PAUSA_CORTA
	evento.pausa_final = PAUSA_CORTA
	evento.hitos_acecho = HITOS_DE_PRUEBA if con_grunones else PackedFloat32Array()
	if con_anfitrion:
		evento.anfitrion = novena
	escenario.add_child(evento)
	evento.iniciar()
	if en_marcha:
		evento.empezar_marcha()
	return evento


## Camina hasta esa fracción (0..1) de la ruta, sin esperar tiempo real.
func avanzar_hasta(fraccion: float) -> void:
	var distancia: float = fraccion * evento.ruta_caminata.longitud()
	evento.avanzar(distancia / evento.velocidad_caminata)


func globos_visibles() -> int:
	var cuenta: int = 0
	for globo: Node in escenario.find_children("*", "GloboDialogo", true, false):
		if not globo.is_queued_for_deletion() and (globo as GloboDialogo).esta_visible_ahora():
			cuenta += 1
	return cuenta


func grunones_vivos() -> Array[Grunon]:
	var vivos: Array[Grunon] = []
	for grunon: Grunon in evento.grunones:
		if is_instance_valid(grunon):
			vivos.append(grunon)
	return vivos


## Hace que los Gruñones lleguen al instante junto a su víctima.
func apurar_grunones() -> void:
	for grunon: Grunon in grunones_vivos():
		grunon.velocidad_ir = 100000.0


func esperar_a(condicion: Callable) -> void:
	await wait_until(condicion, ESPERA)
