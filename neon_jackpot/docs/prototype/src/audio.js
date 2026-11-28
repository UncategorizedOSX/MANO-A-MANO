/* =============== AUDIO: grabaciones reales (CC0 / CC-BY, ver CREDITOS.md) =============== */
// Música: un tema lounge/bossa por sala, con fundidos. Efectos: buffers decodificados una sola vez
// (nada de síntesis en vivo, que en celulares sonaba "rota").
const MUSIC={lobby:'airport_lounge',bonus:'lobby_time',neon_seven:'chill_wave',triple_nova:'smooth_lovin',star_fruits:'easy_lemon',
  dragon_jackpot:'bossa_antigua',galaxy_coins:'wallpaper',cosmic_cascade:'local_forecast_elevator'};
/* identidad sonora de cada máquina */
const SOUNDSET={
  neon_seven:{stop:'stop_plate',win:'pizzi',bonus:'steel'}, triple_nova:{stop:'stop_metal',win:'steel',bonus:'sax'},
  star_fruits:{stop:'stop_wood',win:'pizzi',bonus:'steel'}, dragon_jackpot:{stop:'stop_metal',win:'sax',bonus:'bell'},
  galaxy_coins:{stop:'stop_plate',win:'steel',bonus:'sax'}, cosmic_cascade:{stop:'glass',win:'pizzi',bonus:'steel'},
};
const AU={ctx:null,music:true,sfx:true,intense:false,buf:{},track:null,el:null,duck:1,
  VOL:{music:.42,sfx:.85},
  init(){
    if(this.ctx){ if(this.ctx.state==='suspended') this.ctx.resume(); return; }
    try{ this.ctx=new (window.AudioContext||window.webkitAudioContext)({latencyHint:'interactive'}); }catch(e){ return; }
    const c=this.ctx;
    this.master=c.createDynamicsCompressor(); this.master.threshold.value=-10; this.master.ratio.value=3; this.master.connect(c.destination);
    this.sfxBus=c.createGain(); this.sfxBus.gain.value=this.sfx?this.VOL.sfx:0; this.sfxBus.connect(this.master);
    this.loadAll(); VOICE.preload(); this.playMusic(this.wanted||'lobby');
  },
  async loadAll(){
    await Promise.all(SFX_LIST.map(async n=>{ try{ const r=await fetch(`audio/sfx/${n}.mp3`); this.buf[n]=await this.ctx.decodeAudioData(await r.arrayBuffer()); }catch(e){} }));
  },
  pick(group){ const keys=Object.keys(this.buf).filter(k=>k.replace(/\d+$/,'')===group); return keys.length?keys[Math.floor(Math.random()*keys.length)]:null; },
  play(name,{vol=1,rate=1,delay=0,group=true}={}){
    if(!this.ctx||!this.sfx) return; const key=group&&!this.buf[name]?this.pick(name):name; const b=this.buf[key]; if(!b) return;
    const s=this.ctx.createBufferSource(), g=this.ctx.createGain(); s.buffer=b; s.playbackRate.value=rate; g.gain.value=vol; s.connect(g).connect(this.sfxBus); s.start(this.ctx.currentTime+delay); return s; },
  setBus(name,on){ this[name]=on; if(name==='music'){ if(on) this.playMusic(this.wanted||'lobby',true); else this.fadeOut(); } if(name==='sfx'&&this.ctx) this.sfxBus.gain.setTargetAtTime(on?this.VOL.sfx:0,this.ctx.currentTime,.1); },
  /* --- música con fundido cruzado; baja sola cuando habla la voz --- */
  playMusic(key,force){
    this.wanted=key; const file=MUSIC[key]||MUSIC.lobby; if(!this.music||!this.ctx) return; if(!force&&this.track===file) return;
    const old=this.el; this.track=file;
    const el=new Audio(`audio/music/${file}.mp3`); el.loop=false; el.volume=0; el.preload='auto'; this.el=el;
    // fin del tema: fundido cruzado hacia el comienzo en vez de un corte seco
    el.addEventListener('timeupdate',()=>{ if(this.el===el&&el.duration&&el.duration-el.currentTime<2.5&&!el._x){ el._x=1; this.track=null; this.playMusic(this.wanted,true); } });
    el.play().then(()=>this.fade(el,this.VOL.music*this.duck,1800)).catch(()=>{});
    if(old) this.fade(old,0,1200,()=>{ old.pause(); old.src=''; });
  },
  fade(el,to,ms,done){ const from=el.volume, t0=performance.now(); const step=t=>{ const k=Math.min(1,(t-t0)/ms); el.volume=Math.max(0,Math.min(1,from+(to-from)*k)); if(k<1) requestAnimationFrame(step); else done&&done(); }; requestAnimationFrame(step); },
  fadeOut(){ if(this.el){ const el=this.el; this.fade(el,0,600,()=>el.pause()); this.el=null; this.track=null; } },
  setDuck(d){ this.duck=d; if(this.el) this.fade(this.el,this.VOL.music*d,350); },
  set intenseMode(v){ this.intense=v; },
  /* --- efectos de sala --- */
  ss(){ return SOUNDSET[S.machine]||SOUNDSET.neon_seven; },
  click(){ this.play('click',{vol:.6}); },
  chips(){ this.play('chips',{vol:.8,rate:.95+Math.random()*.1}); },
  spin(){ this.play('switch',{vol:.5}); // palanca + traqueteo de rodillos que se va frenando
    for(let i=0;i<16;i++) this.play('tick',{vol:.22*(1-i/20),rate:1.2-i*.02,delay:.05+i*.06}); },
  stop(i,n){ this.play(this.ss().stop,{vol:.75,rate:1+i*.06}); },              // cada rodillo un poquito más agudo
  anticipate(){ this.play('swell',{vol:.5}); for(let i=0;i<10;i++) this.play('tick',{vol:.3,rate:1.4+i*.05,delay:i*.09}); },
  win(level){ const ss=this.ss();
    if(level<=0){ this.play('coin',{vol:.5}); return; }                         // premio menor a la apuesta: discreto
    if(level===1){ this.play('coins_few',{vol:.8}); this.play(ss.win+'00',{vol:.5,group:false}); return; }
    if(level===2){ this.play('coins_sev',{vol:.9}); this.play(ss.win+'04',{vol:.6,group:false}); return; }
    this.play('coins_pour',{vol:1}); this.play(ss.win+'10',{vol:.7,group:false}); },
  laser(){ this.play('chime',{vol:.6}); this.play('glass',{vol:.4,delay:.08}); },
  shimmer(){ const ss=this.ss(); this.play(ss.bonus+'07',{vol:.8,group:false}); this.play('bell',{vol:.5,delay:.1}); },
  riser(){ this.play('swell',{vol:.6}); },
  fanfare(){ const ss=this.ss(); this.play(ss.bonus+'12',{vol:.85,group:false}); this.play('coins_pour',{vol:.9,delay:.2}); this.play('collide',{vol:.6,delay:.35}); },
  coin(p=0){ this.play('coin',{vol:.28,rate:.9+p*.5}); },
  tick(){ this.play('tick',{vol:.55,rate:1.1}); },
  gems(){ this.play('gems',{vol:.8}); this.play('glass',{vol:.5}); },
  chipLay(){ this.play('chiplay',{vol:.9}); },
};
