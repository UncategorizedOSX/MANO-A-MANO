# Voz de la locutora con Kokoro-82M (Apache 2.0): más natural que Piper.
#   pip install kokoro-onnx soundfile
#   modelos: huggingface.co/onnx-community/Kokoro-82M-v1.0-ONNX (onnx/model.onnx, voices/ef_dora.bin)
#   python3 tool/build_voices_kokoro.py <DIR_MODELOS>
# Acento rioplatense: fonemas en español latinoamericano (seseo) y "ll"/"y" como "sh" (ʃ).
import json, os, subprocess, sys, tempfile
import numpy as np, soundfile as sf
from kokoro_onnx import Kokoro

d = sys.argv[1]
np.savez(f"{d}/voices.npz", ef_dora=np.fromfile(f"{d}/ef_dora.bin", dtype=np.float32).reshape(-1, 1, 256))
k = Kokoro(f"{d}/model.onnx", f"{d}/voices.npz")
out = "docs/prototype/audio/voice"; os.makedirs(out, exist_ok=True)
lines = json.load(open("docs/prototype/src/voice_lines.json"))
FX = "aresample=44100,highpass=f=70,bass=g=2:f=200,acompressor=threshold=-22dB:ratio=2:attack=10:release=150,loudnorm=I=-16:TP=-1.5"
for key, L in lines.items():
    for i, text in enumerate(L.get("s", L["t"])):
        ph = k.tokenizer.phonemize(text, "es-419").replace("ʝ", "ʃ").replace("ʎ", "ʃ")
        samples, sr = k.create(ph, voice="ef_dora", speed=1.0, is_phonemes=True, sentence_pause=0.2)
        with tempfile.NamedTemporaryFile(suffix=".wav") as w:
            sf.write(w.name, samples, sr)
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", w.name, "-af", FX, "-ac", "1", "-b:a", "80k", f"{out}/{key}_{i}.mp3"], check=True)
        print(key, i)
