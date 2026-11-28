/* =============== MOTOR: el mismo código Dart de la app, compilado a JS (NJEngine) =============== */
const INFO={}, ENGINES={};
for(const [id,c] of Object.entries(CONFIGS)){
  const info=JSON.parse(NJEngine.load(JSON.stringify(c))); INFO[id]=info;
  const sym=Object.fromEntries(info.symbols.map(s=>[s.id,s]));
  ENGINES[id]={info,base:info.base,free:info.free,sym,kind:k=>sym[k].kind,
    play:(bet,lines,held)=>JSON.parse(NJEngine.play(id,bet,lines,held?JSON.stringify(held):null)),
    nudge:plan=>JSON.parse(NJEngine.nudge(id,JSON.stringify(plan)))};
}

/* =============== CATÁLOGO =============== */
const MACHINES=[
  {id:'neon_seven',about:'Video slot de 5×3 y 20 líneas con wilds x2 y x3 que se multiplican entre sí, giros gratis con premios x3 y una rueda bonus de hasta x1000.',name:'NEON SEVEN',mech:'WILDS x2·x3',cats:['featured','video'],c:['#1a0530','#ff3dcb','#3df2ff'],cab:'cab-neon',logo:'<div class="neon">NEON SEVEN</div>',lineSteps:[1,5,10,15,20],badge:'NUEVA'},
  {id:'galaxy_coins',about:'5×3 y 25 líneas. Seis o más monedas fijan sus valores y arrancan 3 re-giros que se vuelven a cargar con cada moneda nueva. Con la pantalla llena sale el GRAND.',name:'GALAXY COINS',mech:'MONEDAS',cats:['featured','bonus','video'],c:['#0c0630','#9d7bff','#ffc94d'],cab:'cab-galaxy',logo:'<div class="neon" style="text-shadow:0 0 4px #fff,0 0 12px #9d7bff,0 0 28px #9d7bff">GALAXY COINS</div>',lineSteps:[1,5,10,15,20,25],badge:'JACKPOTS'},
  {id:'cosmic_cascade',about:'Seis rodillos que muestran de 2 a 7 gemas: hasta 117.649 formas de ganar. Cada premio hace caer gemas nuevas y, en los giros gratis, el multiplicador sube con cada cascada.',name:'COSMIC CASCADE',mech:'CASCADAS',cats:['featured','video','bonus'],c:['#021a1f','#3dffb4','#b04dff'],cab:'cab-cosmic',logo:'<div class="neon" style="text-shadow:0 0 4px #fff,0 0 12px #3dffb4,0 0 28px #3dffb4">COSMIC CASCADE</div>',badge:'117.649 FORMAS'},
  {id:'dragon_jackpot',about:'5×3 y 25 líneas de alta volatilidad. En los giros gratis se elige un símbolo que se expande por rodillos enteros y paga en todas las líneas.',name:'DRAGON JACKPOT',mech:'EXPANSIVO',cats:['video','bonus'],c:['#2a0303','#ff6a1f','#ffc94d'],cab:'cab-dragon',logo:'<div class="goldtxt">DRAGON JACKPOT</div>',lineSteps:[1,5,10,15,20,25],badge:'ALTA VOLATILIDAD'},
  {id:'triple_nova',about:'Clásica de 3 rodillos y 5 líneas: Nova x2 y Nova x5 se multiplican (x10), cualquier BAR paga y la rueda superior llega a x1000.',name:'TRIPLE NOVA',mech:'x2 · x5 = x10',cats:['classic'],c:['#2a0410','#ffc94d','#ff2e4d'],cab:'cab-classic',logo:'<div class="goldtxt">TRIPLE NOVA</div>',lineSteps:[1,3,5]},
  {id:'star_fruits',about:'La de bar de toda la vida: 3×3, 5 líneas, frutas y sietes. Sin giros gratis, pero con AVANCES y RETENER.',name:'STAR FRUITS',mech:'RETENER · AVANZAR',cats:['classic'],c:['#04210c','#7dff9b','#ffc94d'],cab:'cab-fruit',logo:'<div class="goldtxt">STAR FRUITS</div>',lineSteps:[1,3,5],badge:'DE BAR'},
  {id:'vegas_royale',name:'VEGAS ROYALE',mech:'PRÓXIMAMENTE',cats:['classic'],c:['#200508','#ff2e4d','#ffc94d'],glyph:'♛'},
  {id:'pharaoh_gold',name:'PHARAOH GOLD',mech:'PRÓXIMAMENTE',cats:['video'],c:['#1f1405','#ffc94d','#2ec4b6'],glyph:'☥'},
  {id:'ocean_treasure',name:'OCEAN TREASURE',mech:'PRÓXIMAMENTE',cats:['video'],c:['#021a26','#2ee6c9','#4d8bff'],glyph:'◈'},
  {id:'cyber_x',name:'CYBER X',mech:'PRÓXIMAMENTE',cats:['video'],c:['#040b1c','#3df2ff','#9dff3d'],glyph:'X'},
];
const MB=Object.fromEntries(MACHINES.map(m=>[m.id,m]));
const TILE_ART={neon_seven:'seven',galaxy_coins:'coin',cosmic_cascade:'nova',dragon_jackpot:'dragon',triple_nova:'nova5',star_fruits:'cherry'};
const CATS=[['featured','★','Destacadas'],['classic','7','Clásicas'],['video','▶','Video'],['bonus','◎','Con bonus'],['all','≡','Todas']];
const LINE_COLORS=['#ff3dcb','#3df2ff','#ffc94d','#7dff9b','#b04dff','#ff8a3d','#4d8bff','#ff2e4d','#d8ff3d','#ff9cf0'];

/* =============== ESTADO =============== */
const S={balance:2000000000,betIdx:{},lines:{},busy:false,auto:false,speed:0,slam:false,spinning:false,autoCfg:null,machine:null,cat:'featured',
  before:null,after:null,delta:null,rounds:0,bet:0,won:0,best:0,bonuses:0,wheelAt:0,toldWheel:false,
  nudge:null,holdAvail:false,held:null,history:[],playedMs:0,careAt:0,holdAdvice:null};
try{ S.wheelAt=+localStorage.getItem('nj-wheel')||0; }catch(e){}
const WHEEL_MS=2*60*60*1000; // la rueda de fichas gratis se renueva cada 2 horas
const fmt=n=>Math.round(n).toLocaleString('es-AR');
const compact=n=>n>=1e9?Math.round(n/1e6).toLocaleString('es-AR')+' M':n>=1e6?(n/1e6).toLocaleString('es-AR',{maximumFractionDigits:1})+'M':n>=1e3?(n/1e3).toLocaleString('es-AR',{maximumFractionDigits:1})+'K':String(n);
const $=s=>document.querySelector(s);
const SPEEDS=[{id:'normal',label:'NORMAL',k:1},{id:'quick',label:'RÁPIDO',k:1.6},{id:'turbo',label:'TURBO',k:2.6}];
const spd=()=>SPEEDS[S.speed].k*(S.slam?4:1);
Object.defineProperty(S,'turbo',{get(){ return S.speed>0||S.slam; }});
const sleep=ms=>new Promise(r=>setTimeout(r,Math.max(40,ms/spd())));
const reduced=matchMedia('(prefers-reduced-motion: reduce)').matches;
const M=()=>S.machine, C=()=>CONFIGS[M()], E=()=>ENGINES[M()], MI=()=>MB[M()];
const isWays=id=>(CONFIGS[id||M()]||{}).type==='ways';
const levels=()=>C().betPerLineLevels;
const bpl=()=>levels()[S.betIdx[M()]??2];
const lines=()=>isWays()?C().ways.betMultiplier:(S.lines[M()]??C().defaultLines);
const totalBet=()=>bpl()*lines();
const maxPrize=id=>{ const c=CONFIGS[id]; return c.betPerLineLevels.at(-1)*(c.type==='ways'?c.ways.betMultiplier:c.paylines.length)*c.maxWinMultiplier; };

function toast(t){ const el=document.createElement('div'); el.className='toast'; el.textContent=t; document.body.appendChild(el); setTimeout(()=>el.remove(),2600); }
function balanceHTML(){ return `<div class="balance" id="balbox" aria-label="Saldo"><div class="coin">N</div><span id="bal">${fmt(S.balance)}</span></div>`; }
function animateNumber(el,from,to,ms,onTick){ if(!el) return Promise.resolve(); if(S.slam) ms=Math.min(ms,150); const t0=performance.now(); return new Promise(res=>{ const step=t=>{ const k=Math.min(1,(t-t0)/ms), e=1-Math.pow(1-k,3), v=from+(to-from)*e; el.textContent=fmt(v); onTick&&onTick(v,k); if(k<1&&!el._skip) requestAnimationFrame(step); else { el.textContent=fmt(to); el._skip=false; res(); } }; requestAnimationFrame(step); }); }
function setBalance(v,animate){ const from=S.balance; S.balance=v; const el=$('#bal'); if(!el) return; if(animate){ animateNumber(el,from,v,800); const b=$('#balbox'); b.classList.add('bump'); setTimeout(()=>b.classList.remove('bump'),250);} else el.textContent=fmt(v); }
function wheelLeft(){ return Math.max(0,S.wheelAt+WHEEL_MS-Date.now()); }
function soundButtons(){ return `<button class="iconbtn" id="tSet" aria-label="Ajustes" title="Ajustes">⚙</button><button class="iconbtn" id="tMusic" aria-pressed="${AU.music}" aria-label="Música" title="Música">♫</button><button class="iconbtn" id="tSfx" aria-pressed="${AU.sfx}" aria-label="Efectos" title="Efectos">✦</button>`; }
function wireSound(){ const m=$('#tMusic'), x=$('#tSfx');
  m&&(m.onclick=()=>{ AU.init(); AU.setBus('music',!AU.music); m.setAttribute('aria-pressed',AU.music); });
  x&&(x.onclick=()=>{ AU.init(); AU.setBus('sfx',!AU.sfx); x.setAttribute('aria-pressed',AU.sfx); });
  const st=$('#tSet'); st&&(st.onclick=openSettings); }
function openSettings(){ AU.init();
  const o=document.createElement('div'); o.className='overlay';
  o.innerHTML=`<div class="sheet" role="dialog" aria-label="Ajustes"><h3>AJUSTES</h3>
    <h4>Voz de la locutora</h4><div class="seg" id="vSel">${[['voice','Dora (nueva)'],['voice_daniela','Daniela'],['off','Sin voz']].map(([v,l])=>`<button class="segb" data-v="${v}" aria-pressed="${(VOICE.on?VOICE.dir:'off')===v}">${l}</button>`).join('')}</div>
    <h4>Volumen</h4><label class="opt">Música <input type="range" id="vMus" min="0" max="100" value="${Math.round(AU.VOL.music*100)}"></label>
    <label class="opt">Efectos <input type="range" id="vSfx" min="0" max="100" value="${Math.round(AU.VOL.sfx*100)}"></label>
    <p>Música de Kevin MacLeod (incompetech.com), CC BY 4.0. Efectos de Kenney (CC0) y Little Robot Sound Factory (CC BY 3.0). Voz: Kokoro (Apache 2.0) y Piper.</p>
    <button class="closebtn">Listo</button></div>`;
  document.body.appendChild(o);
  o.querySelectorAll('#vSel .segb').forEach(b=>b.onclick=()=>{ const v=b.dataset.v; VOICE.on=v!=='off'; if(VOICE.on) VOICE.setDir(v); o.querySelectorAll('#vSel .segb').forEach(x=>x.setAttribute('aria-pressed',x===b)); if(VOICE.on) VOICE.say('wheel_win',{},true); });
  $('#vMus').oninput=e=>{ AU.VOL.music=e.target.value/100; AU.setDuck(AU.duck); };
  $('#vSfx').oninput=e=>{ AU.VOL.sfx=e.target.value/100; if(AU.ctx) AU.sfxBus.gain.value=AU.sfx?AU.VOL.sfx:0; AU.play('chips'); };
  o.querySelector('.closebtn').onclick=()=>o.remove(); }
function haptic(p){ try{ navigator.vibrate && navigator.vibrate(p); }catch(e){} }

/* =============== ARTE: relieve + baldosa =============== */
const DECO={};
function decorate(svg,machine){
  const inner=svg.replace(/^<svg viewBox="0 0 100 100">/,'').replace(/<\/svg>$/,'');
  if(!inner.trim()) return svg;
  const glass=['neon_seven','galaxy_coins','cosmic_cascade'].includes(machine);
  const tile=glass?'<rect x="3" y="3" width="94" height="94" rx="17" fill="url(#tile-neon)" stroke="rgba(176,77,255,.45)" stroke-width="1.5"/>':'';
  const gloss=glass?'<path d="M8 20Q8 8 20 8h60q12 0 12 12v14Q50 46 8 34z" fill="url(#gloss)"/>':'';
  return `<svg viewBox="0 0 100 100">${tile}<g class="fx" filter="url(#bevel)" transform="${glass?'translate(9 9) scale(.82)':''}">${inner}</g>${gloss}</svg>`;
}
/* Arte en imagen (generado por IA a partir de docs/art): reemplaza al vectorial cuando existe */
const IMG_ART={neon_seven:{seven:{},wild:{text:'WILD',sub:'x2'},wild3:{text:'WILD',sub:'x3'}}};
Object.entries(IMG_ART).forEach(([m,set])=>Object.keys(set).forEach(id=>{ const i=new Image(); i.decoding='async'; i.src=`art/${m}/${id}.webp`; }));
function art(id,m=M()){ const k=m+':'+id; if(DECO[k]) return DECO[k];
  const im=IMG_ART[m]&&IMG_ART[m][id];
  DECO[k]=im?`<div class="imgsym ${['neon_seven','galaxy_coins','cosmic_cascade'].includes(m)?'glass':''}"><img src="art/${m}/${id}.webp" alt="" draggable="false" decoding="async">${im.text?`<span class="symtxt">${im.text}<small>${im.sub||''}</small></span>`:''}</div>`
    :decorate(ART[m][id],m);
  return DECO[k]; }
function cellHTML(id){ return `<div class="cell" data-sym="${id}">${art(id)}</div>`; }

/* =============== LOBBY (apaisado) =============== */
function clockTxt(ms){ const s=Math.ceil(ms/1000); return [Math.floor(s/3600),Math.floor(s/60)%60,s%60].map(v=>String(v).padStart(2,'0')).join(':'); }
let lobbyTimer;
function renderLobby(){
  S.machine=null; clearInterval(lobbyTimer); AU.playMusic('lobby');
  const list=MACHINES.filter(m=>S.cat==='all'||m.cats.includes(S.cat));
  $('#app').innerHTML=`<section class="view lobby">
    <header class="ltop"><div class="brand"><div class="neon">NEON</div><div class="goldtxt">JACKPOT</div></div>
      <div class="center"><button class="bigbonus" id="wheelBtn"></button></div>
      ${balanceHTML()}${soundButtons()}</header>
    <nav class="rail" aria-label="Categorías">${CATS.map(([k,i,l])=>`<button class="cat" data-cat="${k}" aria-pressed="${S.cat===k}"><i>${i}</i>${l}</button>`).join('')}</nav>
    <section class="floor" id="floor"><div class="tiles">${list.map((m,i)=>tileHTML(m,i,i===0&&S.cat==='featured')).join('')}</div></section>
    <aside class="rright">
      <button class="event" id="evWheel"><span class="dot" id="wheelDot"></span><div class="mini"></div><b>Rueda de fichas</b><span id="evWheelTxt"></span></button>
      <div class="event"><b>Tu sesión</b><span class="num">${S.rounds}</span>tiradas<span class="num">${compact(S.best)}</span>mejor premio</div>
      <div class="event"><b>Bonus</b><span class="num">${S.bonuses}</span>activados</div>
    </aside>
    <footer class="lbottom">
      <button class="bbtn" id="bStats"><i>▤</i>Tu sesión</button><button class="bbtn" id="bAI"><i>◈</i>IA</button>
      <div class="hourly"><div class="t"><b id="hTitle"></b><div class="bar"><div id="hBar"></div></div></div><span class="clock" id="hClock"></span><button class="pill" id="hClaim">GIRAR</button></div>
      <span class="disclaimer">Fichas virtuales sin valor real. Acá no se apuesta plata ni se canjean premios. Prototipo.</span>
    </footer></section>`;
  document.querySelectorAll('.cat').forEach(b=>b.onclick=()=>{ AU.init(); AU.click(); S.cat=b.dataset.cat; renderLobby(); });
  document.querySelectorAll('.tile').forEach(t=>t.onclick=()=>{ AU.init(); AU.chips(); haptic(15); const m=MB[t.dataset.id];
    if(CONFIGS[m.id]) enterMachine(t,m.id); else toast(`${m.name} se está armando. ¡Ya viene, con el mismo motor!`); });
  $('#wheelBtn').onclick=chipWheel; $('#evWheel').onclick=chipWheel; $('#hClaim').onclick=chipWheel; $('#bStats').onclick=showStats; $('#bAI').onclick=showAI;
  const fl=$('#floor'); fl.addEventListener('wheel',e=>{ if(Math.abs(e.deltaY)>Math.abs(e.deltaX)&&matchMedia('(orientation:landscape)').matches){ fl.scrollLeft+=e.deltaY; e.preventDefault(); } },{passive:false});
  wireSound(); tickWheel(); lobbyTimer=setInterval(tickWheel,1000);
  if(!wheelLeft()&&!S.toldWheel&&S.introDone){ S.toldWheel=true; setTimeout(()=>HOST.react('wheel_ready','lobby'),900); }
  markRecommendation();
}
function tickWheel(){ const left=wheelLeft(), t=$('#hTitle'); if(!t) return clearInterval(lobbyTimer); const ready=!left;
  t.textContent=ready?'¡La rueda de fichas está lista!':'Rueda de fichas gratis · cada 2 horas'; $('#hClock').textContent=ready?'¡YA!':clockTxt(left);
  $('#hBar').style.width=(100*(1-left/WHEEL_MS))+'%'; $('#hClaim').disabled=!ready;
  $('#wheelBtn').innerHTML=ready?'¡GIRÁ LA RUEDA!<small>HASTA 10 PALOS EN FICHAS</small>':`RUEDA DE FICHAS<small>VUELVE EN ${clockTxt(left)}</small>`; $('#wheelBtn').disabled=!ready;
  $('#evWheelTxt').textContent=ready?'¡Lista!':clockTxt(left); $('#wheelDot').hidden=!ready; $('#evWheel').classList.toggle('ready',ready); }
function enterMachine(tile,id){ // efecto de "acercarse" a la máquina elegida
  const r=tile.getBoundingClientRect(), v=$('.view'); v.style.transformOrigin=`${r.left+r.width/2}px ${r.top+r.height/2}px`;
  v.classList.add('zoomin'); setTimeout(()=>location.hash=id.replace(/_/g,'-'),380); }
function tileHTML(m,i,featured){
  const playable=!!CONFIGS[m.id], a=playable?`<div class="art">${art(TILE_ART[m.id],m.id)}</div>`:`<div class="art glyph">${m.glyph}</div>`;
  return `<button class="tile ${featured?'featured':''} ${playable?'':'soon'}" data-id="${m.id}" style="--c0:${m.c[0]};--c1:${m.c[1]};--c2:${m.c[2]};animation-delay:${i*60}ms">
    <div class="rays"></div>${m.badge?`<div class="badge">${m.badge}</div>`:''}<div class="mech">${m.mech}</div>${a}
    <div class="name">${m.name}</div>${featured&&playable?'<div class="playbtn">¡JUGAR!</div>':''}
    <div class="maxwin">${playable?`HASTA ${compact(maxPrize(m.id))} FICHAS`:'YA VIENE'}</div></button>`;
}
async function chipWheel(){
  if(wheelLeft()) return; AU.init();
  const prizes=[500000,1000000,2000000,3000000,5000000,10000000], weights=[30,25,20,12,9,4];
  let r=rngInt(100), idx=0; for(;idx<prizes.length;idx++){ if(r<weights[idx]) break; r-=weights[idx]; }
  await spinWheel({title:'RUEDA DE FICHAS',labels:prizes.map(compact),index:idx,result:`+${fmt(prizes[idx])} fichas`});
  S.wheelAt=Date.now(); try{ localStorage.setItem('nj-wheel',S.wheelAt); }catch(e){}
  setBalance(S.balance+prizes[idx],true); coinShower(60); HOST.react('wheel_win','lobby'); renderLobby();
}
function showStats(){
  const o=document.createElement('div'); o.className='overlay';
  o.innerHTML=`<div class="sheet"><h3>TU SESIÓN</h3><div class="kpis"><div><b>${S.rounds}</b>Tiradas</div><div><b>${compact(S.bet)}</b>Apostado</div><div><b>${compact(S.won)}</b>Ganado</div><div><b>${compact(S.best)}</b>Mejor premio</div></div>
    <p>Retorno de tu sesión: <b>${S.bet?(100*S.won/S.bet).toLocaleString('es-AR',{maximumFractionDigits:1})+' %':'—'}</b>. Bonus activados: <b>${S.bonuses}</b>.</p><button class="closebtn">Cerrar</button></div>`;
  document.body.appendChild(o); o.querySelector('.closebtn').onclick=()=>o.remove();
}

/* =============== MÁQUINA =============== */
let reelEls=[];
function renderMachine(id){
  S.machine=id; S.auto=false; S.nudge=null; S.holdAvail=false; S.held=null; clearInterval(lobbyTimer); AU.playMusic(id);
  if(S.introDone) setTimeout(()=>HOST.react('enter','base'),700);
  if(S.betIdx[id]==null) S.betIdx[id]=2;
  const c=C(), mi=MI(), ways=isWays(), classic=!!c.holdNudge;
  const wilds=c.symbols.filter(s=>s.kind==='wild'&&s.multiplier>1);
  const chips=[...wilds.map(w=>`<span class="chip">WILD x${w.multiplier}</span>`)];
  if(c.freeSpins) chips.push(`<span class="chip" id="chipFs">GIROS GRATIS${c.freeSpins.multiplier>1?' x'+c.freeSpins.multiplier:''}</span>`);
  if(c.bonus) chips.push('<span class="chip">RUEDA x1000</span>');
  if(c.holdWin) chips.push(`<span class="chip">${c.holdWin.triggerCount} MONEDAS = BONUS</span><span class="chip">GRAND x${c.holdWin.grandMultiplier}</span>`);
  if(classic) chips.push('<span class="chip">RETENER</span><span class="chip">AVANCES</span>');
  if(ways) chips.push('<span class="chip wayscount" id="waysCount">FORMAS</span><span class="chip" id="chipMult" hidden>x1</span>');
  else chips.push('<span class="chip" id="chipLines"></span>');
  $('#app').innerHTML=`<section class="view machine">
    <header class="mbar"><button class="iconbtn" id="back" aria-label="Volver al lobby">‹</button><div class="title">${mi.logo}</div>${balanceHTML()}${soundButtons()}</header>
    <div class="stage" id="stage">
      <div class="cabinet ${mi.cab}" id="cab"><div class="bulbs"></div>
        <div class="status">${chips.join('')}</div>
        <div id="reelwrap">${ways?`<div class="ways" id="reels" style="grid-template-columns:repeat(${c.reels},auto)">${Array.from({length:c.reels},(_,r)=>`<div class="wcol" id="wcol${r}"></div>`).join('')}</div>`
          :`<div class="reels" id="reels" style="grid-template-columns:repeat(${c.reels},auto)">${Array.from({length:c.reels},(_,r)=>`<div class="reel" id="reel${r}"><div class="strip"></div></div>`).join('')}<svg id="lines"></svg></div>`}</div>
        ${classic?`<div class="reelbtns" id="reelbtns" style="grid-template-columns:repeat(${c.reels},var(--cw))"></div>`:''}
      </div>
      <div class="msg" id="msg">Dale, tocá <b>GIRAR</b>. Cada resultado sale del motor, sin vueltas.</div>
    </div>
    <footer class="controls">
      <div class="ctl"><small>${ways?'APUESTA':'APUESTA/LÍNEA'}</small><div class="stepper"><button class="step" id="betDown" aria-label="Bajar apuesta">−</button><div class="betval" id="bpl"></div><button class="step" id="betUp" aria-label="Subir apuesta">+</button></div></div>
      ${ways?'':`<div class="ctl"><small>LÍNEAS</small><div class="stepper"><button class="step" id="linDown" aria-label="Menos líneas">−</button><div class="betval" id="lin"></div><button class="step" id="linUp" aria-label="Más líneas">+</button></div></div>`}
      <div class="ctl winctl"><small>GANANCIA · APUESTA <span id="tb"></span></small><div class="amt" id="win">0</div><div class="x" id="winx"></div><div class="ledger" id="ledger"></div></div>
      <div class="tools"><button class="tool" id="auto" aria-pressed="false">AUTO</button><button class="tool" id="speed" aria-pressed="${S.speed>0}">${SPEEDS[S.speed].label}</button><button class="tool" id="maxbet">MÁX</button><button class="tool" id="info">PREMIOS</button></div>
      <button class="spin" id="spin">GIRAR<small id="spinSub"></small></button>
    </footer></section>`;
  sizeMachine();
  if(ways){ const e=E(); for(let r=0;r<c.reels;r++){ const h=3+Math.floor(Math.random()*3), s=e.base[r], st=Math.floor(Math.random()*s.length); renderCol(r,Array.from({length:h},(_,i)=>s[(st+i)%s.length]),true); } $('#waysCount').textContent='HASTA 117.649 FORMAS'; }
  else { reelEls=Array.from({length:c.reels},(_,r)=>$('#reel'+r)); const e=E(); reelEls.forEach((el,r)=>{ const s=e.base[r], st=Math.floor(Math.random()*s.length); setStrip(el,[0,1,2].map(i=>s[(st+i)%s.length])); }); }
  $('#back').onclick=()=>{ if(!S.busy&&!S.nudge){ S.auto=false; location.hash='lobby'; } };
  $('#spin').onclick=()=>{ AU.init(); if(S.auto){ setAuto(false,'Paraste el AUTO.'); return; } if(S.spinning){ slam(); return; } if(S.busy&&!S.nudge){ slam(); return; } doSpin(); };
  $('#betUp').onclick=()=>changeBet(1); $('#betDown').onclick=()=>changeBet(-1);
  if(!ways){ $('#linUp').onclick=()=>changeLines(1); $('#linDown').onclick=()=>changeLines(-1); }
  $('#auto').onclick=()=>{ AU.init(); if(S.auto){ setAuto(false,'Paraste el AUTO.'); return; } if(!S.busy) openAuto(); };
  $('#speed').onclick=e2=>{ if(S.spinning) return; S.speed=(S.speed+1)%SPEEDS.length; e2.currentTarget.textContent=SPEEDS[S.speed].label; e2.currentTarget.setAttribute('aria-pressed',S.speed>0); AU.click(); };
  $('#maxbet').onclick=()=>{ if(S.busy) return; if(!ways) S.lines[M()]=C().paylines.length; let i=levels().length-1; while(i>0&&levels()[i]*lines()>S.balance) i--; S.betIdx[M()]=i; AU.play('collide',{vol:.9}); updateControls(); };
  $('#info').onclick=showPaytable; wireSound();
  renderReelButtons(); updateLedger(); updateControls(); requestAnimationFrame(fitCabinet);
}
function sizeMachine(){
  const st=$('#stage'); if(!st||!M()) return; const c=C(), ways=isWays();
  const extra=30+(c.holdNudge?40:0); // chips + botones de rodillo
  const W=st.clientWidth-56, H=st.clientHeight-extra-60;
  const reels=$('#reels');
  if(ways){ const colH=Math.max(160,Math.min(H,W/c.reels*2.6)); const cw=Math.floor(Math.min((W-12-4*(c.reels-1))/c.reels,colH/2.1));
    reels.style.setProperty('--colh',Math.floor(colH)+'px'); reels.style.setProperty('--cw',cw+'px'); }
  else { const n=c.reels, wide=n<=3?1.3:1; const cell=Math.floor(Math.max(54,Math.min((W-12-5*(n-1))/(n*wide),H/3)));
    const host=$('#cab'); host.style.setProperty('--cell',cell+'px'); host.style.setProperty('--cw',Math.floor(cell*wide)+'px'); }
}
function fitCabinet(){ // escala el gabinete para que entre completo en el escenario
  const st=$('#stage'), cab=$('#cab'); if(!st||!cab) return; cab.style.transform='none';
  const portrait=matchMedia('(orientation:portrait)').matches;
  const s=Math.min(1,(st.clientWidth-12)/cab.offsetWidth,portrait?1:(st.clientHeight-28)/cab.offsetHeight);
  cab.style.transform=s<1?`scale(${s})`:'none'; }
addEventListener('resize',()=>{ if(M()&&!S.busy){ sizeMachine(); if(isWays()) relayoutWays(); fitCabinet(); } });
function setStrip(el,ids){ const s=el.querySelector('.strip'); s.style.transition='none'; s.style.transform='translateY(0)'; s.innerHTML=ids.map(cellHTML).join(''); }
function changeBet(d){ if(S.busy||S.nudge) return; S.betIdx[M()]=Math.max(0,Math.min(levels().length-1,(S.betIdx[M()]??2)+d)); AU.init(); AU.chips(); haptic(8); updateControls(); }
function changeLines(d){ if(S.busy||S.nudge) return; const st=MI().lineSteps, i=Math.max(0,st.indexOf(lines())); S.lines[M()]=st[Math.max(0,Math.min(st.length-1,i+d))]; AU.init(); AU.click(); haptic(8); updateControls(); previewLines(); }
function setAuto(on,why){ S.auto=on; if(!on){ S.autoCfg=null; if(why) toast(why); } $('#auto')?.setAttribute('aria-pressed',on); spinLabel(); updateControls(); }
function spinLabel(){ const sp=$('#spin'); if(!sp) return; sp.classList.toggle('auto',S.auto); sp.classList.toggle('slamable',S.spinning&&!S.auto);
  sp.firstChild.textContent=S.auto?'PARAR':S.spinning?'FRENAR':'GIRAR';
  const sub=$('#spinSub'); if(sub) sub.textContent=S.auto?(S.autoCfg?`QUEDAN ${S.autoCfg.left}`:'AUTO'):S.spinning?'TOCÁ':compact(totalBet()); }
/* Frenar: salta al resultado final ya resuelto (no cambia premios ni orden de eventos) */
const SPIN={finishers:[]};
function slam(){ if(S.slam) return; S.slam=true; SPIN.finishers.splice(0).forEach(f=>f()); document.querySelectorAll('#win').forEach(el=>el._skip=true); AU.play('stop_metal',{vol:.6}); haptic(15); spinLabel(); }
/* AUTO con confirmación, límite de tiradas y condiciones de parada (autoplay-system-designer) */
function openAuto(){
  const bet=totalBet(), o=document.createElement('div'); o.className='overlay';
  o.innerHTML=`<div class="sheet autosheet" role="dialog" aria-label="Juego automático"><h3>JUEGO AUTOMÁTICO</h3>
    <p>Elegí cuántas tiradas y cuándo frenar. Podés pararlo cuando quieras con <b>PARAR</b>.</p>
    <div class="seg" id="aSpins">${[10,25,50,100].map((n,i)=>`<button class="segb" data-n="${n}" aria-pressed="${i===1}">${n}</button>`).join('')}</div>
    <label class="opt"><input type="checkbox" id="aBonus" checked> Frenar cuando salga un bonus</label>
    <label class="opt"><input type="checkbox" id="aBig" checked> Frenar con un premio de x50 o más</label>
    <label class="opt">Frenar si el saldo baja más de <select id="aFloor"><option value="0.25">25 %</option><option value="0.5" selected>50 %</option><option value="0">sin límite</option></select></label>
    <p class="cost" id="aCost"></p>
    <div class="row"><button class="closebtn ghost" id="aCancel">Cancelar</button><button class="pill" id="aGo">EMPEZAR AUTO</button></div></div>`;
  document.body.appendChild(o); let n=25;
  const cost=()=>{ $('#aCost').innerHTML=`Apuesta por tirada: <b>${fmt(bet)}</b> · ${n} tiradas: hasta <b>${fmt(bet*n)}</b> fichas`; };
  o.querySelectorAll('.segb').forEach(b=>b.onclick=()=>{ n=+b.dataset.n; o.querySelectorAll('.segb').forEach(x=>x.setAttribute('aria-pressed',x===b)); cost(); AU.click(); }); cost();
  $('#aCancel').onclick=()=>o.remove();
  $('#aGo').onclick=()=>{ const f=+$('#aFloor').value; S.autoCfg={left:n,stopBonus:$('#aBonus').checked,stopBigX:$('#aBig').checked?50:null,floor:f?S.balance*(1-f):null};
    o.remove(); AU.chips(); setAuto(true); doSpin(); };
}
function autoNext(round,bet){
  if(!S.auto) return; const c=S.autoCfg; if(!c){ setAuto(false); return; }
  c.left--; const bonus=!!(round.wheel||round.hold||(round.free&&round.free.length)), x=round.total/bet;
  if(c.stopBonus&&bonus) return setAuto(false,'AUTO frenado: salió un bonus.');
  if(c.stopBigX&&x>=c.stopBigX) return setAuto(false,`AUTO frenado: premio de x${Math.floor(x)}.`);
  if(c.floor!=null&&S.balance<c.floor) return setAuto(false,'AUTO frenado: llegaste al límite de saldo que elegiste.');
  if(totalBet()>S.balance) return setAuto(false,'AUTO frenado: no alcanza el saldo para otra tirada.');
  if(c.left<=0) return setAuto(false,'AUTO terminado.');
  spinLabel(); setTimeout(()=>{ if(S.auto&&M()) doSpin(); },Math.max(120,450/SPEEDS[S.speed].k));
}
function updateControls(){
  if(!M()||!$('#bpl')) return; const ways=isWays(), lock=S.busy||S.auto||!!S.nudge;
  $('#bpl').textContent=compact(ways?totalBet():bpl()); $('#tb').textContent=fmt(totalBet()); spinLabel();
  if(!ways){ $('#lin').textContent=lines(); $('#chipLines').textContent=lines()+(lines()===1?' LÍNEA':' LÍNEAS'); }
  const tooMuch=totalBet()>S.balance;
  $("#spin").disabled=(tooMuch&&!S.auto&&!S.nudge&&!S.busy);
  ['betUp','betDown','linUp','linDown','maxbet'].forEach(k=>{ const b=$('#'+k); if(b) b.disabled=lock; }); const sb=$('#speed'); if(sb) sb.disabled=S.spinning;
  if(!lock){ $('#betUp').disabled=S.betIdx[M()]===levels().length-1; $('#betDown').disabled=S.betIdx[M()]===0;
    if(!ways){ const st=MI().lineSteps; $('#linUp').disabled=lines()===st.at(-1); $('#linDown').disabled=lines()===st[0]; } }
  if(tooMuch&&!S.busy) $('#msg').innerHTML='Esa apuesta supera tu saldo. <b>Bajala un toque</b> para seguir.';
}
function updateLedger(){ const el=$('#ledger'); if(!el) return;
  if(S.before==null){ el.innerHTML=`Saldo <b>${fmt(S.balance)}</b>`; return; }
  el.innerHTML=`Antes <b>${compact(S.before)}</b> → Después <b>${compact(S.after)}</b> <span class="${S.delta>=0?'up':'down'}">${S.delta>=0?'+':'−'}${compact(Math.abs(S.delta))}</span>`; }
function cellCenter(r,row){ const reels=$('#reels'), cab=$('#cab'), cell=parseFloat(getComputedStyle(cab).getPropertyValue('--cell')), cw=parseFloat(getComputedStyle(cab).getPropertyValue('--cw')); return [r*(cw+5)+cw/2,row*cell+cell/2]; }
function drawLines(wins,flash){ const svg=$('#lines'); if(!svg) return;
  svg.innerHTML=wins.map(w=>{ const pts=C().paylines[w.line].map((row,r)=>cellCenter(r,row).join(',')).join(' '), col=LINE_COLORS[w.line%LINE_COLORS.length];
    return `<polyline points="${pts}" fill="none" stroke="${col}" stroke-width="4" stroke-linejoin="round" stroke-linecap="round" opacity=".95" ${flash?'class="lineflash" stroke-dasharray="14 6"':''} style="filter:drop-shadow(0 0 6px ${col})"/>`; }).join(''); }
let pvT; function previewLines(){ drawLines(Array.from({length:lines()},(_,i)=>({line:i}))); clearTimeout(pvT); pvT=setTimeout(()=>{ if(!S.busy) drawLines([]); },900); }
function clearHighlights(){ document.querySelectorAll('.cell,.wcell').forEach(c=>c.classList.remove('win','dim','expand')); document.querySelectorAll('.cval').forEach(v=>v.remove()); drawLines([]); }

/* --- botones bajo los rodillos (máquina de bar) --- */
function renderReelButtons(){
  const host=$('#reelbtns'); if(!host) return; const n=C().reels;
  if(S.nudge){ const adv=S.nudge.advice;
    host.innerHTML=Array.from({length:n},(_,r)=>`<button class="rb ${adv&&adv.plan[r]>S.nudge.plan[r]?'suggest':''}" data-r="${r}" ${S.nudge.left?'':'disabled'}>▼ AVANZAR</button>`).join('');
    host.querySelectorAll('.rb').forEach(b=>b.onclick=()=>nudgeReel(+b.dataset.r)); }
  else if(S.holdAvail){ const sug=S.holdAdvice&&S.holdAdvice.held; host.innerHTML=Array.from({length:n},(_,r)=>`<button class="rb hold ${sug&&sug[r]?'suggest':''}" data-r="${r}" aria-pressed="${!!S.held[r]}">RETENER</button>`).join('');
    host.querySelectorAll('.rb').forEach(b=>b.onclick=()=>{ const r=+b.dataset.r; S.held[r]=!S.held[r]; b.setAttribute('aria-pressed',S.held[r]); reelEls[r].classList.toggle('held',S.held[r]); AU.click(); }); }
  else host.innerHTML=Array.from({length:n},()=>`<button class="rb hold" disabled>RETENER</button>`).join('');
}
function nudgeReel(r){
  const nd=S.nudge; if(!nd||!nd.left) return; nd.left--; nd.plan[r]++; AU.stop(r,3); haptic(10);
  const s=E().base[r], len=s.length, top=((nd.stops[r]-nd.plan[r])%len+len)%len, el=reelEls[r], strip=el.querySelector('.strip');
  const cell=parseFloat(getComputedStyle($('#cab')).getPropertyValue('--cell'));
  const ids=[0,1,2,3].map(i=>s[(top+i)%len]);
  strip.style.transition='none'; strip.innerHTML=ids.map(cellHTML).join(''); strip.style.transform=`translateY(${-cell}px)`; strip.getBoundingClientRect();
  strip.style.transition='transform .28s cubic-bezier(.3,1.4,.5,1)'; strip.style.transform='translateY(0)';
  setTimeout(()=>{ strip.style.transition='none'; strip.innerHTML=ids.slice(0,3).map(cellHTML).join(''); },300);
  $('#msg').innerHTML=`Avances restantes: <b>${nd.left}</b>. ${nd.left?'Tocá ▼ en el rodillo que quieras bajar, o GIRAR para terminar.':'¡Listo!'}`;
  renderReelButtons(); if(!nd.left) setTimeout(finishNudges,450);
}
async function autoNudge(){ // en AUTO se usa la sugerencia del asesor
  const adv=S.nudge&&S.nudge.advice; if(!adv){ setTimeout(finishNudges,500); return; }
  for(let r=0;r<adv.plan.length;r++) for(let k=0;k<adv.plan[r];k++){ await sleep(380); if(S.nudge&&S.nudge.left) nudgeReel(r); }
  if(S.nudge) setTimeout(finishNudges,450);
}
async function finishNudges(){
  const nd=S.nudge; if(!nd) return; S.nudge=null; renderReelButtons();
  const res=E().nudge(nd.plan), bet=res.totalBet;
  if(res.total>0){ await showWins(res.base,bet); const el=$('#win'); await animateNumber(el,0,res.total,700,()=>Math.random()<.3&&AU.coin());
    S.after+=res.total; S.delta+=res.total; S.won+=res.total; S.best=Math.max(S.best,res.total); setBalance(S.balance+res.total,true); updateLedger();
    if(res.total/bet>=10) await bigWin(res.total,bet,res.capped); }
  else $('#msg').innerHTML='Esta vez los avances no armaron premio.';
  updateControls(); if(S.auto&&S.autoCfg) autoNext({total:res.total},res.totalBet);
}

/* --- rodillos de líneas --- */
function spinReels(o,fast,held){
  const e=E(), strips=o.mode==='free'?e.free:e.base, n=strips.length, cell=parseFloat(getComputedStyle($('#cab')).getPropertyValue('--cell')), k=SPEEDS[S.speed].k*(fast?1.4:1);
  S.spinning=true; spinLabel(); let pending=reelEls.length;
  const kinds=Object.fromEntries(Object.entries(e.sym).map(([k,v])=>[k,v.kind]));
  const hot=!!(AI.call('anticipation',o.mode==='free'?'free':'base',{grid:o.grid,kinds})||{}).extendLast;
  return Promise.all(reelEls.map((el,r)=>new Promise(res=>{
    if(held&&held[r]){ if(--pending===0){ S.spinning=false; spinLabel(); } res(); return; }
    const s=strips[r], extra=(hot&&r===n-1&&!S.slam)?18:0, K=Math.round((14+r*5)/Math.sqrt(k))+extra, stop=o.stops[r];
    const ids=Array.from({length:K+3},(_,j)=>s[(stop+j)%s.length]);
    const strip=el.querySelector('.strip'); strip.style.transition='none'; strip.innerHTML=ids.map(cellHTML).join('');
    strip.style.transform=`translateY(${-K*cell}px)`; el.classList.add('blur'); strip.getBoundingClientRect();
    const dur=S.slam?120:reduced?60:Math.max(300,(760+r*230)/k)+(extra?900:0);
    if(extra) setTimeout(()=>{ if(!S.slam) AU.anticipate(); },dur-1200);
    strip.style.transition=`transform ${dur}ms cubic-bezier(.22,.1,.25,1.1)`; strip.style.transform='translateY(0)';
    let done=false; const finish=()=>{ if(done) return; done=true; clearTimeout(h); el.classList.remove('blur'); if(!S.slam||r===n-1) AU.stop(r,n); haptic(6); strip.style.transition='none'; strip.style.transform='translateY(0)'; strip.innerHTML=ids.slice(0,3).map(cellHTML).join(''); if(--pending===0){ S.spinning=false; SPIN.finishers.length=0; spinLabel(); } res(); };
    const h=setTimeout(finish,dur);
    SPIN.finishers.push(()=>{ clearTimeout(h); strip.style.transition='transform 110ms ease-out'; strip.style.transform='translateY(0)'; setTimeout(finish,120); });
  })));
}
function cellAt(r,row){ return reelEls[r].querySelectorAll('.cell')[row]; }
function labelCoins(coins,bet){ coins.forEach(c=>{ const el=cellAt(c.reel,c.row); if(!el) return; const v=document.createElement('span'); v.className='cval'+(c.label?' jp':''); v.textContent=c.label||compact(c.mult*bet); el.appendChild(v); }); }
async function showWins(o,bet,expandingId){
  const e=E(); if(o.coins&&o.coins.length) labelCoins(o.coins,bet);
  if(!o.wins.length && !o.scatterWin && !o.bonus && !o.fsAwarded && !o.expansion) return;
  const hit=new Set(); o.wins.forEach(w=>w.positions.forEach(([r,row])=>hit.add(r+':'+row)));
  o.grid.forEach((col,r)=>col.forEach((id,row)=>{ const k=e.kind(id); if((k==='scatter'&&o.fsAwarded)||(k==='bonus'&&o.bonus)) hit.add(r+':'+row); }));
  if(hit.size){ reelEls.forEach((el,r)=>el.querySelectorAll('.cell').forEach((c,row)=>{ const w=hit.has(r+':'+row); c.classList.add(w?'win':'dim'); if(w) sparkAt(c,o.total/bet); })); drawLines(o.wins,true); if(o.total>0) floatWin(o.total); }
  const best=[...o.wins].sort((a,b)=>b.amount-a.amount)[0], name=id=>e.sym[id]?e.sym[id].name:id, parts=[];
  if(best) parts.push(`Línea ${best.line+1}: <b>${best.count}× ${name(best.sym)}</b>${best.mult>1?` · <b style="color:var(--cyan)">x${best.mult}</b>`:''}${o.wins.length>1?` · +${o.wins.length-1} líneas`:''}`);
  if(o.fsAwarded) parts.push(`<b>${o.sc} ${name(Object.keys(e.sym).find(k=>e.kind(k)==='scatter'))}</b> → <b>${o.fsAwarded} giros gratis</b>`);
  if(o.bonus) parts.push(`<b>${o.bo} símbolos de rueda</b> → ¡rueda bonus!`);
  $('#msg').innerHTML=parts.join(' · ')||'&nbsp;';
  const x=o.total/bet;
  if(o.fsAwarded||o.bonus){ AU.shimmer(); haptic([30,40,30]); } else if(o.wins.length) AU.win(x>=10?3:x>=3?2:x>=1?1:0);
  if(best&&best.mult>=4) AU.laser();
  if(hit.size) await sleep(reduced?300:(x>=1||o.bonus||o.fsAwarded?1100:650));
  if(o.expansion){ // símbolo expansivo: cubre los rodillos y paga en todas las líneas
    const ex=o.expansion; drawLines([]); document.querySelectorAll('.cell').forEach(c=>c.classList.remove('win','dim'));
    AU.riser(.8); await sleep(500);
    for(const r of ex.reels){ const strip=reelEls[r].querySelector('.strip'); strip.innerHTML=[0,1,2].map(()=>cellHTML(ex.sym)).join(''); strip.querySelectorAll('.cell').forEach(c=>c.classList.add('expand')); AU.stop(r,5); haptic(20); await sleep(180); }
    drawLines(Array.from({length:lines()},(_,i)=>({line:i})),true);
    $('#msg').innerHTML=`¡<b>${name(ex.sym)}</b> se expande en ${ex.reels.length} rodillos y paga en las ${lines()} líneas! <b style="color:var(--gold)">+${fmt(ex.amount)}</b>`;
    AU.fanfare(); coinShower(30); await sleep(1500);
  }
}
async function doSpin(){
  if(S.busy||!M()) return; if(S.nudge){ finishNudges(); return; }
  if(isWays()) return doSpinWays();
  AU.init(); const bet=totalBet(); if(bet>S.balance){ setAuto(false); updateControls(); return; }
  S.busy=true; S.slam=false; updateControls(); clearHighlights();
  const held=(S.holdAvail&&S.held&&S.held.some(Boolean))?[...S.held]:null;
  const round=E().play(bpl(),lines(),held); // ronda atómica: en producción la resuelve el servidor
  S.holdAvail=false; S.held=null; S.holdAdvice=null; renderReelButtons();
  S.before=S.balance; setBalance(S.balance-bet);
  $('#ledger').innerHTML=`Apuesta <b class="down">−${fmt(bet)}</b>`; $('#win').textContent='0'; $('#winx').textContent=''; $('#msg').innerHTML='&nbsp;';
  AU.spin();
  let shown=0; const winEl=$('#win');
  const addWin=async amt=>{ if(!amt) return; const to=shown+amt; await animateNumber(winEl,shown,to,reduced?50:Math.min(1500,300+amt/bet*50),(v,k)=>{ if(Math.random()<.35) AU.coin(k); $('#winx').textContent='x'+(v/bet).toLocaleString('es-AR',{maximumFractionDigits:1}); }); shown=to; };
  await spinReels(round.base,false,held);
  reelEls.forEach(el=>el.classList.remove('held'));
  await showWins(round.base,bet); await addWin(round.base.total);
  if(round.wheel){ S.bonuses++; HOST.react('wheel','wheel'); const seg=C().bonus.segments, w=round.wheel;
    await spinWheel({title:'RUEDA BONUS',labels:seg.map(s=>'x'+s.multiplier),index:w.index,result:`x${w.mult} = ${fmt(w.amount)}`,auto:S.auto}); await addWin(w.amount); }
  if(round.hold){ S.bonuses++; HOST.react('holdwin','holdwin'); await playHoldWin(round.hold,bet,addWin); }
  if(round.free.length){ S.bonuses++;
    const cab=$('#cab'), c=C(), e=E(); AU.playMusic('bonus'); HOST.react('free','free');
    const ex=round.expanding;
    await banner(`${round.base.fsAwarded} GIROS GRATIS`,ex?`Símbolo expansivo: ${e.sym[ex].name}`:(c.freeSpins.multiplier>1?`Todos los premios x${c.freeSpins.multiplier}`:'¡A girar!'),ex?art(ex):null);
    cab.classList.add('fs'); const chip=$('#chipFs'); chip.classList.add('hot'); setBgMode('free'); S.inFree=true;
    let left=round.base.fsAwarded, fsWin=0;
    for(const [i,f] of round.free.entries()){
      left--; chip.textContent=`GRATIS ${i+1} · QUEDAN ${left}${ex?' · '+e.sym[ex].name.toUpperCase():''}`;
      clearHighlights(); AU.spin(); await spinReels(f,true); await showWins(f,bet,ex); await addWin(f.total); fsWin+=f.total;
      if(f.fsAwarded){ left+=f.fsAwarded; await banner(`+${f.fsAwarded} GIROS`,'¡Se reactivan los giros gratis!'); }
    }
    cab.classList.remove('fs'); chip.classList.remove('hot'); chip.textContent='GIROS GRATIS'+(c.freeSpins.multiplier>1?' x'+c.freeSpins.multiplier:''); setBgMode('base'); AU.playMusic(M()); S.inFree=false;
    $('#msg').innerHTML=`¡Se terminaron los giros gratis! Jugaste <b>${round.free.length}</b> y te llevaste <b>${fmt(fsWin)}</b>`;
    if(fsWin/bet<10) HOST.react('free_end','free');
  }
  if(round.capped) winEl.textContent=fmt(round.total);
  S.after=S.before-bet+round.total; S.delta=round.total-bet; S.rounds++; S.bet+=bet; S.won+=round.total; S.best=Math.max(S.best,round.total);
  afterRound(round,bet,'base');
  if(round.capped||round.total/bet>=10) await bigWin(round.total,bet,round.capped);
  else if(!round.total && !round.nudges) $('#msg').innerHTML=`Esta no salió. Apuesta: ${fmt(bet)}.`;
  setBalance(S.after,round.total>0); updateLedger();
  S.busy=false;
  if(round.nudges>0){ // AVANCES: el jugador baja rodillos y el motor evalúa el resultado
    const advice=AI.call('playAdvisor','nudge',{machine:M(),kind:'nudge'});
    S.nudge={left:round.nudges,plan:Array(C().reels).fill(0),stops:round.base.stops,advice}; AU.shimmer(); haptic([20,30,20]);
    const tip=advice&&advice.win>0?` <span class="tip">Sugerencia: ${advice.plan.map((k,r)=>k?`rodillo ${r+1} ×${k}`:'').filter(Boolean).join(', ')} (+${fmt(advice.win)})</span>`:' <span class="tip">Esta vez ningún avance arma premio.</span>';
    $('#msg').innerHTML=`¡Tenés <b>${round.nudges} AVANCE${round.nudges>1?'S':''}</b>! Tocá ▼ para bajar un rodillo.${tip}`; renderReelButtons(); updateControls(); HOST.react('nudge','nudge');
    if(S.auto) autoNudge(); S.slam=false; return; }
  if(round.holdOffered){ S.holdAvail=true; S.held=Array(C().reels).fill(false); AU.shimmer();
    S.holdAdvice=AI.call('playAdvisor','nudge',{machine:M(),kind:'hold'});
    const sug=S.holdAdvice&&S.holdAdvice.held; if(S.auto&&sug) S.held=[...sug];
    $('#msg').innerHTML=`¡Podés <b>RETENER</b>! Elegí los rodillos que se quedan quietos en la próxima tirada.${sug?` <span class="tip">Sugerencia: retené ${sug.map((h,r)=>h?r+1:0).filter(Boolean).join(' y ')}</span>`:' <span class="tip">Esta vez conviene girar todo.</span>'}`;
    renderReelButtons(); HOST.react('hold','nudge'); }
  updateControls();
  S.slam=false; spinLabel(); autoNext(round,bet);
}

function afterRound(round,bet,mode){
  const now=performance.now(); if(S.lastSpinAt&&now-S.lastSpinAt<5*60*1000) S.playedMs+=now-S.lastSpinAt; S.lastSpinAt=now;
  S.history.push({id:M(),bonus:!!(round.wheel||round.hold||(round.free&&round.free.length)),x:round.total/bet}); if(S.history.length>60) S.history.shift();
  const care=AI.call('sessionCare',mode,{playedMs:S.playedMs,lastNotice:S.careAt});
  if(care&&care.notify){ S.careAt=S.playedMs; toast(`Llevás ${care.minutes} minutos jugando. ¿Un cafecito y seguimos?`); }
}
function markRecommendation(){
  const rec=AI.call('recommender','lobby',{history:S.history,machines:MACHINES}); if(!rec||!S.history.length) return;
  const t=document.querySelector(`.tile[data-id="${rec.id}"]`); if(t&&!t.querySelector('.foryou')) t.insertAdjacentHTML('beforeend','<div class="foryou">PARA VOS</div>');
}
function showAI(){
  const rows=AI.summary().sort((a,b)=>a.key.localeCompare(b.key));
  const o=document.createElement('div'); o.className='overlay';
  o.innerHTML=`<div class="sheet"><h3>DIAGNÓSTICO DE IA</h3><p>La IA sólo decide presentación y sugerencias; los premios los resuelve el motor antes de consultarla.</p>
    <table><tr><td><b>Sistema:modo</b></td><td class="n">Llamadas</td><td class="n">Respaldo</td><td class="n">p50</td><td class="n">p95</td></tr>
    ${rows.map(r=>`<tr><td>${r.key}</td><td class="n">${r.n}</td><td class="n">${(100*r.fallbackRate).toFixed(0)} %</td><td class="n">${r.p50.toFixed(1)} ms</td><td class="n">${r.p95.toFixed(1)} ms</td></tr>`).join('')||'<tr><td>Todavía no hay llamadas.</td></tr>'}</table>
    <p>Últimos eventos: ${AI.log.slice(-8).map(e=>`${e.type} ${e.systemId||''}${e.audit?' · '+e.audit:''}`).join(' | ')||'—'}</p><button class="closebtn">Cerrar</button></div>`;
  document.body.appendChild(o); o.querySelector('.closebtn').onclick=()=>o.remove();
}

/* --- bonus de monedas --- */
async function playHoldWin(hold,bet,addWin){
  const c=C(), hw=c.holdWin, n=c.reels, rows=c.rows, coinArt=art(hw.coinSymbol);
  await banner('¡BONUS DE MONEDAS!',`${hw.respins} re-giros · cada moneda nueva los vuelve a cargar`);
  AU.playMusic('bonus'); setBgMode('free');
  const wrap=$('#reelwrap'), old=wrap.innerHTML;
  wrap.innerHTML=`<div class="featurebar"><span class="respins" id="resp">RE-GIROS ${Array.from({length:hw.respins},()=>'<i class="on"></i>').join('')}</span><span id="hwsum">0</span></div>
    <div class="hw" id="hw" style="grid-template-columns:repeat(${n},var(--cw))">${Array.from({length:n*rows},(_,i)=>{ const r=i%n,row=Math.floor(i/n); return `<div class="hwc" id="hw${r}_${row}"></div>`; }).join('')}</div>`;
  let sum=0;
  const place=(cn,isNew)=>{ const el=$(`#hw${cn.reel}_${cn.row}`); el.classList.remove('spin'); el.innerHTML=coinArt+`<span class="cval${cn.label?' jp':''}">${cn.label||compact(cn.mult*bet)}</span>`; if(isNew){ el.classList.add('new'); AU.chipLay(); AU.play('coin',{vol:.7}); if(cn.label) AU.shimmer(); haptic(25); } sum+=cn.mult*bet; $('#hwsum').textContent=fmt(sum); };
  const setLeft=k=>{ $('#resp').innerHTML='RE-GIROS '+Array.from({length:hw.respins},(_,i)=>`<i class="${i<k?'on':''}"></i>`).join(''); };
  fitCabinet(); hold.initial.forEach(cn=>place(cn,false)); await sleep(900);
  for(const st of hold.steps){
    const empties=[...document.querySelectorAll('.hwc')].filter(el=>!el.innerHTML); empties.forEach(el=>el.classList.add('spin')); AU.spin();
    await sleep(reduced?100:750); empties.forEach(el=>el.classList.remove('spin'));
    for(const cn of st.newCoins){ place(cn,true); await sleep(220); }
    setLeft(st.left); if(st.newCoins.length) AU.play('bell',{vol:.45,rate:1.2}); await sleep(st.newCoins.length?650:450);
  }
  if(hold.grand){ HOST.react('grand','holdwin'); await banner('¡GRAND!',`¡Pantalla llena! +x${hw.grandMultiplier} tu apuesta`); }
  $('#msg').innerHTML=`Bonus de monedas: <b>${hold.initial.length+hold.steps.reduce((a,s)=>a+s.newCoins.length,0)} monedas</b>${hold.grand?' + GRAND':''} = <b style="color:var(--gold)">${fmt(hold.amount)}</b>`;
  await addWin(hold.amount); await sleep(900);
  wrap.innerHTML=old; reelEls=Array.from({length:n},(_,r)=>$('#reel'+r)); sizeMachine(); fitCabinet();
  AU.playMusic(M()); setBgMode('base');
}

/* =============== FORMAS + CASCADAS =============== */
function renderCol(r,ids,instant,newCount=ids.length){
  const col=$('#wcol'+r), H=col.clientHeight||parseFloat(getComputedStyle($('#reels')).getPropertyValue('--colh')), ch=H/ids.length;
  col.innerHTML=ids.map((id,i)=>`<div class="wcell" data-i="${i}" style="height:${ch}px;top:${instant||i>=newCount?i*ch:(i-newCount)*ch-H*.4}px">${art(id)}</div>`).join('');
  col._ids=ids;
  if(!instant){ col.getBoundingClientRect(); col.querySelectorAll('.wcell').forEach((el,i)=>{ el.style.transitionDelay=(i<newCount?(newCount-1-i)*40:0)+'ms'; el.style.top=(i*ch)+'px'; }); }
}
function relayoutWays(){ for(let r=0;r<C().reels;r++){ const col=$('#wcol'+r); if(col&&col._ids) renderCol(r,col._ids,true); } }
async function dropGrid(grid){ for(let r=0;r<grid.length;r++){ renderCol(r,grid[r],false); AU.stop(r,grid.length); await sleep(reduced?10:90); } await sleep(reduced?50:420); }
async function tumble(prev,next,wins){
  const remove=new Set(wins.flatMap(w=>w.positions.map(([r,i])=>r+':'+i)));
  document.querySelectorAll('.wcell.win').forEach(el=>el.classList.add('pop')); AU.gems(); await sleep(reduced?50:330);
  for(let r=0;r<next.length;r++){
    const col=$('#wcol'+r), H=col.clientHeight, ch=H/next[r].length, keep=[];
    [...col.children].forEach((el,i)=>{ if(remove.has(r+':'+i)) el.remove(); else keep.push(el); });
    const k=next[r].length-keep.length;
    keep.forEach((el,j)=>{ el.classList.remove('win','dim'); el.style.transitionDelay='0ms'; el.dataset.i=k+j; el.style.top=((k+j)*ch)+'px'; });
    for(let j=k-1;j>=0;j--){ const el=document.createElement('div'); el.className='wcell'; el.style.height=ch+'px'; el.style.top=((j-k)*ch-20)+'px'; el.innerHTML=art(next[r][j]); col.prepend(el); }
    col.getBoundingClientRect(); [...col.children].forEach((el,i)=>{ if(i<k){ el.style.transitionDelay=((k-1-i)*45)+'ms'; el.style.top=(i*ch)+'px'; } });
    col._ids=next[r];
  }
  await sleep(reduced?50:480);
}
function markWays(wins){ const hit=new Set(wins.flatMap(w=>w.positions.map(([r,i])=>r+':'+i)));
  for(let r=0;r<C().reels;r++) [...$('#wcol'+r).children].forEach((el,i)=>{ const w=hit.has(r+':'+i); el.classList.add(w?'win':'dim'); if(w) sparkAt(el,1); }); }
async function playWaysSpin(sp,bet,addWin,fs){
  const e=E(), name=id=>e.sym[id].name;
  $('#waysCount').textContent=`${fmt(sp.ways)} FORMAS`; AU.spin();
  await dropGrid(sp.cascades[0].grid);
  if(sp.fsAwarded){ const sc=new Set(); sp.cascades[0].grid.forEach((col,r)=>col.forEach((id,i)=>{ if(e.kind(id)==='scatter') sc.add(r+':'+i); }));
    for(let r=0;r<C().reels;r++) [...$('#wcol'+r).children].forEach((el,i)=>{ if(sc.has(r+':'+i)) el.classList.add('win'); }); AU.shimmer(); await sleep(900); document.querySelectorAll('.wcell').forEach(el=>el.classList.remove('win')); }
  for(let i=0;i<sp.cascades.length-1;i++){
    const cs=sp.cascades[i]; if(!cs.wins.length) break;
    if(fs){ const m=$('#chipMult'); m.hidden=false; m.textContent='x'+cs.mult; m.classList.add('hot'); }
    markWays(cs.wins); const best=[...cs.wins].sort((a,b)=>b.amount-a.amount)[0];
    $('#msg').innerHTML=`${i?`Cascada ${i+1}: `:''}<b>${name(best.sym)}</b> en ${best.reels} rodillos · ${fmt(best.ways)} formas${cs.mult>1?` · <b style="color:var(--cyan)">x${cs.mult}</b>`:''}${cs.wins.length>1?` · +${cs.wins.length-1} símbolos`:''}`;
    floatWin(cs.total); AU.win(cs.total/bet>=10?3:cs.total/bet>=3?2:cs.total/bet>=1?1:0); AU.play('chime',{vol:.4,rate:1+i*.08}); haptic(15); await addWin(cs.total); await sleep(reduced?100:450);
    await tumble(cs.grid,sp.cascades[i+1].grid,cs.wins);
  }
}
async function doSpinWays(){
  AU.init(); const bet=totalBet(); if(bet>S.balance){ setAuto(false); updateControls(); return; }
  S.busy=true; S.slam=false; updateControls(); clearHighlights(); $('#chipMult').hidden=true;
  const round=E().play(bpl(),lines(),null);
  S.before=S.balance; setBalance(S.balance-bet);
  $('#ledger').innerHTML=`Apuesta <b class="down">−${fmt(bet)}</b>`; $('#win').textContent='0'; $('#winx').textContent=''; $('#msg').innerHTML='&nbsp;';
  let shown=0; const winEl=$('#win');
  const addWin=async amt=>{ if(!amt) return; const to=shown+amt; await animateNumber(winEl,shown,to,reduced?50:Math.min(1300,300+amt/bet*50),(v,k)=>{ if(Math.random()<.35) AU.coin(k); $('#winx').textContent='x'+(v/bet).toLocaleString('es-AR',{maximumFractionDigits:1}); }); shown=to; };
  await playWaysSpin(round.base,bet,addWin,false);
  if(round.free.length){ S.bonuses++; const cab=$('#cab'), chip=$('#chipFs'); AU.playMusic('bonus'); HOST.react('free','free');
    await banner(`¡${round.base.fsAwarded} GIROS GRATIS!`,'El multiplicador sube con cada cascada'); cab.classList.add('fs'); chip.classList.add('hot'); setBgMode('free');
    let left=round.base.fsAwarded, fsWin=0;
    for(const [i,f] of round.free.entries()){ left--; chip.textContent=`GRATIS ${i+1} · QUEDAN ${left}`; await playWaysSpin(f,bet,addWin,true); fsWin+=f.total;
      if(f.fsAwarded){ left+=f.fsAwarded; await banner(`+${f.fsAwarded} GIROS`,'¡Se reactivan los giros gratis!'); } }
    cab.classList.remove('fs'); chip.classList.remove('hot'); chip.textContent='GIROS GRATIS'; $('#chipMult').hidden=true; setBgMode('base'); AU.playMusic(M());
    $('#msg').innerHTML=`¡Se terminaron los giros gratis! Jugaste <b>${round.free.length}</b> y te llevaste <b>${fmt(fsWin)}</b>`; if(fsWin/bet<10) HOST.react('free_end','free'); }
  if(round.capped) winEl.textContent=fmt(round.total);
  S.after=S.before-bet+round.total; S.delta=round.total-bet; S.rounds++; S.bet+=bet; S.won+=round.total; S.best=Math.max(S.best,round.total);
  afterRound(round,bet,'cascade');
  if(round.capped||round.total/bet>=10) await bigWin(round.total,bet,round.capped); else if(!round.total) $('#msg').innerHTML=`Esta no salió. Apuesta: ${fmt(bet)}.`;
  setBalance(S.after,round.total>0); updateLedger(); S.busy=false; updateControls();
  S.slam=false; spinLabel(); autoNext(round,bet);
}

/* =============== OVERLAYS =============== */
function banner(title,sub,symSvg){ return new Promise(res=>{ title=title.startsWith('¡')||title.startsWith('+')?title:`¡${title}!`; const o=document.createElement('div'); o.className='overlay'; o.innerHTML=`<div class="bigwin">${symSvg?`<div class="sym">${symSvg}</div>`:''}<div class="neon">${title}</div><p>${sub}</p></div>`;
  document.body.appendChild(o); AU.riser(1); AU.shimmer(); haptic([40,60,40]); setTimeout(()=>{ o.remove(); res(); },reduced?400:(S.turbo?1000:(symSvg?2400:1700))); }); }
const TIERS=[[10,'¡PEGASTE!'],[30,'¡QUÉ GOLAZO!'],[100,'¡ESTÁS ON FIRE!'],[500,'¡HISTÓRICO!']];
function bigWin(amount,bet,capped){
  return new Promise(res=>{
    const finalX=amount/bet, finalTier=TIERS.filter(t=>finalX>=t[0]).length-1;
    const o=document.createElement('div'); o.className='overlay';
    o.innerHTML=`<div class="bigwin"><div class="neon" id="bwT">${TIERS[0][1]}</div><div class="goldtxt goldnum" id="bw">0</div><p id="bwX">x0</p><button class="pill" id="bwok">¡A COBRAR!</button></div>`;
    document.body.appendChild(o); $('.view').classList.add('shake'); setTimeout(()=>$('.view')?.classList.remove('shake'),500);
    AU.riser(); setTimeout(()=>AU.fanfare(),300); coinShower(40); haptic([60,40,120]);
    HOST.react('win',isWays()?'cascade':(S.inFree?'free':'base'),{x:capped?1000:finalX});
    let tier=0; const el=o.querySelector('#bw'); const dur=reduced?60:(S.auto||S.turbo?1600:2200+finalTier*1100);
    animateNumber(el,0,amount,dur,v=>{ const x=v/bet; o.querySelector('#bwX').textContent='x'+x.toLocaleString('es-AR',{maximumFractionDigits:1})+' tu apuesta';
      if(Math.random()<.4) AU.coin(Math.min(1,x/finalX));
      const t=TIERS.filter(tt=>x>=tt[0]).length-1; if(t>tier){ tier=t; const T=o.querySelector('#bwT'); T.textContent=TIERS[t][1]; T.classList.remove('up'); void T.offsetWidth; T.classList.add('up'); AU.fanfare(); coinShower(50+t*30); haptic(80); } })
      .then(()=>{ if(capped){ o.querySelector('#bwT').textContent='¡LA ROMPISTE!'; o.querySelector('#bwX').textContent=`Premio máximo: x${C().maxWinMultiplier} tu apuesta`; } });
    let closed=false; const close=()=>{ if(closed) return; if(el.textContent!==fmt(amount)){ el._skip=true; return; } closed=true; o.remove(); res(); };
    o.querySelector('#bwok').onclick=close; setTimeout(()=>{ if(!closed){ el._skip=true; setTimeout(close,600);} },dur+(S.auto?900:3500));
  });
}
function spinWheel({title,labels,index,result,auto}){
  return new Promise(res=>{
    const o=document.createElement('div'); o.className='overlay';
    o.innerHTML=`<div class="wheelwrap"><div class="neon" style="font-size:24px">${title}</div><div class="wheelbox"><canvas width="720" height="720"></canvas><div class="pointer"></div></div><button class="pill" id="wgo">¡GIRALA!</button></div>`;
    document.body.appendChild(o); AU.shimmer();
    const cv=o.querySelector('canvas'), ctx=cv.getContext('2d'), n=labels.length, seg=2*Math.PI/n, cols=['#3a0b5c','#0b2a5a','#5a0a2a','#10203f','#2b0d4f','#063a3a'];
    let lights=0;
    const draw=rot=>{ ctx.clearRect(0,0,720,720); ctx.save(); ctx.translate(360,360);
      ctx.beginPath(); ctx.arc(0,0,356,0,7); ctx.fillStyle='#1a0d00'; ctx.fill(); ctx.lineWidth=8; ctx.strokeStyle='#ffc94d'; ctx.stroke();
      for(let i=0;i<24;i++){ const a=i/24*2*Math.PI; ctx.beginPath(); ctx.arc(Math.cos(a)*346,Math.sin(a)*346,7,0,7); ctx.fillStyle=(i+lights)%2?'#fff4c2':'#7a5a10'; ctx.shadowColor='#ffc94d'; ctx.shadowBlur=(i+lights)%2?14:0; ctx.fill(); }
      ctx.shadowBlur=0; ctx.rotate(rot);
      for(let i=0;i<n;i++){ ctx.beginPath(); ctx.moveTo(0,0); ctx.arc(0,0,330,i*seg,(i+1)*seg); ctx.closePath(); ctx.fillStyle=cols[i%cols.length]; ctx.fill(); ctx.strokeStyle='#ffc94d'; ctx.lineWidth=3; ctx.stroke();
        ctx.save(); ctx.rotate(i*seg+seg/2); ctx.textAlign='right'; const big=i>=n-3; ctx.fillStyle=big?'#ffc94d':'#fff'; ctx.font=`bold ${big?42:36}px "Chakra Petch", monospace`; ctx.fillText(labels[i],310,13); ctx.restore(); }
      ctx.beginPath(); ctx.arc(0,0,62,0,7); const g=ctx.createRadialGradient(-15,-15,5,0,0,62); g.addColorStop(0,'#ffd1f3'); g.addColorStop(1,'#ff3dcb'); ctx.fillStyle=g; ctx.fill(); ctx.lineWidth=6; ctx.strokeStyle='#ffc94d'; ctx.stroke(); ctx.restore(); };
    const target=-Math.PI/2-(index+.5)*seg+(Math.random()-.5)*seg*.6; let idleRot=0, spinning=false;
    const idle=()=>{ if(spinning||!o.isConnected) return; idleRot+=.004; lights=Math.floor(performance.now()/300)%2; draw(idleRot); requestAnimationFrame(idle); }; idle();
    const go=()=>{ if(spinning) return; spinning=true; o.querySelector('#wgo').disabled=true; AU.riser(1.2); haptic(30);
      const start=idleRot, final=target-2*Math.PI*8, t0=performance.now(), D=reduced?100:(S.turbo?2600:4600); let last=-1;
      const step=t=>{ const k=Math.min(1,(t-t0)/D), ease=1-Math.pow(1-k,4), rot=start+(final-start)*ease; lights=Math.floor(t/90)%2; draw(rot);
        const s=Math.floor((((-rot-Math.PI/2)%(2*Math.PI))+2*Math.PI)%(2*Math.PI)/seg); if(s!==last){ last=s; AU.tick(); }
        if(k<1) requestAnimationFrame(step); else { o.querySelector('#wgo').outerHTML=`<span class="goldtxt goldnum" style="font-size:30px">${result}</span>`; AU.fanfare(); coinShower(70); haptic([80,50,120]);
          const blink=setInterval(()=>{ lights^=1; draw(rot); },160); setTimeout(()=>{ clearInterval(blink); o.remove(); res(); },S.turbo?1300:2200); } };
      requestAnimationFrame(step); };
    o.querySelector('#wgo').onclick=go; if(auto) setTimeout(go,700);
  });
}
function showPaytable(){
  const c=C(), e=E(), id=M(), ways=isWays(), regs=c.symbols.filter(s=>s.kind==='regular'&&c.pays[s.id]);
  const counts=[...new Set(Object.values(c.pays).flatMap(p=>Object.keys(p).map(Number)))].sort((a,b)=>a-b);
  const k=STATS[id]||{}, unit=ways?`fichas (1 ficha = apuesta ÷ ${c.ways.betMultiplier}) por forma`:`apuesta por línea (${compact(bpl())})`;
  const W=c.bonus?c.bonus.segments:[], WW=W.reduce((a,s)=>a+s.weight,0), pct=(w,t)=>(100*w/t).toLocaleString('es-AR',{maximumFractionDigits:1})+' %';
  const scat=c.symbols.find(s=>s.kind==='scatter');
  const parts=[];
  c.symbols.filter(s=>s.kind==='wild').forEach(w=>parts.push(`<p><b>${w.name}</b>: sustituye símbolos regulares${w.multiplier>1?` y multiplica x${w.multiplier} (varios se multiplican entre sí)`:''}.</p>`));
  (c.groupPays||[]).forEach(g=>parts.push(`<p><b>${g.name}</b>: ${Object.entries(g.pays).map(([n,p])=>`${n}× ${p}`).join(' · ')}.</p>`));
  if(ways) parts.push(`<p><b>Formas</b>: cada rodillo muestra de ${c.ways.minRows} a ${c.ways.maxRows} símbolos. Un símbolo paga si aparece en rodillos consecutivos desde la izquierda; las formas se multiplican (hasta 117.649). <b>Cascadas</b>: los ganadores desaparecen y caen símbolos nuevos de la misma tira.</p>`);
  if(c.freeSpins&&scat) parts.push(`<p><b>${scat.name}</b>: ${Object.entries(c.freeSpins.awards).map(([n,v])=>`${n} → ${v} giros`).join(' · ')}${c.freeSpins.retrigger?`; durante los giros, ${Object.keys(c.freeSpins.retrigger)[0]} o más dan +${Object.values(c.freeSpins.retrigger)[0]}`:''}.${ways?' Se cuentan en la grilla inicial de cada giro. En los giros gratis el multiplicador sube +1 con cada cascada del giro.':''}${c.freeSpins.multiplier>1?` Premios x${c.freeSpins.multiplier}.`:''}</p>`);
  if(c.freeSpins&&c.freeSpins.expanding){ const ex=c.freeSpins.expanding, tw=ex.reduce((a,x)=>a+x.weight,0); parts.push(`<p><b>Símbolo expansivo</b>: al empezar los giros gratis se elige uno (${ex.map(x=>`${e.sym[x.id].name} ${pct(x.weight,tw)}`).join(' · ')}). Si aparece en suficientes rodillos, los cubre enteros y paga en todas las líneas aunque no estén juntos.</p>`); }
  if(c.bonus) parts.push(`<p><b>Rueda bonus</b> (${c.bonus.triggerCount} símbolos): ${W.map(s=>`x${s.multiplier} (${pct(s.weight,WW)})`).join(' · ')}.</p>`);
  if(c.holdWin){ const h=c.holdWin, tw=h.values.reduce((a,v)=>a+v.weight,0); parts.push(`<p><b>Bonus de monedas</b>: ${h.triggerCount} o más monedas activan ${h.respins} re-giros. Las monedas quedan fijas; cada moneda nueva reinicia los re-giros. En cada re-giro, cada casilla libre tiene ${pct(h.landChancePer10000,10000)} de recibir una moneda. Valores: ${h.values.map(v=>`${v.label?v.label+' ':''}x${v.multiplier} (${pct(v.weight,tw)})`).join(' · ')}. <b>GRAND</b>: llenar las ${c.reels*c.rows} casillas suma x${h.grandMultiplier}.</p>`); }
  if(c.holdNudge){ const h=c.holdNudge; parts.push(`<p><b>AVANCES</b>: tras una jugada sin premio, ${pct(h.nudgeChancePer1000,1000)} de recibir ${h.nudges.map(x=>x.count).join(', ')} avances para bajar rodillos de a una posición. <b>RETENER</b>: si no hubo avances, ${pct(h.holdChancePer1000,1000)} de poder retener rodillos en la próxima jugada (los retenidos no giran).</p>`); }
  const o=document.createElement('div'); o.className='overlay';
  o.innerHTML=`<div class="sheet" role="dialog" aria-label="Tabla de premios"><h3>TABLA DE PREMIOS · ${MI().name}</h3>
    <h4>Sobre el juego</h4><p>${MI().about||''}</p>
    <h4>Pagos por símbolo</h4><p>Los pagos están en múltiplos de la ${unit}${ways?'':', de izquierda a derecha'}.</p>
    <table>${regs.map(s=>`<tr><td class="sym">${art(s.id)}</td><td>${s.name}</td>${counts.map(n=>`<td class="n">${c.pays[s.id][n]?`${n}× ${c.pays[s.id][n]}`:''}</td>`).join('')}</tr>`).join('')}</table>
    <h4>Símbolos especiales y funciones</h4>${parts.join('')}
    <h4>Cómo se gana</h4><p>${ways?'Por formas: el mismo símbolo en rodillos seguidos desde el primero, en cualquier fila.':`Por líneas: ${c.paylines.length} líneas configurables; se paga el premio más alto de cada línea.`} Si una ronda llega al tope, termina y se paga el máximo.</p>
    <p>Premio máximo por ronda: <b style="color:var(--gold)">x${c.maxWinMultiplier}</b> la apuesta total.</p>
    <div class="kpis"><div><b>${k.rtp||'—'}</b>RTP (20 M rondas)</div><div><b>${k.hit||'—'}</b>Rondas con premio</div><div><b>${k.bonus||'—'}</b>Algún bonus</div><div><b>${k.big||'—'}</b>Premio x100+</div></div>
    ${c.holdNudge?'<p>Ojo: el RTP de esta máquina supone usar bien los avances y la retención (el asesor te muestra la mejor jugada).</p>':''}
    <h4>Avisos</h4><p>Fichas virtuales sin valor real: no se compran con plata ni se canjean. El RTP es teórico y surge de simulaciones de 20 millones de rondas; en una sesión corta el resultado puede ser muy distinto.</p>
    <button class="closebtn" id="ptc">Cerrar</button></div>`;
  document.body.appendChild(o); o.querySelector('#ptc').onclick=()=>o.remove(); o.addEventListener('click',ev=>{ if(ev.target===o) o.remove(); });
}

/* =============== FONDO: sala de casino real, fuera de foco (bokeh) + lluvia de fichas =============== */
const bg=$('#bg'), b=bg.getContext('2d'), fx=$('#fx'), f=fx.getContext('2d'); let coins=[], bgMode='base', modeK=0, room=null, bokeh=[];
function seeded(n){ let x=Math.sin(n*9301+49297)*233280; return x-Math.floor(x); }
function buildRoom(W,H){ // se dibuja una vez: máquinas, techo, alfombra; luego se desenfoca como una foto con poca profundidad de campo
  const c=document.createElement('canvas'); c.width=W; c.height=H; const x=c.getContext('2d');
  const g=x.createLinearGradient(0,0,0,H); g.addColorStop(0,'#07060f'); g.addColorStop(.45,'#120a1e'); g.addColorStop(.62,'#1a0c18'); g.addColorStop(1,'#0a0510'); x.fillStyle=g; x.fillRect(0,0,W,H);
  // luces de techo
  for(let i=0;i<14;i++){ const lx=seeded(i)*W, ly=H*(.04+seeded(i+40)*.12), r=12+seeded(i+80)*26; const rg=x.createRadialGradient(lx,ly,0,lx,ly,r*4); rg.addColorStop(0,'rgba(255,230,180,.9)'); rg.addColorStop(.2,'rgba(255,190,110,.35)'); rg.addColorStop(1,'transparent'); x.fillStyle=rg; x.fillRect(lx-r*4,ly-r*4,r*8,r*8); }
  // franjas de neón del techo
  [['#ff2e7a',.16],['#3df2ff',.2],['#ff9a2e',.24]].forEach(([col,yy],k)=>{ x.strokeStyle=col; x.lineWidth=5; x.shadowColor=col; x.shadowBlur=24; x.beginPath(); x.moveTo(-20,H*yy+k*8); x.quadraticCurveTo(W*.5,H*(yy-.06),W+20,H*yy+k*12); x.stroke(); }); x.shadowBlur=0;
  // filas de tragamonedas en perspectiva (fondo → frente)
  const rows=[{y:.42,h:.16,w:.045,n:26,a:.55},{y:.47,h:.22,w:.065,n:18,a:.75},{y:.53,h:.3,w:.095,n:12,a:.95}];
  const pal=['#ff3b5c','#ffb02e','#3df2ff','#b04dff','#2ee68a','#ff6ad5','#4d8bff','#ffe23d'];
  rows.forEach((row,ri)=>{ for(let i=0;i<row.n;i++){ const mw=W*row.w, mh=H*row.h, mx=(i/(row.n-1))*(W+mw)-mw*.5+(ri%2?mw*.4:0), my=H*row.y-mh*.5;
    const col=pal[Math.floor(seeded(i*7+ri*31)*pal.length)];
    x.globalAlpha=row.a; x.fillStyle='#120a14'; x.fillRect(mx,my,mw*.92,mh);                              // gabinete
    const sg=x.createLinearGradient(mx,my,mx,my+mh*.5); sg.addColorStop(0,col); sg.addColorStop(1,'#1a0a2a'); x.fillStyle=sg; x.fillRect(mx+mw*.1,my+mh*.12,mw*.72,mh*.34); // pantalla
    x.fillStyle=pal[(Math.floor(seeded(i+ri*13)*8)+3)%8]; x.fillRect(mx+mw*.06,my,mw*.8,mh*.07);            // marquesina
    x.fillStyle='rgba(255,220,150,.5)'; x.fillRect(mx+mw*.15,my+mh*.6,mw*.62,mh*.05); }});                  // botonera
  x.globalAlpha=1;
  // alfombra de casino con dibujo
  const fy=H*.68; const fg=x.createLinearGradient(0,fy,0,H); fg.addColorStop(0,'#1c0a2e'); fg.addColorStop(1,'#0b0618'); x.fillStyle=fg; x.fillRect(0,fy,W,H-fy);
  for(let r=0;r<16;r++){ const z=(r+1)/16, yy=fy+(H-fy)*z*z, sp=18+z*70; for(let k=-2;k<W/sp+2;k++){ x.fillStyle=(k+r)%2?'rgba(255,190,80,.16)':'rgba(61,160,255,.12)'; x.beginPath(); x.ellipse(k*sp+(r%2)*sp/2,yy,sp*.18,sp*.07,0,0,7); x.fill(); } }
  // desenfoque tipo foto
  const out=document.createElement('canvas'); out.width=W; out.height=H; const o=out.getContext('2d');
  o.filter='blur(9px) saturate(1.25)'; o.drawImage(c,0,0); o.filter='none';
  const vg=o.createRadialGradient(W/2,H*.5,Math.min(W,H)*.2,W/2,H*.5,Math.max(W,H)*.75); vg.addColorStop(0,'rgba(0,0,0,0)'); vg.addColorStop(1,'rgba(0,0,0,.72)'); o.fillStyle=vg; o.fillRect(0,0,W,H);
  return out;
}
function resizeCanvases(){ const d=Math.min(devicePixelRatio||1,1.5); for(const [cv,cx] of [[bg,b],[fx,f]]){ cv.width=innerWidth*d; cv.height=innerHeight*d; cx.setTransform(d,0,0,d,0,0); }
  room=buildRoom(Math.ceil(innerWidth),Math.ceil(innerHeight));
  bokeh=Array.from({length:46},(_,i)=>({x:seeded(i*3+1),y:.1+seeded(i*5+2)*.6,r:8+seeded(i+9)*34,c:['255,190,90','255,70,140','61,220,255','180,90,255','255,240,200'][i%5],p:seeded(i+77)*6,s:.2+seeded(i+33)*.6})); }
resizeCanvases(); addEventListener('resize',resizeCanvases);
function setBgMode(m){ bgMode=m; }
let sparks=[];
function sparkAt(el,x){ if(reduced) return; const r=el.getBoundingClientRect(), cx=r.left+r.width/2, cy=r.top+r.height/2, n=Math.min(18,6+Math.floor(x*2));
  for(let i=0;i<n;i++){ const a=Math.random()*Math.PI*2, v=1.5+Math.random()*3.5; sparks.push({x:cx,y:cy,vx:Math.cos(a)*v,vy:Math.sin(a)*v-1,life:1,c:['#fff6cf','#ffc94d','#3df2ff','#ff9ce8'][i%4]}); } }
function floatWin(amount){ const st=$('#stage'); if(!st) return; const d=document.createElement('div'); d.className='floatwin'; d.textContent='+'+fmt(amount); st.appendChild(d); setTimeout(()=>d.remove(),1400); }
function coinShower(n){ if(reduced) return; for(let i=0;i<n;i++) coins.push({x:Math.random()*innerWidth,y:-20-Math.random()*innerHeight*.6,vx:(Math.random()-.5)*2,vy:2+Math.random()*4,r:9+Math.random()*9,a:Math.random()*6,va:.1+Math.random()*.25}); }
function frame(t){
  const W=innerWidth,H=innerHeight,s=t/1000; modeK+=((bgMode==='free'?1:0)-modeK)*.03;
  b.drawImage(room,0,0,W,H);
  b.globalCompositeOperation='lighter';
  for(const k of bokeh){ const tw=.45+.55*(.5+.5*Math.sin(s*k.s+k.p)), x=k.x*W+Math.sin(s*.05+k.p)*8, y=k.y*H;
    const rg=b.createRadialGradient(x,y,0,x,y,k.r); rg.addColorStop(0,`rgba(${k.c},${.0})`); rg.addColorStop(.75,`rgba(${k.c},${.10*tw})`); rg.addColorStop(.92,`rgba(${k.c},${.22*tw})`); rg.addColorStop(1,`rgba(${k.c},0)`); b.fillStyle=rg; b.beginPath(); b.arc(x,y,k.r,0,7); b.fill(); }
  if(modeK>.02){ b.fillStyle=`rgba(40,180,255,${.12*modeK})`; b.fillRect(0,0,W,H); }
  b.globalCompositeOperation='source-over';
  f.clearRect(0,0,W,H); coins=coins.filter(c=>c.y<H+40);
  sparks=sparks.filter(k=>k.life>0); f.globalCompositeOperation='lighter';
  for(const k of sparks){ k.x+=k.vx; k.y+=k.vy; k.vy+=.05; k.life-=.025; f.globalAlpha=Math.max(0,k.life); f.fillStyle=k.c; f.beginPath(); f.arc(k.x,k.y,2.2*k.life+.6,0,7); f.fill(); }
  f.globalAlpha=1; f.globalCompositeOperation='source-over';
  for(const c of coins){ c.x+=c.vx; c.y+=c.vy; c.vy+=.12; c.a+=c.va; const sx=Math.abs(Math.cos(c.a));
    f.save(); f.translate(c.x,c.y); f.scale(Math.max(.15,sx),1); const cg=f.createRadialGradient(-c.r*.3,-c.r*.3,1,0,0,c.r); cg.addColorStop(0,'#fff6cf'); cg.addColorStop(.5,'#ffc94d'); cg.addColorStop(1,'#a86a00');
    f.fillStyle=cg; f.beginPath(); f.arc(0,0,c.r,0,7); f.fill(); f.strokeStyle='#7a4a00'; f.lineWidth=1.5; f.stroke(); f.fillStyle='rgba(122,74,0,.8)'; f.font=`900 ${c.r}px Bungee,Impact`; f.textAlign='center'; f.fillText('N',0,c.r*.36); f.restore(); }
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);

/* =============== INTRO: saludo y entrada a la sala =============== */
function intro(){
  const o=document.createElement('div'); o.id='intro'; o.className='intro';
  o.innerHTML=`<div class="curtain l"></div><div class="curtain r"></div>
    <div class="ilogo"><div class="ibulbs"></div><div class="neon">NEON</div><div class="goldtxt">JACKPOT</div><p>SALA DE JUEGOS · FICHAS VIRTUALES</p></div>
    <button class="ienter" id="ienter">TOCÁ PARA ENTRAR</button>`;
  document.body.appendChild(o);
  const go=async()=>{ if(o.dataset.go) return; o.dataset.go=1; AU.init(); AU.play('swell',{vol:.6}); o.classList.add('lit');
    const greet=VOICE.say('greet',{},true);
    await Promise.race([greet,new Promise(r=>setTimeout(r,6500))]);
    o.classList.add('open'); AU.play('chime',{vol:.5}); AU.chips();
    setTimeout(()=>{ o.remove(); S.introDone=true; if(!M()) setTimeout(()=>HOST.react(wheelLeft()?'lobby':'wheel_ready','lobby'),600); S.toldWheel=true; },1300); };
  $('#ienter').onclick=go;
}
/* =============== RUTAS =============== */
function route(){ if(S.busy) return; const h=location.hash.slice(1).replace(/-/g,'_'); if(CONFIGS[h]) renderMachine(h); else renderLobby(); }
addEventListener('hashchange',route);
addEventListener('pointerdown',()=>AU.init(),{once:true});
intro();
document.fonts&&document.fonts.ready.then(()=>{ if(M()){ sizeMachine(); if(isWays()) relayoutWays(); fitCabinet(); } });
route();
