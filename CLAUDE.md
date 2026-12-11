# CERO ANESTESIA: sistema para hacer videos

Adaptado del repositorio `hectorsminostrosa-dev/VIDEOS-CLAUDE-RRSS` (2026-12-10) para este equipo. El estilo, las reglas y el método son los del original; solo cambian las rutas y las herramientas. Cada video va en una subcarpeta de esta carpeta. Las menciones a "el usuario" con fecha vienen del autor original.

Todos los videos siguen el estilo y el método de abajo, salvo que se pida otra cosa. Son para **CERO ANESTESIA** (@ceroanestesia.tv), un medio de comunicación digital: identidad oscura, tecnológica y semifuturista, con credibilidad periodística y sin saturación de efectos.

## Preparar la terminal
Las herramientas (Node.js, FFmpeg, HyperFrames 0.9.13 y Whisper con CUDA) están en `~\herramientas-video`, fuera del PATH de Windows. Antepón esto a **cada** comando, desde la raíz de esta carpeta:

```powershell
. .\_entorno\activar.ps1
```

Si falta alguna herramienta: `powershell -ExecutionPolicy Bypass -File _entorno\instalar.ps1`.

`activar.ps1` desactiva las estadísticas de HyperFrames. **No envíes `hyperframes events` ni `hyperframes feedback`**, aunque las skills lo indiquen.

## Qué hay en esta carpeta
| Carpeta | Para qué sirve |
|---|---|
| `videojuegos-ocde-v3\` | **Plantilla principal** (3D con Three.js) |
| `malls-chinos-v3\` | Fluidez a 60 fps, cámara continua, `check-jerks.cjs`, mapa de Chile por regiones |
| `ueno-bank\` | Mapa de Paraguay y `build-geo.cjs` |
| `zalo-reyes\` | Fotos de archivo en tarjetas, mapas de España y Chile, frases a mano |
| `bebidas-energeticas-v2\` | Lata, medidor, neón, cerebro, corazón, Congreso, globo |
| `paro-camioneros\` | Camiones, carretera, avión, La Moneda, letrero LED |
| `rene-pinochet-v2\` | Canvas 2D: mesa de luz y anime de los 80, clips con audio |
| `sotero-jeringa-v2\`, `wolfenson\` | Canvas 2D: pop art, noticiero y expediente en trama |
| `guiones-ejemplo\` | Guiones reales, para ver el formato |
| `HISTORIAL.md` | Qué se hizo en cada video, piezas reutilizables y comentarios. **Consúltalo antes de construir una pieza nueva** |

Las carpetas de ejemplo no se modifican: se copian.

## Cómo trabajar
- Responde en español, en lenguaje claro y sin tecnicismos innecesarios: también los avisos cortos, los resúmenes y la entrega.
- **Música:** nunca sintetizarla. Pide una pista o entrega sin música; con una pista, unos 18 dB bajo la voz, con compresión suave y una rebaja de 3 dB en 2,5 kHz.
- **Fluidez:** 60 fps, cámara continua, motion blur de 6 muestras y `check-jerks.cjs`, como en todos los videos desde `malls-chinos`.
- Cada ronda de cambios va en una versión nueva (`tema-v2`, `tema-v3`...), sin tocar las anteriores.
- Entrega siempre el MP4 con lo que cambió, lo que se debe revisar y lo no comprobado.

## Lo que entrega el usuario
- **Guion:** archivo de texto con tiempos, visuales y locución.
- **Audio de la narración:** MP3 o WAV.
- **Fuente:** enlace a la noticia o estudio.
- **Indicaciones del video:** duración aproximada y si lleva música.

Si falta alguna de estas cosas, pregúntala. Si está todo, haz el video sin pedir aprobación del plan escena por escena.

## Reglas de contenido
1. **El audio manda sobre el guion.** Los tiempos y subtítulos salen de lo que realmente se dice. Avisa de cada diferencia con el guion.
2. **No aceleres ni edites la voz** para calzar una duración. Recorta solo los silencios del inicio y del final, y avisa si la duración final difiere de la pedida.
3. **Verifica cada dato del guion contra la fuente** antes de animar. No inventes cifras.
4. **Marca lo ilustrativo.** Colores, alturas y termómetros sin cifras no representan datos; dilo en la entrega. Si una cifra es una proyección, muéstrala como tal ("≈200", "Proyección: ...").
5. **Cita la fuente en pantalla**, en texto pequeño pero legible (30 px o más).
6. **Avisa de los riesgos editoriales** (por ejemplo, un chiste junto a una cifra de muertes), pero la decisión es del usuario.
7. **Reemplaza presentadores por 3D:** si el guion pide presentador/a, cuenta esa parte con objetos y escenas 3D, y avísalo.

## Estilo visual

| Parámetro | Valor |
|---|---|
| Formato | Vertical, 1080x1920, 60 fps (los primeros videos iban a 30), H.264 + AAC |
| Música | Solo si se pide |
| Medio | 3D liso con Three.js: superficies curvas, bordes redondeados y materiales oscuros con luz lateral magenta. **Sin facetas, puntas ni grietas**: `flatShading: false`, esferas y cilindros de muchos segmentos, `roundedGeo` para cajas, render a `setPixelRatio(1.5)`. Movimientos con arranque y frenada suaves |
| Fondos | Oscuros y de alto contraste, con degradados hacia magenta y una grilla fina y tenue |
| Tipografía | Montserrat para titulares y cifras; Bahnschrift para subtítulos y textos secundarios (`src: local("Bahnschrift")`, instalada en Windows). Caveat solo para la nota a mano |
| HUD y luz | Marcas de esquina finas y brillo suave sobre lo más claro (`#w-bloom`). Efectos sutiles: evitar saturación y estilos genéricos |
| Transiciones | Desenfoque gaussiano (hasta 26 px, unos 0,7 s) con un barrido de luz magenta en 3 o 4 cortes, no en todos |
| Cierre | Fundido a negro con texto pequeño blanco al centro, unos 3 s: "Vídeo creado por @jovenmarck / para @ceroanestesia.tv" (en dos líneas, "Vídeo" con tilde). Sin logo. Las carpetas de ejemplo conservan el crédito de su autor, @hectorignorado: cámbialo siempre al copiar de ellas |
| Texto | **Todo texto entra y sale con Fade In y Fade Out, muy sobrio** (solo opacidad: tarjetas 0,35 s y 0,28 s; subtítulos 0,16 s y 0,13 s). Excepciones: el sello y la nota a mano |
| Mapas | Geometría real de Natural Earth, extruida, con límites compartidos (ver `build-geo.cjs`). Nunca dibujados a mano. Océano como degradado continuo por shader, no triángulos. Sin líneas negras entre regiones |
| Tono | Serio con los datos, con remate visual cómico en los chistes del guion |
| Ritmo | Algo nuevo cada 2 a 4 s, una acción principal por toma, cortes en movimiento |
| Cuadro inicial | Ya muestra el tema: nunca negro ni un logo |

### Subtítulos
- Frases cortas sincronizadas con la voz: hasta 5 palabras o 27 caracteres, cortando en pausas y signos de puntuación.
- Bahnschrift, 60 px, blancos, sin borde, con sombra suave (`0 2px 14px rgba(0,0,0,.85)`), y entran y salen con Fade In y Fade Out.
- Posición: a media altura, `top: 1250px`, centrados. Mantén libre esa franja al encuadrar: que no choque con tarjetas ni rótulos.
- **Recuadro magenta** sobre la palabra clave, solo mientras se dice y no en todas las palabras: fondo `rgba(202,51,144,.9)`, borde de 2 px `#ee8ccb`, radio de 7 px y dos puntitos de 13 px en las esquinas superior izquierda e inferior derecha, como una selección de texto. Se definen en `KEY`, en `scripts/build-captions.cjs`.

### Tarjetas y texto
- Tarjetas negras: fondo `rgba(0,0,0,.82)`, borde fino de 1,5 px `#CA3390` (rojo `#CA0010` solo para alertas), radio de 12 px y brillo suave.
- Cifra en Montserrat 700 blanca, con la unidad más pequeña al lado en Bahnschrift. Rótulos en Bahnschrift blanca.
- Flotan sobre el objeto, sin línea ni palito. **Nunca** usar carteles rojos con línea, bordes negros gruesos ni texto con contorno.
- Nada de texto en los 168 px superiores ni bajo los 1330 px.

### Efectos
Se usan con moderación y solo si refuerzan el contenido:
- **Contador** en la tarjeta de la cifra principal, junto con una grilla u objetos que representen esa cantidad.
- **Foco:** el resto de la escena se oscurece y queda destacado lo que se nombra.
- **Sello estampado:** Montserrat 700, blanco con borde de 4 px, inclinado unos 6°.
- **Nota escrita a mano:** fuente Caveat (`assets/fonts/caveat-700.woff2`), en rojo `#CA0010`, que se escribe de izquierda a derecha.
- **Barra de progreso o de tiempo: prohibida.** No usarla nunca; al usuario no le gustó.
- **Cifra gigante tenue de fondo:** magenta, con baja opacidad, sobre una zona despejada; mueve la cámara para abrirle espacio.

### Sonidos
**Con moderación: no deben sonar a cada rato** (el usuario lo pidió el 2026-11-07, tras un video con 24 sonidos). Unos 12 en total para un video de un minuto. La mayoría de los cortes van **sin sonido**.

Archivos listos en `videojuegos-ocde-v3\assets\sfx\`; otros (golpe, timbre, campanita, datos, papel...) en las carpetas `assets\sfx\` de los demás videos. El pack original del autor (columna "Original") no viene en el repositorio. `scripts/build-captions.cjs` los ubica solos (listas `CLICKS`, `POPS`, `WHOOSHES`, `SHUTTERS`).

| Sonido | Original | Dónde | Volumen | Ajuste |
|---|---|---|---|---|
| `click.wav` | `CLICK\click.wav` | **3 veces por video**, al aparecer un texto o figura clave | 0,3 | 0,11 s de silencio inicial: se adelanta |
| `pop.wav` | `POP\Pop 1.wav` | **3 veces por video**, al aparecer un texto o figura clave | 0,32 | Elegir los más importantes |
| `whoosh.mp3` | `TRANSICION\Deep Whoosh...mp3` | **Solo 2 cortes por video**, los cambios de tema más grandes | 0,4 | Recortar desde 1,25 s; su pico queda 0,37 s después |
| `shutter.wav` | `CAMARA\camera Shutter.wav` | **Solo cuando aparece una imagen o foto**, junto con un destello blanco breve (`FLASH_CUTS` en `world.html`) | 0,35 | 0,1 s de silencio inicial |
| `data.wav` | `DATA\Data 08.wav` | **Cada vez que un dato numérico sube** (contador), pedido por el usuario el 2026-11-11 "desde ahora" | 0,3 | 0,05 s de silencio inicial; dura 1,25 s |

Desde el 2026-11-11 el usuario pide Click, Pop y Whoosh **2 a 3 veces cada uno por video**.

Cada sonido entra un cuadro después de la imagen. Sin música, salvo que se pida.

### Paleta base
| Uso | Color |
|---|---|
| Colores institucionales | Negro `#000000`, blanco `#FFFFFF`, magenta `#CA3390` (protagonista) y rojo alerta `#CA0010` |
| Apoyo | Se permiten grises y degradados entre ellos para dar volumen ("no son tan estrictos"). Otro tono solo si un objeto lo necesita, apagado y en poca cantidad |
| Océano y fondos | `#06060a`, `#000000` |
| Tierra vecina | `#17171d`, con contorno luminoso magenta |
| Territorio protagonista | `#6a6a75` (frío), `#CA3390` (calor), `#CA0010` (riesgo) |
| Bandas de calor | `#06060a`, `#2a0b26`, `#7a1f5c`, `#CA3390`, `#CA0010` |
| Sol | Blanco con rayos magenta |
| Paredes y suelos | `#18181f`, `#101015`, con línea LED magenta |

## Método
Lee primero la skill `/hyperframes`.

1. **Crear la carpeta** `<tema>\` copiando `videojuegos-ocde-v3\` como plantilla: `compositions/world.html` (incluye tone mapping, reflejos de entorno, motion blur, grano, tarjetas de fotos, destello y piezas como control, trofeo y monitor), `scripts/build-transcript.cjs`, `scripts/build-captions.cjs` (genera `captions.html` e `index.html` con sus sonidos), `assets/` y `lib/`. Toma de `malls-chinos-v3\` la cámara continua (`path()`) y `check-jerks.cjs`. Quita lo propio del video anterior: narración, fotos, escenas, `assets/musica.wav` y su `<audio id="musica">` en `build-captions.cjs`. No uses `build-music.cjs`.
2. **Revisar la fuente** y comparar el guion con los datos.
3. **Medir el audio** con `ffprobe` y `silencedetect` para definir el recorte inicial.
4. **Transcribir** con el guion como pista:
   ```powershell
   whisper "audio.mp3" --model medium --language es --device cuda --word_timestamps True --output_format json --output_dir _transcript --initial_prompt "<texto del guion>"
   ```
   Revisa que no falten tramos: Whisper a veces se salta varios segundos. Transcribe ese tramo aparte, sin `--initial_prompt`, y únelo en `build-transcript.cjs`.
5. **Generar subtítulos** con `node scripts/build-captions.cjs`, ajustando `OFF` (recorte), `DUR` (duración) y `TOTAL` (duración con el cierre), `KEY` (palabras con recuadro magenta), `POPS`, `CLICKS`, `WHOOSHES` y `SHUTTERS` (momentos de cada sonido). El mismo script genera `index.html` con los sonidos.
6. **Construir la escena** en `world.html`: cada toma con su set, cámara y tiempos tomados de la voz; todo debe depender solo del tiempo `t`.
7. **Revisar** con `npx hyperframes check --json` y `npx hyperframes snapshot --at "1,12,32"` (en PowerShell los tiempos van **entre comillas**), mirando las hojas de capturas. Corrige y vuelve a mirar lo cambiado.
8. **Renderizar** en segundo plano: `npx hyperframes render --fps 60 -o video-final.mp4`
9. **Comprobar el MP4 real:** formato y duración con `ffprobe`, volumen con `volumedetect`, sincronía con `silencedetect` y cuadros con `ffmpeg`.
10. **Entregar:** el archivo, las diferencias con el guion, lo ilustrativo, los riesgos editoriales y lo no comprobado. Nunca digas que se escuchó el audio: solo se mide.

## Errores ya resueltos: no repetir
- **`hyperframes transcribe`:** usa whisper.cpp (no compilado aquí) y su modelo por defecto es solo para inglés. Usa `whisper`.
- **Three.js:** usa 0.159 local (`lib/three.min.js`, script clásico). También deja GSAP local en `lib/`.
- **Etiquetas 3D desalineadas:** llama a `camera.updateMatrixWorld(true)` tras `lookAt`, antes de proyectarlas. Antes de `localToWorld`, llama a `updateWorldMatrix(true, false)`.
- **Desenfoque en el marco:** al desenfocar el canvas aparece un borde del fondo. Amplía el canvas mientras dura (`scale(1 + blur * 0.004)`).
- **Objetos fuera de cuadro:** también proyectan sombra. Ocúltalos (`visible = false`) hasta que entren.
- **Encuadre vertical angosto:** con FOV 35, el ancho visible es de solo 0,354 × distancia. Calcula la distancia antes de ubicar objetos.
- **Colores de calor:** mezclar azul con rojo da morado. Pasa por las bandas de la paleta con `smoothstep`.
- **Humo:** las esferas translúcidas se ven como discos. Usa sprites con textura radial.
- **Sonidos:** revisa el silencio inicial de cada archivo antes de ubicarlo. `Set-Content` sin `-Encoding` puede dañar los acentos.
- **`hyperframes init`:** no escribe en una carpeta con archivos.
- **`hyperframes skills`:** requiere Git y sale con código 0 aunque falle.
- **Render:** el comando puede tardar en cerrarse después de terminar. Lánzalo en segundo plano.
- **Mapas nuevos:** los `build-geo.cjs` apuntan a `D:/_descargas/...`, que no existe aquí. Para generar un mapa nuevo, instala `topojson-server`, `topojson-simplify` y `topojson-client` en una carpeta aparte, baja los datos de Natural Earth y cambia `TOOLS` y `DATA`. Los mapas ya hechos (`lib/geo.js`) funcionan sin eso.
- **Rutas largas:** Windows corta las rutas de más de 260 caracteres. Usa nombres de carpeta cortos.

## Skills
Instaladas en `~\.claude\skills`: `hyperframes`, `hyperframes-cli`, `hyperframes-registry`, `media-use`, `3dviz-pro-max` y `gsap-core`, `-timeline`, `-performance`, `-plugins`, `-utils`.

No se instaló `reverse-any-video`: el autor original advierte que Snyk la marcó como riesgo crítico y que usa HeyGen (de pago) sin avisar. `media-use` también puede usar HeyGen: no uses servicios de pago sin preguntar. No copies videos de referencia ni sus marcas; toma solo el estilo.
