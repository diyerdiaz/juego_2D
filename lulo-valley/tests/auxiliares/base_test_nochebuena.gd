class_name BaseTestNochebuena
extends GutTest
## Base de los tests de Nochebuena: crea el evento con la fecha del 24 de diciembre, un
## calendario que deja pasar la noche y una aceleración alta para no esperar tiempo real.

const ESCENA: PackedScene = preload("res://scenes/eventos/nochebuena.tscn")
const TEXTOS: DatosNochebuena = preload("res://datos/eventos/celebraciones/nochebuena_textos.tres")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 24}
const AMANECER: int = 30 * 60
const NOCHE_LARGA: int = AMANECER + 90
const ACELERACION: float = 10.0
const ESPERA: float = 12.0

var evento: EventoNochebuena


func before_each() -> void:
	EstadoJuego.nueva_partida()
	EstadoJuego.calendario.postergar_hora_limite(NOCHE_LARGA)
	TemporadaNavidad.fecha_forzada = FECHA
	evento = ESCENA.instantiate() as EventoNochebuena
	evento.fecha = FECHA
	add_child_autofree(evento)
	evento.acelerar(ACELERACION)
	evento.duracion_minima_globo = 0.0


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func esperar_a(condicion: Callable) -> void:
	await wait_until(condicion, ESPERA)


## Lleva el evento hasta que los cuatro Gruñones ya llevan su regalo.
func llegar_a_la_persecucion() -> void:
	evento.iniciar()
	await esperar_a(
		func() -> bool: return evento.persecucion.pendientes() == TEXTOS.cantidad_regalos
	)


func grunones_que_huyen() -> Array[Grunon]:
	var huyendo: Array[Grunon] = []
	for grunon: Grunon in evento.grunones:
		if is_instance_valid(grunon) and grunon.estado() == Grunon.Estado.HUYENDO:
			huyendo.append(grunon)
	return huyendo


func recuperar(cuantos: int) -> void:
	for _vuelta in cuantos:
		(grunones_que_huyen().front() as Grunon).atrapar()


func llegar_el_amanecer() -> void:
	EstadoJuego.calendario.adelantar_a(AMANECER)
	evento.amanecer()
