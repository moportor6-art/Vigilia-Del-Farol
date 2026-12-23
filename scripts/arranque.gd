extends Node
## 1.4: lo primero que se abre. Si una actualización no consigue llegar al menú dos veces seguidas, la quita y vuelve
## a la anterior. No depende de nada más del juego, para que funcione aunque lo demás esté roto.

const DIR := "user://actualizador/"
const EST := DIR + "estado.json"
const CUENTA := DIR + "arranques.json"
const ANT := "user://actualizador_ant/"        # aparte: el actualizador borra las capas viejas de su carpeta

static func _json(r: String) -> Dictionary:
	if not FileAccess.file_exists(r): return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(r))
	return d if d is Dictionary else {}

static func _pon(r: String, d: Dictionary) -> void:
	var f := FileAccess.open(r, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d))

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ANT)
	var es := _json(EST)
	var v := str(es.get("version", ""))
	var c := _json(CUENTA)
	var n: int = (int(c.get("n", 0)) if str(c.get("v", "")) == v else 0) + 1
	if v != "" and n > 2 and _vuelve(es): return
	if v != "": _pon(CUENTA, {"v": v, "n": n})
	var s = load("res://scripts/main.gd")
	if s == null or not s.can_instantiate():
		if v != "" and _vuelve(es): return
	var m := Node3D.new()
	m.set_script(s)
	m.name = "Main"
	add_child(m)

## Quita la capa que falla. Con copia de la anterior, la pone; sin copia, arranca la de la app
func _vuelve(es: Dictionary) -> bool:
	var mala := str(es.get("version", ""))
	var a := _json(ANT + "estado.json")
	var nuevo := {"base": es.get("base", ""), "bad_md5": es.get("md5", "")}
	if str(a.get("version", "")) not in ["", mala] and str(a.get("base", "")) == str(es.get("base", "")) and FileAccess.get_md5(ANT + str(a["file"])) == str(a["md5"]):
		if DirAccess.copy_absolute(ANT + str(a["file"]), DIR + str(a["file"])) == OK:
			for k: String in ["version", "file", "md5"]: nuevo[k] = a[k]
	_pon(EST, nuevo)
	_pon(CUENTA, {"v": str(nuevo.get("version", "")), "n": 0, "quitada": mala})
	print("Arranque: la v%s falló y se quita" % mala)
	OS.set_restart_on_exit(true, OS.get_cmdline_args())
	get_tree().quit()
	return true

## El menú lleva unos segundos en pantalla: esta versión funciona. Se guarda copia por si la próxima falla
static func sana() -> String:
	var es := _json(EST)
	var v := str(es.get("version", ""))
	var c := _json(CUENTA)
	var q := str(c.get("quitada", ""))
	if v != "" or q != "": _pon(CUENTA, {"v": v, "n": 0})
	var fi := str(es.get("file", ""))
	if v != "" and fi != "" and Updater.installed == v and str(_json(ANT + "estado.json").get("md5", "")) != str(es.get("md5", "")):
		DirAccess.make_dir_recursive_absolute(ANT)
		if DirAccess.copy_absolute(DIR + fi, ANT + fi) == OK:
			var vie := str(_json(ANT + "estado.json").get("file", ""))
			_pon(ANT + "estado.json", {"base": es.get("base", ""), "version": v, "file": fi, "md5": es.get("md5", "")})
			if vie != "" and vie != fi: DirAccess.remove_absolute(ANT + vie)
	return q
