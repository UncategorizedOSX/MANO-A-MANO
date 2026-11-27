# Arma docs/prototype/neon_jackpot_prototype.html con la matemática real
# (assets/machines/*/math.json) y las estadísticas de docs/sim_*.txt.
#   python3 tool/build_prototype.py
import json, re, glob, os
machines = ["neon_seven", "triple_nova"]
configs = {m: json.load(open(f"assets/machines/{m}/math.json")) for m in machines}
def every(line):
    m = re.search(r"1 cada ([\d.]+)", line); return float(m.group(1)) if m else None
stats = {}
for m in machines:
    txt = open(f"docs/sim_{m}.txt").read()
    rtp = re.search(r"RTP total \.+ ([\d.]+) %", txt).group(1)
    hit = re.search(r"Frecuencia de acierto\s+([\d.]+) %", txt).group(1)
    fs = every(re.search(r"Giros gratis \.+ (.*)", txt).group(1))
    wh = every(re.search(r"Rueda bonus \.+ (.*)", txt).group(1))
    rate = sum(1 / x for x in (fs, wh) if x)
    big = sum(1 / every(l) for l in txt.splitlines() if ("x100 –" in l or "x500 –" in l) and every(l))
    es = lambda v: v.replace(".", ",")
    stats[m] = {"rtp": es(f"{float(rtp):.1f} %"), "hit": es(f"{float(hit):.1f} %"),
                "bonus": f"1 / {round(1 / rate)}", "big": f"1 / {round(1 / big)}"}
src = open("docs/prototype/src/prototype.html").read()
out = src.replace("__CONFIGS__", json.dumps(configs, separators=(",", ":"))).replace("__STATS__", json.dumps(stats, ensure_ascii=False))
open("docs/prototype/neon_jackpot_prototype.html", "w").write(out)
print(json.dumps(stats, ensure_ascii=False))
