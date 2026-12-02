class_name AlboradaDiciembre
extends EventoConElfos
## Alborada de diciembre: pólvora sobre la granja y, en un claro junto al sendero, cuatro elfos
## brindando con cerveza alrededor de una mesita. El jugador pulsa E y un elfo le ofrece una.

signal cerveza_ofrecida

@onready var _zona: ZonaInteractuable = $ZonaBrindis


func _ready() -> void:
	_zona.interactuada.connect(ofrecer_cerveza)


func ofrecer_cerveza() -> void:
	var elfo: Elfo = elfos[_turno % elfos.size()]
	_turno += 1
	elfo.decir(celebracion.frase_ofrecimiento, celebracion.duracion_globo)
	cerveza_ofrecida.emit()
