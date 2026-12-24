extends Node
## 1.713: paquetes aparte de la capa (hoy, los mapas grandes). La lista viaja en la capa (paquetes.json) y cada uno se baja
## solo una vez: mientras no cambie, las actualizaciones no lo repiten. Mientras falta, ese mapa sale cerrado con su aviso.
## El actualizador de la app base no se puede cambiar por capas; por eso esto va aparte. (Sin class_name.)
signal cambio
const DIR := "user://paquetes/"
const TROZO := 2097152
var lista := {}
var estado := ""          # lo que se enseña en el mapa cerrado
var ocupado := false
var _h: HTTPRequest

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(DIR)
	if FileAccess.file_exists("res://paquetes.json") or ResourceLoader.exists("res://paquetes.json"):
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://paquetes.json"))
		if j is Dictionary: lista = j
	for k: String in lista:
		if not tiene(k): _carga(k)

## ¿Están ya sus archivos en el juego?
func tiene(k: String) -> bool:
	return (lista[k]["trae"] as Array).all(func(f): return FileAccess.file_exists("res://" + str(f)))

func _carga(k: String) -> bool:
	var f: String = DIR + str(lista[k]["file"])
	if not FileAccess.file_exists(f): return false
	if FileAccess.get_md5(f) != lista[k]["md5"] or not ProjectSettings.load_resource_pack(f, false):
		DirAccess.remove_absolute(f)
		return false
	return tiene(k)

## Baja lo que falte. Se llama al abrir y cada vez que se vuelve al menú
func mira() -> void:
	if ocupado: return
	ocupado = true
	for k: String in lista:
		if tiene(k) or _carga(k): continue
		estado = "Bajando el mapa…"; cambio.emit()
		var ok := false
		for u: String in [Updater.base_url, Updater.ESPEJO]:
			ok = await _baja(u + str(lista[k]["file"]), k)
			if ok: break
		estado = "" if ok else "Falta bajar el mapa: conecta y vuelve al menú"
		if ok: _limpia()
		cambio.emit()
	ocupado = false

func _baja(url: String, k: String) -> bool:
	if _h == null:
		_h = HTTPRequest.new(); _h.use_threads = true; _h.timeout = 30.0; _h.accept_gzip = false
		add_child(_h)
	var tam := int(lista[k]["size"])
	var par: String = DIR + str(lista[k]["file"]) + ".part"
	if not FileAccess.file_exists(par): FileAccess.open(par, FileAccess.WRITE).close()
	var f := FileAccess.open(par, FileAccess.READ_WRITE)
	if f == null: return false
	var van := f.get_length()
	f.seek(van)
	var mal := 0
	while van < tam:
		if _h.request(url, PackedStringArray(["Range: bytes=%d-%d" % [van, mini(van + TROZO, tam) - 1]])) != OK: f.close(); return false
		var r: Array = await _h.request_completed
		if r[0] != HTTPRequest.RESULT_SUCCESS or int(r[1]) not in [200, 206] or (r[3] as PackedByteArray).is_empty():
			mal += 1
			if mal > 2: f.close(); return false
			await get_tree().create_timer(1.5 * mal).timeout
			continue
		if int(r[1]) == 200 and van > 0: f.close(); f = FileAccess.open(par, FileAccess.WRITE); van = 0      # sin Range: llega entero
		f.store_buffer(r[3]); van += (r[3] as PackedByteArray).size()
		estado = "Bajando el mapa… %d %%" % int(100.0 * van / tam); cambio.emit()
	f.close()
	if van != tam or FileAccess.get_md5(par) != lista[k]["md5"]: DirAccess.remove_absolute(par); return false
	DirAccess.rename_absolute(par, DIR + str(lista[k]["file"]))
	return _carga(k)

func _limpia() -> void:
	var usa := lista.values().map(func(q): return str(q["file"]))
	for f in DirAccess.get_files_at(DIR): if not f.trim_suffix(".part") in usa: DirAccess.remove_absolute(DIR + f)
