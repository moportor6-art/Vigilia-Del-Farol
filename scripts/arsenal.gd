extends RefCounted
## Conjuntos de armadura y objetos únicos. (Sin class_name: llega por el actualizador.)

## id -> nombre, ropa que enseña y premios por 2, 3 y 5 piezas (mismas claves que las mejoras)
const CONJ := {
	"brasa": {"n": "Brasa viva", "ropa": "cloth_sunsilk", 2: {"quema": 2.0}, 3: {"dmg_arma": 0.1}, 5: {"explota": 0.12}},
	"hiedra": {"n": "Hiedra", "ropa": "cloth_druid", 2: {"veneno": 2.0}, 3: {"hp": 20.0}, 5: {"dmg_debil": 0.25}},
	"bronce": {"n": "Bronce viejo", "ropa": "mail_bronze", 2: {"red": 0.04}, 3: {"aturde": 0.08}, 5: {"red": 0.08}},
	"acero": {"n": "Guardia de acero", "ropa": "mail_steel", 2: {"hp": 15.0}, 3: {"red": 0.05}, 5: {"dmg_arma": 0.2}},
	"cobalto": {"n": "Cobalto", "ropa": "mail_cobalt", 2: {"crit": 0.05}, 3: {"critx": 0.25}, 5: {"cd_arma": 0.12}},
	"oricalco": {"n": "Oricalco", "ropa": "mail_orichalcum", 2: {"ulti": 0.1}, 3: {"dmg_arma": 0.12}, 5: {"ulti": 0.3}},
	"asesina": {"n": "Paso mudo", "ropa": "assassin", 2: {"vel": 0.05}, 3: {"crit": 0.08}, 5: {"esq_dmg": 1.0}},
	"rastrera": {"n": "Rastreadora", "ropa": "hide_leather", 2: {"vel": 0.04}, 3: {"dmg_arco": 0.15}, 5: {"flechas": 1.0}},
	"lunar": {"n": "Seda lunar", "ropa": "cloth_moonweave", 2: {"poder_cd": 0.08}, 3: {"rad": 0.12}, 5: {"poder_cd": 0.2}},
	"cuero": {"n": "Cuero curtido", "ropa": "hide_rawhide", 2: {"hp": 12.0}, 3: {"sangre": 0.08}, 5: {"furia": 0.4}},
	"peregrina": {"n": "Peregrina", "ropa": "adventurer", 2: {"xp": 0.06}, 3: {"vel": 0.05}, 5: {"xp": 0.15}},
	"ruda": {"n": "Leña y sudor", "ropa": "rugged", 2: {"sangre": 0.05}, 3: {"dmg_arma": 0.08}, 5: {"hp": 45.0}},
	"placas": {"n": "Placas de cuero", "ropa": "leather_plate", 2: {"red": 0.03}, 3: {"esq_cd": 0.1}, 5: {"evita": 0.1}},
	"hierro": {"n": "Hierro negro", "ropa": "mail_iron", 2: {"sangra": 0.08}, 3: {"red": 0.05}, 5: {"sangra": 0.2}},
	"escarcha": {"n": "Primera helada", "ropa": "cloth_moonweave", 2: {"hiela": 0.05}, 3: {"red": 0.04}, 5: {"hiela": 0.12}},
}

## Únicos: n, base, malla, texto, bonos, y quién lo suelta ("" = cualquier jefe)
const UNICOS := {
	"alba": {"n": "Última luz", "base": "espada", "m": "x_a_sword_caladbolg", "d": "La definitiva se carga un 50 % antes.", "b": {"ulti": 0.5, "dmg_arma": 0.1}, "de": ""},
	"luna": {"n": "Heredera de la luna roja", "base": "katana", "m": "x_a_sword_bloodmoon_heiress_sword", "d": "Cada baja te cura 0,3 y sangran mucho.", "b": {"sangre": 0.3, "sangra": 0.4}, "de": ""},
	"escarcha": {"n": "Diente del invierno", "base": "espada", "m": "x_a_sword_frost_0", "d": "Uno de cada tres golpes hiela.", "b": {"hiela": 0.3}, "de": "aliento_blanco"},
	"colosal": {"n": "Espadón sin cabeza", "base": "espadon", "m": "x_a_sword_greatsword_2h_dullahan", "d": "Golpea un 35 % más fuerte, pero recibes un 10 % más.", "b": {"dmg_arma": 0.35, "red": -0.1}, "de": ""},
	"incendio": {"n": "Rescoldo gigante", "base": "espadon", "m": "x_a_sword_sword_gigas_fire", "d": "Todo lo que toca arde.", "b": {"quema": 9.0}, "de": ""},
	"cantaro": {"n": "Filo de barro cocido", "base": "sable", "m": "x_a_sword_terracotta_pursuer_sword", "d": "Un 15 % más rápida y 12 % de críticos.", "b": {"cd_arma": 0.15, "crit": 0.12}, "de": "rey_cantaro"},
	"guadana": {"n": "Hacha del deshielo", "base": "hacha", "m": "x_a_axe_2haxe_gigas_frost", "d": "Hiela y golpea en un círculo mayor.", "b": {"hiela": 0.15, "rad": 0.2}, "de": "aliento_blanco"},
	"cuernos": {"n": "Hacha astada", "base": "hacha", "m": "x_a_axe_2haxe_minotaur", "d": "Más daño cuanta menos vida te queda.", "b": {"furia": 1.0}, "de": "arbolon"},
	"arcoiris": {"n": "Media luna de Parashu", "base": "alabarda", "m": "x_a_axe_parashu", "d": "+20 % de daño y +15 % de críticos.", "b": {"dmg_arma": 0.2, "crit": 0.15}, "de": ""},
	"tormenta": {"n": "Martillo del trueno", "base": "mazo", "m": "x_a_hammer_2hhammer_mjolnir", "d": "Uno de cada tres golpes aturde.", "b": {"aturde": 0.33}, "de": "guardafaro"},
	"ciclope": {"n": "Puño del cíclope", "base": "mazo", "m": "x_a_hammer_2hhammer_cyclops_0", "d": "Las bajas estallan a menudo.", "b": {"explota": 0.22}, "de": ""},
	"nieve": {"n": "Garrote del yeti", "base": "mazo", "m": "x_a_hammer_2hhammer_yeti", "d": "+60 de vida y golpes que hielan.", "b": {"hp": 60.0, "hiela": 0.1}, "de": "aliento_blanco"},
	"cosecha": {"n": "Maza de la cosecha", "base": "maza", "m": "x_a_hammer_2hhammer_harvester", "d": "Un 25 % más de ascuas de experiencia.", "b": {"xp": 0.25}, "de": "arbolon"},
	"brazo": {"n": "Muslo quemado", "base": "maza", "m": "x_a_hammer_burnt_drumstick", "d": "Absurdo, grasiento y muy rápido.", "b": {"cd_arma": 0.3}, "de": ""},
	"mariscal": {"n": "Espada del Mariscal", "base": "espada", "m": "x_a_sword_haniwa_general_sword", "d": "+18 % de daño y recibes un 6 % menos.", "b": {"dmg_arma": 0.18, "red": 0.06}, "de": "mariscal"},
	"arlequin": {"n": "Risa del arlequín", "base": "daga", "m": "x_a_dagger_dagger_cult_0", "d": "Los críticos pegan un 80 % más.", "b": {"critx": 0.8, "crit": 0.06}, "de": "tejedora"},
	"marea": {"n": "Tridente de las mareas", "base": "lanza", "m": "x_a_spear_tidal_spear", "d": "Atraviesa filas enteras y pega un 25 % más.", "b": {"dmg_arma": 0.25, "rad": 0.1}, "de": "guardafaro"},
	"mente": {"n": "Vara del devorador", "base": "baston", "m": "x_a_staff_firestaff_mindflayer", "d": "Las explosiones son un 35 % más grandes.", "b": {"rad": 0.35}, "de": "tejedora"},
	"culto": {"n": "Tea del culto", "base": "baston", "m": "x_a_staff_firestaff_cultist", "d": "Quema el doble y gasta tu calma: −20 de vida.", "b": {"quema": 8.0, "hp": -20.0, "dmg_arma": 0.15}, "de": ""},
	"caduceo": {"n": "Vara de las dos sierpes", "base": "cetro", "m": "x_a_sceptre_caduceus", "d": "Cada baja cura 0,35 y envenena.", "b": {"sangre": 0.35, "veneno": 3.0}, "de": "madre_lodo"},
	"raizmala": {"n": "Raíz torcida", "base": "cetro", "m": "x_a_sceptre_root_evil", "d": "Tus venenos son terribles.", "b": {"veneno": 8.0}, "de": "madre_lodo"},
	"sagita": {"n": "Sagita", "base": "arco_largo", "m": "x_a_bow_sagitta", "d": "Sus flechas atraviesan tres criaturas más.", "b": {"pasa": 3.0, "dmg_arco": 0.15}, "de": ""},
	"asedio": {"n": "Arco de asedio", "base": "arco_guerra", "m": "x_a_bow_terracotta_besieger_bow", "d": "Dos flechas más.", "b": {"flechas": 2.0}, "de": "rey_cantaro"},
}

static func cuenta(eq: Dictionary) -> Dictionary:
	var o := {}
	for k in eq:
		if eq[k] != null and eq[k].has("s"): o[eq[k]["s"]] = int(o.get(eq[k]["s"], 0)) + 1
	return o

## Suma a los bonos lo que dan rasgos, encantamientos, conjuntos y únicos
static func suma(eq: Dictionary, bo: Dictionary) -> void:
	var l := []
	for k in eq:
		var it = eq[k]
		if it == null: continue
		var b: Dictionary = Items.BASES[it["b"]]
		if b.has("ras"): l.append([b["ras"], 1.0])
		if it.has("u"): l.append([UNICOS[it["u"]]["b"], 1.0])
		for id: String in it["e"]:
			if Items.ENC.get(id, {}).has("b"): l.append([Items.ENC[id]["b"], float(it["e"][id])])
	var c := cuenta(eq)
	for s: String in c:
		for n: int in [2, 3, 5]:
			if c[s] >= n: l.append([CONJ[s][n], 1.0])
	for q: Array in l:
		for k: String in q[0]: bo[k] = float(bo.get(k, 0.0)) + float(q[0][k]) * q[1]

const NOM := {"quema": "quemar %+.0f", "dmg_arma": "daño de arma %+d %%", "explota": "bajas que estallan %+d %%", "veneno": "veneno %+.0f", "hp": "vida %+.0f", "dmg_debil": "daño a debilitadas %+d %%", "red": "defensa %+d %%", "aturde": "aturdir %+d %%", "crit": "críticos %+d %%", "critx": "daño crítico %+d %%", "cd_arma": "velocidad de ataque %+d %%", "ulti": "carga de definitiva %+d %%", "vel": "velocidad %+d %%", "esq_dmg": "esquivar hiere", "dmg_arco": "daño de arco %+d %%", "flechas": "flechas %+.0f", "poder_cd": "golpe cargado %+d %% antes", "rad": "área %+d %%", "sangre": "cura por baja %+.2f", "furia": "daño con poca vida %+d %%", "xp": "experiencia %+d %%", "esq_cd": "esquiva %+d %% antes", "evita": "evitar golpes %+d %%", "sangra": "sangrado %+d %%", "hiela": "helar %+d %%", "pasa": "atraviesa %+.0f", "cd_arco": "disparo %+d %% antes"}
static func texto(b: Dictionary) -> String:
	var o := []
	for k: String in b:
		var f: String = NOM.get(k, k)
		o.append(f % (roundi(float(b[k]) * 100) if "%+d" in f else b[k]) if "%" in f else f)
	return ", ".join(o)

static func unico(id: String, p: int) -> Dictionary:
	var it := Items.crear(UNICOS[id]["base"], 3, p)
	it["u"] = id
	return it

## Al morir un jefe (o señor menor, menos veces) puede soltar un único
static func premio(quien: String, p: int, arcos: bool, prob: float) -> Dictionary:
	if randf() > prob: return {}
	var l := []
	for id: String in UNICOS:
		if not arcos and Items.BASES[UNICOS[id]["base"]]["t"] == "arco": continue
		if UNICOS[id]["de"] == quien: l.append(id); l.append(id); l.append(id)
		elif UNICOS[id]["de"] == "": l.append(id)
	return unico(l.pick_random(), p)
