extends Control
## 2.3: elegir golpe cargado y remate para hacha, mazo y arco
const Te := preload("res://scripts/tecnicas.gd")
var hud
var datos: Dictionary
var volver: Callable
var fam := ""
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var l: Array = Te.lleva(datos["equipo"]); fam = l[0] if not l.is_empty() else "hacha"
	pinta()
func pinta() -> void:
	for x: Node in get_children(): x.queue_free()
	var cl: String = Data.pj(datos)["clase"]; var n: int = Te.nivel(datos, fam); var x := int(Te.de(datos)["xp"].get(fam, 0)); var mia: bool = fam in Te.lleva(datos["equipo"])
	var v := VBoxContainer.new(); add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_left = 50; v.offset_right = -50; v.offset_top = 18; v.offset_bottom = -14; v.add_theme_constant_override("separation", 8)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); v.add_child(h)
	var t: Label = hud._txt("Técnicas", 42, Hud.LLAMA, true); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(t)
	for f: String in Te.FAM:
		var b: Button = hud._bot("%s, dominio %d" % [Te.FAM[f], Te.nivel(datos, f)], func(): fam = f; pinta(), 220, 20); b.custom_minimum_size.y = 50; h.add_child(b)
		if f == fam: hud.encendido(b)
	var bv: Button = hud._bot("Equipo", func(): _sal(), 140, 22); bv.custom_minimum_size.y = 50; h.add_child(bv)
	var ba := Control.new(); ba.custom_minimum_size.y = 34; v.add_child(ba)
	var de := Te.pide(n); var a := Te.pide(n + 1)
	ba.draw.connect(func():
		var tx: String = "Dominio al máximo" if n >= Te.TOPE else "%d de %d bajas con %s para el dominio %d" % [x, a, {"hacha": "hacha", "mazo": "mazo", "arco": "arco o ballesta"}[fam], n + 1]
		if not mia: tx += ". Ahora no llevas: equípate %s para usarlas" % {"hacha": "un hacha o alabarda", "mazo": "un mazo o maza", "arco": "un arco (Cazadora o Ballestero)"}[fam]
		ba.draw_string(hud.f_txt, Vector2(0, 18), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Hud.PAPEL if mia else Color("ffb0a0"))
		ba.draw_rect(Rect2(0, 26, ba.size.x, 7), Color("2a3242")); ba.draw_rect(Rect2(0, 26, ba.size.x * (1.0 if n >= Te.TOPE else float(x - de) / float(a - de)), 7), Hud.LLAMA))
	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(sc)
	var w := VBoxContainer.new(); w.size_flags_horizontal = Control.SIZE_EXPAND_FILL; w.add_theme_constant_override("separation", 6); sc.add_child(w)
	for q: Array in [["c", "Golpe cargado"], ["r", "Cada tercer disparo" if fam == "arco" else "Remate: el tercer golpe"]]:
		w.add_child(hud._txt(q[1], 24, Hud.LLAMA, true))
		var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 8); w.add_child(g)
		var pu: String = Te.puesta(datos, cl, fam, q[0]); var pod: Array = Clases.C[cl]["pod"]
		_carta(g, "pod_" + cl if q[0] == "c" else "farol", "%s, de %s" % [pod[0], Clases.C[cl]["n"]] if q[0] == "c" else "El de siempre", "%s  Vuelve en %s s." % [pod[1], String.num(pod[2]).replace(".", ",").trim_suffix(",0")] if q[0] == "c" else "Sin técnica.", true, pu == "", func(): _pon(cl, q[0], ""))
		for k: String in Te.T:
			var c: Array = Te.T[k]
			if c[2] != fam or c[3] != q[0]: continue
			var ab: bool = Te.abierta(datos, k)
			_carta(g, "tec_" + k, c[0], (c[1] + ("  Vuelve en %s s." % String.num(c[5]).replace(".", ",").trim_suffix(",0") if q[0] == "c" else "")) if ab else "%s  Pide dominio %d." % [c[1], c[6]], ab, pu == k, func(): _pon(cl, q[0], k))
	bv.grab_focus.call_deferred()
func _pon(cl: String, ti: String, k: String) -> void:
	Te.elige(datos, cl, fam, ti, k); Data.save_store(datos); hud.main.sfx.play("boton")
	if hud.g != null and not hud.g.demo: hud.g.equipar()
	pinta()
func _sal() -> void:
	hud.ver_equipo()
func _carta(g: Control, ic: String, no: String, tx: String, ab: bool, on: bool, fn: Callable) -> void:
	var b: Button = hud._bot("", fn, 300); b.custom_minimum_size = Vector2(0, 74); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.disabled = not ab; g.add_child(b)
	if on: hud.encendido(b)
	b.draw.connect(func():
		var a := 1.0 if ab else 0.45
		hud.icono(b, ic, Vector2(40, b.size.y / 2), 24.0, a)
		b.draw_string(hud.f_txt, Vector2(78, 27), no, HORIZONTAL_ALIGNMENT_LEFT, b.size.x - 90, 21, Color(Color("fff6e0") if on else Hud.LLAMA, a))
		b.draw_multiline_string(hud.f_txt, Vector2(78, 46), tx, HORIZONTAL_ALIGNMENT_LEFT, b.size.x - 90, 15, 2, Color(Color("f1e3c6"), maxf(a, 0.6))))
