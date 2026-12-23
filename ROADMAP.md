# Vigilia del Farol — Roadmap

Survivor original de cubos. Godot 4.7, Android y Windows. ✅ hecho · ❌ falta

**Regla de la casa:** historia, héroes, nombres, zonas, niveles, reglas y arte de interfaz son nuestros.
De Veloren (GPL 3.0) salen piezas sueltas: modelos, música y sonidos, con créditos. No se copian sus misiones,
su mapa, sus mazmorras ni su historia.

## Plan de las 15 etapas (23 dic 2026)
Van alternando los dos juegos. Cada una se publica por el actualizador, sin APK nuevo.

| Etapa | Juego | Versión | Qué trae | |
|---|---|---|---|---|
| 1 | Vigilia | 0.65 | Arsenal: 24 armas y arcos, 22 únicos, 15 conjuntos, 18 artefactos, 25 encantamientos | ✅ |
| 2 | Hytale | 2.30 | Dificultad a elegir y enemigos que crecen con el tiempo | ✅ |
| 3 | Vigilia | 0.7 | 6 clases más (12 en total), maestría y talentos | ✅ |
| 4 | Hytale | 2.31 | Ruinas explorables con guardianes y tesoro | ✅ |
| 5 | Vigilia | 0.75 | Recolectar de noche, consumibles y taller de recetas | ✅ |
| 6 | Hytale | 2.32 | Eventos de partida: meteoros, mercader, altares, duende ladrón, enjambre | ✅ |
| 7 | Vigilia | 0.8 | Mascotas que ayudan y suben de nivel, bestiario con modelo | ✅ |
| 8 | Hytale | 2.33 | Rendimiento, segunda parte: calidad que se ajusta sola | ✅ |
| 9 | Vigilia | 0.85 | Hora, clima, luna roja y eventos de la noche | ✅ |
| 10 | Hytale | 2.34 | Amuletos: objetos raros que cambian la partida | ✅ |
| 11 | Vigilia | 0.9 | 4 zonas más (10 en total) con jefes gigantes | ✅ |
| 12 | Hytale | 2.35 | Relieve en mazmorras y especiales, y antorchas dentro | ✅ |
| 13 | Vigilia | 0.95 | Ruinas por salas e historia por capítulos | ✅ |
| 14 | Hytale | 2.36 | Bestias legendarias y contratos de caza | ✅ |
| 15 | Vigilia | 0.98 | Cámaras, texto, daltonismo, mando y acabado | ✅ |

Recursos externos: Vigilia usa piezas de Veloren (GPL 3.0), con su crédito en CREDITOS.md. Hytale usa los del propio cliente.

## Orden de trabajo
| # | Versión | Qué cambia para ti | Por qué ahí |
|---|---|---|---|
| ✅ | 0.42 | Fluidez, ajustes ordenados, HUD a tu gusto, respaldo, héroe articulado | Hecho; falta confirmar los FPS en tus equipos |
| ✅ | 0.43 | Movimiento natural de criaturas y gestos del héroe | Hecho |
| ✅ | 0.5 | Tu personaje y 6 clases | Lo que más motiva a jugar otra vez |
| ✅ | 0.55 | Dificultades, modo sin fin, misiones, logros, evoluciones | Mucha duración con poco trabajo |
| ✅ | 0.6 | Guardia, golpes cargados, estados | Hace que cada clase se sienta distinta |
| ✅ | 0.65 | 14 familias de arma, conjuntos, únicos | Necesita el combate nuevo |
| ✅ | 0.7 | 6 clases más, talentos y maestría | Necesita combate y arsenal |
| ✅ | 0.75 | Recolectar y fabricar | Da uso a todo lo que recoges |
| después | — | Refugio y vecinos | Necesita materiales |
| ✅ | 0.8 | Mascotas y monturas | Viven en el refugio |
| 10 | 0.9 | 4 zonas más y jefes gigantes | Multiplica lo ya hecho |
| 11 | 0.95 | Ruinas e historia | Une las zonas |
| 12 | 0.98 | Acabado | Al final, para no repetirlo |

Si algo falla o aburre en tus partidas, se arregla antes de seguir con la lista.

# Pendiente, por prioridad

## 0.42 — Que vaya fino en tu teléfono
*Hecha, salvo la prueba en tus equipos · Llega: actualizador*

**Pedido del 22 de diciembre, hecho primero**
- ✅ El arco ya no va clavado en la espalda: sale en la mano al disparar y se guarda
- ✅ Héroe articulado en 9 piezas: el torso, la cabeza, las manos y los pies se mueven por separado
- ✅ Paso con apoyo real, arranque y frenada suaves, inclinación en las curvas, respiración al estar quieto
- ✅ El tajo y el disparo giran el torso hacia el enemigo; la voltereta rueda sobre el cuerpo y no sobre los pies
- ✅ Capa de tela que se dobla (parecía una tabla) y farol que se balancea

**Fluidez y ajustes**
- ✅ Ajustes por secciones: Rendimiento y FPS, Gráficos, Audio, Cámara, Controles, Interfaz, Datos y versión
- ✅ Mostrar FPS y límite: 30, 60, 90, 120 o sin límite
- ✅ Editor del HUD: mover, tamaño, opacidad, ocultar, modo zurdo y 3 diseños
- ✅ Perfiles: Batería, Móvil, Poco F8 Ultra y PC RX 7800 XT
- ✅ Criaturas simplificadas en multitud: la mitad de triángulos con 300 en pantalla
- ✅ Copia de seguridad por código
- ❌ Confirmar 60 FPS con 300 criaturas en el Poco F8 Ultra y en el PC

## 0.43 — Movimiento natural para todos
*Hecha · Llega: actualizador*

- ✅ Corregido: las criaturas movían las patas al revés y por eso patinaban
- ✅ Paso ajustado al largo de cada pata; arranque, frenada y giro con peso
- ✅ Marcha propia: lobos al galope, reptiles que ondulan, ranas a saltos, cangrejos de costado, gólems que se balancean
- ✅ Aviso, golpe y recuperación en todas; árboles, troles y gólems levantan los brazos
- ✅ Caen al morir y se hunden, en vez de desaparecer
- ✅ Se enciman mucho menos: de unas 92 a unas 17 de cada 300
- ✅ Héroe: gestos al beber, usar artefactos, recibir un golpe, ganar y caer
- ✅ Héroe: postura y golpe propios con espada, hacha, mazo y daga

## 0.5 — Crea a tu portador
*Hecha · Llega: app completa 0.55, una sola vez*

Al empezar, el juego te pide crear personaje. Se puede cambiar cuando quieras desde el menú; más adelante, también en el refugio.

**Creador**
- ✅ Vista 3D girable, con acercamiento a la cara
- ✅ Cuerpo: 2 tipos, 6 complexiones de cabeza, tonos de piel libres
- ✅ Cara: ojos, color de ojos, cicatrices, accesorios
- ✅ Pelo y barba: más de 100 peinados disponibles, con color libre
- ✅ Ropa por capas: pecho, pantalón, botas, guantes, cinturón, hombreras, capa, sombrero
- ✅ Tinte propio para cada prenda y para la llama del farol
- ✅ Botón Al azar, nombre, 4 personajes guardados
- ✅ Aspecto separado de las estadísticas: lleva la armadura buena y enseña la ropa que te guste
- ✅ Voz y pose de victoria

**Clases, primera tanda** (cada una con arma, pasiva, golpe cargado, definitiva propia y 6 mejoras exclusivas)
- ✅ **Vigía** (espada y farol): equilibrada. Definitiva: Círculo de luz. Libre
- ✅ **Leñador** (hacha a dos manos): área y vida. Definitiva: Tala. Libre
- ✅ **Cazadora** (arco): distancia y movilidad. Definitiva: Lluvia de astas. Libre
- ✅ **Farolero** (bastón de fuego): explosiones. Definitiva: Hoguera viva. Vence al jefe del Bosque
- ✅ **Sombra** (dagas): críticos y veneno. Definitiva: Apagón. 500 bajas en una noche
- ✅ **Campanera** (mazo): aturde y empuja. Definitiva: Tañido mayor. Vence al jefe del Marjal
- ✅ Pantalla de clases con modelo, estadísticas, dificultad y requisito
- ✅ Las mejoras actuales se reparten entre comunes y de clase

**Recursos por adelantado**
- ✅ La app incluye ya las armas, armaduras, muebles, plantas y minerales de las versiones siguientes

## 0.55 — Razones para otra noche
*Hecha · Viene dentro de la app 0.55*

- ✅ Noche sin fin, asalto de jefes, viaje (las zonas seguidas) y paseo tranquilo (se construirá en él desde la 0.8)
- ✅ 10 niveles de oscuridad con reglas que se suman
- ✅ Misiones diarias y semanales, contratos y retos por zona
- ✅ Más de 120 logros con premio · títulos y estadísticas
- ✅ Evoluciones: arma al máximo más su pasiva se transforma

## 0.6 — Movimiento y combate
*Hecha · Llega: actualizador*

- ✅ Aguante: correr, esquivar y guardia lo gastan
- ✅ Salto y planeo con la capa
- ✅ Guardia y contragolpe al pulsar justo a tiempo
- ✅ Golpe cargado por arma · cadena de golpes de 3 pasos
- ✅ Estados: quemadura, veneno, hielo, raíces, aturdido, sangrado, marcado. Con icono y tiempo
- ✅ Combinaciones: hielo + mazo rompe, veneno + fuego estalla, agua + rayo se extiende
- ✅ Resistencias y puntos débiles por criatura
- ✅ Animación por huesos para la heroína: correr, golpear, cargar, caer y festejar
- ✅ El arco automático que llevaban todas las clases se fue: solo dispara la Cazadora, y con flechas de verdad
- ✅ Dos armas propias por clase con su evolución: raíces y zarzal, sombra gemela y humo, temblor y resaca, cepos, reguero
- ✅ Pestaña Criaturas en el registro con puntos débiles

## 0.65 — Arsenal
*Hecha · Llega: actualizador*

- ✅ 14 familias de arma y 6 arcos: sable, katana, espadón, sierra, alabarda, maza de púas, lanza, cetro, arco de guerra, compuesto y ornado, entre otras
- ✅ 4 metales y 4 maderas según la rareza: cambian el aspecto y la fuerza
- ✅ 15 conjuntos con premio por 2, 3 y 5 piezas; la ropa del conjunto se ve si enseñas la armadura
- ✅ 12 artefactos más (18 en total)
- ✅ 22 objetos únicos con efecto propio que sueltan los jefes
- ✅ 25 encantamientos, 3 de ellos malditos
- ❌ Mejorar artefactos (pasa a la 0.75, con el taller)

## 0.7 — Clases, segunda tanda
*Hecha · Llega: actualizador*

- ✅ **Boticaria** (frascos): venenos y curas. Definitiva: Miasma
- ✅ **Raizal** (cetro): invoca brotes y raíces. Definitiva: Bosque en pie
- ✅ **Guardián** (escudo y maza): bloquea y devuelve. Definitiva: Muralla
- ✅ **Escarcha** (bastón de hielo): frena y rompe. Definitiva: Noche blanca
- ✅ **Lancera** (lanza): embiste en línea. Definitiva: Carga del alba
- ✅ **Ballestero** (ballesta y trampas): torretas. Definitiva: Batería
- ✅ Maestría por clase: 30 niveles con premios y aspecto exclusivo
- ✅ Árbol de talentos por clase: 3 ramas, reasignable
- ✅ Definitiva mayor al llegar a maestría 15 (2 s más y 35 % más fuerte)

## 0.75 — Recolectar y fabricar
*Hecha · Llega: actualizador*

- ✅ Materiales por el suelo durante la noche: 12 distintos, uno propio de cada zona
- ✅ Hacha, pico y hoz con 6 niveles
- ✅ 11 consumibles: vida, furia, corteza, viento, bomba, trampa, tótem, escarcha, rayos, cebo y rescoldo (te levanta una vez)
- ✅ Bolsa con botón propio para usar y cambiar (G y T en PC); se mueve en el editor del HUD
- ✅ Forja: subir el poder de lo que llevas, también los artefactos, y cambiar encantamientos
- ❌ Más de 100 recetas y equipo fabricado desde cero
- ❌ Explosiones que rompen el decorado
- ❌ Elegir mejoras solas según tu plan

## Más adelante — Refugio del Alba
*Prioridad: 8, media · Llega: actualizador*

- ❌ Refugio recorrible que crece en 10 niveles
- ❌ Vecinos rescatados con historia y oficio: herrera, sastre, cocinera, boticario, bibliotecaria, mercader
- ❌ Casa decorable con más de 100 muebles
- ❌ Huerto, corral y pesca
- ❌ Muñeco de entrenamiento con medidor de daño
- ❌ Expediciones: mandas vecinos por materiales mientras no juegas

## 0.8 — Compañía
*Hecha · Llega: actualizador*

- ✅ 18 mascotas con ayuda distinta y 20 niveles: muerden, curan, marcan, congelan el golpe, traen ascuas o buscan materiales
- ✅ Una vez por noche asoma una criatura mansa: quédate a su lado y se viene contigo. Cada zona tiene las suyas
- ✅ Fichas de criaturas con modelo giratorio; estudiarlas (100 y 500 vencidas) sube tu daño contra ellas
- ✅ Crianza: nido, generaciones, virtud heredada y ocho colores (0.982)
- ✅ Once monturas, una por zona, que se doman en rodeo (0.982)

## 0.85 — Noche viva
*Hecha · Llega: actualizador*

- ✅ Hora de la noche, de las 20:00 a las 6:00, y cinco lunas: creciente, llena, nueva, azul y dorada
- ✅ El tiempo cambia en plena partida: lluvia, tormenta con rayos, niebla, vendaval, brasas, nevada y polvo de cristal
- ✅ Luna roja: un minuto de furia con cofre al final
- ✅ Diez sucesos: campana, campamento, estrellas, la marcada, altar, buhonera, luces, tótems, cerco y grieta
- ✅ Flecha y distancia al suceso, con lo que hay que hacer escrito
- ❌ Aldeanos que se mueven por el mapa

## 0.9 — Mundo vivo
*Hecha en su mayor parte · Llega: actualizador*

- ✅ 4 zonas más (10 en total): Selva Ciega, Tierra Quemada, Islas del Cielo y Fondo del Mar
- ✅ Peligro propio en cada una: esporas, lava, ráfagas que empujan y falta de aire con géiseres de burbujas
- ✅ 35 criaturas nuevas (unas 90 en juego) y 8 señores menores
- ✅ Jefes gigantes: Hidra de Raíz, Cinder (dragón), Velo Lila (guiverno) y Dagón. Vuelan en picado y barren filas
- ✅ Todos los jefes tienen tres fases
- ✅ 4 mascotas más (22) y el viaje recorre las diez tierras
- ✅ Hora, lunas, luna roja y sucesos (0.85)
- 🔶 Las zonas nuevas usan la música de otras: la suya iría en un repositorio público y el permiso es de uso privado
- ✅ Ríos en seis zonas (helado en la Cumbre), puentes de tablas y mesetas de uno y dos bloques que se saltan o se trepan (0.981)
- ✅ Las zonas altas aflojan: menos vida y daño por zona (0.981)
- ❌ Hasta 150 criaturas

## 0.95 — Ruinas e historia
*Hecha · Llega: actualizador*

- ✅ Modo Ruinas: siete salas al azar con combate, pinchos por turnos, acertijo de braseros, guardián con llave y cámara del tesoro
- ✅ Diez ruinas, una por zona, cada una con un jefe que no sale en otra parte
- ✅ Plano de la ruina en pantalla y rejas que se cierran al pelear
- ✅ Historia propia en diez capítulos, con escenas y meta en cada uno (casilla Historia del mapa)
- ✅ 20 notas que aparecen en las ruinas; se releen en Misiones y logros, Historia
- ✅ Mina Honda: 50 pisos en cinco vetas, trampilla escondida, mejora por piso, guardián y elevador cada cinco, y el Corazón de la Veta al fondo (0.984)
- ❌ Murales y escenas animadas

## 0.98 — Acabado
*Hecha en su mayor parte · Llega: actualizador*

- ✅ Botón de cámara junto a la pausa (V en PC, botón de vista en mando) y sexta vista a ras de suelo, como la del Hytale (0.983)
- ✅ Cinco cámaras: normal, lejana, desde arriba, isométrica y al hombro (esta gira contigo)
- ✅ Tamaño del texto, tres filtros para daltonismo y opción de menos temblor
- ✅ Mando: elige botones en los menús, enseña sus letras en pantalla y vibra
- ✅ Entrada a cada zona con su nombre y fundido
- ✅ La resolución 3D baja sola si caen los FPS (se apaga en Rendimiento)
- ✅ Marcos de píxel propios en toda la interfaz y 114 iconos de habilidad de Veloren para mejoras, poderes y definitivas (0.985)
- ❌ Niebla con volumen y agua con reflejos

## Veloren al completo: lo que aún no se usa o lo suplo con algo mío peor
*Añadido el 23 dic 2026, mirando su código y sus recursos. Llega: actualizador*

### Animaciones (0.99)
Hoy cada criatura tiene un paso según su cuerpo y **un solo gesto de ataque**. Veloren trae una animación por acción, y es donde más se nota la diferencia.
- ❌ Ataque propio por cuerpo: mordisco, zarpazo en cadena, embestida, salto y caída, coletazo, pisotón con onda, giro
- ❌ Ataques a distancia: disparar, rayo sostenido, soplar fuego o hielo, invocar, cargar fuerza
- ❌ Aturdida: hoy se quedan quietas; en Veloren se tambalean cada una a su manera
- ❌ Reposo vivo: respirar, mirar alrededor, pastar, picotear, rascar con la pezuña
- ❌ Aves y guivernos: planear, batir y posarse por separado. Nadar para las de agua
- ❌ Muerte con caída del cuerpo en vez de deshacerse sin más
- ❌ Heroína: nadar, trepar por la pared, ir agachada, tambalearse, recoger, comer, acariciar a la mascota, sentarse, dormir, bailar, tocar música
- ❌ Golpes por arma: combos de espada, hacha, mazo, daga, cetro, vara y arco con sus tiempos originales
- ❌ Riendas y postura de montar de Veloren según el animal

### Efectos (0.991)
Mis efectos son discos y chispas. Veloren tiene unas 80 clases de partícula.
- ❌ Fuego: llama, humo, ceniza, tornado, pilar y onda de fuego
- ❌ Hielo, rayo, veneno, sangre, tinta, hojas, esporas, burbujas, vapor y espuma
- ❌ Estela que sigue el filo del arma
- ❌ Agua con ondas y reflejo, nubes, cielo con estrellas y luna, niebla con volumen
- ❌ Polvo de cueva, luciérnagas, abejas y goteo según la zona

### Sonido (0.992)
- ❌ Ambiente grabado (viento, lluvia, trueno, hojas, río, cueva, pájaros, grillos, búho) en lugar del mío sintético
- ❌ Voces de criaturas que faltan y sonido propio de cada poder, voltereta, planeador, bloqueo y subida de nivel

### Modelos (0.993)
- ❌ Los 16 faroles de Veloren, para elegir (hoy hay uno hecho por mí)
- ❌ Los 17 planeadores permitidos, en vez de abrir la capa
- ❌ Las especies que faltan: 110 convertidas de unas 200
- ❌ Más armas (782 modelos, usamos unas 60), armaduras completas y escudos
- ❌ Muñeco de entrenamiento, totems, minas, ballesta y lanzallamas como trampas
- ❌ Muebles, huerto, puertas, ventanas y castillo para el Refugio
- ❌ Peces: cardenal, payaso y demás para la pesca
- ❌ Sustituir por modelos de Veloren lo que hice a mano: Bufido, Vejiga roja y parte de los árboles

### Interfaz (0.985)
- ✅ Iconos de habilidad de Veloren en lugar de los míos dibujados; marcos, botones, casillas y barras nuevos
- ❌ Iconos de estado sobre las criaturas (veneno, quemadura, hielo, sangre) y cursor propio en PC

## De otros juegos y paquetes libres
*Todo lo que se use llevará autor y licencia en CREDITOS.md*

| Fuente | Licencia | Para qué |
|---|---|---|
| Voxel Dungeon Set (austin-io) | CC0 | 50 modelos de mazmorra: suelos, muros, puertas, cofres, para las minas |
| Voxel creature pack 1 (kooow) | CC0 | Pato vampiro, gallo, piraña con patas, uro: criaturas raras de las minas |
| Fantasy Bundle (padadu) | CC0 | Armas y dragones sueltos |
| Voxel models (enkisoftware) | CC BY 4.0 | Escenas y miniaturas para decorar el Refugio |
| VoxeLibre / Mineclonia | Código GPL 3.0; arte CC BY-SA y CC0 | Ideas de cultivo, animales y recetas. El arte, pieza a pieza según licencia |
| VampireSurvivorsClone (M. Broske) | Código MIT, arte aparte | Aparición de enemigos por curvas de tiempo |
| SurvivorsStarterKit (DarkRewar) | Código MIT | Comparar oleadas y mejoras |
| Medieval Theme Voxels (OpenGameArt, 363 modelos) | Por confirmar | Aldea y Refugio, solo si la licencia lo permite |
| VoxelAssets (Phyronnaz) | CC0 o CC BY según pieza, por confirmar | Escenario |

- ❌ Bajar, revisar licencia por pieza, igualar escala y paleta, y meter lo que encaje
- ❌ Oleadas por curvas de tiempo, para que el ritmo suba y respire

## 1.0 — El alba
*Prioridad: meta · Llega: app completa*

- ❌ Jefe final, desenlace y créditos
- ❌ 12 clases, 10 zonas y 150 criaturas equilibradas con partidas reales
- ❌ Inglés además de español

## 1.x — Después
*Prioridad: sin fecha · Llega: según el caso*

- ❌ Cooperativo de dos en red local
- ❌ Modo construcción libre
- ❌ Temporadas con criaturas, zona y clase nuevas

---
# Hecho

## 0.1 — Base jugable
- ✅ Mundo de cubos sin fin, heroína, 5 criaturas y jefe con 3 apariciones
- ✅ 6 armas automáticas, 7 pasivas, 3 opciones por nivel
- ✅ Esquiva, tisana, fulgor, cofres y veteranas
- ✅ Táctil, teclado y mando · menú, taller, ajustes y guardado
- ✅ Música por momento

## 0.2 — Equipo
- ✅ 4 armas, 3 arcos y 3 armaduras visibles, 4 rarezas y nivel de poder
- ✅ 6 artefactos, 3 ranuras con botón y recarga
- ✅ 11 encantamientos de 3 niveles
- ✅ Botín, mochila, comparar, equipar en pausa y fundir
- ✅ Actualizador: los cambios de código llegan solos

## 0.3 — La gran despensa y las seis tierras
- ✅ Conversor general: arma solo cuadrúpedos, aves, bípedos, gólems, insectos, crustáceos, reptiles y dragones
- ✅ 63 criaturas convertidas (incluye mascotas, monturas y jefes gigantes para más adelante)
- ✅ Patas que penden de su cadera, alas que baten y gesto de ataque
- ✅ 62 piezas de decorado: árboles, cactus, corales, cristales, cofres
- ✅ Seis zonas: Bosque de Ceniza, Marjal Hondo, Dunas de Vidrio, Cumbre Muda, Galerías de Cristal, Costa Ahogada
- ✅ Cada zona con suelo, luz, decorado, criaturas, jefe y música propios; se abren venciendo dos veces al jefe anterior
- ✅ Conducta nueva: las fieras se agachan y saltan · moles (gólems, troles, yeti)
- ✅ Voces de criaturas y sonidos de combate

## 0.4 — Peligros y jefes con carácter (llega por el actualizador)
- ✅ Peligro de cada zona: ascuas que caen, charcos que frenan, tormenta de arena, frío con hogueras, derrumbes, marea
- ✅ 9 ataques de jefe; cada jefe usa 3 y se enfurece a media vida
- ✅ 12 jefes menores con nombre: dos por zona, a los 2:50 y 7:30
- ✅ Clima por zona: ascuas, lluvia, arena, nieve, motas de luz, llovizna
- ✅ Ambiente sonoro propio y pasos según el suelo
- ✅ 0.41: heroína nueva con cuerpo, cara, pelo y tres ropas visibles

---
## Qué hay disponible (Veloren, copia del 18 dic 2026)
| Recurso | Cantidad | Usado en la 0.3 |
|---|---|---|
| Criaturas (carpetas) | 219 | 63 convertidas, 48 en juego |
| Armas (modelos) | 782 | 18 |
| Decorado y plantas | 950 | 48 |
| Armadura | 315 | 0 |
| Cuerpos, caras y pelo | 359 | 0 |
| Árboles y estructuras | 120 | 14 |
| Música | 89 pistas (7 no se usan) | 9 |
| Efectos de sonido | 548 | 33 |

No se usan: las 7 canciones reservadas para Veloren, el planeador "Vroom", los lingotes y el tronco (licencia no GPL),
ni criaturas que recuerden a personajes de otras marcas. Los sonidos con licencia CC BY llevan su crédito aparte.

Las cifras son metas: se ajustan con lo que salga en tus partidas.
