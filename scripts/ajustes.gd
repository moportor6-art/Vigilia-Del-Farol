extends Control
## Ajustes por secciones: menú a la izquierda, solo la sección elegida a la derecha.
## (Sin class_name: llega por el actualizador.)

const SEC := [["rend", "Rendimiento y FPS"], ["graf", "Gráficos"], ["audio", "Audio"], ["cam", "Cámara"], ["ctrl", "Controles"], ["piloto", "AUTO"], ["ui", "Interfaz"], ["datos", "Datos y versión"]]
const CLAVES := {"rend": ["perfil", "fps", "vsync", "ver_fps", "escala", "detalle", "auto"], "graf": ["sombras", "msaa", "particulas", "t_arma", "halo", "resplandor", "brillo", "pantalla"],
	"audio": ["v_gen", "v_mus", "v_efe", "v_amb"], "cam": ["guia", "vista", "fov", "temblor"], "ctrl": ["rotulos", "zurdo", "fijo", "palanca", "muerta", "vibra", "vib_m"], "piloto": ["au_on", "au_mej", "au_est", "au_tis", "au_bolsa", "au_def", "au_art", "au_eq"], "ui": ["consejos", "ui", "texto", "dalton", "calma_luz", "numeros", "mapa", "confirma"]}
static var sec := "rend"
var hud
var volver: Callable
var filas: VBoxContainer
var msj: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pintar()

func pon(k: String, v) -> void:
	Data.aj[k] = v
	hud.main.aplicar()
	Data.save_store(hud.main.datos)

func pintar() -> void:
	for c in get_children(): c.queue_free()
	var v := VBoxContainer.new()
	add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 50; v.offset_right = -50; v.offset_top = 16; v.offset_bottom = -20
	v.add_child(hud._txt("Ajustes", 52, Hud.LLAMA, true))
	var h := HBoxContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 34)
	v.add_child(h)
	var iz := VBoxContainer.new()
	iz.add_theme_constant_override("separation", 6)
	h.add_child(iz)
	for q: Array in SEC:
		var b: Button = hud._bot(q[1], func(): sec = q[0]; pintar(), 270, 21)
		b.name = "S_" + q[0]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 52
		if q[0] == sec: _encendido(b)
		iz.add_child(b)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	iz.add_child(sp)
	iz.add_child(hud._bot("Volver", volver, 270))
	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	h.add_child(sc)
	filas = VBoxContainer.new()
	filas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filas.add_theme_constant_override("separation", 8)
	sc.add_child(filas)
	call("_s_" + sec)
	if CLAVES.has(sec):
		var b: Button = hud._bot("Restablecer esta sección", func():
			for k: String in CLAVES[sec]: Data.aj[k] = Data.AJ_DEF[k]
			pon(CLAVES[sec][0], Data.aj[CLAVES[sec][0]]); pintar(), 300, 18)
		b.custom_minimum_size.y = 46
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		filas.add_child(b)

func _encendido(b: Button) -> void:
	if not b.is_inside_tree():
		b.tree_entered.connect(_encendido.bind(b), CONNECT_ONE_SHOT)   # el tema solo se conoce dentro del árbol
		return
	Hud.Marco.enciende(b)

func _fila(t: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var l: Label = hud._txt(t, 22)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(l)
	filas.add_child(h)
	return h

func _elige(t: String, k: String, nombres: Array, valores: Array, fn = null) -> void:
	var h := _fila(t)
	for i in nombres.size():
		var b: Button = hud._bot(nombres[i], func():
			if fn != null: fn.call(valores[i])
			else: pon(k, valores[i])
			pintar(), 74, 18)
		b.custom_minimum_size.y = 46
		if is_equal_approx(float(Data.aj[k]), float(valores[i])): _encendido(b)
		h.add_child(b)

func _si(t: String, k: String) -> void:
	_elige(t, k, ["No", "Sí"], [0, 1], func(x): pon(k, x == 1))

func _barra(t: String, k: String, a: float, b: float, paso: float, pct := true) -> void:
	var h := _fila(t)
	var s := HSlider.new()
	s.min_value = a; s.max_value = b; s.step = paso; s.value = float(Data.aj[k])
	s.custom_minimum_size = Vector2(300, 46)
	var l: Label = hud._txt("", 21)
	l.custom_minimum_size.x = 66
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var f := func(x: float): l.text = ("%d %%" % roundi(x * 100)) if pct else "%+d" % roundi(x)
	f.call(s.value)
	s.value_changed.connect(func(x: float): f.call(x); Data.aj[k] = x; hud.main.aplicar())
	s.drag_ended.connect(func(_c): Data.save_store(hud.main.datos))
	h.add_child(s); h.add_child(l)

func _nota(t: String) -> Label:
	var l: Label = hud._txt(t, 19, Color("b9c3d6"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	filas.add_child(l)
	return l

func _s_rend() -> void:
	_elige("Perfil", "perfil", ["Batería", "Móvil", "Poco F8 Ultra", "PC RX 7800 XT"], [0, 1, 2, 3], func(i): Data.perfil(i); pon("perfil", i))
	_nota("El perfil cambia de una vez esta sección y la de Gráficos. Para tu equipo (%s): %s." % [RenderingServer.get_video_adapter_name(), ["Batería", "Móvil", "Poco F8 Ultra", "PC RX 7800 XT"][Data.detecta()]])
	_elige("Límite de FPS", "fps", ["30", "60", "90", "120", "Sin límite"], [30, 60, 90, 120, 0])
	_si("Sincronía vertical (VSync)", "vsync")
	_si("Mostrar FPS", "ver_fps")
	_elige("Resolución 3D", "escala", ["60 %", "80 %", "100 %", "125 %", "150 %"], [0.6, 0.8, 1.0, 1.25, 1.5])
	_si("Bajar la resolución sola si caen los FPS", "auto")
	_elige("Detalle de las criaturas", "detalle", ["Simple", "Automático", "Completo"], [0, 1, 2])
	_nota("Automático simplifica solo a las que están lejos cuando hay una multitud.")

func _s_graf() -> void:
	_elige("Sombras", "sombras", ["No", "Bajas", "Medias", "Altas"], [0, 1, 2, 3])
	_elige("Suavizado de bordes", "msaa", ["No", "2x", "4x"], [0, 1, 2])
	_elige("Partículas del clima", "particulas", ["No", "Pocas", "Normales", "Muchas"], [0.0, 0.4, 1.0, 1.8])
	_elige("Tamaño de las armas", "t_arma", ["Original", "Grande", "Enorme"], [0, 1, 2], func(i): pon("t_arma", i); hud.main.game.equipar())
	_elige("Halo del arma", "halo", ["No", "Suave", "Completo"], [0, 1, 2], func(i): pon("halo", i); hud.main.game.equipar())
	_si("Resplandor de las luces", "resplandor")
	_barra("Brillo", "brillo", 0.6, 1.6, 0.05)
	if not OS.has_feature("mobile"): _si("Pantalla completa", "pantalla")
	if hud.g != null: _nota("Las partículas cambian en la próxima salida.")

func _s_audio() -> void:
	_barra("General", "v_gen", 0, 1, 0.05); _barra("Música", "v_mus", 0, 1, 0.05)
	_barra("Efectos", "v_efe", 0, 1, 0.05); _barra("Ambiente", "v_amb", 0, 1, 0.05)

func _s_cam() -> void:
	_elige("Vista", "vista", ["Normal", "Lejana", "Desde arriba"], [0, 1, 2])
	_elige("Otras vistas", "vista", ["Isométrica", "Al hombro", "A ras de suelo"], [3, 4, 5])
	_nota("Durante la noche se cambia con el botón de cámara (V en PC, botón de vista en mando). Al hombro y a ras de suelo, la cámara va detrás de ti y gira al moverte de lado. Con mando se gira con la palanca derecha; en PC, con Z y X.")
	_barra("Apertura", "fov", -8, 12, 1, false)
	_si("Halo que guía al objetivo", "guia")
	_si("Temblor en golpes fuertes", "temblor")

func _s_ctrl() -> void:
	_si("Modo zurdo (botones a la izquierda)", "zurdo")
	_elige("Palanca", "fijo", ["Donde toques", "Fija"], [0, 1], func(x): pon("fijo", x == 1))
	_barra("Tamaño de la palanca", "palanca", 0.6, 1.6, 0.05)
	_barra("Zona muerta", "muerta", 0.0, 0.4, 0.02)
	_nota("Mantén Esquivar para correr. Salta y vuelve a pulsar para abrir la capa. Sube la Guardia justo antes del golpe: lo paras y tu siguiente golpe pega 2,6 veces más.")
	_si("Nombre debajo de cada botón", "rotulos")
	if OS.has_feature("mobile"): _si("Vibrar al recibir daño", "vibra")
	_si("Vibración del mando", "vib_m")
	_nota("Mando: palanca izquierda mover, A esquivar (mantener: correr), arriba saltar, LT guardia, RT golpe cargado, X tisana, Y definitiva, LB, RB y B artefactos, izquierda y derecha la bolsa, Start pausa.")
	_nota("PC: WASD mover, Espacio esquivar (mantener: correr), F saltar (otra vez: abrir la capa), C guardia, G usar la bolsa, T cambiarla, E tisana, Q definitiva, R o clic derecho (mantener) golpe cargado, 1 a 3 artefactos, Esc pausa.")

func _s_piloto() -> void:
	_nota("El botón AUTO de la noche enciende y apaga todo esto a la vez (B en PC, pulsar la palanca izquierda en mando). Moverte, esquivar y cubrirte sigue siendo cosa tuya.")
	_si("AUTO encendido", "au_on")
	_si("Elegir mejoras sin parar la partida", "au_mej")
	_elige("Qué prefiere", "au_est", ["Se adapta", "Ataque", "Defensa"], [0, 1, 2])
	_nota("Se adapta: tira a defensa si vas justa de vida y a ataque con un jefe delante. Siempre busca evoluciones.")
	_si("Beber la tisana", "au_tis")
	_si("Usar la bolsa", "au_bolsa")
	_si("Soltar la definitiva", "au_def")
	_si("Usar los artefactos", "au_art")
	_si("Ponerte lo mejor que recojas", "au_eq")
	_nota("El reto de llegar al alba sin tisana no se cumple si AUTO la bebe: apágala aquí antes.")

func _s_ui() -> void:
	_si("Consejos la primera vez", "consejos")
	_elige("Tamaño de la interfaz", "ui", ["80 %", "90 %", "100 %", "110 %", "125 %"], [0.8, 0.9, 1.0, 1.1, 1.25])
	_elige("Tamaño del texto", "texto", ["90 %", "100 %", "110 %", "120 %"], [0.9, 1.0, 1.1, 1.2])
	_elige("Colores para daltonismo", "dalton", ["No", "Rojo", "Verde", "Azul"], [0, 1, 2, 3])
	_nota("Rojo: protanopia. Verde: deuteranopia. Azul: tritanopia. Cambia toda la imagen para separar los colores que se confunden.")
	_si("Menos destellos y temblor", "calma_luz")
	_si("Números de daño", "numeros")
	_si("Minimapa", "mapa")
	_si("Confirmar cada mejora con un segundo toque", "confirma")
	var b: Button = hud._bot("Mover y ajustar los botones", hud.ver_editor, 420, 23)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	filas.add_child(b)

func _s_datos() -> void:
	_fila("Versión instalada: %s" % Updater.current_version())
	hud.act_l = _nota(hud.act)
	var t: String = "Reiniciar y actualizar" if Updater.pending != "" else "Bajar la app completa" if hud.act_url.begins_with("https://") else "Buscar actualización"
	var bu: Button = hud._bot(t, func():
		if Updater.pending != "": Updater.restart()
		elif hud.act_url.begins_with("https://"): OS.shell_open(hud.act_url)
		else:
			await Updater.check(true)
			if is_inside_tree() and (Updater.pending != "" or hud.act_url != ""): pintar(), 420, 23)
	bu.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	filas.add_child(bu)
	if hud.g == null:
		var bn: Button = hud._bot("Notas del parche", hud.Notas.pinta.bind(hud), 420, 23)
		bn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		filas.add_child(bn)
	_nota("Respaldo: tu progreso como un código de texto. Guárdalo en tus notas; sirve aunque desinstales o cambies de teléfono.")
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	filas.add_child(h)
	h.add_child(hud._bot("Copiar respaldo", func():
		var c := Data.respaldo(hud.main.datos)
		DisplayServer.clipboard_set(c)
		msj.text = "Copiado (%d letras). Pégalo en un lugar seguro." % c.length(), 270, 22))
	var r: Button = hud._bot("Restaurar respaldo", func(): pass, 330, 22)
	r.disabled = hud.g != null
	r.pressed.connect(func():
		var d = Data.leer_respaldo(DisplayServer.clipboard_get())
		if d == null:
			msj.text = "No hay un respaldo válido en el portapapeles. Cópialo primero."
		elif r.text != "¿Reemplazar todo? Sí":
			r.text = "¿Reemplazar todo? Sí"
			msj.text = "Tu progreso actual se cambia por el del respaldo. No se puede deshacer."
		else:
			Data.save_store(d); hud.main.Pausada.borra()
			get_tree().paused = false
			get_tree().reload_current_scene())
	h.add_child(r)
	var co: Array = Data.copias()
	if not co.is_empty():
		_nota("Copia automática de cada día (las últimas siete):")
		var hc := HFlowContainer.new()
		hc.add_theme_constant_override("h_separation", 8); hc.add_theme_constant_override("v_separation", 8)
		filas.add_child(hc)
		for c: String in co:
			var fe := c.trim_suffix(".json").split("-")
			var t0 := "%s/%s" % [fe[2], fe[1]] if fe.size() == 3 else c
			var bc: Button = hud._bot(t0, func(): pass, 120, 20)
			bc.disabled = hud.g != null
			bc.pressed.connect(func():
				if bc.text == t0:
					bc.text = "¿Volver al %s?" % t0
					msj.text = "Tu progreso vuelve a como estaba al empezar ese día. No se puede deshacer."
					return
				var dd = Data._lee(Data.COPIAS + c)
				if dd == null: msj.text = "Esa copia está dañada."; return
				Data.save_store(dd); hud.main.Pausada.borra()
				get_tree().paused = false
				get_tree().reload_current_scene())
			hc.add_child(bc)
	msj = _nota("Restaura desde el menú principal, no a mitad de una salida." if hud.g != null else "")
	_nota("Con modelos y música de Veloren (veloren.net), licencia GPL 3.0.")
