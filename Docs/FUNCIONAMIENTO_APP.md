# VertCalc Pro — Funcionamiento de la app

## 1. Objetivo

VertCalc Pro es una aplicación móvil para el cálculo hidráulico de **vertederos** (rectangulares, triangulares y trapezoidales) y para el ajuste e interpolación de **curvas H vs Q** a partir de datos experimentales.

Permite:

- Calcular **caudal Q** a partir de una **carga H** dada.
- Calcular la **carga H** a partir de un **caudal Q** dado (cálculo inverso).
- Cargar pares experimentales (H, Q) y ajustar una curva potencial **Q = a · Hⁿ** por mínimos cuadrados log-log.
- Buscar bidireccionalmente sobre la curva ajustada (dado H → Q, o dado Q → H).
- Personalizar tamaño de texto, contraste, sistema de unidades (SI / US) y precisión decimal.
- Generar reportes internos de cada cálculo, listos para exportar a PDF en una iteración futura.

## 2. Estructura general

```
lib/
  main.dart                       # Bootstrap: SharedPreferences + ProviderScope
  app.dart                        # MaterialApp + GoRouter (StatefulShellRoute)
  core/
    theme/                        # Colores, tipografía y theme global
    utils/                        # Validators, formatters, constants
    widgets/                      # AppCard, AppInput, AppButton, ResultCard,
                                  # StepperHeader, BottomNav, FormulaChip,
                                  # PageHeader, SegmentedSelector
  features/
    home/                         # Pantalla inicial + thumbnails de módulo
    calculations/
      domain/                     # HydraulicCalculator (servicio puro)
      presentation/               # Pantallas Rectangular, Triangular,
                                  # Trapezoidal y CalculationHub
    curve/
      domain/                     # CurvePoint + CurveFitService
      presentation/               # CurveScreen + HQChart (CustomPainter)
    settings/
      application/                # SettingsController (Riverpod) + persistencia
      presentation/               # SettingsScreen
    reports/
      domain/                     # ReportModel
      application/                # ReportService
      presentation/               # ReportScreen
docs/
  FUNCIONAMIENTO_APP.md
```

La estructura es **feature-first**, separando dominio (lógica pura, sin Flutter), capa de aplicación (controladores Riverpod) y capa de presentación (widgets).

## 3. Pantallas

### 3.1 Inicio (`/`)
- Hero superior con marca y claim "Cálculo hidráulico, simple."
- Grid 2×2 con cuatro módulos: Rectangular, Triangular, Trapezoidal, Curva H vs Q.
- Banner de consejo con unidades esperadas.

### 3.2 Vertedero Rectangular (`/calculation/rectangular`)
- Stepper visual (Datos → Cálculo → Resultado).
- Selector de tipo (con/sin contracciones).
- Campos: H, L, B, P, n, Cd.
- Selector segmentado: calcular Q o calcular H.
- Resultado en tarjeta verde + desglose (Le, √(2g), H^(3/2)).
- Acciones: Limpiar, Reporte, Regresar al menú.

### 3.3 Vertedero Triangular (`/calculation/triangular`)
- Selector de ángulo θ entre 30°, 45°, 60°, 90°, 120°.
- m = tan(θ/2) y Cd ≈ 0.58 se muestran como campos *auto-calculados* (sólo lectura, fondo azul punteado).
- Resultado con desglose (m, Cd, H^(5/2)).

### 3.4 Vertedero Trapezoidal (`/calculation/trapezoidal`)
- Diagrama esquemático Cipolletti (1:4) con CustomPainter.
- Sólo dos parámetros: cresta b y carga H.
- Resultado con desglose (constante 1.859, b, H^(3/2)).

### 3.5 Curva H vs Q (`/curve`)
- Ingreso de pares (H, Q), botón "Agregar punto".
- Lista editable, puntos eliminables, ordenados por H ascendente.
- Gráfica nativa con CustomPainter: ejes, grilla suave, puntos como círculos y curva ajustada continua.
- Chip con la ecuación resultante (Q = a·Hⁿ) y R².
- Búsqueda bidireccional H ↔ Q sobre la curva ajustada.

### 3.6 Ajustes (`/settings`)
- Tamaño de texto: Normal / Grande / Extra (afecta MediaQuery.textScaler globalmente).
- Modo de visualización: Normal / Alto contraste.
- Unidades: SI (m, m³/s) / US (ft, cfs).
- Precisión: 2 a 6 decimales (slider).
- Sobre: versión (2.0.1), última sincronización, cálculos guardados.
- Botón "Guardar preferencias" (persiste con SharedPreferences).

## 4. Módulo Rectangular

**Fórmula:** `Q = (2/3) · Cd · Le · √(2g) · H^(3/2)`, donde `Le = L − 0.1 · n · H`.

- **Q dado H**: cálculo directo.
- **H dado Q**:
  - Si `n = 0` → solución cerrada `H = (Q / ((2/3)·Cd·L·√(2g)))^(2/3)`.
  - Si `n > 0` → punto fijo: a partir de la solución sin contracción se itera reemplazando `Le(H)` hasta convergencia (≈ 60 iteraciones máx., tolerancia 1e-9).

## 5. Módulo Triangular

**Fórmula:** `Q = (8/15) · Cd · √(2g) · tan(θ/2) · H^(5/2)`.

- `m = tan(θ/2)` se calcula automáticamente al elegir θ.
- `Cd = 0.58` se asume estándar para V-notch de pared delgada.
- **H dado Q**: solución cerrada `H = (Q / ((8/15)·Cd·√(2g)·m))^(2/5)`.

## 6. Módulo Trapezoidal (Cipolletti)

**Fórmula:** `Q = 1.859 · b · H^(3/2)`.

Las paredes 1:4 del Cipolletti compensan exactamente la contracción lateral, así que la fórmula no necesita coeficiente Cd ni n.

- **H dado Q**: `H = (Q / (1.859 · b))^(2/3)`.

## 7. Módulo Curva H vs Q

**Modelo:** `Q = a · Hⁿ` (curva potencial).

- Se linealiza tomando logaritmos: `ln Q = ln a + n · ln H`.
- Mínimos cuadrados sobre `(ln H, ln Q)`:
  - `n = (N · Σxy − Σx · Σy) / (N · Σx² − (Σx)²)`
  - `ln a = (Σy − n · Σx) / N`
- Se computa **R²** sobre el ajuste lineal en escala log.

**Búsqueda bidireccional** (sobre la curva ajustada):
- `Q dado H`: `Q = a · Hⁿ`.
- `H dado Q`: `H = (Q / a)^(1/n)`.

La gráfica se dibuja con `CustomPainter`: ejes y grilla, líneas de referencia, puntos como círculos blancos con borde azul y curva continua azul.

## 8. Ajustes

El estado de Ajustes vive en un `StateNotifier` (Riverpod) y se persiste en `SharedPreferences`:

- `textSize` → factor en `MediaQuery.textScaler` (1.0 / 1.15 / 1.3).
- `highContrast` → bordes y textos más fuertes.
- `unitSystem` → conversión transparente al renderizar resultados y desgloses.
- `precision` → decimales en valor principal y desglose.
- `savedCalculations` → contador interno (incrementado al abrir un Reporte).
- `lastSyncIso` → timestamp del último guardado.

## 9. Reportes

Cada módulo de cálculo arma un `ReportModel` con:
- Tipo de cálculo y fecha (DateTime.now()).
- Fórmula aplicada en texto.
- Datos de entrada (con sus unidades).
- Resultado principal (`label`, `value`, `unit`).
- Desglose intermedio.
- Sistema de unidades y precisión usados.

`ReportScreen` lo presenta como pantalla apilada (Navigator.push) con la misma estética de tarjetas. `ReportService.toPlainText` produce una versión en texto plano lista para portapapeles y, en el futuro, para PDF.

## 10. Fórmulas utilizadas

- **Rectangular (Francis):** `Q = (2/3) · Cd · Le · √(2g) · H^(3/2)`, `Le = L − 0.1·n·H`.
- **Triangular (V-notch):** `Q = (8/15) · Cd · √(2g) · tan(θ/2) · H^(5/2)`.
- **Trapezoidal (Cipolletti):** `Q = 1.859 · b · H^(3/2)`.
- **Curva H–Q:** `Q = a · Hⁿ` (mínimos cuadrados log-log).

Constante física: `g = 9.81 m/s²`. Conversión SI → US: `1 m = 3.28084 ft`, `1 m³/s = 35.3146667 cfs`.

## 11. Validaciones

- **Campos requeridos**: todos los inputs numéricos.
- **Números válidos**: se permite punto o coma como separador decimal; un único separador por valor.
- **Positivos** (H, L, B, P, b, Q): rechaza ≤ 0 con mensaje específico.
- **No negativos** (n entero): rechaza negativos.
- **Coeficiente Cd**: rango 0 < Cd ≤ 1.5.
- **Curva H–Q**:
  - Mínimo 2 puntos para poder ajustar.
  - Todos los H y Q deben ser positivos (logaritmos).
  - Si los H son colineales (varianza nula), se reporta el error en pantalla.

## 12. Arquitectura

- **Riverpod** (`flutter_riverpod`) para estado y dependencias. `SharedPreferences` se inyecta como `Override` desde `main()`.
- **GoRouter** con `StatefulShellRoute.indexedStack`: cada tab del bottom-nav es una rama con su propio Navigator, así que las sub-rutas de cálculo conservan la barra inferior.
- **Capas separadas**:
  - `domain/` → cálculo puro (sin Flutter, totalmente testeable).
  - `application/` → controladores y servicios.
  - `presentation/` → widgets, pantallas y CustomPainters.
- **Theme único** (`AppTheme.light()`), paleta centralizada (`AppColors`) y tipografía (`AppTextStyles`).
- **Widgets reutilizables**: `AppCard`, `AppInput`, `AppButton`, `ResultCard`, `StepperHeader`, `BottomNav`, `FormulaChip`, `PageHeader`, `SegmentedSelector`.

Las pantallas no contienen lógica matemática; instancian el servicio (`HydraulicCalculator`, `CurveFitService`) y se limitan a orquestar entrada/salida.

## 13. Cómo ejecutar la app

Requisitos:
- Flutter ≥ 3.19 (Dart ≥ 3.3).
- Android Studio, Xcode o un dispositivo físico.

Pasos:

```bash
flutter pub get
flutter run
```

Para generar el bundle release:

```bash
flutter build apk --release
# o
flutter build ios --release
```

Plataforma probada: Android (objetivo principal). El código no usa APIs específicas de plataforma, por lo que iOS también está soportado.

## 14. Posibles mejoras futuras

- **Exportar reportes a PDF**: `ReportService` ya entrega la representación en texto plano; integrar `printing` + `pdf` para construir el documento.
- **Historial local**: persistir cada `ReportModel` en SQLite (`sqflite`) o Hive, accesible desde una nueva sección "Historial".
- **Sincronización en la nube**: backend opcional (Firebase / Supabase) para respaldar reportes y usar la misma cuenta entre dispositivos.
- **Modo offline completo**: actualmente la app ya funciona offline; reforzar con caching explícito de fuentes (Google Fonts) si la red no está disponible al primer arranque.
- **Exportar datos CSV**: lista de puntos H–Q y reportes a `.csv` con `share_plus`.
- **Mejoras de accesibilidad**: lector de pantalla (semantic labels en cards y resultados), navegación por teclado, modo de daltonismo.
- **Internacionalización**: sustituir literales por `flutter_localizations` (es/en).
- **Tests**: unit tests para `HydraulicCalculator` y `CurveFitService` (servicios puros), widget tests para los flujos clave de cada módulo.
