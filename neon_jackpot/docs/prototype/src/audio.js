/* =============== AUDIO: chill-out generativo suave + efectos cuidados (todo sintetizado en vivo) =============== */
const AU={ctx:null,music:true,sfx:true,amb:false,intense:false,
  VOL:{music:.3,sfx:.6,amb:.12},
  init(){
    if(this.ctx){ if(this.ctx.state==='suspended') this.ctx.resume(); return; }
    try{ this.ctx=new (window.AudioContext||window.webkitAudioContext)(); }catch(e){ return; }
    const c=this.ctx;
    this.comp=c.createDynamicsCompressor(); this.comp.threshold.value=-18; this.comp.ratio.value=3; this.comp.attack.value=.01; this.comp.release.value=.25;
    this.master=c.createGain(); this.master.gain.value=.85; this.master.connect(this.comp).connect(c.destination);
    // la música pasa por un filtro cálido (sin agudos ásperos)
    this.warm=c.createBiquadFilter(); this.warm.type='lowpass'; this.warm.frequency.value=4200; this.warm.connect(this.master);
    this.musicBus=c.createGain(); this.musicBus.gain.value=0; this.musicBus.connect(this.warm);
    this.musicBus.gain.setTargetAtTime(this.music?this.VOL.music:0,c.currentTime,1.5); // entra con fundido
    this.sfxBus=c.createGain(); this.sfxBus.gain.value=this.sfx?this.VOL.sfx:0; this.sfxBus.connect(this.master);
    this.ambBus=c.createGain(); this.ambBus.gain.value=this.amb?this.VOL.amb:0; this.ambBus.connect(this.master);
    // reverb de sala grande, suave
    const len=c.sampleRate*3.2, ir=c.createBuffer(2,len,c.sampleRate);
    for(let ch=0;ch<2;ch++){ const d=ir.getChannelData(ch); let lp=0; for(let i=0;i<len;i++){ lp=lp*.6+(Math.random()*2-1)*.4; d[i]=lp*Math.pow(1-i/len,3); } }
    this.verb=c.createConvolver(); this.verb.buffer=ir; this.verbIn=c.createGain(); this.verbIn.gain.value=.5;
    const vlp=c.createBiquadFilter(); vlp.type='lowpass'; vlp.frequency.value=3500; this.verbIn.connect(this.verb).connect(vlp).connect(this.master);
    // eco estéreo para el piano y las campanitas
    this.delayIn=c.createGain(); const dl=c.createDelay(1), dr=c.createDelay(1), fb=c.createGain(), pl=c.createStereoPanner(), pr=c.createStereoPanner(), dlp=c.createBiquadFilter();
    dl.delayTime.value=.536; dr.delayTime.value=.357; fb.gain.value=.3; pl.pan.value=-.6; pr.pan.value=.6; dlp.type='lowpass'; dlp.frequency.value=2200;
    this.delayIn.connect(dl); this.delayIn.connect(dr); dl.connect(dlp).connect(fb).connect(dl); dl.connect(pl).connect(this.musicBus); dr.connect(pr).connect(this.musicBus);
    const nb=c.createBuffer(1,c.sampleRate*2,c.sampleRate), nd=nb.getChannelData(0); for(let i=0;i<nd.length;i++) nd[i]=Math.random()*2-1; this.noise=nb;
    this.startMusic(); this.startAmbience();
  },
  setBus(name,on){ this[name]=on; const bus={music:'musicBus',sfx:'sfxBus',amb:'ambBus'}[name]; if(this.ctx) this[bus].gain.setTargetAtTime(on?this.VOL[name]:0,this.ctx.currentTime,.4); },
  mf(n){ return 440*Math.pow(2,(n-69)/12); },
  env(g,t,a,peak,d,curve=3){ g.gain.setValueAtTime(0,t); g.gain.linearRampToValueAtTime(peak,t+a); g.gain.setTargetAtTime(0,t+a,d/curve); },
  /* piano eléctrico (FM): ataque de campana suave que se apaga a sinusoide pura */
  epiano(f,t,d,vol,dest,pan=0){ const c=this.ctx, car=c.createOscillator(), mod=c.createOscillator(), mg=c.createGain(), g=c.createGain(), p=c.createStereoPanner(), trem=c.createOscillator(), tg=c.createGain();
    car.frequency.value=f; mod.frequency.value=f; mg.gain.setValueAtTime(f*1.6,t); mg.gain.setTargetAtTime(f*.08,t,.12);
    mod.connect(mg).connect(car.frequency); this.env(g,t,.008,vol,d);
    trem.frequency.value=4.2; tg.gain.value=vol*.18; trem.connect(tg).connect(g.gain); p.pan.value=pan;
    car.connect(g).connect(p); p.connect(dest); p.connect(this.verbIn); [car,mod,trem].forEach(o=>{o.start(t);o.stop(t+d+.1);}); },
  /* campanita cristalina (FM inarmónica) */
  bell(f,t,d,vol,dest,pan=0){ const c=this.ctx, car=c.createOscillator(), mod=c.createOscillator(), mg=c.createGain(), g=c.createGain(), p=c.createStereoPanner();
    car.frequency.value=f; mod.frequency.value=f*3.5; mg.gain.setValueAtTime(f*2,t); mg.gain.setTargetAtTime(0,t,d/4);
    mod.connect(mg).connect(car.frequency); this.env(g,t,.003,vol,d,4); p.pan.value=pan; car.connect(g).connect(p); p.connect(dest); p.connect(this.verbIn);
    car.start(t); mod.start(t); car.stop(t+d+.1); mod.stop(t+d+.1); },
  pad(freqs,t,d,vol,dest){ const c=this.ctx, lp=c.createBiquadFilter(), g=c.createGain(); lp.type='lowpass'; lp.frequency.setValueAtTime(500,t); lp.frequency.linearRampToValueAtTime(1100,t+d*.5); lp.frequency.linearRampToValueAtTime(600,t+d);
    g.gain.setValueAtTime(0,t); g.gain.linearRampToValueAtTime(vol,t+d*.35); g.gain.linearRampToValueAtTime(0,t+d); lp.connect(g); g.connect(dest); g.connect(this.verbIn);
    freqs.forEach((f,i)=>[-6,6].forEach(dt=>{ const o=c.createOscillator(); o.type='triangle'; o.frequency.value=f; o.detune.value=dt+(i%2?3:-3); o.connect(lp); o.start(t); o.stop(t+d+.1); })); },
  sine(f,t,d,vol,dest,opt={}){ const c=this.ctx,o=c.createOscillator(),g=c.createGain(); o.type=opt.type||'sine'; o.frequency.setValueAtTime(f,t); if(opt.to) o.frequency.exponentialRampToValueAtTime(opt.to,t+(opt.glide||d*.5));
    this.env(g,t,opt.a||.005,vol,d,opt.curve||3); o.connect(g); g.connect(dest); if(opt.send) g.connect(this.verbIn); o.start(t); o.stop(t+d+.1); },
  noiseHit(t,d,vol,dest,type,f,opt={}){ const c=this.ctx,s=c.createBufferSource(),fl=c.createBiquadFilter(),g=c.createGain(); s.buffer=this.noise; fl.type=type; fl.frequency.setValueAtTime(f,t); if(opt.to) fl.frequency.exponentialRampToValueAtTime(opt.to,t+d); fl.Q.value=opt.q||.7;
    this.env(g,t,opt.a||.002,vol,d,opt.curve||4); s.connect(fl).connect(g); g.connect(dest); if(opt.send) g.connect(this.verbIn); s.start(t,Math.random()); s.stop(t+d+.1); },

  /* --- música chill-out: 84 BPM, ii–V–I–vi en Do mayor con acordes de 9.ª/13.ª, swing suave --- */
  CHORDS:[{b:38,v:[53,57,60,64]},{b:43,v:[53,59,64,69]},{b:48,v:[52,55,59,62]},{b:45,v:[55,60,64,71]}],
  SCALE:[72,74,76,79,81,84,86,88],
  startMusic(){ this.step=0; this.next=this.ctx.currentTime+.2; this.timer=setInterval(()=>{ if(!this.ctx) return; const bpm=this.intense?92:84, dt=60/bpm/4;
      while(this.next<this.ctx.currentTime+.2){ const swing=(this.step%2)?dt*.16:0; this.playStep(this.step,this.next+swing,dt); this.next+=dt; this.step=(this.step+1)%128; } },30); },
  playStep(st,t,dt){
    const bus=this.musicBus, bar=Math.floor(st/16), s=st%16, ch=this.CHORDS[Math.floor(bar/2)%4], first=bar%2===0;
    if(s===0&&first) this.pad(ch.v.map(n=>this.mf(n-12)),t,dt*32,.045,bus);
    // piano: acorde en el 1 y anticipación en el "y" del 2
    if(s===0||s===6||(s===12&&!first)){ const vol=s===0?.05:.035; ch.v.forEach((n,i)=>this.epiano(this.mf(n),t+i*.012,s===0?2.6:1.4,vol,bus,(i-1.5)*.25)); }
    // bajo redondo
    if(s===0) this.sine(this.mf(ch.b),t,dt*7,.32,bus,{a:.02,curve:2});
    if(s===10) this.sine(this.mf(ch.b+7),t,dt*5,.22,bus,{a:.02,curve:2});
    // batería lo-fi muy suave
    if(s===0||s===11) this.sine(95,t,.35,.42,bus,{to:45,glide:.09,a:.003});
    if(s===4||s===12) this.noiseHit(t,.22,.05,bus,'bandpass',2200,{q:.6,send:true,curve:5});
    if(s%2===0||this.intense) this.noiseHit(t,.05,s%4===2?.03:.016,bus,'highpass',9000);
    // melodía generativa: campanitas pentatónicas al azar, con eco
    const p=this.intense?.32:.14;
    if(s%2===0 && Math.random()<p){ const n=this.SCALE[rngInt(this.SCALE.length)]; this.bell(this.mf(n),t,1.8,.03,this.delayIn,(Math.random()-.5)*.8); this.bell(this.mf(n),t,1.8,.02,bus); }
  },
  /* --- ambiente opcional (apagado por defecto): sólo campanitas lejanas muy espaciadas --- */
  startAmbience(){ const chime=()=>{ if(!this.ctx) return; const t=this.ctx.currentTime, base=[1047,1175,1319,1568][rngInt(4)];
      for(let i=0;i<3;i++) this.bell(base*[1,1.25,1.5][i],t+i*.14,2.2,.035,this.ambBus,(Math.random()-.5));
      setTimeout(chime,7000+rngInt(9000)); }; setTimeout(chime,5000); },

  /* --- efectos --- */
  now(){ return this.ctx.currentTime; },
  ok(){ return this.ctx && this.sfx; },
  click(){ if(!this.ok())return; const t=this.now(); this.sine(700,t,.09,.12,this.sfxBus,{to:1050,glide:.04}); },
  spin(){ if(!this.ok())return; const t=this.now();
    this.noiseHit(t,.45,.07,this.sfxBus,'bandpass',500,{to:1400,q:1.2,a:.06,curve:2});         // aire suave de arranque
    this.sine(220,t,.18,.08,this.sfxBus,{to:330,glide:.15});
    for(let i=0;i<22;i++){ const tt=t+.08+i*.055; this.noiseHit(tt,.025,.025*(1-i/26),this.sfxBus,'bandpass',2600,{q:3}); } }, // tic-tic mecánico que se apaga
  stop(i,n){ if(!this.ok())return; const t=this.now();
    this.sine(160,t,.16,.28,this.sfxBus,{to:85,glide:.06});                                   // golpe de madera
    this.noiseHit(t,.04,.07,this.sfxBus,'lowpass',1500);
    if(i===n-1) this.bell(this.mf(84),t+.02,.6,.025,this.sfxBus); },
  anticipate(){ if(!this.ok())return; const t=this.now(); this.pad([this.mf(60),this.mf(67),this.mf(74)],t,1.3,.06,this.sfxBus); },
  win(level){ if(!this.ok())return; const t=this.now(), notes=[72,76,79,84,88,91,96], n=Math.min(notes.length,2+level);
    for(let i=0;i<n;i++) this.bell(this.mf(notes[i]),t+i*.085,1.2,.06,this.sfxBus,(i-n/2)*.15); },
  laser(){ if(!this.ok())return; const t=this.now(); [84,88,91,96].forEach((n,i)=>this.bell(this.mf(n),t+i*.05,.9,.04,this.sfxBus,i%2?.4:-.4)); },
  shimmer(){ if(!this.ok())return; const t=this.now(); [72,76,79,83,86,88,91,95].forEach((n,i)=>this.bell(this.mf(n),t+i*.06,1.6,.045,this.sfxBus,(i%3-1)*.5)); this.pad([this.mf(60),this.mf(64),this.mf(67),this.mf(71)],t,2,.05,this.sfxBus); },
  riser(d=1.6){ if(!this.ok())return; const t=this.now(); this.pad([this.mf(57),this.mf(64),this.mf(69),this.mf(76)],t,d+.6,.08,this.sfxBus); this.noiseHit(t,d,.035,this.sfxBus,'bandpass',400,{to:3000,q:1,a:d*.8,curve:1.2}); },
  fanfare(){ if(!this.ok())return; const t=this.now();
    [[60,64,67,72],[62,65,69,74],[64,67,71,76],[65,69,72,77,81]].forEach((ch,j)=>ch.forEach((n,i)=>this.epiano(this.mf(n),t+j*.16+i*.01,j===3?2.4:.6,.05,this.sfxBus,(i-2)*.2)));
    [84,88,91,96].forEach((n,i)=>this.bell(this.mf(n),t+.5+i*.07,1.5,.04,this.sfxBus));
    this.sine(55,t+.48,1.4,.35,this.sfxBus,{to:41,glide:.4,a:.01}); },
  coin(p=0){ if(!this.ok())return; const t=this.now(); this.bell(1900+p*700,t,.18,.02,this.sfxBus,(Math.random()-.5)*.6); },
  tick(){ if(!this.ok())return; const t=this.now(); this.noiseHit(t,.03,.09,this.sfxBus,'bandpass',3200,{q:4}); this.sine(1100,t,.03,.03,this.sfxBus); },
};
