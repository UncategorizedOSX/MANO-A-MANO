# Especificaciones de arte (método de la skill asset-spec, modo mínimo: sin art bible).
# Genera design/assets/asset-manifest.md, design/assets/specs/<máquina>-assets.md y
# docs/art/art_prompts.html (página para copiar las instrucciones).
#   python3 tool/art_specs.py
import json, html

ART_DIRECTION = ("Casino de lujo moderno, apto para Android: renders 3D brillantes con dorados pulidos, "
                 "luz de estudio desde arriba a la izquierda, fondos oscuros que hagan resaltar cada símbolo.")
SYMBOL = ("Premium casino slot machine symbol, single object: {desc}. Ultra-detailed 3D render, glossy materials, "
          "polished gold trim, dramatic studio lighting from the upper left with a soft rim light, rich specular highlights, "
          "centered, front three-quarter view, the object fills about 80% of the frame. {style}. "
          "Transparent background (PNG). {text}No watermark, no frame around the image, square 1:1, 1024x1024.")
NO_TEXT = "No text, no letters, no numbers. "
BG = ("Background art for a premium mobile slot machine game, wide 16:9, 1920x1080: {desc}. {style}. "
      "Cinematic lighting, soft depth of field, the central area darker and calm so the reels sit on top of it. "
      "No text, no logos, no people, no slot reels, no watermark.")
LOGO = ("Game logo for a premium slot machine, the exact words \"{name}\" in large luxury 3D lettering, {desc}. {style}. "
        "Transparent background (PNG), wide 8:3, 1600x600, centered, no other text, no watermark.")
GREEN = "Si tu herramienta no puede hacer fondo transparente, agregá al final: \"on a solid pure green #00FF00 background\" (yo lo recorto)."

M = {
 "neon_seven": {"name": "NEON SEVEN", "style": "Luxury neon Las Vegas style, hot magenta and electric cyan glow, chrome and gold, dark violet ambience",
   "bg": "a glamorous neon-lit Las Vegas lounge at night, magenta and cyan neon tubes, chrome details, blurred bokeh lights",
   "logo": "hot pink neon tubes with chrome and gold edges, glowing",
   "symbols": [("seven","Siete","a bold numeral 7 sculpted in hot-pink neon glass with chrome edges",True),
     ("wild","Wild x2","a glowing magenta-to-violet crystal badge plate with a gold frame and a blank face",False),
     ("wild3","Wild x3","a glowing cyan-to-blue crystal badge plate with a platinum frame and a blank face",False),
     ("diamond","Diamante","a brilliant-cut cyan diamond",False),("bell","Campana","a polished golden bell with a ruby clapper",False),
     ("bar","BAR","a blank rectangular violet enamel plate with a gold bevel",False),("cherry","Cerezas","a pair of shiny red cherries with a green stem",False),
     ("lemon","Limón","a glossy bright lemon",False),("scatter","Estrella (giros gratis)","a five-pointed golden star with light rays",False),
     ("bonus","Ficha bonus","a casino chip shaped like a miniature prize wheel in cyan and gold",False)]},
 "galaxy_coins": {"name": "GALAXY COINS", "style": "Deep space luxury style, violet nebula glow, gold and platinum, sparkling stars",
   "bg": "a luxurious space station casino window overlooking a violet nebula and distant galaxies",
   "logo": "gold and platinum metallic letters with a violet cosmic glow and tiny stars",
   "symbols": [("coin","Moneda galáctica","a thick golden casino coin with a star engraving and an empty smooth center",False),
     ("planet","Planeta","a ringed planet with a violet atmosphere and golden rings",False),("rocket","Cohete","a sleek white-and-gold retro rocket",False),
     ("ufo","Platillo","a golden flying saucer with a cyan glass dome and pink lights",False),("comet","Cometa","a blazing icy-blue comet with a long glowing tail",False),
     ("star","Estrella","a faceted violet crystal star",False),("moon","Luna","a silver crescent moon with craters",False),
     ("wild","Wild","a glowing magenta badge plate with a gold frame and a blank face",False)]},
 "cosmic_cascade": {"name": "COSMIC CASCADE", "style": "Cosmic jewel style, faceted crystal gems with an inner glow, teal and violet light, gold settings",
   "bg": "a crystal cave floating in space, glowing teal and violet gemstones, starlight",
   "logo": "faceted crystal letters with a teal and violet inner glow and gold edges",
   "symbols": [("nova","Nova","a radiant golden supernova starburst",False),("comet","Cometa","a blazing icy-blue comet",False),
     ("ring","Planeta anillado","a ringed planet in violet and gold",False),("ruby","Rubí","an octagon-cut ruby gemstone",False),
     ("sapphire","Zafiro","a hexagon-cut sapphire gemstone",False),("emerald","Esmeralda","a square emerald-cut emerald gemstone",False),
     ("amethyst","Amatista","a diamond-shaped amethyst gemstone",False),("topaz","Topacio","a teardrop-cut golden topaz gemstone",False),
     ("opal","Ópalo","a trillion-cut opal gemstone with rainbow fire",False),("quartz","Cuarzo","a triangle-cut pink quartz gemstone",False),
     ("wild","Agujero negro (wild)","a black hole with a glowing orange accretion disk",False),("galaxy","Galaxia (giros gratis)","a spiral galaxy swirl in pink and violet",False)]},
 "dragon_jackpot": {"name": "DRAGON JACKPOT", "style": "Chinese imperial luxury style, red lacquer, carved jade and 24k gold, fiery orange glow",
   "bg": "an imperial Chinese palace hall at night with red lacquer columns, golden dragons carved on the walls, lanterns and drifting embers",
   "logo": "24k gold letters with red lacquer inlay and flames, an elegant dragon curling around the words",
   "symbols": [("dragon","Dragón","a fierce red-and-gold Chinese dragon head",False),("phoenix","Fénix","a flaming golden phoenix with spread wings",False),
     ("tiger","Tigre","a majestic white tiger head with golden armor ornaments",False),("lantern","Farol","a red Chinese paper lantern with gold tassels",False),
     ("ace","A","only the letter A carved in red jade with gold edges",True),("king","K","only the letter K carved in golden jade with gold edges",True),
     ("queen","Q","only the letter Q carved in violet jade with gold edges",True),("jack","J","only the letter J carved in turquoise jade with gold edges",True),
     ("ten","10","only the number 10 carved in green jade with gold edges",True),
     ("wild","Fuego (wild)","a swirling golden flame emblem",False),("egg","Huevo de dragón (giros gratis)","a dragon egg with red-gold scales glowing from inside",False)]},
 "triple_nova": {"name": "TRIPLE NOVA", "style": "Classic Vegas reel style, deep red and gold, polished chrome, vintage luxury",
   "bg": "a vintage 1960s Las Vegas casino with red velvet, gold ornaments and warm chandeliers, softly blurred",
   "logo": "chrome and gold vintage Vegas sign letters with marquee light bulbs",
   "symbols": [("nova2","Nova x2","an eight-pointed golden starburst emblem with an empty center medallion",False),
     ("nova5","Nova x5","an eight-pointed magenta-violet starburst emblem with an empty center medallion",False),
     ("seven","Siete rojo","a classic red lucky numeral 7 with a thick gold outline",True),
     ("bar3","Triple BAR","three stacked black lacquer bars with gold edges, blank",False),("bar2","Doble BAR","two stacked black lacquer bars with ruby edges, blank",False),
     ("bar1","BAR","one black lacquer bar with sapphire edges, blank",False),("cherry","Cereza","a pair of classic red cherries",False),
     ("bonus","Rueda","a miniature fortune wheel with red, gold, violet and cyan segments",False)]},
 "star_fruits": {"name": "STAR FRUITS", "style": "Classic fruit machine style, juicy glossy fruits, emerald green and gold accents, warm bar lighting",
   "bg": "a cozy retro bar with warm amber lights, wood paneling and a vintage fruit machine glow, softly blurred",
   "logo": "juicy glossy 3D letters in red and gold with small fruits and a golden star",
   "symbols": [("seven","Siete","a classic red lucky numeral 7 with a chrome bevel",True),("bar","BAR","a blank black bar plate with a gold border",False),
     ("bell","Campana","a polished golden bell",False),("melon","Sandía","a juicy slice of watermelon with seeds",False),
     ("grape","Uvas","a bunch of purple grapes with a leaf",False),("plum","Ciruela","a ripe purple plum with a leaf",False),
     ("orange","Naranja","a shiny orange with a leaf",False),("lemon","Limón","a bright yellow lemon",False),("cherry","Cereza","a pair of red cherries with a leaf",False)]},
}
NOTES = {"bar": "Sin letras: el texto BAR lo agrego yo en el juego.", "wild": "Cara lisa: el texto WILD y el multiplicador los agrego yo.",
         "wild3": "Cara lisa: el texto WILD x3 lo agrego yo.", "coin": "Centro liso: el valor de la moneda lo agrega el juego.",
         "nova2": "Centro liso: el 2X lo agrego yo.", "nova5": "Centro liso: el 5X lo agrego yo.", "bar1": "Sin letras.", "bar2": "Sin letras.", "bar3": "Sin letras."}

data = []
for mid, m in M.items():
    assets = []
    for sid, label, desc, keep_glyph in m["symbols"]:
        assets.append({"file": f"{mid}/{sid}.png", "label": label, "kind": "Símbolo", "size": "1024×1024 PNG transparente",
                       "prompt": SYMBOL.format(desc=desc, style=m["style"], text="" if keep_glyph else NO_TEXT), "note": NOTES.get(sid, "")})
    assets.append({"file": f"{mid}/bg.jpg", "label": "Fondo", "kind": "Fondo", "size": "1920×1080 JPG", "prompt": BG.format(desc=m["bg"], style=m["style"]), "note": ""})
    assets.append({"file": f"{mid}/logo.png", "label": "Logo", "kind": "Logo", "size": "1600×600 PNG transparente",
                   "prompt": LOGO.format(name=m["name"], desc=m["logo"], style=m["style"]), "note": "Revisá que el nombre esté bien escrito."})
    data.append({"id": mid, "name": m["name"], "style": m["style"], "assets": assets})
data.append({"id": "lobby", "name": "LOBBY Y BIENVENIDA", "style": "Photorealistic luxury casino", "assets": [
    {"file": "lobby/bg.jpg", "label": "Fondo del salón", "kind": "Fondo", "size": "1920×1080 JPG",
     "prompt": "Photorealistic luxury casino floor at night, rows of glowing slot machines in soft focus, golden chandeliers, deep blue and violet neon accents, patterned carpet, cinematic shallow depth of field, warm and inviting, no people, no text, no logos, no watermark, wide 16:9, 1920x1080.", "note": "El fondo que se ve detrás del lobby."},
    {"file": "lobby/curtain.jpg", "label": "Telón de la intro", "kind": "Fondo", "size": "1920×1080 JPG",
     "prompt": "Rich red velvet theater curtain with heavy folds and gold fringe, dramatic spotlight from above, photorealistic, no text, no watermark, wide 16:9, 1920x1080.", "note": "Se parte al medio en la animación de entrada."}]})

json.dump({"direction": ART_DIRECTION, "green": GREEN, "machines": data}, open("design/assets/art_specs.json", "w"), ensure_ascii=False, indent=1)
# manifiesto y specs por máquina (formato asset-spec)
total = sum(len(x["assets"]) for x in data)
man = [f"# Manifiesto de assets — NEON JACKPOT\n\n> **Dirección de arte**: modo mínimo (sin art bible). {ART_DIRECTION}\n> Las reglas de color y forma son propuestas, no restricciones.\n\n"
       f"Total: **{total} imágenes**. Entrega: `neon_jackpot/assets/art/<máquina>/<archivo>` o por el chat.\n\n| # | Archivo | Tipo | Tamaño | Estado |\n|---|---|---|---|---|"]
i = 0
for mach in data:
    for a in mach["assets"]:
        i += 1; man.append(f"| {i} | `{a['file']}` | {a['kind']} | {a['size']} | Pendiente |")
    spec = [f"# {mach['name']} — Especificación de assets\n\n> **Art direction**: brief de una línea, sin art bible. {ART_DIRECTION}\n> **Estilo de la máquina**: {mach['style']}\n"]
    for a in mach["assets"]:
        spec.append(f"\n## {a['label']} — `{a['file']}`\n- **Tipo:** {a['kind']} · **Tamaño:** {a['size']}\n- **Brief anchor:** {ART_DIRECTION}\n"
                    f"- **Prompt (IA):**\n\n```\n{a['prompt']}\n```\n" + (f"- **Nota:** {a['note']}\n" if a["note"] else "") +
                    "- **Criterios de aceptación:** objeto centrado y completo, sin texto (salvo logo y letras indicadas), misma luz que el resto del set, "
                    "se reconoce a 96 px, fondo transparente o verde puro.\n")
    open(f"design/assets/specs/{mach['id']}-assets.md", "w").write("".join(spec))
open("design/assets/asset-manifest.md", "w").write("\n".join(man) + "\n")
print("assets:", total)
