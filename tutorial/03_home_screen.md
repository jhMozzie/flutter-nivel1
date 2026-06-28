# 03 — HomeScreen

## ¿Qué construimos aquí?

La pantalla principal que tiene 3 tarjetas. Al tocar cada una,
navegas a un proyecto diferente.

**Conceptos que aprenderás:**
- `Scaffold` y `SafeArea`
- `Column` con `Expanded`
- `Container` con gradientes y bordes
- `GestureDetector` para detectar toques
- `Navigator.push()` para navegar

---

## Paso 1 — Crea el archivo

**Ruta:** `lib/features/home/home_screen.dart`

Empieza con el esqueleto mínimo:

```dart
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: const Center(
          child: Text('Home', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
```

> **Verifica:** Corre la app — pantalla negra con "Home" en el centro.

---

## Paso 2 — Entiende Scaffold y SafeArea

```
┌─────────────────────────┐
│  🔋 barra de estado     │  ← SafeArea lo respeta automáticamente
│─────────────────────────│
│                         │
│      body               │  ← aquí va tu contenido
│                         │
│─────────────────────────│
│  📱 barra navegación    │  ← SafeArea lo respeta automáticamente
└─────────────────────────┘
```

- `Scaffold` = la carcasa de la pantalla. Tiene slots para appBar, body, FAB, etc.
- `SafeArea` = asegura que tu contenido no quede bajo la muesca del iPhone
  o la barra de navegación de Android.

---

## Paso 3 — Agrega el header

Reemplaza el `Center` con una `Column` y agrega el encabezado:

```dart
body: SafeArea(
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    //                                  ↑ 24px a izquierda y derecha
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      //                  ↑ alinea hijos al inicio (izquierda)
      children: [
        const SizedBox(height: 32),   // espacio desde arriba

        // Badge "NIVEL 1"
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF6C63FF).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
            ),
          ),
          child: const Text(
            'NIVEL 1 · SIN BACKEND',
            style: TextStyle(
              color: Color(0xFF9C8FFF),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Título principal
        const Text(
          'Fundamentos\ny UI Estática',
          style: TextStyle(
            color: Colors.white,
            fontSize: 34,
            fontWeight: FontWeight.bold,
            height: 1.2,   // interlineado
          ),
        ),

        const SizedBox(height: 10),

        // Subtítulo
        Text(
          'Aprende modelos, widgets y layouts.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 15,
          ),
        ),
      ],
    ),
  ),
),
```

> **Verifica:** El header aparece arriba a la izquierda con el badge morado.

---

## Paso 4 — Añade las tarjetas de proyecto

Las 3 tarjetas deben dividirse el espacio disponible en partes iguales.
Para eso usamos `Expanded`:

```dart
// Después del subtítulo, dentro de la Column principal:
const SizedBox(height: 40),

// Expanded ocupa TODO el espacio restante de la Column
Expanded(
  child: Column(
    children: [
      // Cada Expanded dentro de esta Column ocupa 1/3 del espacio
      Expanded(
        child: _ProjectCard(
          number: '01',
          title: 'Tarjeta Digital',
          description: 'Modelo UserProfile · Layout estático',
          gradientColors: const [Color(0xFF6C63FF), Color(0xFF3D5A80)],
          icon: Icons.contact_page_outlined,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TarjetaDigitalScreen()),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Expanded(
        child: _ProjectCard(
          number: '02',
          title: 'Catálogo Fijo',
          description: 'Modelo Product · GridView · Lista',
          gradientColors: const [Color(0xFF10B981), Color(0xFF065F46)],
          icon: Icons.grid_view_rounded,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CatalogoScreen()),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Expanded(
        child: _ProjectCard(
          number: '03',
          title: 'Instagram UI',
          description: 'Modelos Post & Story · Feed scroll',
          gradientColors: const [Color(0xFFF97316), Color(0xFFEC4899)],
          icon: Icons.photo_camera_outlined,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const InstagramScreen()),
          ),
        ),
      ),
      const SizedBox(height: 24),
    ],
  ),
),
```

**¿Cómo funciona `Expanded` aquí?**

```
Column principal
├── Header (tamaño fijo)
└── Expanded ← ocupa TODO lo que sobra
      └── Column de tarjetas
            ├── Expanded ← 1/3 del espacio
            ├── SizedBox(16)
            ├── Expanded ← 1/3 del espacio
            ├── SizedBox(16)
            └── Expanded ← 1/3 del espacio
```

---

## Paso 5 — Crea el widget `_ProjectCard`

Fuera de la clase `HomeScreen`, al final del archivo:

```dart
class _ProjectCard extends StatelessWidget {
  final String number;
  final String title;
  final String description;
  final List<Color> gradientColors;
  final IconData icon;
  final VoidCallback onTap;  // VoidCallback = () → void (función sin retorno)

  const _ProjectCard({
    required this.number,
    required this.title,
    required this.description,
    required this.gradientColors,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,   // ejecuta la función que recibimos como parámetro
      child: Container(
        decoration: BoxDecoration(
          // gradiente de fondo semitransparente
          gradient: LinearGradient(
            colors: [
              gradientColors[0].withValues(alpha: 0.12),
              gradientColors[1].withValues(alpha: 0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: gradientColors[0].withValues(alpha: 0.25),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              // Ícono con gradiente
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: gradientColors),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),

              const SizedBox(width: 18),

              // Textos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Proyecto $number',
                      style: TextStyle(
                        color: gradientColors[0],
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.42),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              // Flecha →
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: gradientColors[0].withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: gradientColors[0],
                  size: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

## Paso 6 — Entiende Navigator

```dart
// PUSH: apila una nueva pantalla encima de la actual
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const TarjetaDigitalScreen()),
);

// POP: regresa a la pantalla anterior (quita la actual de la pila)
Navigator.pop(context);
```

```
Pila de pantallas:
[ HomeScreen ]              ← inicial
[ HomeScreen | TarjetaDigital ]   ← después de push
[ HomeScreen ]              ← después de pop (en TarjetaDigital)
```

`MaterialPageRoute` define la animación de transición.
El parámetro `builder: (_)` es una función que retorna el widget de la nueva pantalla.
El `_` es el `context` que en este caso no necesitamos usar.

---

## Conceptos de este archivo

| Concepto | Qué hace |
|---|---|
| `Scaffold` | Estructura base de la pantalla |
| `SafeArea` | Respeta muesca y barra de sistema |
| `Column` | Organiza hijos verticalmente |
| `Expanded` | Hijo que ocupa el espacio restante |
| `Padding` | Espacio interno |
| `SizedBox` | Espacio fijo entre widgets |
| `Container` + `BoxDecoration` | Caja con gradiente, bordes y esquinas redondeadas |
| `GestureDetector` | Detecta el toque del usuario |
| `VoidCallback` | Tipo de una función `() → void` |
| `Navigator.push()` | Navega a nueva pantalla |
| `MaterialPageRoute` | Define la transición de pantalla |
