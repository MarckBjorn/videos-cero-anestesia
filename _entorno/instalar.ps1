# Instala las herramientas de video en una carpeta portable (sin administrador, sin tocar el PATH de Windows).
# Adaptado del _entorno\instalar.ps1 de VIDEOS-CLAUDE-RRSS para un PC sin disco D:.
# Se puede correr mas de una vez: lo ya instalado se salta.
# Uso: powershell -ExecutionPolicy Bypass -File _entorno\instalar.ps1

param([string]$Destino = "$env:USERPROFILE\herramientas-video")

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$NODE_VER = "v26.13.0"
$HF_VER = "0.9.13"
$TORCH_VER = "2.6.0"
$WHISPER_VER = "20250625"

function Write-Paso($t) { Write-Output ""; Write-Output "== $t" }
function Get-Archivo($url, $a) {
    Write-Output "   Bajando $url"
    & curl.exe -L --fail --silent --show-error --retry 3 -o $a $url
    if ($LASTEXITCODE -ne 0) { throw "No se pudo descargar $url" }
}
function Test-Salida($que) { if ($LASTEXITCODE -ne 0) { throw "Fallo: $que (codigo $LASTEXITCODE)" } }

$tmp = Join-Path $env:TEMP "herramientas-video-tmp"
New-Item -ItemType Directory -Force $tmp, $Destino | Out-Null

function Get-UltimoAsset($repoGh, $patron) {
    $rel = Invoke-RestMethod "https://api.github.com/repos/$repoGh/releases/latest" -Headers @{ "User-Agent" = "instalar-entorno" }
    $a = $rel.assets | Where-Object { $_.name -match $patron } | Select-Object -First 1
    if (-not $a) { throw "No encontre '$patron' en $repoGh" }
    return $a.browser_download_url
}

Write-Paso "Skills de Claude"
$zip = Join-Path $PSScriptRoot "skills.zip"
if (Test-Path $zip) {
    $skills = "$env:USERPROFILE\.claude\skills"
    New-Item -ItemType Directory -Force $skills, "$tmp\skills" | Out-Null
    & tar.exe -xf $zip -C "$tmp\skills"; Test-Salida "descomprimir skills"
    foreach ($s in Get-ChildItem "$tmp\skills" -Directory) {
        if (Test-Path "$skills\$($s.Name)") { Write-Output "   $($s.Name): ya esta, no se toca" }
        else { Copy-Item $s.FullName $skills -Recurse; Write-Output "   $($s.Name): instalada" }
    }
} else { Write-Output "   No esta skills.zip; se omite." }

Write-Paso "Git y GitHub CLI"
if (-not (Test-Path "$Destino\git\cmd\git.exe")) {
    Get-Archivo (Get-UltimoAsset "git-for-windows/git" '^MinGit-[\d\.]+-64-bit\.zip$') "$tmp\git.zip"
    New-Item -ItemType Directory -Force "$Destino\git" | Out-Null
    & tar.exe -xf "$tmp\git.zip" -C "$Destino\git"; Test-Salida "descomprimir Git"
} else { Write-Output "   Git ya esta." }
if (-not (Test-Path "$Destino\gh\bin\gh.exe")) {
    Get-Archivo (Get-UltimoAsset "cli/cli" '^gh_[\d\.]+_windows_amd64\.zip$') "$tmp\gh.zip"
    New-Item -ItemType Directory -Force "$Destino\gh" | Out-Null
    & tar.exe -xf "$tmp\gh.zip" -C "$Destino\gh"; Test-Salida "descomprimir GitHub CLI"
} else { Write-Output "   GitHub CLI ya esta." }

Write-Paso "Node.js $NODE_VER"
if (-not (Test-Path "$Destino\node\node.exe")) {
    $n = "node-$NODE_VER-win-x64"
    Get-Archivo "https://nodejs.org/dist/$NODE_VER/$n.zip" "$tmp\node.zip"
    Get-Archivo "https://nodejs.org/dist/$NODE_VER/SHASUMS256.txt" "$tmp\node-sha.txt"
    $esperado = ((Get-Content "$tmp\node-sha.txt" | Where-Object { $_ -match "\s$([regex]::Escape($n))\.zip$" }) -split '\s+')[0]
    if ((Get-FileHash "$tmp\node.zip" -Algorithm SHA256).Hash -ne $esperado) { throw "La firma de Node.js no coincide" }
    & tar.exe -xf "$tmp\node.zip" -C $Destino; Test-Salida "descomprimir Node"
    Rename-Item "$Destino\$n" "node"
} else { Write-Output "   Ya esta." }

Write-Paso "FFmpeg"
if (-not (Test-Path "$Destino\ffmpeg\bin\ffmpeg.exe")) {
    Get-Archivo "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip" "$tmp\ffmpeg.zip"
    & tar.exe -xf "$tmp\ffmpeg.zip" -C $Destino; Test-Salida "descomprimir FFmpeg"
    Rename-Item "$Destino\ffmpeg-master-latest-win64-gpl" "ffmpeg"
} else { Write-Output "   Ya esta." }

$env:Path = "$Destino\node;$Destino\ffmpeg\bin;$Destino\uv;$Destino\whisper\Scripts;" + $env:Path
$env:HYPERFRAMES_NO_TELEMETRY = "1"
$env:HYPERFRAMES_SKIP_SKILLS = "1"

Write-Paso "HyperFrames $HF_VER"
if (-not (Test-Path "$Destino\node\node_modules\hyperframes\package.json")) {
    & "$Destino\node\npm.cmd" install -g "hyperframes@$HF_VER" --no-fund --no-audit --loglevel=error; Test-Salida "instalar HyperFrames"
} else { Write-Output "   Ya esta." }

Write-Paso "Python 3.12 y Whisper (baja unos 3 GB)"
if (-not (Test-Path "$Destino\uv\uv.exe")) {
    Get-Archivo "https://github.com/astral-sh/uv/releases/latest/download/uv-x86_64-pc-windows-msvc.zip" "$tmp\uv.zip"
    New-Item -ItemType Directory -Force "$Destino\uv" | Out-Null
    & tar.exe -xf "$tmp\uv.zip" -C "$Destino\uv"; Test-Salida "descomprimir uv"
}
$env:UV_PYTHON_INSTALL_DIR = "$Destino\python"
$env:UV_CACHE_DIR = "$tmp\uv-cache"
$wpy = "$Destino\whisper\Scripts\python.exe"
if (-not (Test-Path "$Destino\whisper\Scripts\whisper.exe")) {
    & "$Destino\uv\uv.exe" venv --quiet --allow-existing --managed-python --python 3.12 "$Destino\whisper"; Test-Salida "crear entorno de Python"
    $nvidia = Get-CimInstance Win32_VideoController | Where-Object { $_.Name -match "NVIDIA" }
    $rama = if ($nvidia) { "cu124" } else { "cpu" }
    Write-Output "   PyTorch: $rama"
    & "$Destino\uv\uv.exe" pip install --quiet --python $wpy "torch==$TORCH_VER" --index-url "https://download.pytorch.org/whl/$rama"; Test-Salida "instalar PyTorch"
    & "$Destino\uv\uv.exe" pip install --quiet --python $wpy "openai-whisper==$WHISPER_VER"; Test-Salida "instalar Whisper"
} else { Write-Output "   Ya esta." }

Write-Paso "Modelo de voz medium (1,5 GB)"
& $wpy -c "import whisper; whisper.load_model('medium', device='cpu'); print('   Modelo listo')"; Test-Salida "bajar el modelo"

Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue

Write-Paso "Revision"
Write-Output "   node $(& "$Destino\node\node.exe" --version)"
Write-Output "   $(& "$Destino\ffmpeg\bin\ffmpeg.exe" -hide_banner -version | Select-Object -First 1)"
Write-Output "   hyperframes $(& "$Destino\node\hyperframes.cmd" --version)"
& $wpy -c "import torch, whisper; print('   whisper', whisper.__version__, '| CUDA:', torch.cuda.is_available())"
Write-Output "LISTO"
