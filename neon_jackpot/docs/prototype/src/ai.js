/* =============== RUNTIME DE IA (presentación y asistencia; nunca toca pagos) ===============
   Contrato (docs/ai/ai_slot_runtime_spec.json):
   - La ronda ya está resuelta por el motor ANTES de consultar a la IA. La IA sólo decide
     qué se dice, cómo se festeja, qué se sugiere y qué se recomienda.
   - Cada sistema declara sus modos, su modelo y su presupuesto de tiempo. Si el modelo falla,
     tarda de más o se lo invoca en un modo no soportado, se usa el respaldo determinista.
   - Todo queda registrado en telemetría (pedidos, respuestas, respaldos, latencias). */
const AI_MODES=['lobby','base','free','holdwin','wheel','cascade','nudge'];
const AI={
  systems:{}, models:{}, log:[], metrics:{}, queue:[], MAX_QUEUE:2, MAX_LOG:300,
  registerModel(id,{provider,purpose,run,fallbackModelId=null}){ this.models[id]={id,provider,purpose,run,fallbackModelId}; },
  registerSystem(id,{modelId,modes,maxLatencyMs,fallback}){ this.systems[id]={id,modelId,modes,maxLatencyMs,fallback}; },
  emit(type,data){ this.log.push({t:Math.round(performance.now()),type,...data}); if(this.log.length>this.MAX_LOG) this.log.shift(); },
  metric(sys,mode,ms,outcome){ const k=sys+':'+mode, m=this.metrics[k]||(this.metrics[k]={n:0,fallback:0,timeout:0,error:0,lat:[]});
    m.n++; if(outcome!=='ok') m[outcome==='timeout'?'timeout':outcome==='error'?'error':'fallback']++; if(outcome!=='ok'&&outcome!=='fallback') m.fallback++;
    m.lat.push(ms); if(m.lat.length>200) m.lat.shift(); },
  /** Llamada sincrónica con presupuesto: si el modelo excede maxLatencyMs, su salida se descarta. */
  call(systemId,mode,input){
    const s=this.systems[systemId]; const t0=performance.now();
    if(!s){ this.emit('ai.error',{systemId,mode,reason:'sistema desconocido'}); return null; }
    if(!s.modes.includes(mode)){ this.emit('ai.fallback',{systemId,mode,reason:'modo no soportado'}); this.metric(systemId,mode,0,'fallback'); return s.fallback(input,mode); }
    this.emit('ai.request',{systemId,mode});
    let modelId=s.modelId, out=null, outcome='ok';
    while(modelId){ const m=this.models[modelId];
      try{ out=m.run(input,mode); const ms=performance.now()-t0;
        if(ms>s.maxLatencyMs){ outcome='timeout'; out=null; this.emit('ai.timeout',{systemId,mode,modelId,ms:+ms.toFixed(2)}); }
        else if(out==null){ outcome='fallback'; }
        else break;
      }catch(e){ outcome='error'; out=null; this.emit('ai.error',{systemId,mode,modelId,reason:String(e&&e.message||e)}); }
      modelId=m.fallbackModelId; }
    if(out==null){ out=s.fallback(input,mode); this.emit('ai.fallback',{systemId,mode,reason:outcome}); if(outcome==='ok') outcome='fallback'; }
    const ms=performance.now()-t0; this.metric(systemId,mode,ms,outcome);
    this.emit('ai.response',{systemId,mode,ms:+ms.toFixed(2),outcome,audit:out&&out.audit}); return out;
  },
  /** Cola acotada para salidas que se reproducen en el tiempo (voz): se descarta lo más viejo. */
  enqueue(job){ if(this.queue.length>=this.MAX_QUEUE){ const drop=this.queue.shift(); this.emit('ai.drop',{job:drop.key}); } this.queue.push(job); this.pump(); },
  async pump(){ if(this.busy) return; this.busy=true; while(this.queue.length){ const j=this.queue.shift(); try{ await j.run(); }catch(e){} } this.busy=false; },
  summary(){ return Object.entries(this.metrics).map(([k,m])=>{ const l=[...m.lat].sort((a,b)=>a-b); const q=p=>l.length?l[Math.min(l.length-1,Math.floor(p*l.length))]:0;
    return {key:k,n:m.n,fallbackRate:m.n?m.fallback/m.n:0,timeouts:m.timeout,errors:m.error,p50:q(.5),p95:q(.95)}; }); },
};

/* ---------- Modelos (todos locales y deterministas a partir de su entrada) ---------- */
// Director de la locutora: elige frase e intensidad según premio, modo, racha y frecuencia reciente.
AI.registerModel('host-director-v1',{provider:'local-rules',purpose:'frase e intensidad de la locutora',fallbackModelId:'host-tiers-v0',
  run({event,x=0,auto=false,machine,recent=[],sinceLast=1e9}){
    const tier=x>=1000?'maxwin':x>=500?'tier3':x>=100?'tier2':x>=30?'tier1':x>=10?'tier0':null;
    let line=null, intensity=0, speak=true;
    if(event==='win'){ line=tier; intensity=tier?['tier0','tier1','tier2','tier3','maxwin'].indexOf(tier)+1:0; }
    else if(event==='enter') line='enter_'+machine;
    else line={free:'free',wheel:'wheel_bonus',holdwin:'coins_bonus',grand:'grand',free_end:'free_end',nudge:'nudge',hold:'hold',wheel_ready:'wheel_ready',wheel_win:'wheel_win',lobby:'lobby'}[event]||null;
    if(!line) return {line:null,intensity,speak:false,audit:'sin frase'};
    // En AUTO habla sólo en momentos grandes; tampoco repite la misma frase dos veces seguidas.
    if(auto && intensity<2 && !['free','holdwin','grand','wheel'].includes(event)) speak=false;
    if(recent[recent.length-1]===line && intensity<3) speak=false;
    if(sinceLast<4000 && intensity<2 && event!=='enter') speak=false;
    return {line,intensity,speak,audit:`${event}:${line}:${speak?'habla':'calla'}`};
  }});
AI.registerModel('host-tiers-v0',{provider:'local-table',purpose:'tabla fija de frases (respaldo)',
  run({event,x=0,machine}){ const t=x>=1000?'maxwin':x>=500?'tier3':x>=100?'tier2':x>=30?'tier1':x>=10?'tier0':null;
    const line=event==='win'?t:event==='enter'?'enter_'+machine:event; return {line,intensity:t?2:0,speak:!!line,audit:'tabla'}; }});
// Asesor de avances/retener: usa el solucionador exacto del motor Dart (mismo código que la app y el simulador).
AI.registerModel('ev-solver-v1',{provider:'neon-engine',purpose:'mejor jugada exacta de avances y retención',
  run({machine,kind}){ const raw=kind==='nudge'?NJEngine.adviseNudge(machine):NJEngine.adviseHold(machine); const a=JSON.parse(raw);
    return a?{...a,audit:kind==='nudge'?`plan ${a.plan.join('')} gana ${a.win}`:(a.held?`retener ${a.held.map(h=>h?1:0).join('')}`:'no retener')}:null; }});
// Anticipación: sólo con el resultado ya resuelto y sólo si hay 2+ símbolos de bonus visibles (sin "casi" falsos).
AI.registerModel('anticipation-v1',{provider:'local-rules',purpose:'giro extendido del último rodillo',
  run({grid,kinds}){ const n=grid.length; const hot=grid.slice(0,n-1).filter(col=>col.some(id=>kinds[id]==='scatter'||kinds[id]==='bonus')).length>=2;
    return {extendLast:hot,audit:hot?'2+ bonus visibles':'normal'}; }});
// Recomendador del lobby: afinidad por mecánicas que te gustaron (bonus vistos, tiempo jugado, mejores premios).
AI.registerModel('recommender-v1',{provider:'local-rules',purpose:'máquina sugerida para vos',
  run({history,machines}){ if(!history.length) return null;
    const score={}; for(const h of history){ const m=MB[h.id]; if(!m) continue; for(const c of m.cats) score[c]=(score[c]||0)+1+(h.bonus?3:0)+(h.x>=10?2:0); }
    const played=new Set(history.map(h=>h.id)); const cand=machines.filter(m=>CONFIGS[m.id]);
    const ranked=cand.map(m=>({id:m.id,s:m.cats.reduce((a,c)=>a+(score[c]||0),0)+(played.has(m.id)?0:2)})).sort((a,b)=>b.s-a.s);
    return {id:ranked[0].id,audit:`afinidad ${ranked[0].s}`}; }});
// Cuidado de sesión: aviso amable de tiempo jugado (no bloquea ni presiona).
AI.registerModel('session-care-v1',{provider:'local-rules',purpose:'aviso de tiempo jugado',
  run({playedMs,lastNotice}){ const step=30*60*1000; const due=playedMs-lastNotice>=step; return {notify:due,minutes:Math.floor(playedMs/60000),audit:due?'aviso':'ok'}; }});

/* ---------- Sistemas: modos, presupuesto y respaldo determinista ---------- */
AI.registerSystem('hostDirector',{modelId:'host-director-v1',modes:['lobby','base','free','holdwin','wheel','cascade','nudge'],maxLatencyMs:8,
  fallback:({event,x=0,machine})=>({line:event==='win'?(x>=10?'tier0':null):event==='enter'?'enter_'+machine:null,intensity:0,speak:false,audit:'respaldo: silencio'})});
AI.registerSystem('playAdvisor',{modelId:'ev-solver-v1',modes:['nudge'],maxLatencyMs:250,fallback:()=>null});
AI.registerSystem('anticipation',{modelId:'anticipation-v1',modes:['base','free'],maxLatencyMs:4,fallback:()=>({extendLast:false,audit:'respaldo: sin anticipación'})});
AI.registerSystem('recommender',{modelId:'recommender-v1',modes:['lobby'],maxLatencyMs:10,fallback:()=>({id:'neon_seven',audit:'respaldo: destacada'})});
AI.registerSystem('sessionCare',{modelId:'session-care-v1',modes:['lobby','base','cascade'],maxLatencyMs:4,fallback:()=>({notify:false,audit:'respaldo'})});

/* ---------- Integración con la voz: la IA decide, la cola acotada reproduce ---------- */
const HOST={recent:[],lastAt:0,
  react(event,mode,extra={}){
    const out=AI.call('hostDirector',mode,{event,machine:S.machine,auto:S.auto,recent:this.recent,sinceLast:performance.now()-this.lastAt,...extra});
    if(!out||!out.speak||!out.line||!VOICE_LINES[out.line]) return out;
    this.recent.push(out.line); if(this.recent.length>6) this.recent.shift(); this.lastAt=performance.now();
    AI.enqueue({key:out.line,run:()=>VOICE.say(out.line,{},true)});
    return out;
  }};
