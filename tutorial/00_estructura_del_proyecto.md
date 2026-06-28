# 00 — Estructura del Proyecto

## ¿Por qué organizamos los archivos así?

Cuando un proyecto crece, poner todo en un solo archivo o carpeta se vuelve un caos.
La estructura que usamos separa **qué son los datos** de **cómo se ven los datos**.

---

## La estructura completa

```
flutter_app/
└── lib/                        ← todo tu código Dart vive aquí
    ├── main.dart               ← punto de entrada, arranca la app
    │
    ├── domain/                 ← "el cerebro" — lógica y datos puros
    │   └── models/             ← clases que representan tus datos
    │       ├── user_profile.dart
    │       ├── product.dart
    │       ├── instagram_post.dart
    │       └── instagram_story.dart
    │
    └── features/               ← "la cara" — pantallas y widgets visuales
        ├── home/
        │   └── home_screen.dart
        ├── tarjeta_digital/
        │   └── tarjeta_digital_screen.dart
        ├── catalogo/
        │   ├── catalogo_screen.dart
        │   └── widgets/
        │       └── product_card.dart
        └── instagram_ui/
            ├── instagram_screen.dart
            └── widgets/
                ├── story_bubble.dart
                └── post_card.dart
```

---

## ¿Por qué `domain/`?

`domain` significa **el dominio del problema** — los objetos reales que existen en tu app.

Si tu app es una tienda, el dominio tiene: Productos, Usuarios, Pedidos.
Si tu app es Instagram, el dominio tiene: Posts, Stories, Usuarios.

> **Regla:** En `domain/` NO hay nada visual. Solo clases con datos.

```dart
// domain/models/product.dart
// Este archivo NO sabe que existe Flutter. Solo define qué ES un producto.
class Product {
  final String name;
  final double price;
  const Product({required this.name, required this.price});
}
```

---

## ¿Por qué `features/`?

`features` son las **funcionalidades** de tu app que el usuario puede ver y usar.

Cada feature tiene su propia carpeta con:
- La pantalla principal (`_screen.dart`)
- Sus widgets propios (`widgets/`)

> **Regla:** En `features/` está todo lo visual. Los widgets usan los modelos de `domain/`.

---

## ¿Por qué separar `domain` de `features`?

Imagina que mañana cambias el diseño del catálogo completamente.
Solo tocas archivos en `features/catalogo/`.
El modelo `Product` en `domain/` no cambia — los datos siguen siendo los mismos.

Ahora imagina que mañana un producto necesita tener también un campo `discount`.
Solo tocas `domain/models/product.dart`.
El diseño de las pantallas no cambia.

> Cada parte tiene una sola responsabilidad. Eso hace el código fácil de mantener.

---

## ¿Qué es `main.dart`?

Es el **punto de entrada** de toda la app. Flutter empieza aquí.

```dart
void main() {
  runApp(const FlutterNivel1App());  // arranca la app
}
```

`main()` es la primera función que corre. `runApp()` le dice a Flutter qué widget
mostrar primero. Desde ahí, todo lo demás es una cadena de widgets.

---

## Flujo de datos

```
main.dart
    └── FlutterNivel1App (MaterialApp)
            └── HomeScreen
                    ├── TarjetaDigitalScreen
                    │       └── usa UserProfile (de domain/)
                    ├── CatalogoScreen
                    │       └── usa Product (de domain/)
                    └── InstagramScreen
                            └── usa InstagramPost + InstagramStory (de domain/)
```

Los datos fluyen de arriba hacia abajo: el padre le pasa datos al hijo.

---

## Resumen rápido

| Carpeta | Contiene | Ejemplo |
|---|---|---|
| `domain/models/` | Clases de datos puras | `Product`, `UserProfile` |
| `features/` | Pantallas y widgets visuales | `CatalogoScreen`, `ProductCard` |
| `main.dart` | Punto de entrada | `runApp()` |
