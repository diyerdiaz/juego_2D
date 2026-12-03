class_name EventoConElfos
extends EventoFestivo
## Evento festivo con un grupo de elfos que celebran: actúan y se turnan para decir las frases
## de sus datos. La pólvora (nodo `Fuegos`) es opcional. Las celebraciones concretas añaden lo
## suyo (mesa, año en el cielo, velitas).

@export var celebracion: DatosCelebracion
@export var escena_elfo: PackedScene
## Si es false, la pólvora no arranca con el evento (un reto la lanza como premio).
@export var polvora_al_iniciar: bool = true

var elfos: Array[Elfo] = []

var _turno: int = 0

@onready var _fuegos: FuegosArtificiales = get_node_or_null("Fuegos") as FuegosArtificiales
@onready var _temporizador: Timer = $TemporizadorFrases


func iniciar() -> void:
	_crear_elfos()
	if _fuegos != null and polvora_al_iniciar:
		_fuegos.iniciar_espectaculo()
	_temporizador.wait_time = celebracion.intervalo_frases
	_temporizador.timeout.connect(decir_siguiente)
	_temporizador.start()


func finalizar() -> void:
	if _fuegos != null:
		_fuegos.detener()
	_temporizador.stop()
	super.finalizar()


## Un elfo, por turnos, dice la siguiente frase de la celebración.
func decir_siguiente() -> GloboDialogo:
	var frase: String = celebracion.frases[_turno % celebracion.frases.size()]
	var elfo: Elfo = elfos[_turno % elfos.size()]
	_turno += 1
	return elfo.decir(texto_de(frase), celebracion.duracion_globo)


## Punto de extensión: las celebraciones que dependen de la fecha transforman la frase aquí.
func texto_de(frase: String) -> String:
	return frase


func _crear_elfos() -> void:
	for indice in celebracion.posiciones.size():
		var elfo := escena_elfo.instantiate() as Elfo
		elfo.variante = indice
		elfo.position = celebracion.posiciones[indice]
		add_child(elfo)
		elfo.actuar(celebracion.accion)
		elfos.append(elfo)
		if _fuegos != null:
			_fuegos.lanzadores.append(elfo)
