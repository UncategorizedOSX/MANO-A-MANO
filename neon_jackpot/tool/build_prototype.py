# Arma docs/prototype/neon_jackpot_prototype.html a partir de docs/prototype/src/:
# motor Dart compilado a JS + matemática real (assets/machines/*/math.json) +
# estadísticas de docs/sim_*.txt + estilos, arte, audio y app.
#   dart compile js -O2 -o docs/prototype/src/engine.js tool/js/engine_bridge.dart
#   python3 tool/build_prototype.py
import json, os, re
SRC = "docs/prototype/src/"
machines = ["neon_seven", "galaxy_coins", "cosmic_cascade", "dragon_jackpot", "triple_nova", "star_fruits"]
configs = {m: json.load(open(f"assets/machines/{m}/math.json")) for m in machines}
def every(text, label):
    m = re.search(label + r" \.+ 1 cada ([\d.]+)", text); return float(m.group(1)) if m else None
stats = {}
for m in machines:
    txt = open(f"docs/sim_{m}.txt").read()
    es = lambda v: v.replace(".", ",")
    rtp = float(re.search(r"RTP total \.+ ([\d.]+) %", txt).group(1))
    hit = float(re.search(r"Frecuencia de acierto\s+([\d.]+) %", txt).group(1))
    rate = sum(1 / x for x in (every(txt, "Giros gratis"), every(txt, "Rueda bonus"), every(txt, "Bonus monedas"), every(txt, "Avances ofrecidos"), every(txt, "Retener ofrecido")) if x)
    big = sum(1 / float(x) for x in re.findall(r"x(?:100|500) – x\d+\s+[\d.]+ %\s+1 cada ([\d.]+)", txt))
    jl = f"docs/rtp/{m}.jsonl"  # corridas de sign-off (rtp-optimizer): 10 × 2 M rondas
    if os.path.exists(jl):
        rows = [json.loads(l) for l in open(jl) if l.strip()]
        if len(rows) >= 5:
            rtp = 100 * sum(r["total_win"] for r in rows) / sum(r["total_bet"] for r in rows)
            hit = 100 * sum(r["hit_rate"] * r["rounds"] for r in rows) / sum(r["rounds"] for r in rows)
    stats[m] = {"rtp": es(f"{rtp:.1f} %"), "hit": es(f"{hit:.1f} %"),
                "bonus": f"1 / {round(1 / rate)}" if rate else "—", "big": f"1 / {round(1 / big)}" if big else "—"}
rd = lambda f: open(SRC + f).read()
out = (rd("shell.html")
       .replace("/*__CSS__*/", rd("style.css"))
       .replace("<!--__DEFS__-->", rd("defs.svg"))
       .replace("/*__ENGINE__*/", rd("engine.js"))
       .replace("/*__CONFIGS__*/", json.dumps(configs, separators=(",", ":")))
       .replace("/*__STATS__*/", json.dumps(stats, ensure_ascii=False))
       .replace("/*__ART__*/", rd("art_base.js") + "\n" + rd("art_new.js"))
       .replace("/*__AUDIO__*/", rd("audio.js"))
       .replace("/*__VOICE__*/", rd("voice.js").replace("/*__VOICELINES__*/", rd("voice_lines.json")).replace("/*__VOICEFILES__*/", json.dumps(sorted(f[:-4] for f in os.listdir("docs/prototype/audio/voice") if f.endswith(".mp3")))))
       .replace("/*__AI__*/", rd("ai.js"))
       .replace("/*__SFX__*/", json.dumps(sorted(f[:-4] for f in os.listdir("docs/prototype/audio/sfx") if f.endswith(".mp3"))))
       .replace("/*__APP__*/", rd("app.js")))
open("docs/prototype/neon_jackpot_prototype.html", "w").write(out)
print(json.dumps(stats, ensure_ascii=False), f"{len(out)//1024} KB")
