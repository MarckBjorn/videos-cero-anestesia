# Videos CERO ANESTESIA

Entorno para crear videos verticales (1080x1920, 60 fps) con Claude Code y HyperFrames, con el sistema visual de @ceroanestesia.tv.

Adaptado de [hectorsminostrosa-dev/VIDEOS-CLAUDE-RRSS](https://github.com/hectorsminostrosa-dev/VIDEOS-CLAUDE-RRSS). El sistema, la plantilla y los proyectos de ejemplo son de su autor, @hectorignorado.

## Qué incluye
- `CLAUDE.md`: estilo, reglas y método. Claude lo lee solo al abrir esta carpeta.
- `HISTORIAL.md`: lo aprendido en cada video y las piezas reutilizables.
- `videojuegos-ocde-v3\`: plantilla principal.
- Otros 8 proyectos de ejemplo, para copiar escenas y piezas.
- `guiones-ejemplo\`: guiones reales, para ver el formato.
- `_entorno\`: instalador, activador y las 10 skills (`skills.zip`).

## Instalar en otro PC con Windows
Abre PowerShell en esta carpeta y ejecuta:

```powershell
powershell -ExecutionPolicy Bypass -File _entorno\instalar.ps1
```

No pide permisos de administrador. Deja Git, GitHub CLI, Node.js, FFmpeg, HyperFrames y Whisper en `herramientas-video`, dentro de tu carpeta de usuario (unos 6 GB), y las skills en `.claude\skills`. No reemplaza las skills que ya existan.

Los textos usan las fuentes Montserrat y Bahnschrift. Bahnschrift viene con Windows.

## Hacer un video
Abre la carpeta en Claude Code y entrega el guion, el audio de la narración, el enlace de la fuente y la duración aproximada.

## Qué no se sube
Los MP4 y las cachés (ver `.gitignore`). GitHub no acepta archivos de más de 100 MB.
