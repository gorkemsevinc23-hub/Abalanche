"""Packt den Export aus Roblox Studio (siehe tools/studio_export.luau) nach src/ aus.

Aufruf: python3 tools/studio_auspacken.py <gespeicherte Teile...>
Braucht: pip install zstandard
"""
import base64, io, json, pathlib, re, shutil, sys
import zstandard

teile, laenge = {}, None
for datei in sys.argv[1:]:
    for m in re.finditer(r"C(\d\d):(\d+):([A-Za-z0-9+/=]+):E", pathlib.Path(datei).read_text()):
        teile[int(m[1])] = m[3]
        assert laenge in (None, int(m[2])), "Teile stammen aus verschiedenen Exporten"
        laenge = int(m[2])
text = "".join(teile[i] for i in sorted(teile))
assert len(text) == laenge, f"unvollstaendig: {len(text)} von {laenge}"
daten = zstandard.ZstdDecompressor().stream_reader(io.BytesIO(base64.b64decode(text))).read()
skripte = json.loads(daten)

src = pathlib.Path(__file__).resolve().parent.parent / "src"
if src.exists():
    shutil.rmtree(src)
benutzt = set()
for s in skripte:
    endung = ".luau"
    if s["c"] == "LocalScript" or s.get("r") == "Client":
        endung = ".client.luau"
    elif s["c"] == "Script":
        endung = ".server.luau"
    teile_pfad = [re.sub(r'[<>:"/\\|?*]', "_", p) for p in s["p"]]
    ordner = src.joinpath(*teile_pfad[:-1])
    # Skripte mit Kindern liegen wie bei Rojo als init-Datei in einem Ordner
    ziel = ordner / teile_pfad[-1] / ("init" + endung) if s["k"] else ordner / (teile_pfad[-1] + endung)
    if str(ziel).lower() in benutzt:
        sys.exit(f"Doppelter Pfad: {ziel}")
    benutzt.add(str(ziel).lower())
    ziel.parent.mkdir(parents=True, exist_ok=True)
    ziel.write_bytes(s["s"].encode("utf-8"))
print(len(skripte), "Skripte,", sum(len(s["s"].encode()) for s in skripte), "Bytes")
