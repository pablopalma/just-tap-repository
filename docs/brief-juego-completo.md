# Just Tap — brief del juego completo

Versión 1.1, 3/11/2026. Parte del *Brief Document Design v1.0.0* de Pablo (PDF del 3/11/2026), lo cruza con lo que el juego ya tiene y suma las decisiones tomadas ese mismo día (§9). Sirve para pasar de la demo al juego completo: qué hay hoy, cómo se arman los capítulos y sus niveles, y qué falta decidir.

En este documento, **nivel = barrera** y **capítulo = zona** (10 barreras): el juego ya está armado así.

Leyenda de estado: ✅ hecho · 🧪 prototipo · 📝 diseñado, sin hacer · 💡 idea nueva

---

## 1. Qué es Just Tap

Una experiencia, un viaje con dos protagonistas: **el narrador, el Padre**, y **el jugador, el Hijo**. El Hijo no tiene género: es masculino y femenino a la vez. "Hijo" se usa en el sentido de hijo del Padre. La niña de la portada es una imagen, no el género del puntito.

El juego busca transmitir paz e invitar a la reflexión: el Padre alienta a seguir y a superar los obstáculos de la vida, y cuenta historias de su vida que dejan un mensaje profundo.

- **La voz es el Padre:** el todo, el absoluto. No hace falta una revelación de otra identidad.
- **El final:** el puntito vuelve a su Padre, al todo.
- **Todo está conectado:** los animales gigantes que despiertan en el camino muestran que somos parte del todo.
- **Duración:** **120 niveles**, siempre que cada capítulo traiga una experiencia propia (sin relleno); si alguno no la tiene, se vuelve a 100. Entre **2:30 y 3 horas**.

### El prólogo y el diálogo final (5/11/2026)
- **El prólogo** (solo la primera partida, después de "empezar"): blanco papel infinito, sin línea ni HUD. La luz cae despacio del cielo y, al posarse, **habla sola en texto** (sin voz): *"¿Dónde estoy?… ¿Qué me pasó?… ¿Y mi cuerpo?"*. **El Padre responde con su voz.** No se define si la luz está muerta: puede ser un sueño, un desmayo, un "entre". El diálogo no usa palabras con género. Termina con el Padre: *"Si tuviste un mal día… solo toca."*, y empieza la práctica del pulso mientras el mundo aparece. Corre solo; un toque adelanta la frase; manteniendo presionado se saltea.
  - Inspiración de tono: el diálogo de *The Egg* (Andy Weir), no su historia.
- **La luz habla siempre en texto, nunca con voz**: conserva el misterio de quién es, pero tiene identidad (piensa, pregunta, siente).
- **El diálogo final:** cuando la luz vuelve al Padre, es **la primera y única vez que se escucha su voz**: el momento en que se revela quién es. Por decidir: qué le pasó (si murió, soñó, se desmayó) y de quién es esa voz.

---

## 2. La mecánica

Se atraviesan barreras que se rompen haciendo el daño suficiente, y el daño crece si el toque **coincide con el pulso de la música** (al estilo Guitar Hero, pero sin castigo). Todo lo que hace el jugador forma una melodía de la que es parte.

| Pieza | Estado |
|---|---|
| Tocar, mantener, el árbol de mejoras | ✅ |
| Tocar con la música: ×2 a ×5 con la racha, notas de luz que marcan el pulso (en la punta, las estrellas y las ramas), la lección con su voz | ✅ |
| Logros de racha (4, 8, 12…): cascada de notas y aros dorados | ✅ |
| Cada sonido en la escala y armonía del tema que suena | ✅ |
| Joystick, con íconos dibujados en tinta | ✅ |
| Una curva de dificultad por capítulo (hoy hay una sola, con un muro en 99–100) | 📝 `juego-completo.md` §6 |

---

## 3. Lo que ya existe (la demo y más)

| Pieza | Dónde | Estado |
|---|---|---|
| Capítulos 1–4 (barreras 1–40) + la oscuridad (41–45) | la demo | ✅ |
| Temas grabados: título, zonas 1–4, la oscuridad, la historia, la carta | `docs/banda-sonora.md` | ✅ 8 temas |
| Historia 1: esperando a papá en la vereda | al final del cap. 4, antes de la oscuridad | ✅ |
| El ave (rodea la torre, canta en la tonalidad) | todo el juego | ✅ |
| La ballena celeste (despierta al salir de la oscuridad) | fin de la oscuridad | ✅ |
| Estrellas: la luz se divide y recorre una estrella, como una orquesta | barreras 16, 27, 37 y más | ✅ |
| Bifurcaciones trenzadas que cantan como un coro | barreras 46–60 | ✅ |
| Geometría sagrada y mandala ("el ahora") | barreras 43–45 | ✅ |
| Direcciones por zona: sube, derecha, diagonal, baja | `Main.ZONE_ANGLE` | ✅ |
| La espiral plana | capítulo 3 | ✅ |
| Caída "hacia adentro" entre zonas (efecto Droste) | entre capítulos | ✅ |
| La espiral hacia abajo, como tramo de ritmo, con el ave de estrellas | `tools/spiral_rhythm.tscn` | 🧪 |
| La carta del creador | final | ✅ |

### El esqueleto de los 12 capítulos (11/11/2026)

El juego completo ya corre de la barrera 1 a la **120**, con los 12 capítulos de §5. Lo que falta de cada uno está provisorio y marcado, para poder jugar el viaje entero y medirlo antes de rellenarlo.

| Pieza | Dónde | Hoy |
|---|---|---|
| 12 capítulos, nombres y números romanos | `data/zones.gd` (`COUNT`, `FINAL`), `scripts/loc.gd` | ✅ Noche (9) y Alba (11) nuevos; Estrella pasa al 10 y Luz al 12 |
| El color que vuelve | `Zones.COLOUR_AFTER`, `Zones.CHAPTER` | rojo tras el 2, verde tras el 4, azul tras el 6, amarillo tras el 10. **Provisorio:** la tinta (9) y la noche estrellada (10) todavía son azules |
| Hacia dónde corre la línea | `Main.ZONE_ANGLE` | Estrella baja (180°), Alba y Luz suben |
| Tono, tempo y acordes | `data/zones.gd` | Noche en menor (i VI iv v), Alba en mayor (I V vi IV) |
| Los temas | `Songs.ZONE_TRACKS` | caps. 1–4 con su tema; **cap. 9 con *What Breaks, Returns*** y **cap. 10 con *Before the Vastness***; el resto, la música generada hasta que lleguen los temas verde, azul y final |
| Lo que falta al final de cada capítulo | `Zones.PENDING` | en las builds de desarrollo, un "falta: …" sobre la última barrera (la historia 2, la historia 3, el diálogo final…) |
| Recorrer los 12 de una | `tools/skeleton_test.tscn` | salta al final de cada capítulo, lo rompe y anota cómo queda el siguiente; termina en el final del juego |

- Las formas de línea nuevas (bucle, marea, grietas, agujero, saltos, convergencia) ya están; falta la malla bajo el cielo azul (capítulo 8).
- Las estrellas-circuito y las bifurcaciones de antes no se juegan desde que cada barrera es una frase (`GameState._enter_stage`); las bifurcaciones ya tienen su versión con frases (el brote, 46–50, y la trenza, 51–60); las estrellas todavía no.
- `audio/music/before_the_vastness.ogg`, `audio/music/the_other_side_of_the_dark.ogg`, `audio/music/what_breaks_returns.ogg` y las voces `audio/voices/madre_*` están excluidos del export (`export_presets.cfg`) porque la demo no los usa: el build del juego completo tiene que incluirlos.
- La curva de dificultad sigue siendo la de 100 barreras estirada: las 101–120 usan el multiplicador del último tramo. Falta rehacerla (§12).

---

## 4. Cómo se arma cada capítulo

**Cada capítulo (10 niveles) tiene su propio arco** y termina con un **acontecimiento** que le deja al jugador la sensación de haber aprendido algo:

| Niveles | Parte | Qué pasa |
|---|---|---|
| 1–3 | **Inicio** | Entra el color, el tema y la forma nueva de la línea. Fácil, se aprende. La voz presenta. |
| 4–6 | **Conflicto** | La mecánica se complica: más vida, más regeneración, variantes de la forma. |
| 7–9 | **Desenlace** | Algo se prepara: un nivel de respiro, una historia, un tramo de ritmo o una criatura que empieza a formarse. |
| 10 | **Final** | La barrera guardiana y **el acontecimiento**: un color que vuelve, una criatura que despierta, una revelación. |

Dentro de cada capítulo sigue valiendo el patrón anti-monotonía de `JUST_TAP_GODOT.md` §19.7, en el que nunca hay más de 3 niveles iguales seguidos: `N N M N R M N M M G` (N normal, M mecánica, R respiro, G guardiana).

**El juego entero también tiene un arco**, que va de la luz a lo más oscuro, vuelve a bajar hacia la luz y sube:

| Parte | Capítulos | Emoción |
|---|---|---|
| **Inicio** | 1–2 | entumecimiento, algo chico que cuenta |
| **Conflicto** | 3–9 | enojo, el asombro de la noche, el caos, crecer, soltar, el miedo; lo más hondo en el 9 (la tinta) |
| **Desenlace** | 10–11 | bajar hacia la luz (la espiral) y subir al amanecer (los saltos) |
| **Final** | 12 | volver al Padre, al todo |

---

## 5. Los 12 capítulos (120 niveles)

Colores: gris (1–2), rojo (3–4), verde (5–6), azul (7–8), **tinta** (9), noche estrellada que se vuelve dorada (10), amarillo (11–12). El brief suma los **niveles oscuros**: unos para trabajar lo interno y otros oscuros pero lindos, iluminados por estrellas que acompañan.

| # | Capítulo | Barreras | Color · tipo | Emoción | La forma de la línea | Tema | El acontecimiento final | Qué aprende |
|---|---|---|---|---|---|---|---|---|
| 1 | **Semilla** | 1–10 | gris · luz | entumecimiento | línea recta que sube ✅ | *After the Hard Day* ✅ | la lección del ritmo: *"That's you."* ✅ | tocar con la música |
| 2 | **Raíz** | 11–20 | gris · luz | algo chico que cuenta | línea hacia la derecha ✅ | *Rooted Light* ✅ | **el color vuelve** (rojo) ✅ | lo chico también cuenta |
| 3 | **Tallo** | 21–30 | rojo · luz | enojo | la espiral (21–27) ✅ + **el bucle** (28–30), un anillo que hay que romper ✅ | *Reach Toward Light* (vals) ✅ | el anillo se abre en pétalos ✅ | el enojo da vueltas; se suelta |
| 4 | **Hoja** | 31–40 | rojo → noche estrellada · **oscuro lindo** | asombro | estrellas que se recorren como orquesta ✅ | *Starlit Drift* ✅ | **historia 1** (papá) ✅ y la noche se cierra: entra la oscuridad ✅ | no todo vuelve fácil |
| 5 | **Flor** | 41–50 | **oscuro** → verde | caos, el ahora | la oscuridad y "el ahora" (41–45) ✅; el brote que se divide en dos y trae la luz (46–50) ✅ | *Light After the Dark* ✅ → tema verde 💡 | **la ballena despierta** ✅ | no estás solo; solo existe este momento |
| 6 | **Fruto** | 51–60 | verde · luz | crecer | **la trenza**: tres ramas que crecen a la vez, con las notas repartidas entre ellas ✅ | tema verde 💡 | las ramas se funden en una flor y la luz madura en fruto ✅ + **historia 2** 💡 | puedes ser más de una cosa a la vez |
| 7 | **Bosque** | 61–70 | azul · luz | tristeza | **la marea**: líneas que ondulan y respiran ✅ | tema azul 💡 | la marea baja y deja ver algo enterrado: **la tortuga gigante** ✅ | la tristeza viene en olas |
| 8 | **Cielo** | 71–80 | azul · luz | soltar | **soltar**: notas que caen si las dejas pasar, en un cielo de nubes ✅; **la malla del espacio-tiempo** bajo el cielo azul 🧪 | tema azul (reutilizado) | **soltar**: la barrera que solo cae si no la tocas ✅ | no todo se pelea; se respira |
| 9 | **Noche** | 81–90 | **tinta · oscuro** | miedo, quiebre | **el monumento**: la luz sube por la Madre de piedra arrodillada y la agrieta ✅ | *What Breaks, Returns* ✅ | **la Madre** se parte, se rearma de pie con las grietas en oro y le habla a la luz ✅ + **historia 3** 💡 | caerse está permitido; lo roto también guarda luz |
| 10 | **Estrella** | 91–100 | noche estrellada → oro · **oscuro lindo** | rendirse a la luz | **el agujero negro**: la malla con un agujero colosal que se acerca ✅; **la órbita**: la espiral hacia abajo, con el agujero en el fondo ✅ | *Before the Vastness* ✅ | **la caída al agujero** hasta la luz blanca ✅: **el ave de estrellas despierta** y te lleva ✅ | dejarse llevar |
| 11 | **Alba** | 101–110 | amarillo · luz | renacer | **los saltos**: subir de piedra en piedra, un salto por nota acertada ✅; líneas espejadas, al revés 💡 | tema final (primera parte) | **el sol sale** ✅ + **historia 4** 💡 | levantarse otra vez |
| 12 | **Luz** | 111–120 | amarillo · luz | calidez, volver a casa | **la convergencia**: las formas del viaje vuelven alrededor de la luz ✅; el coloso (120) ✅ | tema final 💡 + la carta ✅ | **el puntito vuelve al Padre**, al todo ✅ (el diálogo final 💡) | estás en casa |

---

## 6. Los saltos y la espiral: dónde van

Los dos son la misma familia de experiencia: la luz se mueve sola con la música y tú la acompañas tocando en el pulso, sin árbol ni barreras que romper. Por eso los pongo **seguidos, en el desenlace, y uno como espejo del otro**:

- **Capítulo 3, Tallo: el bucle.** El enojo da vueltas; se suelta. ✅
  - **En el juego (27/12/2026):** `scripts/world/loop_view.gd` (`LoopView`) y `shaders/loop_paper.gdshader`.
    - **21–27:** la espiral, como antes.
    - **28–29, el bucle:** la luz queda atrapada en un anillo rojo y lo recorre; una vuelta es una pasada de la frase. Aquí las notas están quietas sobre el anillo y es la luz la que pasa por ellas. Cada nota acertada rompe el tramo que le sigue; una perdida espera a la vuelta siguiente. Roto el anillo, se cierra otro más grande y más pesado, y el Padre dice *"Vuelve y vuelve, ¿no?"* (`vo_08`, que estaba grabada esperando esta mecánica).
    - **30, los pétalos:** el tercer anillo no salta en pedazos: cada tramo se afloja y muestra oro. Con la última nota se abren hacia afuera y son los pétalos de una flor, con la luz en el medio, mientras suena *"El enojo es energía que todavía no encontró su camino"* (13 s). Del blanco sale la zambullida en Hoja.
    - **Las frases:** las tres barreras tienen frases propias en compás de vals (`PhraseLine.OWN`): cuatro compases, cuatro y ocho.
    - Está dentro de la demo (1–45). Prueba: `tools/loop_test.tscn` (`-- 28 miss` pierde las primeras notas).
- **Capítulo 5, Flor: la oscuridad y el brote.** No estás solo; solo existe este momento. ✅
  - **En el juego (27/12/2026):**
    - **41–45, la oscuridad:** la misma de la demo, ahora también en el juego completo (`BuildFlags.DARK_LAST`). Al romper la 45 el caos se ordena y la ballena despierta; en el juego completo la luz no vuelve de golpe con ella.
    - **46–50, el brote** (`BraidView.shoot`): de la oscuridad sale un tallo verde con la luz en la punta. Al romper la 46 se divide en dos ramas, verde y dorada, y el verde oscuro se va aclarando con cada barrera. En la 48, *"Mira atrás. Has estado construyendo algo"* (`vo_14`, que estaba en la 44 y ahí la tapaba la oscuridad).
    - **Al romper la 50:** las dos luces se juntan y nace la tercera rama, la azul, que abre la trenza del 6.
    - **Para probar el juego completo** sin cambiar el build: `-- fullgame` en modo debug. Prueba: `tools/dark_exit_test.tscn`.
  - **El contador** pasa a claro donde el fondo es oscuro (capítulos 4, 5, 9 y 10).
- **Capítulo 6, Fruto: la trenza.** Puedes ser más de una cosa a la vez. ✅
  - **En el juego (27/12/2026):** `scripts/world/braid_view.gd` (`BraidView`) y `shaders/grove.gdshader`.
    - **51–60, la trenza:** la luz son tres luces, cada una en la punta de su rama (verde, dorada y azul). Las ramas crecen hacia arriba trenzándose, entre manchas de hoja y sol. Las notas bajan repartidas por las tres, y cada nota acertada hace brotar una hoja en su rama. Cada barrera rota las junta un instante, y la trenza se ensancha con el capítulo. Al entrar, el Padre dice *"Puedes ser más de una cosa a la vez"* (`vo_13`).
    - **Al romper la 60:** las tres luces se vuelven una (*"Y todo eso… sigues siendo tú"*, `vo_converge`), desde ahí las ramas tejen una flor de tres anillos de pétalos cruzados, y la luz madura en el centro como un fruto de oro (15 s). El azul vuelve después, ya en Bosque, con *"Y ahora duele un poco"* (`vo_18`).
    - **Las frases:** el capítulo tiene las suyas, de cuatro compases (la 60, de seis). Prueba: `tools/braid_test.tscn`.
- **Capítulo 7, Bosque: la marea.** La tristeza viene en olas. ✅
  - **En el juego (22/12/2026):** `scripts/world/tide_view.gd` (`TideView`) y `shaders/tide_sky.gdshader`.
    - **61–70, la marea:** al entrar al capítulo la vista cubre el mundo: un cielo gris azulado y el mar de costado, con cinco líneas de agua en profundidad. La luz va sobre la ola del frente y las notas de cada frase llegan por la ola hacia ella. Las líneas ondulan y **respiran**: suben y bajan con una respiración lenta de 8 pulsos, crecen hacia la mitad del capítulo y se calman al final. Cada barrera rota manda una ola grande que cruza de izquierda a derecha.
    - **Al romper la 70:** la marea baja, el agua se retira hacia el horizonte y queda el fondo de arena con un montículo. La arena se desliza y deja ver **una tortuga gigante dormida** (la paciencia, de la lista de animales de `docs/pendientes.md`); abre el ojo, las juntas de su caparazón se vuelven de oro, la luz salta sobre ella, vuelve la marea y se va nadando con la luz hacia el azul (unos 17 s). Del blanco sale la zambullida en Cielo.
    - **La duración:** con las frases normales, alrededor de 1 min tocando todo bien, más la marea baja.
    - `tools/tide_test.tscn` juega el capítulo solo y lo graba (`-- 68` empieza cerca del final).
  - **Falta:** el tema azul; un canto propio para la tortuga, como el de la ballena; que la tortuga tenga más detalle (hoy es de formas simples).
- **Capítulo 8, Cielo: soltar.** No todo se pelea; se respira. ✅
  - **En el juego (22/12/2026):** `scripts/world/sky_view.gd` (`SkyView`), `shaders/sky_clouds.gdshader` y una mecánica nueva en las frases.
    - **La mecánica, notas para soltar** (`PhraseLine`, tipo `"s"`): llegan como las demás, pero huecas. Si las dejas pasar sin tocarlas, suenan solas en su pulso, se disuelven en el cielo y cuentan; si las tocas, se arrugan (un anillo chico que tiembla) y vuelven en la vuelta siguiente de la frase. Las primeras veces aparece al lado *"déjala pasar"* (`let_go` en `scripts/loc.gd`). Las frases del capítulo (`SETS[8]`) las van sumando de a poco.
    - **71–79:** al entrar al capítulo la vista cubre el mundo: un cielo azul con nubes de acuarela en tres planos que pasan. La luz flota sobre la línea del viento y respira; las notas llegan por el viento. Cada barrera es un muro de nube adelante, que se acerca y se adelgaza con su frase y al romperse se deshace en bruma. En la 75 el Padre dice *"Nunca se trató de romper paredes"*.
    - **80, la barrera que solo cae si no la tocas:** su frase es solo de notas para soltar. Al dejarlas pasar todas, las nubes se abren, el cielo se aclara y el viento se lleva la luz hacia arriba (unos 12 s). Del blanco sale la zambullida en Noche.
    - **La duración:** con las frases normales, alrededor de 1 min tocando todo bien, más el cielo abierto.
    - `tools/sky_test.tscn` juega el capítulo solo y lo graba (`-- 78` empieza cerca del final; `-- grab` toca las primeras notas para soltar, para ver cómo vuelven).
  - **Falta:** el tema azul; la malla bajo el cielo azul (sigue como idea); decidir si las notas para soltar aparecen también en otros capítulos.
- **Capítulo 9, Noche: el monumento.** La noche más dura: la luz trepa una estatua colosal, la Madre arrodillada con la cabeza baja, y la va agrietando. Al llegar arriba la piedra se parte, y los pedazos vuelven a juntarse en algo nuevo: la Madre de pie, con las grietas en oro, que toma la luz en la mano y le habla. Es la lección del capítulo hecha imagen: lo roto también guarda luz. ✅
  - **En el juego (22/12/2026):** `scripts/world/monument_view.gd` (`MonumentView`), la misma vista que el prototipo de F1 (`tools/monument.tscn`, que ahora es solo una envoltura).
    - **81–90, la subida:** al entrar al capítulo la vista cubre el mundo (en un `SubViewport` propio, porque tiene su cámara). Las notas de cada frase bajan por la piedra hacia la luz; cada nota acertada agrieta un poco la piedra alrededor, y cada barrera la agrieta más, con un anillo y un crujido. La luz sube un décimo del contorno por barrera, de la rodilla a la coronilla; la cámara arranca abierta a sus pies y se acerca hasta la cara. Es de noche, con la luna (el look azul, sin el atardecer rojo del prototipo).
    - **La música:** suena *What Breaks, Returns* desde la 81. Mientras se juegan las 81–89, el tema se queda en su piano (del compás 9 al 16, de 24 a 48 s, en bucle con `Music.track_hold`); la 90 lo suelta y entra la subida del tema.
    - **Al romper la 90:** la luz llega a la coronilla y la Madre se parte en el clímax del tema (si llega antes, espera hasta 12 s; si no, el tema salta). El oro corre por las grietas, los pedazos quedan flotando, la luz baja sola con una melodía y los pedazos se juntan a su paso en la Madre de pie. Ella abre los ojos, se agacha, toma la luz y le dice sus tres frases; la luz sigue su camino y una luz cálida lo cubre todo (unos 60 s). De ahí sale la zambullida en Estrella.
    - **La duración:** con las frases normales, cada barrera dura unos 6 s tocando todo bien: la subida es corta, alrededor de 1 min, más el final. 
    - `tools/monument_test.tscn` juega el capítulo solo y lo graba (`-- 88` empieza cerca de la cima).
  - **Reemplaza** al "ave sanada" como acontecimiento final: la Madre dice lo mismo, y mejor. El ave de estrellas sigue en el capítulo 10.
  - **Falta:** la historia 3; las voces de la Madre en español (hoy suenan las tres en inglés, con los subtítulos en español); quizás frases más largas para que la subida dure más; un sonido propio para el estallido.
- **Capítulo 10, Estrella: el agujero negro y la espiral hacia abajo.** Después de la noche más dura (cap. 9), bajar hacia adentro, hacia la luz del fondo. Es entregarse: un agujero negro no se pelea, solo se deja que te lleve. ✅
  - **Niveles 1–6:** la malla del espacio-tiempo con un agujero negro colosal en el horizonte (estilo *Interstellar*). Barrera a barrera se acerca, la lente crece y el espacio se desdobla; al final la cámara baja sobre el disco y el agujero se alza como una cúpula. Suena *Before the Vastness* todo el capítulo.
  - **Desenlace (7–10):** la espiral hacia abajo, ya en órbita. Las notas acertadas dibujan el ave de estrellas.
  - **Barrera 100:** la caída al agujero, con el temblor y las estrellas pasando, hasta la luz blanca. Adentro, entre las estelas, el ave de estrellas despierta y te lleva a la luz, de donde sale el alba del capítulo 11.
  - El recorrido de color es el del capítulo: espacio oscuro con estrellas, el disco dorado, el blanco.
  - **En el juego (11/11/2026):** `scripts/world/spacetime_view.gd` (`SpacetimeView`) y `scripts/world/spiral_well.gd` (`SpiralWell`).
    - **91–96, la malla:** al entrar al capítulo la vista cubre el mundo; las frases bajan por la línea de la malla hacia la luz y suenan con la voz espacial del agujero; cada barrera lo acerca un décimo del camino, y hacia el final la cámara baja al disco.
    - **97–100, la órbita:** la vista gira y mira hacia abajo, a un pozo en espiral que baja hacia el agujero, visto de frente con su disco girando. Las notas suben por la espiral al encuentro de la luz; cada dos notas acertadas, el ave de estrellas enciende una línea detrás del pozo, y queda entera al final de la 100.
    - **La caída:** al romper la 100 el pozo se funde en el agujero que crece; el ave abre el ojo, baja adelante de la luz y por adentro la lleva, entre las estelas de las estrellas tragadas.
    - **El otro lado (22/12/2026):** al salir de las estelas, un mandala dorado, espejado como un caleidoscopio (`shaders/other_side.gdshader`): anillos de círculos que se cruzan como la flor de la vida, filamentos finos como fuego que corren desde el centro, y un zoom sin fin hacia la luz del medio. Al final estalla: chispas que pasan de largo y un horizonte de luz que se abre a lo ancho, hasta el blanco. Suena su propio tema, *The Other Side of the Dark* (desde que la luz entra: oscuro en las estelas, se abre con el mandala, se apaga en el blanco). Idea de Pablo a partir de un reel (zoom fractal dorado). Toda la caída dura unos 53 s; del blanco sale la zambullida en Alba, y ahí vuelve el amarillo.
    - **La duración:** frases largas propias del capítulo (de 4 a 6 compases): unos 3 min y medio tocando todo bien, más la caída; con errores, más.
    - El prototipo de F1 (`tools/spacetime.tscn`) usa la misma vista; `tools/hole_test.tscn` juega el capítulo solo y lo graba (`-- 97` empieza en la órbita).
  - **Falta:** escucharlo con la música y ajustar; un sonido propio para el ave al despertar.
- **Capítulo 11, Alba: los saltos hacia arriba.** Del fondo de la espiral, la luz sale y sube: un toque a tiempo la impulsa a la piedra siguiente; si no, se queda ahí hasta acertar. De abajo hacia arriba, en zigzag. Es levantarse. ✅
  - **En el juego (22/12/2026):** `scripts/world/dawn_view.gd` (`DawnView`) y `shaders/dawn_sky.gdshader`.
    - **101–110, los saltos:** al entrar al capítulo la vista cubre el mundo: el cielo de noche con estrellas, colinas al pie y piedras flotantes que suben en zigzag. La luz **no avanza sola**: cada nota acertada es un salto a la piedra siguiente (la variante "avanzar con el pulso" de `docs/pendientes.md`). Las notas que vienen están sobre las piedras de arriba, cada una con un anillo que se cierra cuando llega su pulso; una nota larga es un hilo de luz que sube desde su piedra. Una nota fallada no salta: vuelve en la vuelta siguiente de la frase.
    - **El amanecer:** con cada barrera la noche se aclara (violeta, rosa, oro, el celeste de la mañana), las estrellas se apagan y el sol sube detrás de las colinas; la piedra de cada barrera rota es más grande y suena con un anillo dorado.
    - **Al romper la 110:** la luz da tres saltos sola, el sol sale entero, se abren sus rayos, la luz sube hacia él y todo se vuelve dorado hasta un blanco cálido (unos 11 s). De ahí sale la zambullida en Luz.
    - **La duración:** con las frases normales, alrededor de 1 min tocando todo bien, más el amanecer.
    - `tools/dawn_test.tscn` juega el capítulo solo y lo graba (`-- 108` empieza cerca del final).
  - **Falta:** la historia 4; el tema final; las líneas espejadas; quizás frases más largas.

- **Capítulo 12, Luz: el camino a casa.** ✅
  - **En el juego (22/12/2026):** `scripts/world/home_view.gd` (`HomeView`), sobre el cielo del alba ya dorado (`shaders/dawn_sky.gdshader`).
    - **111–119, la convergencia:** al entrar al capítulo la vista cubre el mundo: un cielo dorado y, arriba, una luz enorme, el Padre, que crece con cada barrera. La línea sube hacia ella y las notas de cada frase bajan por la línea hacia la lucecita. Cada barrera rota dibuja en oro, alrededor de la luz, una forma del viaje: los anillos del pulso, la espiral del tallo, la estrella de la orquesta, el mar de la ballena, las tres ramas trenzadas, la marea, la malla, las grietas reparadas de la Madre y los brazos en espiral del ave. Cada una gira para su lado y juntas arman un mandala.
    - **120, el coloso:** al romper la 119 se suma la última forma, una flor de la vida alrededor de todo: el coloso es el mandala entero, y es la última barrera.
    - **Al romper la 120:** el Padre empieza sus últimas palabras ("Soy la parte de ti que sigue adelante. Me volviste a encontrar."); las formas se pliegan hacia la luz, la lucecita sube y entra en ella, y todo se vuelve luz (unos 12 s). Del blanco sigue el final de siempre: *"Creaste todo esto"* con la ciudad entera, la última frase y la carta. Si "Creaste todo esto" llega antes de que empiece el final, la ciudad espera a que empiece (`_grand_wait`).
    - **La duración:** con las frases normales, alrededor de 1 min tocando todo bien, más la llegada.
    - `tools/home_test.tscn` juega el capítulo hasta la carta y lo graba (`-- 118` empieza cerca del final).
  - **Falta:** el diálogo final (la primera y única vez que se oye la voz de la luz, §1); el tema final; quizás frases más largas; que las formas se parezcan más a las de cada capítulo (hoy son símbolos en línea dorada).

**Bajar para después subir:** el punto más hondo del viaje queda en el medio, y los dos tramos se responden. Además, como se tocan en el pulso, son de lo más **distinto** del juego: rompen la rutina justo antes del final, cuando más hace falta.

Para que no sean capítulos enteros de lo mismo, cada uno usa la forma especial en su parte de **Desenlace** (niveles 7–9) y la combina con niveles normales del color en el resto.

---

## 7. Catálogo de formas de nivel

El brief pide que cada capítulo se sienta como un **"flash" visual y sonoro**: la línea se deforma según lo que el nivel busca transmitir.

| Forma | Qué es | Estado | Capítulo |
|---|---|---|---|
| Línea recta, con dirección | sube, derecha, diagonal, baja | ✅ | todos |
| Espiral plana | la línea se enrolla | ✅ | 3 |
| Estrella | la luz se divide y recorre una estrella | ✅ | 2–4 y más |
| Bifurcación trenzada | varias luces a la vez que se funden y separan | ✅ | 5–6 |
| Geometría sagrada | figuras que se dibujan barrera a barrera | ✅ | 5 (el ahora) |
| Bucle | un anillo de segmentos que hay que romper | ✅ | 3 |
| Líneas que ondulan | la línea fluye como agua, con la marea | 📝 | 7 |
| **Malla del espacio-tiempo** | una malla se hunde bajo el "peso" de la luz al pasar (solo visual) | 🧪 | 8 |
| **Agujero negro** | la malla con un agujero colosal que se acerca, su lente y la caída hasta la luz blanca | ✅ | 10 |
| Grietas, apagón, la sombra | partes oscuras para trabajar lo interno | 📝 | 9 |
| Espiral hacia abajo | un pozo con escalera caracol hacia el agujero (la órbita) | ✅ | 10 |
| **Saltos (subida)** | un toque a tiempo impulsa la luz a la barrera siguiente | 💡 | 11 |
| **Espejada, al revés, en reversa, oblicua** | la línea se refleja, se invierte o baja | 💡 (en parte, las direcciones ✅) | 11–12 |
| Caída hacia adentro | entre capítulos | ✅ | entre todos |

---

## 8. Música: pocos temas, reutilizados

La idea es no tener muchas canciones: **unos 10 temas**, varios usados en más de un capítulo. Todo suena en la escala y la armonía del tema que suena. ✅

| Tema | Estado | Dónde suena |
|---|---|---|
| *Watercolor Recovery* (título) | ✅ | el menú y la pantalla final |
| *After the Hard Day* | ✅ | cap. 1 |
| *Rooted Light* | ✅ | cap. 2 |
| *Reach Toward Light* (vals) | ✅ | cap. 3 |
| *Starlit Drift* | ✅ | cap. 4 y **cap. 10** (la espiral, de noche) |
| *Light After the Dark* | ✅ | cap. 5 (41–45) |
| *What Breaks, Returns* | ✅ | **cap. 9** (el monumento) |
| *Sun Through the Leaves* | ✅ | las historias |
| *Letter to the Player* | ✅ | la carta |
| **Tema verde** | falta | caps. 5 (46–50) y 6 |
| **Tema azul** | falta | caps. 7 y 8 |
| **Tema final** | falta | caps. 11 y 12 |

En total son **11 temas**, con **3 nuevos**. Para quedar en 10: que el tema final sea un arreglo del tema del título, así el juego termina donde empezó.

---

## 9. Decisiones (3/11/2026)

1. **El Hijo no tiene género**: es masculino y femenino. "Hijo" en el sentido de hijo del Padre.
2. **La voz es el Padre**, el todo. Se descarta la revelación de "la parte de ti que sigue adelante".
3. **120 niveles**, si cada capítulo trae una experiencia propia y no hay relleno. Si no, 100.
4. **Pocos temas, reutilizados** (§8).
5. **La oscuridad de la demo (41–45) queda igual en el juego completo**. ✅ (27/12/2026)
6. **Los saltos y la espiral van en una etapa avanzada**: propuesta en §6 (caps. 10 y 11).
7. **La duración sale de la cantidad de experiencias, no solo de la dificultad** (§10).

---

## 10. La duración, por experiencias

Las 2:30–3 h tienen que salir de **cosas distintas para vivir**, no de barreras más duras. Cada capítulo, unos **12–15 minutos**, con este presupuesto:

| Ingrediente | Por capítulo | Ejemplo |
|---|---|---|
| Una forma nueva de la línea | 1 | el bucle, la marea, la malla |
| Niveles normales con esa forma, variando | 5–6 | `N N M N … M M` |
| Un nivel de respiro | 1 | fácil, con un momento visual |
| Una historia o una criatura | 1 | la historia de papá, la ballena |
| Un acontecimiento final | 1 | el color que vuelve, el ave que despierta |
| Un tema (propio o reutilizado) | 1 | §8 |

12 capítulos × 12–15 min ≈ **2:25 a 3:00 h**. La dificultad sigue ahí (las barreras piden más daño y el árbol importa), pero acompaña a las experiencias en lugar de estirarlas. Un capítulo que no llegue a tener su experiencia propia es la señal para volver a 100 niveles.

---

## 11. Precio, público y lanzamiento (3/11/2026)

### La identidad: un incremental que no se trata de los números (4/11/2026)
Just Tap usa **el esqueleto de un incremental**: una acción simple da una moneda (tocar da luz), las mejoras hacen crecer lo que se gana (el árbol), las barreras piden cada vez más y hay prestigio (el renacer). **Pero no su objetivo:**

| Incremental típico | Just Tap |
|---|---|
| El objetivo es ver crecer los números | Los números son el medio; **lo que crece es el mundo**: el color, la música, la ciudad, las criaturas |
| Progreso infinito, sesiones para volver siempre | Un **viaje con principio y final** (2:30–3 h) |
| Público core o hardcore que busca poder y optimizar | Público que busca **calma, emoción y una historia** |
| Muchas monedas y árboles enormes | **Una sola moneda** (la luz) y un árbol chico |
| Idle: el juego avanza solo | **Activo:** se toca con la música |

- **Su familia:** los incrementales narrativos que terminan: **A Dark Room**, **Universal Paperclips**, **Spaceplan**, **Candy Box**. El sistema está al servicio de lo que cuentan, y se los recuerda por la experiencia.
- **Lo que ya cumple** de la charla de Lucy Morris (GCAP 2017, UI/UX de incrementales): la interacción más chica se siente bien (cada toque es una nota); el cansancio del clic se resuelve con el ritmo (en el pulso vale más, no hace falta tocar rápido) y con mantener presionado; una sola moneda; la información dentro del mundo (el árbol al costado de la línea, las notas sobre la línea).
- **Lo que hay que cuidar:**
  - **No venderlo como "idle":** atraería al público equivocado ("too short, no endgame").
  - **Que los números no tapen la experiencia:** el HUD (luz, daño por toque, contador) se queda discreto y no suma más.
- **La frase:** *"An incremental where the numbers aren't the point: every tap is a note, and what grows is the world."*
- **Etiquetas de Steam:** *Incremental, Clicker, Rhythm, Relaxing, Story Rich, Emotional, Atmospheric, Hand-drawn*. Sin *Idler*.

### El público
- **Quien compra Just Tap juega en Steam a GRIS, To the Moon, A Short Hike, Before Your Eyes, Florence o A Dark Room:** juegos cortos, emotivos, relajantes y personales. El incremental es el gancho original ("un clicker que se juega con la música y te cuenta una historia"), no el público principal.
- **itch.io es el laboratorio, no la tienda:** público indie que juega muchísimo gratis en el navegador y casi no paga. La demo de la 0.17 lo muestra: 369 jugaron en el navegador y 6 descargaron. Sirve para medir retención, recibir comentarios y probar portadas.
- **Los fans de los clickers** (r/incremental_games) buscan números y progresión larga: van a probar la demo, pero no son el núcleo comprador.

### El precio
- **El juego: USD 7,99**, con un **10–15 % de descuento de lanzamiento**.
  - Comparables en Steam: A Dark Room USD 6,99 · A Short Hike USD 7,99 · To the Moon USD 9,99 · Before Your Eyes USD 9,99 (~2 h, con quejas de "caro para lo que dura") · GRIS USD 14,99.
  - Para 2:30–3 h es la zona sin quejas: los juegos cortos se perdonan, los cortos y caros (USD 13–25) no.
  - Menos de USD 10 convierte mejor las wishlists (mediana 0,15 ventas por wishlist en la primera semana; 0,10 por encima de USD 10, según GameDiscoverCo).
  - Más barato (USD 2,99) da la impresión de juego chico.
- **La banda sonora como DLC: USD 3,99** (*Just Tap — Soundtrack*), y un **bundle juego + banda sonora con 10–15 % de descuento**. Detalle en `docs/banda-sonora.md`.
- En itch, el juego completo al mismo precio y la demo gratis.

### Cuánta gente hace falta (estimación gruesa)
A USD 7,99 quedan unos **USD 4,50–5 por copia** después del 30 % de Steam, impuestos y precios regionales.

| Objetivo | Copias | Wishlists al lanzar |
|---|---|---|
| USD 20.000 | ~4.200 | ~7.000–10.000 |
| USD 100.000 | ~21.000 | ~35.000–50.000, o un éxito que viaje solo |

Como referencia del embudo: impresión → visita ≈ 2–5 % (la página de itch: 2,19 %); visita → compra ≈ 3 %; wishlist → venta en la primera semana ≈ 10–20 %.

### Referencias de How To Market A Game (Chris Zukowski)
Sus benchmarks (howtomarketagame.com/benchmarks) por nivel de ingresos de por vida: **Bronce** USD 0–10.000 · **Plata** USD 10.000–249.000 · **Oro** USD 250.000–999.000. El objetivo de Just Tap (USD 20–100.000) es **Plata**.

| Para Plata | Mediana |
|---|---|
| Wishlists al lanzar | **~8.000** (Bronce ~5.000, Oro ~50.000) |
| Wishlists el día que abre la página "próximamente" | 79–441 |
| Wishlists por semana normal | 15–120 |
| Wishlists en Steam Next Fest | 1.000–6.999 |
| Conversión wishlist → venta, primera semana | ~20 % (15 % con menos de 5.000 wishlists) |
| Tiempo de juego de la demo | ~18 min (Oro ~38 min) |
| Ventas por reseña | ~31 |

- **La demo de Just Tap ya está en zona Plata:** la mediana hasta el final de la demo es de ~15 min (0.17), y quien la termina juega más. Alargar la experiencia de la demo acerca al nivel Oro.
- **El DLC de la banda sonora suma poco dinero:** la tasa de compra de DLC suele ser baja (1,5–3 % en Bronce y Oro). Vale como gesto para los fans y como vidriera de la música, no como fuente de ingresos.
- **Su advertencia más importante:** *"Players don't typically buy indie games that are linear with a single on rails narrative"*, salvo con un arte excepcional (cita GRIS como excepción). Lo que se vende en Steam son juegos con sistemas que se combinan y se pueden rejugar; el terror y las novelas visuales son las excepciones narrativas.
  - **Qué significa para Just Tap:** comunicar el **sistema**, no solo la historia. El gancho es *"un incremental que se toca con la música"*: el árbol, la racha, las luces que se dividen como orquesta, la Madre que se rompe. La historia va como lo que lo vuelve especial, no como el género.
  - Cuidar que el arte esté a la altura (por eso la luz, la niebla y los rayos del monumento).
- **De dónde salen los picos de wishlists** (su encuesta a desarrolladores, de más a menos): **festivales de Steam → TikTok → streamers → Reddit → prensa → Twitter**. Twitter se lleva mucho tiempo y rinde poco. TikTok, Reddit y Twitter funcionan si el juego es muy llamativo a la vista; si no, lo que más pesa es **tener una demo gratis y llevarla a festivales y a streamers**.
  - **Para Just Tap:** la demo ya existe. Prioridades: festivales (Next Fest y los festivales temáticos cozy o relajantes), streamers (como el del "guau" con la ballena), y clips cortos verticales para TikTok de los momentos más visuales (la ballena que despierta, la orquesta de luces, la Madre que se rompe y se rearma). Twitter, lo mínimo.
- **Next Fest:** lanzar la demo **más de un mes antes** del festival rinde más, y cuenta el impulso de wishlists de las dos semanas previas. Las wishlists del festival convierten menos (calcular la mitad).

Fuentes: [Benchmarks](https://howtomarketagame.com/benchmarks/) · [El plan de 10 pasos](https://howtomarketagame.com/2021/07/12/how-to-market-your-indie-game-a-10-step-plan/) · [Por qué no consigo wishlists](https://howtomarketagame.com/2023/12/05/why-am-i-not-getting-wishlists-a-step-by-step-solution/) · [Next Fest de febrero 2026](https://howtomarketagame.com/2026/04/13/making-sense-of-the-february-2026-steam-next-fest/) · [Impulso antes del Next Fest](https://howtomarketagame.com/2026/07/14/games-that-used-momentum-for-steam-next-fest-success/) · [La mayoría juega la demo y no agrega a la wishlist](https://howtomarketagame.com/2026/06/30/nobody-plays-demos-and-that-is-ok/)

### Lo que sigue
1. **Abrir la página de Steam cuanto antes**, aunque el juego no esté terminado, para empezar a juntar wishlists.
2. **Steam Next Fest** con la demo.
3. Buscar al público emotivo y relajado: Wholesome Direct, streamers de juegos cozy y emotivos (r/CozyGamers no acepta juegos con IA). Etiquetas: ver "La identidad".
4. Material de venta: la ballena que despierta, la Madre que se rompe y se rearma, la portada estilo Journey.

---

## 12. Próximos pasos sugeridos

0. ~~Armar el esqueleto de los 12 capítulos~~ ✅ (11/11/2026, §3).
1. ~~Llevar el capítulo 10 al juego: el agujero negro, la órbita en espiral, el ave y la caída~~ ✅ (11/11/2026, §6).
2. Diseñar la forma de cada capítulo que falta (bucle, marea, malla, grietas, saltos, convergencia) y prototipar las nuevas como se hizo con la espiral.
3. ~~Activar la oscuridad 41–45 en el juego completo.~~ ✅
4. Pedir los 3 temas nuevos (verde, azul, final) con prompts como los de la demo.
5. Escribir las historias 2, 3 y 4 (recuerdos reales).
6. Rehacer la curva de dificultad por capítulo para 120 barreras y simularla junto con el tiempo de cada experiencia.
