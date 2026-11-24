# MANO A MANO — Análisis, arquitectura y plan

Documento vivo. Registra las decisiones importantes y el estado de cada fase.

## 1. Análisis del entorno (23/11/2026)

| Elemento | Estado |
|---|---|
| Proyecto Flutter | Existe (`mano_a_mano`, commit `c75dfa6`), Android únicamente, en GitHub `UncategorizedOSX/MANO-A-MANO`. |
| Flutter / Dart | 3.50.1 / 3.14.0. Material vive en el paquete `material_ui` (desde 3.47). |
| Java | OpenJDK 21. |
| Android SDK | **No disponible en el entorno de desarrollo en la nube** (`dl.google.com` bloqueado). APK/AAB se compilan en una máquina local o con ese host habilitado. |
| PostgreSQL | 16 local, usado sólo para probar migraciones y RLS con un stub de Supabase. |
| Supabase | Sin proyecto configurado aún. Se necesitan `SUPABASE_URL` y la *publishable key*. |
| Mercado Pago | Sin credenciales. Ver Fase 3. |

Dependencias principales: `supabase_flutter` (Auth, DB, Storage), `flutter_riverpod` (estado e
inyección), `go_router` (navegación y guardas), `image_picker`, `cached_network_image`,
`share_plus`, `url_launcher`, `intl` + `flutter_localizations` (es-AR), `timeago`,
`shared_preferences` (sólo preferencias locales no sensibles).

## 2. Arquitectura

**Stack propuesto en el prompt: se mantiene.** Flutter + Supabase es adecuado: Postgres con RLS
resuelve la autorización en la base (la app nunca es la única barrera), Storage cubre imágenes y
las Edge Functions permiten alojar la lógica de pagos con secretos fuera del APK. No hay una
alternativa claramente superior que justifique cambiarlo.

Capas por funcionalidad (*feature-first*):

```
presentation/  pantallas y widgets (sin acceso directo a Supabase)
   │  ref.watch / ref.read
data/          repositorios + providers Riverpod (únicos que hablan con Supabase)
   │
domain/        modelos inmutables, enums y reglas puras (testeables sin red)
```

Reglas de negocio críticas **duplicadas a propósito en la base** (triggers + RLS): la UI valida
para dar buena experiencia, la base valida para que nadie pueda saltearla con un cliente propio.

- Montos recaudados y contadores: sólo los escriben triggers `security definer`.
- Edad mínima: se valida en el trigger de alta de usuario.
- Estados de historia: el autor no puede autodesocultar una historia moderada.
- Secretos (service role, Mercado Pago): sólo en Edge Functions / variables del servidor.

### Estructura de carpetas

```
lib/
  app/                 MaterialApp, router y guardas de sesión
  core/                config, tema, tipografía, utilidades, widgets reutilizables
  features/
    onboarding/        splash y bienvenida
    auth/              registro, login, recuperación de contraseña
    stories/           feed, explorar, detalle, "Contá tu historia", actualizaciones
    activity/          guardadas, acompañadas (Fase 2: notificaciones, seguidas)
    comments/          comentarios (Fase 2: respuestas y reacciones)
    contributions/     colaboraciones (se reemplaza en Fase 3 por donations + pagos)
    profile/           perfil propio/ajeno, edición, configuración, eliminar cuenta
    home/              navegación inferior de 5 secciones
supabase/
  migrations/          SQL versionado (un archivo por cambio, nunca se edita uno aplicado)
  functions/           (Fase 3) Edge Functions de Mercado Pago
  tests/               stub de Supabase + pruebas de RLS
docs/                  este documento y políticas legales (Fase 4/5)
test/                  tests de Dart
```

## 3. Esquema de base de datos

Estado por fase. ✅ = implementado y probado.

| Tabla | Fase | Propósito |
|---|---|---|
| `profiles` ✅ | 1 | Alias, foto, bio, estado de cuenta, privacidad. Sin email. |
| `private_profiles` ✅ | 1 | Fecha de nacimiento, aceptación de términos. Sólo la ve su dueño. |
| `story_categories` ✅ | 1 | Catálogo de las 10 categorías (slug, nombre, ícono, orden). |
| `stories` ✅ | 1 | Historia, urgencia declarada, formas de ayuda, objetivo, contadores calculados. |
| `story_updates` ✅ | 1 | Novedades, "recibí ayuda", "necesidad resuelta", agradecimientos. |
| `comments` ✅ | 2 | Comentarios. Se agrega `parent_id` para respuestas (no hace falta tabla aparte). |
| `supports` ✅ → `reactions` | 2 | "Acompañar" pasa a reacciones ❤️ 🤝 🙏 (una por persona e historia). |
| `saved_stories` ✅ | 2 | Guardadas. |
| `follows` | 2 | Seguir historias para recibir novedades. |
| `notifications` | 2 | Bandeja in-app, generada por triggers; push con FCM. |
| `contributions` ✅ → `donations` | 3 | Intención de colaborar (monto, mensaje, anónimo). |
| `payment_transactions` | 3 | Operaciones del proveedor: id externo único, estado, comisión, neto, raw del webhook. |
| `payment_accounts` | 3 | Cuenta Mercado Pago vinculada por OAuth del destinatario (tokens cifrados, sólo servidor). |
| `reports` ✅ | 4 | Denuncias con las 7 categorías del prompt y estado de revisión. |
| `blocked_users` | 4 | Bloqueos; RLS oculta contenido entre usuarios bloqueados. |
| `admin_users` | 4 | Roles: `moderator`, `admin`. |
| `moderation_actions` | 4 | Registro inmutable de toda acción administrativa con motivo. |

Ordenamientos del feed: **más recientes** (por defecto), **más acompañadas**, **mayor urgencia
declarada**, **todavía necesitan colaboración**. No hay algoritmo de relevancia: el feed por
defecto es cronológico y toda historia aparece, tenga o no interacción.

## 4. Riesgos

### Técnicos
| Riesgo | Mitigación |
|---|---|
| No poder compilar Android en la nube | Compilar local; o habilitar `dl.google.com` en el entorno. |
| Spam / cuentas automatizadas | Confirmación de email, CAPTCHA de Supabase Auth (hCaptcha/Turnstile) y límites por usuario en la base (Fase 4). |
| Imágenes con datos sensibles (EXIF/GPS) | `image_picker` re-codifica al redimensionar; se agrega limpieza explícita en Fase 4. |
| Webhooks duplicados o falsos | Firma `x-signature` de MP, consulta del pago a la API antes de aceptarlo, `unique(provider, external_id)`. |
| Crecimiento del feed | Índices por estado/fecha/categoría; paginación por rango; luego cursor. |

### Legales (Argentina) — requieren revisión de un/a abogado/a
- **Ley 25.326 de Protección de Datos Personales:** política de privacidad, finalidad, derechos
  ARCO (acceso, rectificación, supresión), inscripción de la base ante la AAIP, datos de salud
  como dato sensible: la app desaconseja publicarlos y no los pide.
- **Intermediación de fondos:** la plataforma **no debe recibir ni custodiar dinero de terceros**
  (podría encuadrarse como actividad regulada por BCRA/UIF). Por eso el diseño es de **pago directo
  al destinatario** mediante el modelo marketplace de Mercado Pago (cada persona vincula su
  cuenta por OAuth y cobra en ella; la plataforma, opcionalmente, una comisión explícita).
- **Prevención de lavado (UIF) y fraude:** límites de montos, registro de operaciones, denuncias,
  suspensión de cuentas y colaboración con requerimientos judiciales.
- **Defensa del consumidor (Ley 24.240) y términos claros:** las colaboraciones son voluntarias y
  la plataforma no garantiza la veracidad de cada historia.
- **Menores:** sin cuentas de menores de 18; prohibido exponer datos o imágenes identificables de
  niñas, niños y adolescentes.
- **Google Play:** política de contenido generado por usuarios (denuncias, bloqueo, moderación),
  formulario de seguridad de datos y política de privacidad pública. Las colectas a particulares
  deben respetar la política de pagos de Play; se revisa antes de publicar.
- **Impuestos:** lo recibido puede tener implicancias para quien recibe; se informa en la política
  de colaboraciones sin dar asesoramiento fiscal.

## 5. Plan por fases

| Fase | Contenido | Estado |
|---|---|---|
| 1 | Proyecto, arquitectura, Supabase, auth, perfiles, feed, explorar, categorías, ordenamientos, "Contá tu historia", edición, fotos, detalle, splash, bienvenida, navegación de 5 secciones | ✅ (ver §6) |
| 2 | Respuestas, reacciones ❤️🤝🙏, compartir con link público, seguir, notificaciones in-app + push | Pendiente |
| 3 | Donaciones con Mercado Pago marketplace, webhooks firmados, idempotencia, estados, reembolsos, comisiones, conciliación | Pendiente: requiere credenciales |
| 4 | Panel admin (roles, denuncias, ocultar/restaurar, suspender, auditoría), bloqueos, anti-spam, límites | Pendiente |
| 5 | Pruebas completas, políticas legales, ícono, APK y AAB firmados, ficha de Google Play | Pendiente |

## 6. Bitácora de fases

### Fase 1 — completada (23/11/2026)

**Desarrollado:** splash nativo + splash Flutter, bienvenida (3 pasos, se recuerda localmente),
navegación de 5 secciones con "Publicar" destacado, Inicio cronológico, Explorar (búsqueda,
10 categorías, 4 ordenamientos), tarjetas rediseñadas, "Contá tu historia" (urgencia declarada,
motivo, formas de ayuda, reglas de la comunidad), detalle con transparencia de lo recaudado y
acciones del autor (novedad, recibí ayuda, resuelta, cerrar, reabrir, agradecimiento),
Actividad (guardadas y acompañadas), identidad verde + tipografía Nunito Sans incluida en la app.

**Base de datos:** migración `20261123100000_fase1_categorias_urgencia.sql` (catálogo
`story_categories`, urgencia, formas de ayuda, tipos de novedad, `funding_updated_at`,
`needs_funding`, índices de orden). Probada sobre base vacía y sobre datos previos.

**Errores encontrados y corregidos durante las pruebas:**
1. *Privacidad:* la vista del feed exponía `location_text` aunque el autor desactivara "mostrar
   ubicación". Ahora la ubicación es opcional por historia y se quitó el ajuste engañoso.
2. *Formato de moneda:* `es_AR` de `intl` producía `12.500 $`; se corrigió a `$ 12.500`.
3. *Validación:* los formularios en `ListView` no validaban campos fuera de pantalla; se pasaron
   a `SingleChildScrollView`.
4. *Layout:* el botón "Quiero ayudar" se cortaba en pantallas de 390 px; ahora ocupa el ancho.

**Pruebas:** `flutter analyze` sin observaciones; 24 tests de Dart (dominio, formatos, consultas,
widgets); pruebas SQL de RLS y reglas; capturas de 5 pantallas (`tool/screenshots`).

**Pendiente de la fase:** probar contra un proyecto Supabase real (faltan credenciales) y en un
dispositivo Android (falta SDK en este entorno).

Decisión sobre colaboraciones en esta etapa: se mantiene el flujo existente de **aporte registrado
por quien colabora y confirmado por quien lo recibe**, claramente señalizado en la app como
"sin pagos integrados". Es la alternativa de prueba honesta que pide el prompt hasta la Fase 3.

### Identidad visual — completada (24/11/2026)
Ver `docs/IDENTIDAD_VISUAL.md`. Logo original (vector), ícono adaptativo y splash de Android,
Fraunces + Nunito Sans, íconos Lucide vía `AppIcons`, 7 ilustraciones propias, fotos procesadas
en el teléfono (sin EXIF, miniatura y blurhash; migración `20261124090000_imagenes_optimizadas.sql`),
esqueletos de carga, transiciones y animaciones que respetan "quitar animaciones".
Hallazgo: `phosphor_flutter` 2.1 no compila con Flutter 3.50 (`IconData` es `final`); se usó Lucide.

### Acceso sólo con alias (24/11/2026)
Decisión del producto: entrar sin email ni contraseña. Se usan **usuarios anónimos de Supabase
Auth** (cuenta real; RLS sin cambios). Mayoría de edad por declaración explícita. Opción de
proteger la cuenta vinculando email. Migración `20261124120000_acceso_solo_alias.sql` con límites
anti-spam (3 historias/día, 30 comentarios/hora, 10 novedades/día, 20 aportes/día, 20 denuncias/día).
Riesgo: más fácil crear cuentas descartables → activar CAPTCHA de Supabase antes de publicar.

### Pendiente: administrador general
El usuario pidió que la cuenta **A.G.R** sea administradora general más adelante (rol `admin`,
panel de moderación y registro de acciones, Fase 4).
