# NEON JACKPOT — Acta de validación del runtime de IA

## 1. Alcance
- Spec: `docs/ai/ai_slot_runtime_spec.json` v1.0.0
- Runtime: prototipo web (`docs/prototype/src/ai.js`) sobre el motor Dart compilado a JS; mismo contrato para la app Flutter.
- Fecha: 2026-11-28

## 2. Cobertura por modo
| Modo | Sistemas de IA | Latencia máx. | Respaldo definido | Estado |
|---|---|---:|---|---|
| lobby | hostDirector, recommender, sessionCare | 10 ms | sí | PASS |
| base | hostDirector, anticipation, sessionCare | 8 ms | sí | PASS |
| free | hostDirector, anticipation | 8 ms | sí | PASS |
| holdwin | hostDirector | 8 ms | sí | PASS |
| wheel | hostDirector | 8 ms | sí | PASS |
| cascade | hostDirector, sessionCare | 8 ms | sí | PASS |
| nudge | hostDirector, playAdvisor | 250 ms | sí | PASS |

## 3. Resultados de validación
| Chequeo | Resultado | Notas |
|---|---|---|
| Secciones requeridas | PASS | `validate_ai_slot_runtime_spec.py` → exit 0 (7 modos, 5 sistemas, 6 modelos) |
| Referencias modo/sistema | PASS | sin modos huérfanos |
| Referencias de respaldo de modelos | PASS | host-director-v1 → host-tiers-v0 |
| Spec = código | PASS | ids, modelos, modos, presupuestos y cola comparados en el navegador |
| Restricciones de runtime | PASS | error y exceso de tiempo inyectados: 4/4 tiradas resueltas, 100 % respaldo, eventos ai.error/ai.timeout/ai.fallback |
| Modo no soportado | PASS | playAdvisor en `base` → respaldo inmediato |
| Ruta de pago determinista | PASS | la IA se consulta después de `engine.play()`; 19 tests del motor en verde |
| Asesor exacto | PASS | test Dart: el plan sugerido es el máximo; en el navegador, seguirlo pagó exactamente lo anunciado (+40.000) |
| Telemetría | PASS | 6 eventos, 4 métricas, marcadores `audit`; panel IA en el lobby |

## 4. Plan de parches (aplicado)
- `lib/slot_engine/advisor.dart` — asesor exacto (avances/retener) compartido por simulador, prototipo y app.
- `lib/slot_engine/simulator.dart` — la estrategia del RTP publicado ahora es el mismo Advisor.
- `tool/js/engine_bridge.dart` — `adviseNudge` / `adviseHold` sobre la última ronda.
- `docs/prototype/src/ai.js` — runtime: adaptadores de modelo, presupuestos, cadena de respaldo, cola acotada, telemetría.
- `docs/prototype/src/app.js` — la voz pasa por `hostDirector`; anticipación por `anticipation`; sugerencias y AUTO con `playAdvisor`; cinta PARA VOS; aviso de sesión; panel de diagnóstico.

## 5. Riesgos residuales
- Los modelos actuales son locales (reglas y solucionador exacto). Si se conecta un proveedor externo (por ejemplo, un LLM para frases), debe ser asíncrono y quedar detrás de la misma cola acotada, con `host-tiers-v0` como respaldo.
- La telemetría vive en memoria del cliente; en la etapa 4 hay que enviarla al servidor.
- El presupuesto de 250 ms del asesor se midió en escritorio; hay que medirlo en un Android de gama baja.

## 6. Decisión
- Estado: **PASS**
