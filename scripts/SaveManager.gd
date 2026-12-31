extends RefCounted
## Lectura y escritura de user://savegame.save (JSON). En Web se guarda en el navegador.

const PATH: String = "user://savegame.save"
const VERSION: int = 1

static func has_save() -> bool:
	return FileAccess.file_exists(PATH)

static func write(night: int, customer_index: int, copper: int, decor: Array[String]) -> bool:
	var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		push_warning("No se pudo guardar: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify({
		"version": VERSION,
		"night": night,
		"customer_index": customer_index,
		"copper": copper,
		"decor": decor
	}))
	file.close()
	return true

## Devuelve un diccionario vacío si no hay partida o el archivo está dañado.
static func read() -> Dictionary:
	if not has_save():
		return {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not data is Dictionary:
		return {}
	for key: String in ["night", "customer_index", "copper"]:
		if not (data as Dictionary).get(key) is float:
			return {}
	if not (data as Dictionary).get("decor") is Array:
		return {}
	return data
