# NEON JACKPOT

Casino social para Android (Flutter + Flame + Supabase) con **monedas virtuales sin valor
económico**. Cada jugador empieza con 2.000.000.000 de fichas y todas las máquinas están abiertas
desde el primer ingreso.

- Arquitectura, matemática y etapas: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)
- Prototipo visual: [`docs/prototype/neon_jackpot_prototype.html`](docs/prototype/neon_jackpot_prototype.html)
  (se abre en cualquier navegador)

## Comandos

```bash
flutter pub get
flutter run                                         # app (etapa 1: lobby + catálogo)
flutter test                                        # motor + UI
dart run tool/simulate.dart neon_seven 1000000      # simulación estadística
```
