# Deja disponibles node, hyperframes, ffmpeg y whisper en esta terminal.
# Uso (con punto y espacio al inicio):  . .\_entorno\activar.ps1
$h = "$env:USERPROFILE\herramientas-video"
$env:Path = "$h\node;$h\ffmpeg\bin;$h\whisper\Scripts;$h\git\cmd;$h\gh\bin;" + $env:Path
$env:HYPERFRAMES_NO_TELEMETRY = "1"   # sin estadisticas de uso ni reportes a HyperFrames
$env:HYPERFRAMES_SKIP_SKILLS = "1"    # que el programa no instale skills por su cuenta
$env:PYTHONIOENCODING = "utf-8"
