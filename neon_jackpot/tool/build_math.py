# Genera assets/machines/neon_seven/math.json desde tool/neon_seven_params.json
#   python3 tool/build_math.py "$(cat tool/neon_seven_params.json)"
import json,sys
lines=[[1,1,1,1,1],[0,0,0,0,0],[2,2,2,2,2],[0,1,2,1,0],[2,1,0,1,2],[0,0,1,2,2],[2,2,1,0,0],[1,0,0,0,1],[1,2,2,2,1],[1,0,1,2,1],[1,2,1,0,1],[0,1,0,1,0],[2,1,2,1,2],[1,1,0,1,1],[1,1,2,1,1],[0,1,1,1,0],[2,1,1,1,2],[0,2,0,2,0],[2,0,2,0,2],[1,0,2,0,1]]
def reel(l,c,b,be,d,s,w=0,sc=0,bo=0):
    r={"lemon":l,"cherry":c,"bar":b,"bell":be,"diamond":d,"seven":s}
    if w:r["wild"]=w
    if sc:r["scatter"]=sc
    if bo:r["bonus"]=bo
    return r
P=json.loads(sys.argv[1])
cfg={
 "id":"neon_seven","name":"NEON SEVEN","version":1,"reels":5,"rows":3,
 "symbols":[
  {"id":"wild","name":"Neon Wild","kind":"wild"},
  {"id":"seven","name":"Siete Neón","kind":"regular"},
  {"id":"diamond","name":"Diamante","kind":"regular"},
  {"id":"bell","name":"Campana","kind":"regular"},
  {"id":"bar","name":"BAR","kind":"regular"},
  {"id":"cherry","name":"Cerezas","kind":"regular"},
  {"id":"lemon","name":"Limón","kind":"regular"},
  {"id":"scatter","name":"Estrella","kind":"scatter"},
  {"id":"bonus","name":"Ficha Bonus","kind":"bonus"}],
 "baseReelCounts":[reel(*r) for r in P["base"]],
 "freeReelCounts":[reel(*r) for r in P["free"]],
 "paylines":lines,
 "pays":P["pays"],
 "scatterPays":P["scatterPays"],
 "wildLineMultiplier":2,
 "freeSpins":{"awards":P["awards"],"multiplier":P["fsMult"],"maxSpins":100},
 "bonus":{"type":"wheel","triggerCount":3,"segments":[{"multiplier":m,"weight":w} for m,w in P["wheel"]]},
 "maxWinMultiplier":1000,
 "betPerLineLevels":[500,1000,2500,5000,10000,25000,50000,100000],
 "defaultLines":20}
json.dump(cfg,open("assets/machines/neon_seven/math.json","w"),indent=1)
