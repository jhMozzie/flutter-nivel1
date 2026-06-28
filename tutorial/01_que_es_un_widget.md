# 01 — ¿Qué es un Widget?

## La idea más importante de Flutter

> En Flutter, **todo es un Widget**.

Un botón es un widget. Un texto es un widget. Un color de fondo es un widget.
Incluso la app entera es un widget. Los widgets se anidan unos dentro de otros
formando un árbol — el **Widget Tree**.

---

## El Widget Tree (árbol de widgets)

Cuando Flutter dibuja tu pantalla, construye un árbol como este:

```
MaterialApp
    └── Scaffold
            ├── AppBar
            │     └── Text("Mi App")
            └── Column
                    ├── Text("Hola")
                    ├── SizedBox(height: 16)
                    └── ElevatedButton
                              └── Text("Toca aquí")
```

Flutter recorre este árbol de arriba hacia abajo para saber qué dibujar en pantalla.

---

## StatelessWidget — widget sin estado

Úsalo cuando tu pantalla o componente **nunca cambia** por sí solo.
Solo muestra información estática.

```dart
class MiTarjeta extends StatelessWidget {
  // super.key le dice a Flutter cómo identificar este widget en el árbol
  const MiTarjeta({super.key});

  // build() es el método que Flutter llama para saber qué dibujar
  // BuildContext = la "posición" de este widget en el árbol
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blue,
      child: Text("Soy un widget estático"),
    );
  }
}
```

**¿Cuándo usarlo?**
- Tarjetas de presentación
- Pantallas que solo muestran datos fijos
- Componentes decorativos

---

## StatefulWidget — widget con estado

Úsalo cuando algo en pantalla **puede cambiar** mientras el usuario interactúa.

```dart
// El StatefulWidget en sí es inmutable (final)
class MiContador extends StatefulWidget {
  const MiContador({super.key});

  // createState() crea el objeto que guarda el estado
  @override
  State<MiContador> createState() => _MiContadorState();
}

// El State sí puede cambiar
class _MiContadorState extends State<MiContador> {
  int _contador = 0;  // ← ESTE es el estado (puede cambiar)

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Contador: $_contador'),
        ElevatedButton(
          onPressed: () {
            setState(() {
              // setState() le dice a Flutter: "algo cambió, redibuja"
              _contador++;
            });
          },
          child: Text('Sumar'),
        ),
      ],
    );
  }
}
```

**¿Cuándo usarlo?**
- Filtros que el usuario puede cambiar (catálogo)
- Formularios
- Tabs, toggles, contadores
- Cualquier cosa que cambie visualmente con interacción

---

## ¿Por qué se llaman "Widgets"?

La palabra viene de "window gadget" (gadget de ventana) — pequeño componente de interfaz.
En Flutter se adoptó como el nombre de cualquier pieza visual, desde la más grande
(toda la app) hasta la más pequeña (un ícono).

---

## Widget vs Método que retorna Widget

Puedes tener widgets de dos formas:

```dart
// FORMA 1: Clase Widget separada (recomendado para componentes reutilizables)
class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(...);
  }
}

// FORMA 2: Método privado dentro de la pantalla (para partes internas)
Widget _buildAvatar() {
  return ClipOval(...);
}
```

**Regla general:**
- Si el widget se usa en **varios lugares** → clase separada
- Si el widget solo existe **dentro de una pantalla** → método `_buildX()`

---

## Widgets más importantes que usamos

| Widget | Para qué sirve |
|---|---|
| `Scaffold` | Estructura base de una pantalla (body, appBar, etc.) |
| `SafeArea` | Evita que el contenido quede bajo la muesca o barra del sistema |
| `Column` | Organiza hijos verticalmente (de arriba a abajo) |
| `Row` | Organiza hijos horizontalmente (de izquierda a derecha) |
| `Container` | Caja con color, borde, padding, sombra y más |
| `Padding` | Agrega espacio interno alrededor de un hijo |
| `SizedBox` | Espacio fijo entre widgets (como un margen) |
| `Expanded` | Hace que un hijo ocupe todo el espacio disponible |
| `Text` | Muestra texto |
| `Icon` | Muestra un ícono de Material Design |
| `Image.network` | Muestra una imagen desde una URL |
| `GestureDetector` | Detecta toques, swipes, etc. en cualquier widget |
| `ListView.builder` | Lista scrolleable que construye items bajo demanda |
| `GridView.builder` | Grid scrolleable que construye items bajo demanda |
| `Stack` | Superpone widgets uno encima del otro |
| `ClipOval` | Recorta su hijo en forma circular |

---

## El método `build(BuildContext context)`

Flutter llama a `build()` automáticamente cuando:
1. El widget se muestra por primera vez
2. Se llama `setState()` (en StatefulWidget)
3. El padre se reconstruye y le pasa nuevos datos

`BuildContext` es la posición del widget en el árbol. Se usa para:
- Navegar a otra pantalla (`Navigator.of(context).push(...)`)
- Acceder al tema (`Theme.of(context)`)
- Obtener el tamaño de pantalla (`MediaQuery.of(context).size`)
