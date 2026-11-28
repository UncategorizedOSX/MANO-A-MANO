# Mezcla pareja de los audios del prototipo (slot-audio-engineer):
#   música  → -18 LUFS integrados (queda debajo de voz y efectos), pico real -1,5 dBTP
#   efectos → pico normalizado a -1 dBFS por archivo
#   voz     → ya sale a -16 LUFS del generador
#   python3 tool/normalize_audio.py            (reporta y corrige)
import json, os, re, subprocess, sys, tempfile
A = "docs/prototype/audio"
def run(args): return subprocess.run(args, capture_output=True, text=True)
report = {"music": {}, "sfx": {}}
for f in sorted(os.listdir(f"{A}/music")):
    p = f"{A}/music/{f}"
    m = run(["ffmpeg", "-hide_banner", "-i", p, "-af", "loudnorm=I=-18:TP=-1.5:print_format=json", "-f", "null", "-"]).stderr
    before = float(json.loads(m[m.rindex("{"):m.rindex("}") + 1])["input_i"])
    if abs(before + 18) > 1:
        with tempfile.NamedTemporaryFile(suffix=".mp3", delete=False) as t: tmp = t.name
        run(["ffmpeg", "-loglevel", "error", "-y", "-i", p, "-af", "loudnorm=I=-18:TP=-1.5", "-ar", "44100", "-b:a", "96k", tmp]); os.replace(tmp, p)
    report["music"][f] = round(before, 1)
for f in sorted(os.listdir(f"{A}/sfx")):
    p = f"{A}/sfx/{f}"
    mx = float(re.search(r"max_volume: ([-\d.]+) dB", run(["ffmpeg", "-hide_banner", "-i", p, "-af", "volumedetect", "-f", "null", "-"]).stderr).group(1))
    gain = -1.0 - mx
    if abs(gain) > 0.5:
        with tempfile.NamedTemporaryFile(suffix=".mp3", delete=False) as t: tmp = t.name
        run(["ffmpeg", "-loglevel", "error", "-y", "-i", p, "-af", f"volume={gain}dB", "-ar", "44100", "-ac", "1", "-b:a", "80k", tmp]); os.replace(tmp, p)
    report["sfx"][f] = round(mx, 1)
json.dump(report, open("docs/audio_mix_report.json", "w"), indent=1)
print("música LUFS antes:", report["music"]); print("efectos con ajuste:", sum(1 for v in report["sfx"].values() if abs(-1 - v) > .5), "de", len(report["sfx"]))
