class_name Cerveza
extends Node2D
## Botella de cerveza de la alborada: está en la mesa, cae al suelo cuando la emboscada y la
## roba un Gruñón. El `indice` dice cuál de las cuatro es (y qué elfo la recibe).

@export_range(0, 3) var indice: int = 0
