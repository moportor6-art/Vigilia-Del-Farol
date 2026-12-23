extends Node
## Autoload "Updater" (0.1): actualizador por capas de código (.pck) desde el repo público, optimizado
## desde el primer momento con lo aprendido en Hytale Survivor:
## - La base (APK/EXE) trae todos los recursos; cada capa solo trae código y lleva TODO el código desde la base,
##   así que solo se baja la última.
## - Busca en segundo plano al abrir el juego (y desde Ajustes). Si llega a mitad de partida se aplica al volver al menú.
## - Descarga por trozos con Range: si se corta (o se cierra el juego) sigue donde iba.
## - Comprueba tamaño y MD5 antes de aplicar; si algo falla se queda la versión anterior (nunca deja el juego roto).
## - Si una capa no carga al arrancar, se descarta sola y arranca la versión anterior.
## - Si hace falta un APK/EXE nuevo (app_min mayor que la base), lo avisa y da el enlace.

signal status(text: String)
signal progress(done: int, total: int)
signal update_ready(version: String, notes: String)
signal app_required(url: String, version: String)

## Versión del APK/EXE instalado (la del build base)
const BASE_VERSION := "0.55"
## Repo PÚBLICO solo para actualizaciones (el juego y los recursos están en el repo privado)
const REPO_RAW := "https://raw.githubusercontent.com/moportor6-art/McDungeon2-Survivor-Actualizador/main/vigilia/"
const URL_FILE := "res://actualizador_url.txt"
const DIR := "user://actualizador/"
const STATE := DIR + "estado.json"
const PART := DIR + "descarga.part"
const CHUNK := 1048576 * 2       # 2 MB por trozo
const RETRIES := 4

var installed := ""        # versión de la capa cargada ("" = solo la base)
var busy := false
var checked := false
var pending := ""          # capa lista esperando reinicio
var notes := ""
## Segunda ruta con los mismos archivos, para redes WiFi que no dejan llegar a GitHub
const ESPEJO := "https://cdn.jsdelivr.net/gh/moportor6-art/McDungeon2-Survivor-Actualizador@main/vigilia/"
var base_url := REPO_RAW
var _http: HTTPRequest

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var st := _read_state()
	if st.has("base") and str(st["base"]) != BASE_VERSION:
		_clear_layers()   # APK/EXE nuevo: las capas viejas y lo a medio bajar no sirven
		return
	var file := str(st.get("file", ""))
	if file == "":
		return
	if FileAccess.file_exists(DIR + file) and FileAccess.get_md5(DIR + file) == str(st.get("md5", "")) \
			and ProjectSettings.load_resource_pack(DIR + file, true):
		installed = str(st.get("version", ""))
		print("Actualizador: capa v%s cargada" % installed)
	else:
		# No carga: se descarta, se recuerda para no volver a bajarla y se arranca con la base
		push_warning("Actualizador: la capa instalada no es válida, se usa la base")
		var bad := str(st.get("md5", ""))
		_clear_layers()
		_write_state({"base": BASE_VERSION, "bad_md5": bad})

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if FileAccess.file_exists(URL_FILE):
		var u := FileAccess.get_file_as_string(URL_FILE).strip_edges()
		if u.begins_with("https://"):
			base_url = u if u.ends_with("/") else u + "/"
	if OS.get_environment("VIGILIA_UPDATE_URL") != "":
		base_url = OS.get_environment("VIGILIA_UPDATE_URL")
	_ensure_http()

func _ensure_http() -> void:
	if _http != null:
		return
	_http = HTTPRequest.new()
	_http.use_threads = true
	_http.timeout = 30.0
	_http.accept_gzip = false
	add_child(_http)

func current_version() -> String:
	return installed if installed != "" else BASE_VERSION

func platform_key() -> String:
	match OS.get_name():
		"Android": return "android"
		"Windows": return "windows"
	return "linux"

static func vnum(v: String) -> float:
	return float(v) if v.is_valid_float() else 0.0

## Petición a memoria (manifiesto o un trozo). Devuelve [ok, código, cuerpo]
func _fetch(url: String, headers := PackedStringArray()) -> Array:
	_ensure_http()
	if _http.request(url, headers) != OK:
		return [false, 0, PackedByteArray()]
	var res: Array = await _http.request_completed
	return [res[0] == HTTPRequest.RESULT_SUCCESS, int(res[1]), res[3]]

## Busca actualización. manual = desde Ajustes (dice siempre algo)
func check(manual := false) -> void:
	if busy:
		return
	busy = true
	checked = true
	if manual:
		status.emit("Buscando actualizaciones…")
	var r: Array = await _fetch(base_url + "manifest.json?t=%d" % Time.get_unix_time_from_system())
	if (not r[0] or r[1] != 200) and base_url != ESPEJO:
		base_url = ESPEJO
		r = await _fetch(base_url + "manifest.json")
	if not r[0] or r[1] != 200:
		busy = false
		base_url = REPO_RAW
		status.emit(("Sin conexión con el servidor. Prueba con datos móviles." if not r[0] else "Servidor de actualizaciones no disponible (%d)" % r[1]) if manual else "")
		return
	var m = JSON.parse_string((r[2] as PackedByteArray).get_string_from_utf8())
	if not m is Dictionary:
		busy = false
		status.emit("Manifiesto inválido" if manual else "")
		return
	var latest := str(m.get("latest", BASE_VERSION))
	notes = str(m.get("notes", ""))
	if vnum(str(m.get("app_min", BASE_VERSION))) > vnum(BASE_VERSION):
		busy = false
		status.emit("La v%s trae contenido nuevo: hay que instalar la app completa una vez. Las siguientes se instalan solas." % latest)
		app_required.emit(str(m.get("app_url", {}).get(platform_key(), "")), latest)
		return
	if vnum(latest) <= vnum(current_version()) or pending == latest:
		busy = false
		status.emit(("Tienes la última versión (v%s)" % current_version()) if manual else "")
		return
	var layer: Dictionary = m.get("layers", {}).get(latest, {}).get(platform_key(), {})
	if str(layer.get("file", "")) == "" or str(layer.get("md5", "")) == str(_read_state().get("bad_md5", "-")):
		busy = false
		status.emit("La v%s no se pudo cargar en este dispositivo; se esperará a la siguiente" % latest if manual else "")
		return
	var ok: bool = await _download(base_url + str(layer["file"]), int(layer.get("size", 0)), str(layer.get("md5", "")), latest)
	if not ok and base_url != ESPEJO:
		base_url = ESPEJO
		ok = await _download(base_url + str(layer["file"]), int(layer.get("size", 0)), str(layer.get("md5", "")), latest)
	if not ok:
		busy = false
		checked = false     # se reintenta al volver al menú (seguirá donde iba)
		return
	var file := str(layer["file"])
	_clear_layers(file)
	DirAccess.rename_absolute(PART, DIR + file)
	_write_state({"base": BASE_VERSION, "version": latest, "file": file, "md5": str(layer.get("md5", "")), "bad_md5": str(_read_state().get("bad_md5", ""))})
	pending = latest
	busy = false
	status.emit("v%s lista" % latest)
	update_ready.emit(latest, notes)

## Descarga reanudable por trozos (Range). Guarda qué versión se estaba bajando para seguir otro día.
func _download(url: String, size: int, md5: String, ver: String) -> bool:
	var st := _read_state()
	var part: Dictionary = st.get("part", {})
	if str(part.get("md5", "")) != md5 or not FileAccess.file_exists(PART):
		if FileAccess.file_exists(PART):
			DirAccess.remove_absolute(PART)
		part = {"md5": md5, "version": ver}
		st["part"] = part
		st["base"] = BASE_VERSION
		_write_state(st)
		FileAccess.open(PART, FileAccess.WRITE).close()
	var f := FileAccess.open(PART, FileAccess.READ_WRITE)
	if f == null:
		status.emit("No se pudo guardar la actualización")
		return false
	var got := f.get_length()
	f.seek(got)
	var fails := 0
	while size <= 0 or got < size:
		var last := (got + CHUNK - 1) if size <= 0 else mini(got + CHUNK, size) - 1
		var r: Array = await _fetch(url, PackedStringArray(["Range: bytes=%d-%d" % [got, last]]))
		if not r[0] or not (r[1] == 206 or r[1] == 200):
			fails += 1
			if fails > RETRIES:
				f.close()
				status.emit("Se cortó la descarga: seguirá donde iba la próxima vez")
				return false
			await get_tree().create_timer(1.5 * fails).timeout
			continue
		fails = 0
		var body: PackedByteArray = r[2]
		if r[1] == 200 and got > 0:
			# El servidor no admite Range: empieza de cero con la respuesta completa
			f.close()
			f = FileAccess.open(PART, FileAccess.WRITE)
			got = 0
		f.store_buffer(body)
		got += body.size()
		progress.emit(got, size)
		status.emit("Descargando v%s… %d%% (%.1f / %.1f MB)" % [ver, int(100.0 * got / maxf(1.0, size)), got / 1048576.0, size / 1048576.0])
		if r[1] == 200 or body.is_empty() or (size <= 0 and body.size() < CHUNK):
			break
	f.close()
	if (size > 0 and got != size) or (md5 != "" and FileAccess.get_md5(PART) != md5):
		DirAccess.remove_absolute(PART)
		status.emit("La descarga llegó dañada; se volverá a bajar")
		return false
	return true

## Reinicia el juego para cargar la capa nueva (Android y PC se vuelven a abrir solos)
func restart() -> void:
	OS.set_restart_on_exit(true, OS.get_cmdline_args())
	get_tree().quit()

func _read_state() -> Dictionary:
	if not FileAccess.file_exists(STATE):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(STATE))
	return d if d is Dictionary else {}

func _write_state(d: Dictionary) -> void:
	var f := FileAccess.open(STATE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))

func _clear_layers(keep := "") -> void:
	var d := DirAccess.open(DIR)
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".pck") and f != keep:
			d.remove(f)
	if keep == "":
		d.remove("estado.json")
