extends RefCounted
## 2.31: lo que se cumple se queda «por cobrar» y se cobra todo de un toque: logros, misiones y tramos de la temporada.
## Lo pendiente vive en datos["porc"]: [{id, cera, chispas, titulo}]. No caduca.
static func de(d: Dictionary) -> Array:
	if not d.get("porc") is Array: d["porc"] = []
	return d["porc"]
static func apunta(d: Dictionary, id: String, cera: int, chispas: int, titulo := "") -> void:
	de(d).append({"id": id, "cera": cera, "chispas": chispas, "titulo": titulo})
static func falta(d: Dictionary, id: String) -> bool: return de(d).any(func(q): return q["id"] == id)
static func _tem(d: Dictionary) -> int:
	var T = load("res://scripts/temporada.gd"); var t: Dictionary = T.de(d); return maxi(0, T.tramo(t) - int(t["c"]))
static func cuantos(d: Dictionary) -> int: return de(d).size() + _tem(d)
static func _n(n: int, uno: String, varios: String) -> String: return "%d %s" % [n, uno if n == 1 else varios]
## Qué hay esperando: "2 logros, 1 misión y 3 tramos"
static func resumen(d: Dictionary) -> String:
	var mi: int = de(d).filter(func(q): return str(q["id"]).begins_with("mis_")).size(); var lo: int = de(d).size() - mi; var t := _tem(d); var l := []
	if lo > 0: l.append(_n(lo, "logro", "logros"))
	if mi > 0: l.append(_n(mi, "misión", "misiones"))
	if t > 0: l.append(_n(t, "premio de temporada", "premios de temporada"))
	return " y ".join([", ".join(l.slice(0, -1)), l[-1]]) if l.size() > 1 else "".join(l)
static func cobra(d: Dictionary) -> String:
	var ce := 0; var ch := 0; var ti := []
	for q: Dictionary in de(d):
		ce += int(q["cera"]); ch += int(q["chispas"])
		if q["titulo"] != "" and not q["titulo"] in d["titulos"]: d["titulos"].append(q["titulo"]); ti.append(q["titulo"])
	d["porc"] = []; Logros.premio(d, ce, ch)
	var o := []
	if ce > 0: o.append("+%d de cera" % ce)
	if ch > 0: o.append("+" + _n(ch, "chispa", "chispas"))
	if ti.size() == 1: o.append("título «%s»" % ti[0])
	elif ti.size() > 1: o.append("%d títulos" % ti.size())
	if _tem(d) > 0:
		var l: Array = load("res://scripts/temporada.gd").recoge(d)
		o.append("de la temporada: " + ", ".join(l) if l.size() < 4 else "%d premios de temporada" % l.size())
	return ", ".join(o)
## Botón que cobra y se cambia por lo cobrado. Lo comparten el final de la noche y Misiones y logros
static func boton(hud, d: Dictionary, luego: Callable, ancho := 300.0) -> Control:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6)
	v.add_child(hud._txt("Por cobrar: " + resumen(d), 21, Color("ffd890")))
	var b: Button = hud._bot("Cobrar todo", func():
		if cuantos(d) == 0: return
		var t := cobra(d); Data.save_store(d); hud.main.sfx.play("nivel")
		for x: Node in v.get_children(): x.queue_free()
		var l: Label = hud._txt("Cobrado: " + t, 21, Color("8df08a")); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = maxf(ancho, 420.0); v.add_child(l)
		luego.call(), ancho, 26)
	v.add_child(b); hud.encendido(b); return v
