# MANO A MANO

> "Una historia puede cambiar una vida. Una mano puede hacer la diferencia."

Una comunidad donde las personas que atraviesan situaciones difíciles cuentan su historia,
dicen qué necesitan y reciben ayuda voluntaria: apoyo emocional, difusión y colaboración económica.

**Stack:** Flutter 3.50 (Dart 3.14) · Supabase (Auth, PostgreSQL, Storage, RLS) · Riverpod 3 · go_router.

Arquitectura, esquema de datos, riesgos y estado de cada fase: [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md).
Identidad visual (logo, paleta, tipografía, íconos, ilustraciones, fotos y movimiento): [`docs/IDENTIDAD_VISUAL.md`](docs/IDENTIDAD_VISUAL.md).

## Qué incluye esta versión

| Área | Funcionalidad |
|---|---|
| Cuenta | **Entrada sólo con alias** + declaración de mayoría de edad (cuenta anónima de Supabase); opción de proteger la cuenta con email; login, logout, recuperar contraseña por deep link, editar perfil y foto, cambio de alias cada 30 días, eliminar cuenta (borra datos e imágenes). |
| Privacidad | El alias es la única identidad pública. Email y fecha de nacimiento nunca se exponen (tabla `private_profiles`, sólo la ve su dueño). Opción de ocultar ubicación y desactivar comentarios. |
| Feed | Historias paginadas, filtro por categoría, búsqueda, pull-to-refresh. Cada tarjeta: foto, título, alias, ubicación aproximada, categoría, relato, objetivo, reunido, %, colaboradores, y botones Colaborar / Acompañar / Comentar / Compartir / Guardar. |
| Historias | Crear/editar/eliminar con foto opcional, marcar "objetivo cumplido", cerrar/reabrir, **actualizaciones** para contar cómo sigue y el desenlace. |
| Comunidad | Comentarios (el autor puede moderar los de su historia), "Acompañar", guardadas, compartir por cualquier app, perfiles públicos, denuncias de historias/comentarios/perfiles. |
| Colaboración económica | Ver sección siguiente. |

### Cómo funcionan las colaboraciones (y por qué así)

El prompt pide no simular funcionalidades críticas. Procesar pagos de verdad requiere una cuenta
de un procesador (Mercado Pago, Stripe…), credenciales y, por cómo funcionan las donaciones entre
particulares, decisiones legales/fiscales que tienen que tomar ustedes. Esta versión hace algo real
sin intermediar dinero:

1. Quien publica indica **cómo recibir aportes**: un link de pago (https) o alias/CBU/CVU.
2. Quien colabora paga **por fuera de la app** y registra su aporte (monto, mensaje, opción anónima).
3. El autor ve los aportes y marca **"Lo recibí"** o **"No lo recibí"**.
4. Sólo los aportes **confirmados** suman al total reunido y al contador de colaboradores.
   Lo calcula un trigger en la base: nadie puede editar esos números desde el cliente.

La pantalla avisa claramente que la plataforma no procesa pagos ni verifica identidades.
El siguiente paso natural es integrar Mercado Pago Checkout Pro con una Edge Function + webhook
para que la confirmación sea automática (ver "Próximos pasos").

## Estructura

```
lib/
  app/                 router (auth guard, deep link de recuperación) y MaterialApp
  core/                config, tema, validadores, errores, widgets comunes
  features/
    auth/              registro, login, recuperación de contraseña
    stories/           dominio, repositorio, feed, detalle, formulario, guardadas
    comments/          comentarios
    contributions/     colaborar y revisión de aportes por el autor
    profile/           perfil, edición, configuración y eliminación de cuenta
    home/              navegación inferior
supabase/
  migrations/          esquema, triggers, vistas, RLS y Storage
  tests/               stub de Supabase + pruebas de RLS en SQL
test/                  tests unitarios de Dart
```

Nota: desde Flutter 3.47 Material vive en el paquete `material_ui`, por eso los imports son
`package:material_ui/material_ui.dart`.

## Puesta en marcha

### 1. Supabase

1. Crear un proyecto en <https://supabase.com>.
2. Ejecutar `supabase/migrations/20261123000000_initial_schema.sql`
   (SQL Editor, o `supabase link` + `supabase db push` con la CLI).
3. **Authentication → Sign In / Providers:** activar **Allow anonymous sign-ins** (la entrada
   principal es sólo con alias, sin email). Recomendado antes de publicar: activar CAPTCHA.
4. **Authentication → URL Configuration → Redirect URLs:** agregar `app.manoamano://auth-callback`
   (lo usa quien protege su cuenta con email).
5. Copiar la URL del proyecto y la **publishable key** (Project Settings → API Keys).

### 2. App

```bash
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://TU-PROYECTO.supabase.co --dart-define=SUPABASE_KEY=sb_publishable_xxx
```

Si faltan esas variables la app muestra una pantalla de configuración: nunca arranca con datos falsos.
Opcional: `--dart-define=SHARE_BASE_URL=https://tu-dominio/h` para incluir un link al compartir.

### 3. Tests

```bash
flutter analyze && flutter test
```

Pruebas de seguridad de la base (PostgreSQL 15+ local, sin Supabase):

```bash
supabase/tests/run.sh mam_test
```

Capturas de pantalla sin backend (datos de ejemplo sólo para la herramienta):

```bash
flutter test tool/screenshots/screenshots_test.dart --update-goldens
```

Verifican, entre otras cosas: rechazo de menores de 18, que nadie pueda falsear montos ni
contadores, que quien colabora no pueda autoconfirmar su aporte, que el autor no pueda
colaborar consigo mismo, privacidad de aportes anónimos, aislamiento de carpetas en Storage
y borrado en cascada al eliminar la cuenta.

## Generar APK y AAB para Google Play

1. Crear la clave de firma (una sola vez, **guardarla y respaldarla**):
   ```bash
   keytool -genkey -v -keystore ~/manoamano-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Crear `android/key.properties` (está en `.gitignore`):
   ```properties
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=/ruta/absoluta/manoamano-upload.jks
   ```
3. Compilar:
   ```bash
   flutter build appbundle --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_KEY=...
   ```
   ```bash
   flutter build apk --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_KEY=...
   ```
   Salidas: `build/app/outputs/bundle/release/app-release.aab` y `build/app/outputs/flutter-apk/app-release.apk`.

ID de aplicación: `app.manoamano` (cambialo en `android/app/build.gradle.kts` antes del primer
envío a Play si preferís otro; después no se puede cambiar).

## Pendiente antes de publicar en Google Play

- Términos de uso y política de privacidad publicados en una URL (Play la exige), y enlazarlos desde el registro.
- Panel de moderación para revisar `reports` y ocultar contenido (`status = 'hidden'` / `account_status = 'suspended'` con la service role).
- Formulario de "Seguridad de los datos" de Play Console (email, fotos, contenido generado por usuarios).
- Política de Play sobre contenido generado por usuarios: ya hay denuncias y moderación por autor; falta bloquear usuarios.

## Próximos pasos sugeridos

- Pagos integrados con Mercado Pago (Edge Function + webhook → aporte confirmado automáticamente).
- Notificaciones push (nuevo aporte, comentario, actualización de una historia guardada).
- App Links (`https://`) para que las historias compartidas abran directo en la app.
- Bloquear usuarios, moderación automática de texto, rate limiting de publicaciones.
