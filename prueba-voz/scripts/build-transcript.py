# Tiempos por palabra sin Whisper (Hugging Face está bloqueado en esta red): se parte de los tiempos exactos
# de cada oración (build-voz.py), se buscan las pausas reales dentro de ella (comas, puntos suspensivos) midiendo
# el volumen, y las palabras de cada tramo se reparten según su número de vocales (aprox. sílabas).
# Uso: python3 -I scripts/build-transcript.py  ->  _transcript/final.json
import json, os, re, numpy as np, soundfile as sf
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
a, sr = sf.read(os.path.join(ROOT, "assets", "narracion.wav"))
ora = json.load(open(os.path.join(ROOT, "_transcript", "oraciones.json")))
HOP = 240  # 10 ms
env = np.array([np.sqrt(np.mean(a[i:i + HOP] ** 2)) for i in range(0, len(a), HOP)])
def pausas(s, e, minlen=0.07, thr=0.012):
    f0, f1 = int(s * 100), int(e * 100)
    quiet = env[f0:f1] < thr
    res, i = [], 0
    while i < len(quiet):
        if quiet[i]:
            j = i
            while j < len(quiet) and quiet[j]: j += 1
            if (j - i) / 100 >= minlen and i > 3 and j < len(quiet) - 3: res.append(((f0 + i) / 100, (f0 + j) / 100))
            i = j
        else: i += 1
    return res
vocales = lambda w: max(1, len(re.findall(r"[aeiouáéíóú]+", w.lower())))
out = []
for o in ora:
    words = o["text"].split()
    # tramos separados por coma / puntos suspensivos
    tramos, cur = [], []
    for w in words:
        cur.append(w)
        if re.search(r"[,…]$|\.\.\.$", w): tramos.append(cur); cur = []
    if cur: tramos.append(cur)
    # cortes proporcionales por vocales; cada pausa real medida reemplaza al corte más cercano (hasta 0,35 s)
    tot = sum(vocales(w) for w in words); acc = o["start"]; cortes = []
    for tr in tramos[:-1]:
        acc += (o["end"] - o["start"]) * sum(vocales(w) for w in tr) / tot; cortes.append([acc, acc])
    for q in sorted(pausas(o["start"], o["end"]), key=lambda x: x[0] - x[1]):
        libres = [c for c in cortes if c[0] == c[1]]
        if not libres: break
        c = min(libres, key=lambda c: abs(c[0] - (q[0] + q[1]) / 2))
        if abs(c[0] - (q[0] + q[1]) / 2) < 0.35: c[0], c[1] = q
    cortes.sort()
    bounds = [o["start"]] + [x for c in cortes for x in c] + [o["end"]]
    for k, tr in enumerate(tramos):
        s, e = bounds[2 * k], bounds[2 * k + 1]
        tot = sum(vocales(w) for w in tr); acc = s
        for w in tr:
            d = (e - s) * vocales(w) / tot
            out.append({"text": w, "start": round(acc, 3), "end": round(acc + d, 3)}); acc += d
json.dump(out, open(os.path.join(ROOT, "_transcript", "final.json"), "w"), ensure_ascii=False, indent=1)
print(" ".join(f'{w["text"]}[{w["start"]:.2f}]' for w in out))
