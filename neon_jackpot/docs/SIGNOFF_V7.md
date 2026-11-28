# NEON JACKPOT v7 — Acta de validación con las skills

Fecha: 2026-11-28 · Rama `ccr-3d5bab48-3te6b8`

## Matemática — `rtp-optimizer`, `senior-game-math-engineer`, `game-math-director`
10 corridas independientes de 2 M rondas por máquina (20 M en total), evaluadas con
`evaluate_rtp_runs.py` contra el RTP publicado, con una tolerancia de ±2 puntos. Datos en `docs/rtp/*.jsonl`.

| Máquina | Objetivo | Media (20 M) | IC95 | Resultado |
|---|---:|---:|---:|---|
| NEON SEVEN | 111,5 % | 112,2 % | ±0,42 | PASS |
| TRIPLE NOVA | 108,2 % | 107,4 % | ±0,53 | PASS |
| STAR FRUITS | 103,9 % | 103,7 % | ±0,14 | PASS |
| DRAGON JACKPOT | 107,9 % | 107,3 % | ±0,49 | PASS |
| GALAXY COINS | 110,8 % | 111,1 % | ±0,69 | PASS |
| COSMIC CASCADE | 112,2 % | 112,3 % (10 M; siguen corridas) | ±0,55 | PASS |

El prototipo muestra ahora la media de las 20 M rondas.

## Mecánicas — `slot-mechanics-designer`
`check_mechanics_spec.py` sobre `docs/specs/mechanics/*.json`: las 6 máquinas pasan (estados alcanzables,
transiciones válidas, reactivaciones con tope, salidas terminales).

## Experiencia — `ui-slot-ux-designer`, `turbo-spin-designer`, `autoplay-system-designer`, `event-animation-designer`
| Spec | Validador | Resultado |
|---|---|---|
| `docs/specs/ux_spec.json` | validate_slot_ux_spec.py | PASS (8 controles, 7 estados, táctil ≥ 44 px) |
| `docs/specs/turbo_spin_spec.json` | validate_turbo_spin_spec.py | OK (NORMAL / RÁPIDO / TURBO, FRENAR en 120 ms) |
| `docs/specs/autoplay_spec.json` | validate_autoplay_spec.py | OK (10–100 tiradas, confirmación con costo, 6 condiciones de parada) |
| `docs/specs/animation_timeline.json` | validate_animation_timeline.py | PASS (6 estados, 9 transiciones, 6 líneas de tiempo) |

Pruebas en el navegador: el botón cambia a FRENAR mientras gira y frena en ~180 ms; el AUTO de 10 tiradas
terminó solo con el aviso "AUTO terminado"; la velocidad no se puede cambiar mientras gira.

## Audio — `slot-audio-engineer`
- Música normalizada a -18 LUFS: antes había 13 dB de diferencia entre temas (-11,7 a -24,9 LUFS).
- 75 de los 85 efectos se reajustaron a un pico de -1 dBFS. El reporte está en `docs/audio_mix_report.json`.
- Al terminar un tema hay un fundido cruzado en lugar de un corte. La música baja mientras habla la voz.
- Voz nueva: Kokoro (Apache 2.0) con acento rioplatense. Daniela queda como alternativa en Ajustes.

## Contenido — `game-info-author`
Las reglas de cada máquina están organizadas en: Sobre el juego · Pagos por símbolo · Símbolos especiales y
funciones · Cómo se gana · Avisos (fichas sin valor real, el RTP es teórico).

## IA — `ai-slot-game-developer`
Sin cambios desde `docs/ai/SIGNOFF.md`: PASS.

## Pendientes
- Arte de los símbolos: sigue siendo vectorial hecho en código. `art-bible` y `asset-spec` sirven para
  encargar o generar arte profesional.
- Falta probar en un Android real (rendimiento de partículas y desenfoque del fondo).
