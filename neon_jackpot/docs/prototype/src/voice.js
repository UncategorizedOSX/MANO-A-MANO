/* =============== VOZ: guía de sala en argentino (locutor y locutora) =============== */
// Si existen grabaciones en audio/voice/<clave>.mp3 se usan esas (calidad de estudio).
// Mientras tanto se usa la voz del sistema en español, eligiendo es-AR si el teléfono la tiene.
const VOICE_LINES={
  greet:{g:'m',t:['¡Hola, bienvenido a Neon Jackpot! Ponete cómodo, pedite un cafecito… la sala es toda tuya.']},
  lobby:{g:'f',t:['Elegí la máquina que más te guste. Y acordate: cada dos horas tenés la rueda de fichas gratis.']},
  wheel_ready:{g:'f',t:['¡Che, ya podés girar la rueda de fichas gratis!']},
  wheel_win:{g:'m',t:['¡Bien ahí! Fichas gratis para vos.','¡Buenísimo! Ya están en tu saldo.']},
  enter_neon_seven:{g:'f',t:['Neon Seven. Acá los wilds se multiplican entre sí. ¡Suerte!']},
  enter_galaxy_coins:{g:'m',t:['Galaxy Coins. Juntá seis monedas y arrancan los re-giros.']},
  enter_cosmic_cascade:{g:'f',t:['Cosmic Cascade. Cada premio hace caer símbolos nuevos.']},
  enter_dragon_jackpot:{g:'m',t:['Dragon Jackpot. En los giros gratis, un símbolo se expande por todos los rodillos.']},
  enter_triple_nova:{g:'f',t:['Triple Nova, la clásica de siempre. Nova por dos y Nova por cinco: ¡por diez!']},
  enter_star_fruits:{g:'m',t:['Star Fruits, como en el bar del barrio: con retener y avances.']},
  free:{g:'m',t:['¡Giros gratis! ¡Agarrate que esto se pone bueno!','¡Giros gratis! ¡Vamos todavía!']},
  wheel_bonus:{g:'f',t:['¡Rueda bonus! A ver dónde para…']},
  coins_bonus:{g:'m',t:['¡Bonus de monedas! ¡A llenar la pantalla!']},
  grand:{g:'f',t:['¡GRAND! ¡Llenaste la pantalla! ¡Increíble!']},
  free_end:{g:'f',t:['¡Se terminaron los giros gratis! Te llevás {amount} fichas.']},
  tier0:{g:'f',t:['¡Pegaste! ¡Muy bien!','¡Eso! ¡Lindo premio!']},
  tier1:{g:'m',t:['¡Qué golazo! ¡Mirá lo que ganaste!','¡Tremendo! ¡Qué manera de ganar!']},
  tier2:{g:'f',t:['¡Estás on fire! ¡Es impresionante!']},
  tier3:{g:'m',t:['¡Histórico! ¡Esto no se ve todos los días!']},
  maxwin:{g:'m',t:['¡La rompiste! ¡Premio máximo!']},
  nudge:{g:'f',t:['¡Tenés avances! Bajá los rodillos que quieras.']},
  hold:{g:'m',t:['¡Podés retener! Elegí qué rodillos se quedan quietos.']},
};
const VOICE={on:true,last:0,files:{},voices:[],
  init(){ if(!('speechSynthesis' in window)) return; const load=()=>{ this.voices=speechSynthesis.getVoices().filter(v=>/^es/i.test(v.lang)); }; load(); speechSynthesis.onvoiceschanged=load; },
  pickVoice(g){ const v=this.voices; if(!v.length) return null;
    const rank=x=>(/es[-_]AR/i.test(x.lang)?40:/es[-_](419|US|MX|UY|CL|CO)/i.test(x.lang)?20:0)+(/natural|neural|online|enhanced|premium/i.test(x.name)?10:0)
      +((g==='m')===/(male|hombre|diego|jorge|tom|pablo|carlos|enrique|juan)/i.test(x.name)&&!/female/i.test(x.name)?5:0);
    return [...v].sort((a,b)=>rank(b)-rank(a))[0]; },
  say(key,vars={},force){
    if(!this.on) return Promise.resolve(); const L=VOICE_LINES[key]; if(!L) return Promise.resolve();
    const now=performance.now(); if(!force&&now-this.last<2500) return Promise.resolve(); this.last=now;
    let text=L.t[Math.floor(Math.random()*L.t.length)]; for(const [k,v] of Object.entries(vars)) text=text.replace('{'+k+'}',v);
    $('#subtitle')?.remove(); const sub=document.createElement('div'); sub.id='subtitle'; sub.className='subtitle '+(L.g==='m'?'m':'f'); sub.innerHTML=`<b>${L.g==='m'?'Locutor':'Locutora'}</b> ${text}`; document.body.appendChild(sub);
    AU.setDuck(.35);
    const end=()=>{ AU.setDuck(1); setTimeout(()=>sub.remove(),600); sub.classList.add('out'); };
    return new Promise(res=>{
      const file=this.files[key];
      if(file){ const a=new Audio(file); a.onended=()=>{ end(); res(); }; a.play().catch(()=>{ end(); res(); }); return; }
      if(!('speechSynthesis' in window)){ setTimeout(()=>{ end(); res(); },2500); return; }
      speechSynthesis.cancel(); const u=new SpeechSynthesisUtterance(text.replace(/…/g,', ')); const v=this.pickVoice(L.g);
      if(v){ u.voice=v; u.lang=v.lang; } else u.lang='es-AR';
      u.pitch=L.g==='m'?.82:1.15; u.rate=1.02; u.volume=1;
      let done=false; const fin=()=>{ if(done) return; done=true; end(); res(); };
      u.onend=fin; u.onerror=fin; setTimeout(fin,Math.max(3500,text.length*85));
      speechSynthesis.speak(u);
    });
  },
};
VOICE.init();
