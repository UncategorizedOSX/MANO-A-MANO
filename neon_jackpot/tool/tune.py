# Herramienta de ajuste: escribe math.json a partir de parámetros compactos.
#   python3 tool/tune.py neon_seven|triple_nova
import json,sys
L20=[[1,1,1,1,1],[0,0,0,0,0],[2,2,2,2,2],[0,1,2,1,0],[2,1,0,1,2],[0,0,1,2,2],[2,2,1,0,0],[1,0,0,0,1],[1,2,2,2,1],[1,0,1,2,1],[1,2,1,0,1],[0,1,0,1,0],[2,1,2,1,2],[1,1,0,1,1],[1,1,2,1,1],[0,1,1,1,0],[2,1,1,1,2],[0,2,0,2,0],[2,0,2,0,2],[1,0,2,0,1]]
def reels(keys,rows): return [{k:v for k,v in zip(keys,r) if v} for r in rows]
def neon_seven():
  keys=["lemon","cherry","bar","bell","diamond","seven","wild","wild3","scatter","bonus"]
  return {"id":"neon_seven","name":"NEON SEVEN","version":2,"reels":5,"rows":3,
  "symbols":[{"id":"wild","name":"Wild x2","kind":"wild","multiplier":2},{"id":"wild3","name":"Wild x3","kind":"wild","multiplier":3},
   {"id":"seven","name":"Siete Neón","kind":"regular"},{"id":"diamond","name":"Diamante","kind":"regular"},{"id":"bell","name":"Campana","kind":"regular"},
   {"id":"bar","name":"BAR","kind":"regular"},{"id":"cherry","name":"Cerezas","kind":"regular"},{"id":"lemon","name":"Limón","kind":"regular"},
   {"id":"scatter","name":"Estrella","kind":"scatter"},{"id":"bonus","name":"Ficha Bonus","kind":"bonus"}],
  "baseReelCounts":reels(keys,[[9,9,6,5,4,3,0,0,1,3],[8,8,6,5,4,3,2,0,2,0],[8,8,6,5,4,3,1,1,2,3],[8,8,6,5,4,3,2,0,2,0],[9,9,6,5,4,3,0,0,1,3]]),
  "freeReelCounts":reels(keys,[[8,8,6,5,4,3,0,0,1,0],[8,8,6,5,4,3,2,0,2,0],[8,8,6,5,4,3,1,1,2,0],[8,8,6,5,4,3,2,0,2,0],[8,8,6,5,4,3,0,0,1,0]]),
  "paylines":L20,
  "pays":{"wild":{"3":50,"4":200,"5":1000},"wild3":{"3":50,"4":200,"5":1000},"seven":{"2":1,"3":12,"4":50,"5":250},"diamond":{"3":6,"4":25,"5":100},
   "bell":{"3":4,"4":15,"5":50},"bar":{"3":3,"4":10,"5":40},"cherry":{"3":1,"4":5,"5":20},"lemon":{"3":1,"4":4,"5":15}},
  "scatterPays":{"3":3,"4":15,"5":100},
  "freeSpins":{"awards":{"3":10,"4":15,"5":25},"multiplier":3,"maxSpins":150},
  "bonus":{"type":"wheel","triggerCount":3,"segments":[{"multiplier":m,"weight":w} for m,w in [[5,350],[10,250],[15,150],[25,100],[50,70],[100,40],[250,20],[500,12],[1000,8]]]},
  "maxWinMultiplier":1000,"betPerLineLevels":[500,1000,2500,5000,10000,25000,50000,100000],"defaultLines":20}
def triple_nova():
  keys=["blank","cherry","bar1","bar2","bar3","seven","nova2","nova5","bonus"]
  return {"id":"triple_nova","name":"TRIPLE NOVA","version":1,"reels":3,"rows":3,
  "symbols":[{"id":"nova2","name":"Nova x2","kind":"wild","multiplier":2},{"id":"nova5","name":"Nova x5","kind":"wild","multiplier":5},
   {"id":"seven","name":"Siete Rojo","kind":"regular"},{"id":"bar3","name":"Triple BAR","kind":"regular"},{"id":"bar2","name":"Doble BAR","kind":"regular"},
   {"id":"bar1","name":"BAR","kind":"regular"},{"id":"cherry","name":"Cereza","kind":"regular"},{"id":"blank","name":"Vacío","kind":"regular"},
   {"id":"bonus","name":"Rueda","kind":"bonus"}],
  "baseReelCounts":reels(keys,[[14,4,5,4,3,2,1,0,3],[14,3,5,4,3,2,1,1,3],[14,3,5,4,3,2,1,0,3]]),
  "paylines":[[1,1,1],[0,0,0],[2,2,2],[0,1,2],[2,1,0]],
  "pays":{"nova5":{"3":1000},"nova2":{"3":500},"seven":{"3":50},"bar3":{"3":25},"bar2":{"3":12},"bar1":{"3":6},"cherry":{"1":1,"2":3,"3":8}},
  "groupPays":[{"name":"Cualquier BAR","symbols":["bar1","bar2","bar3"],"pays":{"3":2}}],
  "scatterPays":{},
  "bonus":{"type":"wheel","triggerCount":3,"segments":[{"multiplier":m,"weight":w} for m,w in [[3,330],[5,250],[8,160],[10,100],[20,70],[40,45],[80,25],[200,12],[500,5],[1000,3]]]},
  "maxWinMultiplier":1000,"betPerLineLevels":[2000,5000,10000,20000,50000,100000,200000,400000],"defaultLines":5}
m=sys.argv[1]; cfg=globals()[m]()
json.dump(cfg,open(f"assets/machines/{m}/math.json","w"),indent=1)
w=cfg["bonus"]["segments"]; print("rueda media x%.1f"%(sum(s["multiplier"]*s["weight"] for s in w)/sum(s["weight"] for s in w)))
