extends SceneTree
# Empaqueta los mapas. SAL=archivo.pck
func _init():
	var p := PCKPacker.new(); p.pck_start(OS.get_environment("SAL"))
	var l := Array(DirAccess.get_files_at("res://modelos")).filter(func(f): return f.begins_with("mapa_")); l.sort()
	for f in l: p.add_file("res://modelos/" + f, "res://modelos/" + f)
	p.flush(); print(l); quit()
