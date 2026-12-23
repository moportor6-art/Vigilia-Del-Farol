extends RefCounted
## 0.985: marcos de la interfaz (nueve trozos) e iconos de habilidad. (Sin class_name.)
static var _ico := {}

static func caja(n: String, col := Color.WHITE, mar := 12.0) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://iconos/ui_%s.png" % n)
	s.set_texture_margin_all(15)
	s.modulate_color = col
	s.set_content_margin_all(mar)
	return s

## Botón elegido: todo él en ámbar
static func enciende(b: Button) -> void:
	var s := caja("on")
	var v := b.get_theme_stylebox("normal")
	for l: int in 4: s.set_content_margin(l, v.get_margin(l))
	for st: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(st, s)

static func icono(id: String) -> Texture2D:
	if not _ico.has(id):
		var r := "res://iconos/h_%s.png" % id
		_ico[id] = load(r) if ResourceLoader.exists(r) else null
	return _ico[id]
