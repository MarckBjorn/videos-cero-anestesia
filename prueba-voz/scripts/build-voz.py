# Genera la narración con voz de IA (Kokoro-82M, local y gratis, voz ef_dora con acento latino es-419).
# Cada oración se genera por separado y se une con pausas fijas: así los tiempos de cada oración son exactos.
# Uso: python3 -I scripts/build-voz.py  ->  assets/narracion.wav y _transcript/oraciones.json
import json, os, numpy as np, soundfile as sf
from kokoro_onnx import Kokoro
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
CACHE = os.path.expanduser("~/.cache/hyperframes/tts")
k = Kokoro(f"{CACHE}/models/kokoro-v1.0.onnx", f"{CACHE}/voices/voices-v1.0.bin")
VOZ, LANG = "ef_dora", "es-419"
INICIO = 0.35  # la voz arranca aquí; el primer cuadro ya muestra el micrófono
ORACIONES = [  # (texto, pausa después en segundos)
    ("¡Hola, hola!", 0.45),
    ("¿Se escucha?", 0.55),
    ("Probando, probando... uno, dos, tres.", 0.6),
    ("Ya, parece que el audio está funcionando.", 0.45),
    ("Esto es una prueba para Cero Anestesia.", 0.5),
    ("¡Nos vemos, chao!", 0.0),
]
def trim(s, thr=0.01):
    idx = np.where(np.abs(s) > thr)[0]
    return s[max(0, idx[0] - 240): idx[-1] + 960]  # deja 10 ms antes y 40 ms de cola
partes, out, t = [np.zeros(int(INICIO * 24000), np.float32)], [], INICIO
for texto, pausa in ORACIONES:
    s, sr = k.create(texto, voice=VOZ, lang=LANG)
    s = trim(s.astype(np.float32))
    d = len(s) / sr
    out.append({"text": texto, "start": round(t, 3), "end": round(t + d, 3)})
    partes += [s, np.zeros(int(pausa * sr), np.float32)]
    t += d + pausa
audio = np.concatenate(partes)
audio = audio / np.max(np.abs(audio)) * 0.89  # pico a -1 dB
sf.write(os.path.join(ROOT, "assets", "narracion.wav"), audio, 24000)
json.dump(out, open(os.path.join(ROOT, "_transcript", "oraciones.json"), "w"), ensure_ascii=False, indent=1)
for o in out: print(f'{o["start"]:6.2f} {o["end"]:6.2f}  {o["text"]}')
print("total", round(len(audio) / 24000, 2))

# Volumen de la voz cada 1/60 s (0 a 1), para que el micrófono, el medidor y la onda reaccionen a la voz real.
HOP = sr // 60
env = np.array([np.sqrt(np.mean(audio[i:i + HOP] ** 2)) for i in range(0, len(audio), HOP)])
env = np.clip(env / np.percentile(env[env > 0.01], 95), 0, 1)
open(os.path.join(ROOT, "lib", "voz-env.js"), "w").write("window.VOZ_ENV=[" + ",".join(f"{x:.3f}" for x in env) + "];\n")
