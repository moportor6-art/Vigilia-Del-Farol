extends RefCounted
## 0.95: la historia en diez capítulos y las notas que aparecen en las ruinas. Texto propio.
## (Sin class_name: llega por el actualizador.)

## [título, zona, modo, meta, cuánto, texto de la meta, entrada, salida]
const CAPS := [
	["La última cerilla", "bosque", "noche", "jefe", 1, "Vence a Cuernohueco", ["Hace cien noches que no amanece.", "En la aldea quedaba un farol encendido y nadie que quisiera llevarlo.", "Lo cogiste tú. No por valiente: tenías frío."], ["Cuernohueco no venía a por ti. Venía a por la llama.", "Antes de caer la miró como se mira a alguien conocido."]],
	["Lo que respira el barro", "marjal", "ruina", "ruina", 1, "Llega al trono de la Capilla del Fango", ["Dicen que en el marjal hay una capilla donde aún se reza.", "Ya nadie recuerda a quién."], ["En la pared, pintado con barro: un sol pequeño, metido en una jaula de cristal.", "Debajo, una sola palabra: perdón."]],
	["El trono vacío", "dunas", "noche", "jefe", 2, "Vence dos veces al Rey Cántaro", ["El Rey Cántaro guardó agua para mil años.", "Cuando el sol se fue, el agua dejó de tener sentido: aquí ya no hacía calor."], ["Dentro del cántaro no había agua. Había cartas.", "Todas pedían lo mismo: que alguien devolviera lo que se llevó."]],
	["Donde se calla el eco", "cumbre", "noche", "min", 12, "Aguanta doce minutos en la Cumbre Muda", ["Quien grita en la cumbre no oye su voz.", "Quizá alguien la esté guardando también."], ["Arriba del todo hay un taller de vidrio, cubierto de nieve.", "Los moldes tienen la forma exacta de tu farol."]],
	["Los libros sin letras", "galerias", "ruina", "ruina", 1, "Llega al trono de la Biblioteca Callada", ["El Lector de Mentes lo leyó todo, menos el final.", "Lleva cien noches esperando a que alguien se lo cuente."], ["Quedaba una página: «No quise robarlo. Lo encendí tan bonito que el sol bajó a mirarlo.»", "«Y cuando cerré la puerta, ya estaba dentro.»"]],
	["El faro", "costa", "noche", "jefe", 2, "Vence dos veces al Guardafaro", ["Si el sol está dentro de un farol, ¿de cuál?", "El Guardafaro lo sabe. Por eso apagó el suyo."], ["«Mira el que llevas», te dijo.", "Y por primera vez notaste que tu farol nunca pidió aceite."]],
	["Las que tienen frío", "selva", "noche", "sucesos", 3, "Resuelve tres sucesos en la Selva Ciega", ["Ahora sabes por qué te siguen.", "No quieren apagarte. Quieren acercarse."], ["Una cría de tigre durmió junto a la llama y nadie la echó.", "Fue la noche más corta desde que empezó la noche."]],
	["La luz que se volvió loca", "quemada", "noche", "jefe", 1, "Vence a Cinder", ["Cinder también quiso guardar un trozo de sol.", "Se lo tragó."], ["Apagada, la dragona parecía mucho más vieja.", "«Suéltalo antes de que te queme», dijo. No hablaba del farol."]],
	["Todo lo alto", "cielo", "ruina", "ruina", 1, "Llega al trono de la Torre sin Escalera", ["Si se abre el farol abajo, el sol no sabrá volver.", "Hay que preguntar arriba por el camino."], ["Desde la torre se ve el sitio por donde salía: una línea limpia, al otro lado del mar.", "Justo encima de lo más hondo."]],
	["El alba", "fondo", "noche", "jefe", 3, "Vence tres veces a Dagón", ["Dagón estaba aquí antes que el mar, y le gusta la oscuridad.", "Es la última puerta. No lleves prisa: llevas el sol."], ["Abriste la puertecita de cristal con el pulgar, como quien suelta un pájaro.", "No hubo trueno. Solo un calor muy suave en la cara.", "Alguien, muy lejos, se quejó de que ya era de día.", "Tu farol sigue contigo. Ahora sí necesita aceite."]]]
const NOTAS := [
	"«Hoy he dejado la ventana abierta por si vuelve.»", "Lista de la compra: pan, sal, velas. Las velas, subrayadas tres veces.", "«El búho ciego no nació ciego. Miró demasiado tiempo hacia donde estaba.»",
	"«Se ofrece cambio: dos gallinas por media hora de luz.»", "Un dibujo infantil: una casa, un perro y un círculo amarillo que alguien intentó borrar.", "«Las setas ya andan. Mi abuela dice que siempre anduvieron, pero de día les daba vergüenza.»",
	"Partitura para campana sola. La última nota no tiene fin.", "«Si encuentras esto, no bajes. Si ya has bajado, sube. Si no puedes subir, siéntate cerca de alguien.»", "«Conté mil pasos en la oscuridad. En el mil uno había otro contando.»",
	"Factura de un vidriero: «Un farol, el más claro que sepa hacer. No importa el precio».", "«El Segador ya no siega. Solo le gusta el ruido que hace.»", "«Hemos enterrado al reloj de la plaza. Vino todo el pueblo.»",
	"Receta de tisana: agua, raíz, paciencia. Se puede hacer sin agua.", "«Mi hijo pregunta de qué color era. Le he dicho que del color de cuando te llaman a cenar.»", "«El General sigue pasando revista. Todos presentes, dice. No queda ninguno.»",
	"«El obispo bendice las olas una por una. Va por la cuarta.»", "Un mapa con una sola ruta y cien tachones.", "«La forja no se apagó: la dejaron sola, que es distinto.»",
	"«Escuché al farol cantar bajito. Nadie me cree.»", "«Vidriero: lo hice yo. Me quedó precioso. Lo siento muchísimo.»"]

static func cap(d: Dictionary) -> int: return int(d.get("cap", 0))
static func notas(d: Dictionary) -> Array:
	if not d.get("notas") is Array: d["notas"] = []
	return d["notas"]
static func nota(d: Dictionary) -> int:
	var l := range(NOTAS.size()).filter(func(i): return not i in notas(d) and not float(i) in notas(d))
	if l.is_empty(): return -1
	notas(d).append(l[0])
	return l[0]
static func lleva(g) -> float:
	var c: Array = CAPS[g.cap]
	match c[3]:
		"jefe": return float(g.vencidos) / c[4]
		"ruina": return float(g.rui.hechas()) / 7.0 if g.rui != null else 0.0
		"min": return g.t / 60.0 / c[4]
		"sucesos": return float(g.noc.hechos) / c[4] if g.noc != null else 0.0
	return 0.0
