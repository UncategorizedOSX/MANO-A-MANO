# Genera las voces de la guía (docs/prototype/audio/voice/<clave>_<n>.mp3) con Piper (TTS neuronal local).
#   pip install piper-tts ; modelos en VOICE_DIR (descargados de huggingface.co/rhasspy/piper-voices)
#   python3 tool/build_voices.py <VOICE_DIR>
# Voz única: locutora es_AR-daniela-high (argentina), con tono apenas más grave y graves cálidos.
import json, os, subprocess, sys, tempfile
vdir = sys.argv[1]
out = "docs/prototype/audio/voice"; os.makedirs(out, exist_ok=True)
lines = json.load(open("docs/prototype/src/voice_lines.json"))
MODELS = {"f": ("es_AR-daniela-high", 1.04)}
FX = {  # cadena de "estudio": tono, compresión, un poco de sala y volumen parejo
  "m": "asetrate=22050*0.9,aresample=44100,atempo=1.111,acompressor=threshold=-20dB:ratio=3:attack=5:release=120,aecho=0.8:0.5:35:0.12,loudnorm=I=-15:TP=-1.5",
  "f": "asetrate=22050*0.96,aresample=44100,atempo=1.0417,bass=g=4:f=180,treble=g=-1.5:f=6000,acompressor=threshold=-22dB:ratio=2.5:attack=8:release=160,aecho=0.85:0.6:45|90:0.1|0.05,loudnorm=I=-15:TP=-1.5",
}
for key, L in lines.items():
    spoken = L.get("s", L["t"])
    model, speed = MODELS[L["g"]]
    for i, text in enumerate(spoken):
        with tempfile.NamedTemporaryFile(suffix=".wav") as w:
            subprocess.run([sys.executable, "-m", "piper", "-m", f"{vdir}/{model}.onnx", "-f", w.name,
                            "--length-scale", str(speed), "--noise-scale", "0.667", "--noise-w-scale", "0.85", "--sentence-silence", "0.08"],
                           input=text.encode(), check=True, stderr=subprocess.DEVNULL)
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", w.name, "-af", FX[L["g"]], "-ac", "1",
                            "-b:a", "72k", f"{out}/{key}_{i}.mp3"], check=True)
        print(key, i)
