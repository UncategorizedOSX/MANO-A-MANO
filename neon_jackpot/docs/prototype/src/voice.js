/* =============== VOZ: guía de sala en argentino (locutor y locutora) =============== */
// Si existen grabaciones en audio/voice/<clave>.mp3 se usan esas (calidad de estudio).
// Mientras tanto se usa la voz del sistema en español, eligiendo es-AR si el teléfono la tiene.
const VOICE_LINES=/*__VOICELINES__*/;
const VOICE_FILES=/*__VOICEFILES__*/; // grabaciones generadas con tool/build_voices.py
const VOICE={on:true,dir:'voice',last:0,buf:{},voices:[],
  setDir(d){ if(d!==this.dir){ this.dir=d; this.buf={}; this.preload(); } },
  init(){ if('speechSynthesis' in window){ const load=()=>{ this.voices=speechSynthesis.getVoices().filter(v=>/^es/i.test(v.lang)); }; load(); speechSynthesis.onvoiceschanged=load; } },
  async load(name){ if(this.buf[name]||!AU.ctx) return this.buf[name];
    try{ const r=await fetch(`audio/${this.dir}/${name}.mp3`); this.buf[name]=await AU.ctx.decodeAudioData(await r.arrayBuffer()); }catch(e){} return this.buf[name]; },
  preload(){ if(!AU.ctx) return; this.load('greet_0').then(()=>VOICE_FILES.forEach(n=>this.load(n))); },
  pickVoice(g){ const v=this.voices; if(!v.length) return null;
    const rank=x=>(/es[-_]AR/i.test(x.lang)?40:/es[-_](419|US|MX)/i.test(x.lang)?20:0)+(/natural|neural|online/i.test(x.name)?10:0);
    return [...v].sort((a,b)=>rank(b)-rank(a))[0]; },
  async say(key,vars={},force){
    if(!this.on) return; const L=VOICE_LINES[key]; if(!L) return;
    const now=performance.now(); if(!force&&now-this.last<2500) return; this.last=now;
    const i=Math.floor(Math.random()*L.t.length); let text=L.t[i]; for(const [k,v] of Object.entries(vars)) text=text.replace('{'+k+'}',v);
    $('#subtitle')?.remove(); const sub=document.createElement('div'); sub.id='subtitle'; sub.className='subtitle f'; sub.innerHTML=`<b>Locutora</b> ${text}`; document.body.appendChild(sub);
    AU.setDuck(.3);
    const end=()=>{ AU.setDuck(1); sub.classList.add('out'); setTimeout(()=>sub.remove(),600); };
    const name=`${key}_${i}`;
    if(VOICE_FILES.includes(name)&&AU.ctx){
      const b=await Promise.race([this.load(name),new Promise(r=>setTimeout(r,2500))]);
      if(b){ return new Promise(res=>{ const s=AU.ctx.createBufferSource(), g=AU.ctx.createGain(); g.gain.value=1.15; s.buffer=b; s.connect(g).connect(AU.master); s.onended=()=>{ end(); res(); }; s.start(); }); }
    }
    // respaldo: voz del sistema (si el navegador la permite)
    await new Promise(res=>{ if(!('speechSynthesis' in window)){ setTimeout(res,2500); return; }
      speechSynthesis.cancel(); const u=new SpeechSynthesisUtterance((L.s||L.t)[i]); const v=this.pickVoice(L.g); if(v){ u.voice=v; u.lang=v.lang; } else u.lang='es-AR';
      u.pitch=L.g==='m'?.82:1.15; let done=false; const fin=()=>{ if(!done){ done=true; res(); } }; u.onend=fin; u.onerror=fin; setTimeout(fin,Math.max(3500,text.length*85)); speechSynthesis.speak(u); });
    end();
  },
};
VOICE.init();
