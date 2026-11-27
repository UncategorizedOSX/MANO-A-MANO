/* ===== Arte de las máquinas nuevas (vectorial propio, sin recursos de terceros) ===== */
const S100=(inner)=>`<svg viewBox="0 0 100 100">${inner}</svg>`;
const shade=(hex,k)=>{ const n=parseInt(hex.slice(1),16); let r=n>>16,g=n>>8&255,b=n&255; const f=v=>Math.max(0,Math.min(255,Math.round(k>0?v+(255-v)*k:v*(1+k)))); return '#'+[f(r),f(g),f(b)].map(v=>v.toString(16).padStart(2,'0')).join(''); };
let GID=0;
function grad(c1,c2,dir='v'){ const id='ga'+(GID++); const [x2,y2]=dir==='v'?[0,1]:[1,1];
  return {id,def:`<linearGradient id="${id}" x1="0" y1="0" x2="${x2}" y2="${y2}"><stop offset="0" stop-color="${c1}"/><stop offset="1" stop-color="${c2}"/></linearGradient>`}; }
/* gema facetada: forma + facetas + brillo */
function gem(shape,color){
  const g=grad(shade(color,.55),shade(color,-.35)); const hi=shade(color,.8), lo=shade(color,-.55);
  const P={
    hex:'50,8 88,29 88,71 50,92 12,71 12,29', oct:'32,8 68,8 92,32 92,68 68,92 32,92 8,68 8,32',
    diamond:'50,6 92,50 50,94 8,50', tri:'50,8 94,88 6,88', square:'18,18 82,18 82,82 18,82',
    drop:'50,6 80,52 72,80 50,92 28,80 20,52', trillion:'50,10 90,40 75,88 25,88 10,40' }[shape];
  const pts=P.split(' ').map(p=>p.split(',').map(Number)); const cx=50, cy=shape==='tri'?62:50;
  const inner=pts.map(([x,y])=>[cx+(x-cx)*.52,cy+(y-cy)*.52]);
  const facets=pts.map((p,i)=>{ const q=pts[(i+1)%pts.length], a=inner[i], b=inner[(i+1)%pts.length]; return `<polygon points="${p} ${q} ${b.join(',')} ${a.join(',')}" fill="${i%2?hi:lo}" opacity="${i%2?.22:.28}"/>`; }).join('');
  return S100(`<defs>${g.def}</defs><polygon points="${P}" fill="url(#${g.id})" stroke="${hi}" stroke-width="2.5" stroke-linejoin="round" style="filter:drop-shadow(0 0 7px ${color})"/>${facets}<polygon points="${inner.map(p=>p.join(',')).join(' ')}" fill="${shade(color,.25)}" opacity=".55"/><path d="M${inner[0][0]-6} ${inner[0][1]+4} l8 -6" stroke="#fff" stroke-width="4" stroke-linecap="round" opacity=".85"/>`);
}
/* letra de naipe ornamentada */
function cardLetter(t,color){ const g=grad(shade(color,.6),shade(color,-.4));
  return S100(`<defs>${g.def}</defs><text x="50" y="74" text-anchor="middle" font-family="Bungee,Impact,sans-serif" font-size="${t.length>1?54:66}" fill="url(#${g.id})" stroke="${shade(color,-.6)}" stroke-width="3" paint-order="stroke" style="filter:drop-shadow(0 0 6px ${color})">${t}</text>`); }
/* medallón con ideograma (estilo dragón) */
function medallion(ch,ring,fill){ const g=grad(shade(fill,.3),shade(fill,-.5));
  return S100(`<defs>${g.def}</defs><circle cx="50" cy="50" r="42" fill="url(#${g.id})" stroke="${ring}" stroke-width="6"/><circle cx="50" cy="50" r="34" fill="none" stroke="${ring}" stroke-width="1.5" stroke-dasharray="3 3"/><text x="50" y="66" text-anchor="middle" font-family="serif" font-weight="900" font-size="44" fill="${ring}" style="filter:drop-shadow(0 0 4px ${ring})">${ch}</text>`); }

Object.assign(ART,{
  star_fruits:{
    seven:`<svg viewBox="0 0 100 100"><path d="M14 12h72v16L52 92H28l34-62H14z" fill="url(#g-red)" stroke="#fff3" stroke-width="2" stroke-linejoin="round"/><path d="M18 16h64" stroke="#fff" stroke-width="3" opacity=".5"/></svg>`,
    bar:`<svg viewBox="0 0 100 100"><rect x="8" y="30" width="84" height="40" rx="8" fill="#141414" stroke="#ffc94d" stroke-width="4"/><text x="50" y="61" text-anchor="middle" font-family="Bungee,Impact,sans-serif" font-size="26" fill="#ffc94d">BAR</text></svg>`,
    bell:ART.neon_seven.bell,
    melon:S100(`<path d="M8 40a42 42 0 0 0 84 0z" fill="#2fa84f"/><path d="M14 40a36 36 0 0 0 72 0z" fill="#fff6c2"/><path d="M18 40a32 32 0 0 0 64 0z" fill="#ff3b4f"/>${[[34,52],[50,60],[66,52],[42,66],[58,66]].map(([x,y])=>`<ellipse cx="${x}" cy="${y}" rx="2.5" ry="4" fill="#2a0a0a"/>`).join('')}`),
    grape:S100(`<path d="M50 10q4 8 0 14" stroke="#6b4a1e" stroke-width="4" fill="none"/><path d="M52 18q16-8 26 2-14 6-26-2z" fill="#3dbb5a"/>${[[38,34],[54,34],[30,50],[46,50],[62,50],[38,66],[54,66],[46,82]].map(([x,y])=>`<circle cx="${x}" cy="${y}" r="10" fill="#8a3dff" stroke="#3a0a7a" stroke-width="1.5"/><circle cx="${x-3}" cy="${y-3}" r="3" fill="#fff" opacity=".5"/>`).join('')}`),
    plum:S100(`<ellipse cx="50" cy="56" rx="32" ry="34" fill="#7a2a9a" stroke="#3a0a4a" stroke-width="2"/><path d="M50 24q-4 30 0 64" stroke="#3a0a4a" stroke-width="2" fill="none" opacity=".5"/><path d="M50 24q14-14 28-8-12 12-28 8z" fill="#3dbb5a"/><ellipse cx="38" cy="44" rx="7" ry="10" fill="#fff" opacity=".3"/>`),
    orange:S100(`<circle cx="50" cy="54" r="36" fill="#ff8a1f" stroke="#a84a00" stroke-width="2"/>${Array.from({length:18},(_,i)=>`<circle cx="${50+26*Math.cos(i*.9)*(.4+.6*((i*7)%5)/5)}" cy="${54+26*Math.sin(i*.9)*(.4+.6*((i*7)%5)/5)}" r="1.4" fill="#c85a00"/>`).join('')}<path d="M50 18q10-12 24-6-10 10-24 6z" fill="#3dbb5a"/><ellipse cx="38" cy="42" rx="8" ry="6" fill="#fff" opacity=".35"/>`),
    lemon:`<svg viewBox="0 0 100 100"><ellipse cx="50" cy="52" rx="38" ry="27" fill="#ffe23d" stroke="#a88a00" stroke-width="2" transform="rotate(-18 50 52)"/><ellipse cx="40" cy="44" rx="10" ry="5" fill="#fff" opacity=".55" transform="rotate(-18 40 44)"/></svg>`,
    cherry:ART.triple_nova.cherry,
  },
  dragon_jackpot:{
    dragon:medallion('龍','#ffc94d','#b3001b'), phoenix:medallion('鳳','#ffd6a0','#d4400a'), tiger:medallion('虎','#fff0b3','#6a3a00'),
    lantern:S100(`<path d="M50 6v10" stroke="#ffc94d" stroke-width="4"/><rect x="36" y="14" width="28" height="8" rx="2" fill="#ffc94d"/><ellipse cx="50" cy="52" rx="32" ry="32" fill="#e0102a" stroke="#ffc94d" stroke-width="3"/>${[-20,-8,8,20].map(x=>`<path d="M${50+x} 22q${x*.6} 30 0 60" stroke="#8a0012" stroke-width="2" fill="none"/>`).join('')}<text x="50" y="62" text-anchor="middle" font-family="serif" font-weight="900" font-size="28" fill="#ffc94d">福</text><rect x="36" y="82" width="28" height="8" rx="2" fill="#ffc94d"/><path d="M44 90v8M50 90v8M56 90v8" stroke="#ffc94d" stroke-width="2.5"/>`),
    ace:cardLetter('A','#ff2e4d'), king:cardLetter('K','#ffc94d'), queen:cardLetter('Q','#b04dff'), jack:cardLetter('J','#3df2ff'), ten:cardLetter('10','#2ee68a'),
    wild:S100(`<path d="M50 4c10 18 30 26 30 52a30 30 0 0 1-60 0c0-12 6-20 12-26 0 10 4 16 10 18-2-18 4-32 8-44z" fill="url(#g-gold)" stroke="#ff6a1f" stroke-width="3" style="filter:drop-shadow(0 0 10px #ff6a1f)"/><path d="M50 40c6 10 14 14 14 26a14 14 0 0 1-28 0c0-8 6-14 14-26z" fill="#fff6cf"/><text x="50" y="94" text-anchor="middle" font-family="Bungee,Impact,sans-serif" font-size="17" fill="#fff" stroke="#8a2a00" stroke-width="3" paint-order="stroke">WILD</text>`),
    egg:S100(`<ellipse cx="50" cy="54" rx="30" ry="40" fill="url(#g-red)" stroke="#ffc94d" stroke-width="3" style="filter:drop-shadow(0 0 10px #ff6a1f)"/>${[0,1,2,3].map(r=>Array.from({length:4},(_,i)=>`<path d="M${30+i*13+(r%2)*6} ${30+r*14}q6 8 12 0" stroke="#ffc94d" stroke-width="2" fill="none" opacity=".75"/>`).join('')).join('')}<ellipse cx="40" cy="36" rx="7" ry="11" fill="#fff" opacity=".35"/><text x="50" y="98" text-anchor="middle" font-family="Bungee,Impact,sans-serif" font-size="13" fill="#ffc94d" stroke="#3a0000" stroke-width="3" paint-order="stroke">FREE</text>`),
  },
  galaxy_coins:{
    planet:S100(`<circle cx="50" cy="50" r="28" fill="url(#g-wild)"/><ellipse cx="50" cy="52" rx="46" ry="12" fill="none" stroke="#ffc94d" stroke-width="5" transform="rotate(-18 50 52)"/><path d="M24 44a28 28 0 0 1 52-6" stroke="#fff" stroke-width="3" opacity=".4" fill="none"/>`),
    rocket:S100(`<path d="M50 6c16 12 20 34 16 56H34C30 40 34 18 50 6z" fill="#e8ecff" stroke="#9aa4d6" stroke-width="2"/><circle cx="50" cy="34" r="8" fill="#3df2ff" stroke="#2a3a7a" stroke-width="3"/><path d="M34 50l-12 18 14-2zM66 50l12 18-14-2z" fill="#ff2e4d"/><path d="M40 62q10 30 10 32 0-2 10-32z" fill="#ffb02e"/><path d="M44 62q6 18 6 20 0-2 6-20z" fill="#fff6cf"/>`),
    ufo:S100(`<ellipse cx="50" cy="40" rx="18" ry="16" fill="#3df2ff" opacity=".8"/><ellipse cx="50" cy="56" rx="44" ry="14" fill="url(#g-gold)" stroke="#8a5a00" stroke-width="2"/>${[20,35,50,65,80].map(x=>`<circle cx="${x}" cy="57" r="3.5" fill="#ff3dcb"/>`).join('')}<path d="M34 70l-8 22h48l-8-22" fill="#7dff9b" opacity=".25"/>`),
    comet:S100(`<path d="M14 86L62 38" stroke="#3df2ff" stroke-width="16" stroke-linecap="round" opacity=".25"/><path d="M22 80L62 40" stroke="#bff9ff" stroke-width="7" stroke-linecap="round" opacity=".6"/><circle cx="66" cy="34" r="18" fill="#e6feff" stroke="#3df2ff" stroke-width="4" style="filter:drop-shadow(0 0 10px #3df2ff)"/>`),
    star:S100(`<path d="M50 6l12 30 33 2-26 21 9 33-28-19-28 19 9-33L5 38l33-2z" fill="#b04dff" stroke="#ecd2ff" stroke-width="3" stroke-linejoin="round"/>`),
    moon:S100(`<path d="M62 10a40 40 0 1 0 28 62A32 32 0 1 1 62 10z" fill="#e8ecff" stroke="#9aa4d6" stroke-width="2"/><circle cx="40" cy="60" r="5" fill="#c3c9ec"/><circle cx="30" cy="40" r="3.5" fill="#c3c9ec"/>`),
    wild:ART.neon_seven.wild.replace('x2','★'),
    coin:S100(`<circle cx="50" cy="50" r="42" fill="url(#g-gold)" stroke="#8a5a00" stroke-width="3" style="filter:drop-shadow(0 0 10px #ffc94d)"/><circle cx="50" cy="50" r="33" fill="none" stroke="#fff6cf" stroke-width="2" opacity=".8"/><path d="M50 22l7 18 19 1-15 12 5 19-16-11-16 11 5-19-15-12 19-1z" fill="#b37400" opacity=".35"/>`),
  },
  cosmic_cascade:{
    nova:S100(`<path d="M50 2l9 30 31-9-21 24 21 24-31-9-9 30-9-30-31 9 21-24L10 23l31 9z" fill="url(#g-nova)" stroke="#fff" stroke-width="2" style="filter:drop-shadow(0 0 10px #ffb000)"/>`),
    comet:null, ring:null,
    ruby:gem('oct','#ff2e4d'), sapphire:gem('hex','#3d7bff'), emerald:gem('square','#2ee68a'), amethyst:gem('diamond','#b04dff'),
    topaz:gem('drop','#ffb02e'), opal:gem('trillion','#7ff0ff'), quartz:gem('tri','#ff9cf0'),
    wild:S100(`<circle cx="50" cy="50" r="40" fill="#05020f"/><ellipse cx="50" cy="50" rx="46" ry="16" fill="none" stroke="#ff9a3d" stroke-width="6" transform="rotate(-20 50 50)" style="filter:drop-shadow(0 0 8px #ff6a1f)"/><circle cx="50" cy="50" r="20" fill="#000" stroke="#b04dff" stroke-width="3"/><text x="50" y="92" text-anchor="middle" font-family="Bungee,Impact,sans-serif" font-size="17" fill="#fff" stroke="#3a0a5a" stroke-width="3" paint-order="stroke">WILD</text>`),
    galaxy:S100(`<g style="filter:drop-shadow(0 0 10px #ff3dcb)">${[0,1,2].map(i=>`<path d="M50 50c0-${14+i*8} ${18+i*8}-${20+i*8} ${30+i*6}-${8+i*4}" stroke="${['#fff','#ff9cf0','#b04dff'][i]}" stroke-width="${7-i*1.5}" fill="none" stroke-linecap="round" transform="rotate(${i*120} 50 50)"/>`).join('')}<circle cx="50" cy="50" r="9" fill="#fff6cf"/></g>`),
  },
});
ART.cosmic_cascade.comet=ART.galaxy_coins.comet; ART.cosmic_cascade.ring=ART.galaxy_coins.planet;
