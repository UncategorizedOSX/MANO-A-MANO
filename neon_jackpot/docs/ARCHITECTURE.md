# NEON JACKPOT — Arquitectura

Casino social para Android con **monedas virtuales sin valor económico**: no hay dinero real,
depósitos, retiros ni premios canjeables.

## Principios

1. **Matemática separada de la presentación.** El motor (`lib/slot_engine/`) es Dart puro, sin
   Flutter. Recibe una configuración y un RNG y devuelve un resultado inmutable. Las animaciones
   sólo reproducen ese resultado: nunca deciden nada.
2. **Cada máquina se define con datos.** `assets/machines/<id>/math.json` define símbolos, tiras,
   líneas, pagos, giros gratis, rueda bonus, tope x1000 y niveles de apuesta. Para crear una
   máquina nueva se agrega un JSON y su capa visual; el motor no se toca.
3. **Ronda atómica.** `playRound()` resuelve en una sola llamada el giro base, la rueda bonus y
   todos los giros gratis encadenados. No hay estado intermedio que el cliente pueda manipular.
4. **El servidor tiene la última palabra (etapa 4).** El saldo vive en Supabase. La ronda la
   resuelve una Edge Function con el mismo JSON. El cliente sólo envía `machine_id`, `bet_per_line`
   y `lines`, y recibe el resultado para animarlo.
5. **Transparencia verificable.** La tabla de premios se genera desde el JSON y las probabilidades
   de la rueda se muestran tal cual. Un simulador reporta RTP con intervalo de confianza. Los
   rodillos se animan recorriendo la tira real hasta la parada: no hay near misses inventados.

## Estructura de archivos

```
neon_jackpot/
├── assets/machines/
│   ├── neon_seven/math.json          # matemática de cada máquina (fuente única de verdad)
│   └── triple_nova/math.json
├── docs/
│   ├── ARCHITECTURE.md
│   ├── sim_neon_seven.txt            # reporte de 5 M rondas
│   └── prototype/neon_jackpot_prototype.html   # prototipo visual (dirección artística)
├── lib/
│   ├── main.dart
│   ├── app/            app.dart (MaterialApp.router) · router.dart (go_router + transiciones)
│   ├── core/
│   │   ├── theme/      neon_theme.dart (paleta negro/azul, dorado, neón violeta)
│   │   ├── widgets/    neon_background · balance_chip · neon_text
│   │   └── format.dart
│   ├── slot_engine/    ← MOTOR REUTILIZABLE (Dart puro)
│   │   ├── model/      slot_symbol · slot_config (+ StripBuilder) · spin_result
│   │   ├── rng.dart    SecureSlotRng (producción) · SeededSlotRng (simulación/tests)
│   │   ├── spin_engine.dart   playRound() + evaluate() determinista
│   │   └── simulator.dart     Monte Carlo: RTP ±IC95, aciertos, tramos, bonus
│   ├── machines/
│   │   ├── machine_info.dart     identidad visual y de catálogo
│   │   ├── machine_catalog.dart  las 6 máquinas (todas visibles, sin desbloqueos)
│   │   └── math_loader.dart      carga math.json desde assets
│   └── features/
│       ├── lobby/      lobby_screen · machine_card
│       ├── machine/    machine_screen (etapa 1: identidad + tabla de premios real)
│       └── wallet/     wallet_controller (etapa 1 local → etapa 4 servidor)
├── tool/
│   ├── simulate.dart          dart run tool/simulate.dart neon_seven 1000000 [líneas] [semilla]
│   ├── tune.py                parámetros de cada máquina → math.json
│   └── build_prototype.py     arma el prototipo HTML con la matemática real
└── test/
    ├── slot_engine_test.dart  pagos, comodín, giros gratis, tope, determinismo, RTP
    └── lobby_test.dart        saldo inicial, 6 máquinas, navegación a la máquina
```

### Lo que se agrega en las próximas etapas

```
lib/
├── slot_ui/                     # etapa 2: capa visual reutilizable con Flame
│   ├── slot_game.dart           FlameGame: rodillos, líneas, partículas
│   ├── reel_component.dart      recorre la tira real hasta la parada
│   ├── win_presenter.dart       líneas ganadoras, conteo, gran premio
│   ├── bonus_wheel.dart         rueda que se detiene en el sector resuelto
│   └── machine_skin.dart        interfaz que implementa cada máquina (arte, colores, sonidos)
├── machines/<id>/skin.dart      # etapas 2–3: arte y sonidos propios de cada máquina
├── features/
│   ├── profile/ history/ stats/ # etapa 4
│   ├── daily_bonus/             # etapa 4 (lo valida el servidor)
│   └── ads/                     # etapa 5: anuncio recompensado voluntario
assets/
├── machines/<id>/math.json      # etapa 3: las otras cinco máquinas
├── audio/<id>/                  # sonidos propios (síntesis o bancos con licencia libre)
└── fonts/                       # Bungee, Sora, Chakra Petch (OFL)
supabase/
├── migrations/                  # wallets, rounds, daily_claims, ad_rewards + RLS
└── functions/
    ├── play-round/              # resuelve la ronda (port TS del motor) y mueve el saldo
    ├── claim-daily/             # bonus diario, una vez por día por usuario
    └── admob-ssv/               # verificación server-side de recompensas de AdMob
```

## Seguridad del saldo (etapa 4)

- Tabla `wallets(user_id, balance bigint)` con RLS de **sólo lectura** para su dueño. Ningún
  cliente puede escribirla.
- `play-round` (Edge Function, rol de servicio):
  1. valida la apuesta contra `betPerLineLevels` y `lines`;
  2. en una transacción, bloquea la fila (`SELECT … FOR UPDATE`), rechaza si `apuesta > saldo`,
     descuenta, resuelve la ronda con RNG criptográfico, acredita el premio y guarda la ronda en
     `rounds` (stops, premio, versión del JSON);
  3. devuelve el resultado y el saldo antes y después.
- **Paridad cliente/servidor:** el motor TS se valida con vectores de prueba generados por el
  motor Dart (mismos stops → mismo premio). Para el prototipo JS ya se hizo: 4.000/4.000 casos
  coinciden.
- Bonus diario y recompensas por anuncio se acreditan sólo en el servidor. Los anuncios usan la
  verificación SSV de AdMob con firma y un id de transacción único para evitar repeticiones.

## Matemática (v2: más premios, más bonus)

Por pedido del producto, las máquinas devuelven **más de lo apostado en promedio** (monedas
virtuales). El tope sigue siendo x1000 la apuesta total por ronda. Simulaciones de 5 M rondas
(`docs/sim_*.txt`):

| | NEON SEVEN v2 | TRIPLE NOVA v1 |
|---|---|---|
| Tipo | 5×3, 20 líneas | clásica 3×3, 5 líneas |
| RTP | **111,5 % ± 1,1 %** | **108,2 % ± 0,9 %** |
| Rondas con premio | 56,2 % | 51,7 % |
| Algún bonus | 1 cada ~40 rondas (giros gratis 1/70 + rueda 1/91) | rueda 1 cada ~62 |
| Premio x100 o más | 1 cada ~830 rondas | 1 cada ~970 |
| Comodines | Wild x2 y Wild x3, se multiplican entre sí | Nova x2 y Nova x5 (x10 juntos) |
| Extras | giros gratis 10/15/25 con premios x3, rueda x5–x1000 | "Cualquier BAR", cereza paga con 1 |

Frente a la v1 de NEON SEVEN (RTP 95 %), los premios x100+ salen ~5 veces más seguido, los x500+
~7 veces más, y hay un bonus cada 40 rondas en lugar de cada 50.

Para ajustar: `python3 tool/tune.py <máquina>` regenera el JSON y
`dart run tool/simulate.dart <máquina> 1000000` lo verifica. `python3 tool/build_prototype.py`
rearma el prototipo con la matemática y las estadísticas nuevas.

## Dependencias

| Paquete | Uso | Etapa |
|---|---|---|
| `material_ui` | widgets Material (en Flutter 3.47+ vive en su propio paquete) | 1 |
| `flutter_riverpod` | estado (saldo, configuración, sesión) | 1 |
| `go_router` | navegación y transiciones | 1 |
| `intl` | formato de monedas `20.000.000` | 1 |
| `flame` | rodillos, partículas y efectos a 60 fps | 2 |
| `flame_audio` | sonidos por máquina | 2 |
| `supabase_flutter` | auth anónima o por email, saldo y funciones | 4 |
| `google_mobile_ads` | anuncios recompensados voluntarios | 5 |

## Etapas

| # | Etapa | Estado |
|---|---|---|
| 1 | Estructura, lobby y catálogo de 6 máquinas | ✅ hecha (analyze limpio, 9 tests) |
| — | Motor reutilizable + matemática de NEON SEVEN + simulador | ✅ adelantado |
| — | Prototipo v1 (lobby + NEON SEVEN) | ✅ aprobado con cambios |
| — | Prototipo v2: música, efectos, salón, TRIPLE NOVA, celebraciones | ✅ para probar |
| 2 | NEON SEVEN completa en Flutter/Flame | después de aprobar la dirección artística |
| 3 | Las otras cinco máquinas con el mismo motor | |
| 4 | Usuarios, saldo en servidor, historial, estadísticas, bonus diario | |
| 5 | AdMob con recompensas verificadas en servidor | |
| 6 | Optimización y publicación Android (firma, R8, clasificación de contenido) | |

> **Publicación:** Google Play exige declarar los juegos de casino social (sin dinero real) en el
> cuestionario de clasificación de contenido y en la política de juegos de azar simulados.
> Corresponde revisarlo en la etapa 6.
