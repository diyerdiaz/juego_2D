class_name Inventario
extends RefCounted
## Espacios con pilas de ítems. No conoce nodos. Los ítems se comparan por `id`.

signal cambiado

const ESPACIOS_POR_DEFECTO: int = 12

var _espacios: Array[PilaItem] = []


func _init(cantidad_de_espacios: int = ESPACIOS_POR_DEFECTO) -> void:
	_espacios.resize(cantidad_de_espacios)


func cantidad_espacios() -> int:
	return _espacios.size()


func espacio(indice: int) -> PilaItem:
	if indice < 0 or indice >= _espacios.size():
		return null
	return _espacios[indice]


func cantidad_de(item: DatosItem) -> int:
	var total: int = 0
	for pila in _espacios:
		if pila != null and pila.item.id == item.id:
			total += pila.cantidad
	return total


func puede_agregar(item: DatosItem, cantidad: int) -> bool:
	return item.max_pila >= 1 and cantidad <= _capacidad_libre_para(item)


func agregar(item: DatosItem, cantidad: int) -> int:
	if item.max_pila < 1:
		return maxi(cantidad, 0)
	var pendiente: int = maxi(cantidad, 0)
	pendiente = _llenar_pilas_existentes(item, pendiente)
	pendiente = _llenar_espacios_vacios(item, pendiente)
	if pendiente < cantidad:
		cambiado.emit()
	return pendiente


func quitar(item: DatosItem, cantidad: int) -> bool:
	if cantidad <= 0 or cantidad_de(item) < cantidad:
		return false
	var pendiente: int = cantidad
	for indice in _espacios.size():
		pendiente -= _quitar_de_espacio(indice, item, pendiente)
	cambiado.emit()
	return true


func _capacidad_libre_para(item: DatosItem) -> int:
	var libre: int = 0
	for pila in _espacios:
		if pila == null:
			libre += item.max_pila
		elif pila.item.id == item.id:
			libre += pila.hueco()
	return libre


func _llenar_pilas_existentes(item: DatosItem, pendiente: int) -> int:
	for pila in _espacios:
		if pendiente > 0 and pila != null and pila.item.id == item.id:
			var anadido: int = mini(pendiente, pila.hueco())
			pila.cantidad += anadido
			pendiente -= anadido
	return pendiente


func _llenar_espacios_vacios(item: DatosItem, pendiente: int) -> int:
	for indice in _espacios.size():
		if pendiente > 0 and _espacios[indice] == null:
			var colocado: int = mini(pendiente, item.max_pila)
			_espacios[indice] = PilaItem.new(item, colocado)
			pendiente -= colocado
	return pendiente


func _quitar_de_espacio(indice: int, item: DatosItem, maximo: int) -> int:
	var pila: PilaItem = _espacios[indice]
	if pila == null or pila.item.id != item.id:
		return 0
	var quitado: int = mini(maximo, pila.cantidad)
	pila.cantidad -= quitado
	if pila.cantidad == 0:
		_espacios[indice] = null
	return quitado
