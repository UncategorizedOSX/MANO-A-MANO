# MANO A MANO — Identidad visual

## Principios
1. **Las personas primero.** La foto real y el relato son protagonistas; la interfaz se corre.
2. **Calma, no urgencia artificial.** Sin rojos de alarma, contadores ni parpadeos.
3. **Cercanía profesional.** Bordes redondeados, mucho aire y tipografía cálida. Nada infantil.
4. **Honestidad visual.** Una historia sin foto se muestra sin foto. Las ilustraciones de la
   marca **nunca** se usan como imagen de una historia.

## Logotipo
Dos trazos —dos manos— que se cruzan abajo y forman un corazón **abierto** arriba: el corazón
sólo se completa cuando alguien tiende la otra mano. El trazo oscuro pasa por delante con un
corte que da profundidad.

- Isotipo: `assets/brand/logo.svg` (y `logo_on_green.svg` para fondos verdes).
- En la app se dibuja con `BrandMark` (vector, nítido en cualquier densidad).
- Wordmark: "MANO A MANO" en Nunito Sans ExtraBold con espaciado amplio; la "A" central en verde suave.
- Ícono de Android: isotipo blanco y verde suave sobre verde profundo (ícono adaptativo).

## Paleta
| Token | Color | Uso |
|---|---|---|
| Verde profundo | `#1F5A44` | Marca, acciones principales, textos destacados |
| Verde suave | `#8CC7A1` | Acompañar, progreso alcanzado, acentos |
| Verde suave fondo | `#E8F3EC` | Chips, contenedores positivos |
| Blanco cálido | `#FBF8F3` | Fondo de la app |
| Beige sutil | `#F1E9DD` | Superficies secundarias, ilustraciones, placeholders |
| Arena | `#E3CDB0` | Urgencia declarada (sin alarmismo) |
| Tinta | `#1E2421` / gris `#6B6F6C` | Textos principales / secundarios |

## Tipografía
- **Fraunces** (serif "suave", OFL) sólo para titulares grandes: bienvenida, título de la
  historia en el detalle y encabezados. Aporta el tono editorial y humano.
- **Nunito Sans** para todo lo demás: lectura cómoda en pantallas chicas.
Ambas se incluyen en la app (sin descargas en tiempo de ejecución).

## Íconos
**Lucide** (trazo redondeado y consistente; peso 600 para estados activos). Se evaluó Phosphor, pero su versión actual no compila con Flutter 3.50.
Se usan a través de `AppIcons`, un único catálogo semántico (`AppIcons.accompany`,
`AppIcons.save`…), así cambiar un ícono se hace en un solo lugar.

## Ilustraciones propias
Línea verde profunda de trazo único sobre una forma orgánica beige, con un acento verde suave.
Abstractas a propósito: objetos y gestos (una carta, un brote, un marcador), nunca personas
que parezcan "casos". Se usan en bienvenida, estados vacíos, errores y mensajes de acompañamiento.

## Fotos de las historias
- Siempre las sube la persona que cuenta la historia.
- Al subirla, la app genera **en el teléfono**: versión de 1600 px (detalle), miniatura de
  720 px (feed) y un **blurhash** (vista previa difuminada de ~30 caracteres).
- El feed carga la miniatura, decodificada al tamaño en pantalla; mientras carga se ve el
  blurhash con la proporción real, sin saltos de diseño.
- Historias sin foto: tarjeta tipográfica con el ícono de la categoría. Sin imágenes de relleno.

## Movimiento
Suave, corto (150–450 ms) y con propósito:
- Transiciones entre pantallas con *shared axis* / *fade through* (paquete oficial `animations`).
- Foto de la tarjeta → detalle con `Hero`.
- Barras de progreso que se llenan al aparecer y al cambiar.
- "Acompañar" y "Guardar" con un pequeño rebote; las tarjetas entran con un leve fundido.
- Esqueletos con brillo suave mientras cargan las listas.
- Se respeta "Quitar animaciones" del sistema (`MediaQuery.disableAnimations`).

### ¿Lottie o Rive?
**No en esta versión.** Todo el movimiento anterior se logra con animaciones nativas de Flutter,
más livianas y sin archivos extra. Usarlos sólo tendría sentido con una animación de marca
diseñada a medida (por ejemplo, el logo "cerrándose" al resolver una necesidad). Queda como
mejora futura con un archivo original; no se agregan animaciones genéricas de catálogo.
