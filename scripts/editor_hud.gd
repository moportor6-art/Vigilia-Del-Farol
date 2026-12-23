extends Control
## Editor del HUD: arrastra cada pieza, cambia tamaño y opacidad, ocúltala. Tres diseños guardados.

const NOM := {"esquiva": "Esquivar", "tisana": "Tisana", "fulgor": "Definitiva", "poder": "Golpe cargado", "salto": "Saltar", "guardia": "Guardia", "bolsa": "Bolsa", "cambia": "Cambiar de bolsa", "monta": "Montura", "art1": "Artefacto 1", "art2": "Artefacto 2", "art3": "Artefacto 3", "pausa": "Pausa", "camara": "Cámara", "vida": "Vida y mejoras", "reloj": "Reloj", "mapa": "Minimapa", "auto": "AUTO", "palanca": "Palanca fija"}
var hud
var volver: Callable
var sel := "esquiva"
var arrastra := false
var barra: HBoxContainer
var titulo: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	titulo = hud._txt("", 24, Hud.LLAMA)
	add_child(titulo)
	titulo.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	titulo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	titulo.offset_top = -178
	barra = HBoxContainer.new()
	add_child(barra)
	barra.add_theme_constant_override("separation", 6)
	barra.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	barra.grow_horizontal = Control.GROW_DIRECTION_BOTH
	barra.offset_top = -130
	barra.offset_bottom = -80
	_botones()

func _pieza() -> Dictionary:
	var d: Dictionary = Data.diseno()
	if not d.has(sel): d[sel] = {"x": 0.0, "y": 0.0, "s": 1.0, "a": 1.0, "o": false}
	return d[sel]

func _botones() -> void:
	for c in barra.get_children(): c.queue_free()
	var pi: Dictionary = Data.diseno().get(sel, {"s": 1.0, "a": 1.0, "o": false})
	titulo.text = "%s: tamaño %d %%, opacidad %d %%%s" % [NOM[sel], roundi(pi["s"] * 100), roundi(pi["a"] * 100), ", oculto" if pi["o"] else ""]
	for q: Array in [["Tamaño −", func(): _pieza()["s"] = maxf(0.5, _pieza()["s"] - 0.1)], ["Tamaño +", func(): _pieza()["s"] = minf(2.0, _pieza()["s"] + 0.1)],
			["Opacidad −", func(): _pieza()["a"] = maxf(0.2, _pieza()["a"] - 0.1)], ["Opacidad +", func(): _pieza()["a"] = minf(1.0, _pieza()["a"] + 0.1)],
			["Mostrar" if pi["o"] else "Ocultar", func(): _pieza()["o"] = not _pieza()["o"] and sel != "pausa"],
			["Diseño %d" % (int(Data.aj["diseno"]) + 1), func(): Data.aj["diseno"] = (int(Data.aj["diseno"]) + 1) % 3], ["Restablecer", func(): Data.diseno().clear()]]:
		var b: Button = hud._bot(q[0], func(): q[1].call(); _botones(); queue_redraw(), 90, 17)
		b.custom_minimum_size.y = 50
		barra.add_child(b)
	var l: Button = hud._bot("Listo", func(): Data.save_store(hud.main.datos); volver.call(), 90, 19)
	l.custom_minimum_size.y = 50
	barra.add_child(l)

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		arrastra = false
		if ev.pressed:
			var cerca := 1e9
			for id: String in NOM:
				var e: Dictionary = hud.pieza(id)
				var dd: float = e["p"].distance_to(ev.position) - e["r"]
				if dd < cerca and dd < 30.0: cerca = dd; sel = id; arrastra = true
			_botones()
			queue_redraw()
	elif ev is InputEventMouseMotion and arrastra:
		var pi := _pieza()
		var m: float = -1.0 if Data.aj["zurdo"] and sel not in ["vida", "reloj", "pausa", "camara", "mapa", "auto"] else 1.0
		pi["x"] += ev.relative.x * m; pi["y"] += ev.relative.y
		# que nunca quede fuera de la pantalla
		var e: Dictionary = hud.pieza(sel)
		var q: Vector2 = e["p"].clamp(Vector2(30, 30), size - Vector2(30, 30)) - e["p"]
		pi["x"] += q.x * m; pi["y"] += q.y
		queue_redraw()

func _draw() -> void:
	for id: String in NOM:
		var e: Dictionary = hud.pieza(id)
		var a: float = 0.25 if e["o"] else e["a"]
		draw_circle(e["p"], e["r"], Color(0.13, 0.17, 0.24, 0.9 * a))
		draw_arc(e["p"], e["r"], 0, TAU, 48, Hud.LLAMA if id == sel else Color(Hud.PAPEL, 0.5 * a), 5 if id == sel else 2, true)
		if id in ["esquiva", "tisana", "fulgor", "poder", "salto", "guardia"]: hud.icono(self, id if id != "poder" else "pod_vigia" if id != "fulgor" else "ult_vigia", e["p"], e["r"] * 0.45, a)
		draw_string(hud.f_txt, e["p"] + Vector2(-90, e["r"] + 18), NOM[id], HORIZONTAL_ALIGNMENT_CENTER, 180, 16, Color(Hud.PAPEL, maxf(0.5, a)))
