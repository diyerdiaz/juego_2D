class_name DatosSuelo
extends Resource
## Datos del suelo de una parcela, comunes a todos los cultivos.

## Nutrientes (0 a 1) que tiene la tierra al prepararla, antes de abonar.
@export_range(0.0, 1.0) var nutrientes_iniciales_suelo: float = 0.0
