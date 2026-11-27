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
L25=L20+[[1,0,1,0,1],[1,2,1,2,1],[0,0,2,0,0],[2,2,0,2,2],[0,2,2,2,0]]
def sym(i,n,k="regular",**kw): return {"id":i,"name":n,"kind":k,**kw}
def star_fruits():
  keys=["cherry","lemon","orange","plum","grape","melon","bell","bar","seven"]
  return {"id":"star_fruits","name":"STAR FRUITS","version":1,"reels":3,"rows":3,
  "symbols":[sym("seven","Siete"),sym("bar","BAR"),sym("bell","Campana"),sym("melon","Sandía"),sym("grape","Uvas"),
   sym("plum","Ciruela"),sym("orange","Naranja"),sym("lemon","Limón"),sym("cherry","Cereza")],
  "baseReelCounts":reels(keys,[[4,6,5,4,4,3,3,2,1],[4,6,5,4,4,3,3,2,1],[4,6,5,4,4,3,3,2,1]]),
  "paylines":[[1,1,1],[0,0,0],[2,2,2],[0,1,2],[2,1,0]],
  "pays":{"seven":{"3":250},"bar":{"3":100},"bell":{"3":50},"melon":{"3":30},"grape":{"3":25},"plum":{"3":20},"orange":{"3":18},"lemon":{"3":14},"cherry":{"1":2,"2":6,"3":16}},
  "holdNudge":{"holdChancePer1000":150,"nudgeChancePer1000":220,"nudges":[{"count":1,"weight":50},{"count":2,"weight":32},{"count":3,"weight":18}]},
  "maxWinMultiplier":1000,"betPerLineLevels":[2000,5000,10000,20000,50000,100000,200000,400000],"defaultLines":5}
def dragon_jackpot():
  keys=["ten","jack","queen","king","ace","lantern","tiger","phoenix","dragon","wild","egg"]
  return {"id":"dragon_jackpot","name":"DRAGON JACKPOT","version":1,"reels":5,"rows":3,
  "symbols":[sym("wild","Fuego","wild"),sym("egg","Huevo de dragón","scatter"),sym("dragon","Dragón"),sym("phoenix","Fénix"),sym("tiger","Tigre"),
   sym("lantern","Farol"),sym("ace","A"),sym("king","K"),sym("queen","Q"),sym("jack","J"),sym("ten","10")],
  "baseReelCounts":reels(keys,[[7,7,6,6,5,4,3,2,1,0,1],[7,7,6,6,5,4,3,2,1,1,2],[7,7,6,6,5,4,3,2,1,1,2],[7,7,6,6,5,4,3,2,1,1,2],[7,7,6,6,5,4,3,2,1,0,1]]),
  "paylines":L25,
  "pays":{"dragon":{"2":10,"3":100,"4":1000,"5":5000},"phoenix":{"2":5,"3":40,"4":400,"5":2000},"tiger":{"2":5,"3":30,"4":100,"5":750},
   "lantern":{"3":30,"4":100,"5":750},"ace":{"3":5,"4":40,"5":150},"king":{"3":5,"4":40,"5":150},"queen":{"3":5,"4":25,"5":100},"jack":{"3":5,"4":25,"5":100},"ten":{"3":5,"4":25,"5":100}},
  "scatterPays":{"3":2,"4":20,"5":200},
  "freeSpins":{"awards":{"3":10,"4":10,"5":10},"retrigger":{"3":10,"4":10,"5":10},"multiplier":1,"maxSpins":100,
   "expanding":[{"id":"dragon","weight":5},{"id":"phoenix","weight":8},{"id":"tiger","weight":12},{"id":"lantern","weight":12},{"id":"ace","weight":13},{"id":"king","weight":13},{"id":"queen","weight":12},{"id":"jack","weight":12},{"id":"ten","weight":13}]},
  "maxWinMultiplier":1000,"betPerLineLevels":[400,1000,2000,4000,10000,20000,40000,80000],"defaultLines":25}
def galaxy_coins():
  keys=["moon","star","comet","ufo","rocket","planet","wild","coin"]
  return {"id":"galaxy_coins","name":"GALAXY COINS","version":1,"reels":5,"rows":3,
  "symbols":[sym("wild","Wild","wild"),sym("coin","Moneda galáctica","coin"),sym("planet","Planeta"),sym("rocket","Cohete"),sym("ufo","Platillo"),
   sym("comet","Cometa"),sym("star","Estrella"),sym("moon","Luna")],
  "stacks":{"coin":2},
  "baseReelCounts":reels(keys,[[8,8,7,6,4,3,0,4],[8,8,7,6,4,3,2,4],[8,8,7,6,4,3,2,4],[8,8,7,6,4,3,2,4],[8,8,7,6,4,3,0,4]]),
  "paylines":L25,
  "pays":{"planet":{"3":40,"4":120,"5":400},"rocket":{"3":25,"4":75,"5":250},"ufo":{"3":15,"4":45,"5":150},"comet":{"3":8,"4":24,"5":75},"star":{"3":4,"4":15,"5":45},"moon":{"3":4,"4":12,"5":40}},
  "holdWin":{"coinSymbol":"coin","triggerCount":6,"respins":3,"landChancePer10000":720,"grandMultiplier":1000,
   "values":[{"multiplier":1,"weight":300},{"multiplier":2,"weight":250},{"multiplier":3,"weight":150},{"multiplier":5,"weight":100},{"multiplier":8,"weight":60},{"multiplier":10,"weight":40},
    {"multiplier":20,"weight":30,"label":"MINI"},{"multiplier":50,"weight":12,"label":"MINOR"},{"multiplier":200,"weight":3,"label":"MAJOR"}]},
  "maxWinMultiplier":1000,"betPerLineLevels":[400,1000,2000,4000,10000,20000,40000,80000],"defaultLines":25}
def cosmic_cascade():
  keys=["quartz","opal","topaz","amethyst","emerald","sapphire","ruby","ring","comet","nova","wild","galaxy"]
  R=lambda w,g:[9,9,8,8,7,7,6,5,4,3,w,g]
  return {"id":"cosmic_cascade","name":"COSMIC CASCADE","version":1,"type":"ways","reels":6,"rows":7,
  "symbols":[sym("wild","Agujero negro","wild"),sym("galaxy","Galaxia","scatter"),sym("nova","Nova"),sym("comet","Cometa"),sym("ring","Planeta anillado"),
   sym("ruby","Rubí"),sym("sapphire","Zafiro"),sym("emerald","Esmeralda"),sym("amethyst","Amatista"),sym("topaz","Topacio"),sym("opal","Ópalo"),sym("quartz","Cuarzo")],
  "baseReelCounts":reels(keys,[R(0,2),R(1,3),R(1,3),R(1,3),R(1,3),R(1,3)]),
  "ways":{"minRows":2,"maxRows":7,"heightWeights":[10,20,25,22,15,8],"betMultiplier":500,"freeTumbleStep":1},
  "pays":{"nova":{"3":15,"4":45,"5":120,"6":300},"comet":{"3":12,"4":30,"5":75,"6":150},"ring":{"3":9,"4":18,"5":45,"6":90},"ruby":{"3":6,"4":12,"5":24,"6":48},
   "sapphire":{"3":5,"4":9,"5":18,"6":36},"emerald":{"3":5,"4":9,"5":18,"6":36},"amethyst":{"3":3,"4":6,"5":12,"6":24},"topaz":{"3":3,"4":6,"5":12,"6":24},
   "opal":{"3":3,"4":5,"5":9,"6":18},"quartz":{"3":3,"4":5,"5":9,"6":18}},
  "freeSpins":{"awards":{"4":12,"5":15,"6":20},"retrigger":{"3":5,"4":5,"5":5,"6":5},"multiplier":1,"maxSpins":100},
  "maxWinMultiplier":1000,"betPerLineLevels":[20,50,100,200,500,1000,2000,4000],"defaultLines":500}
m=sys.argv[1]; cfg=globals()[m]()
json.dump(cfg,open(f"assets/machines/{m}/math.json","w"),indent=1)
print("ok", m)
