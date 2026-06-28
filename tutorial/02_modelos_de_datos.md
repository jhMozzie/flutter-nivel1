# 02 — Modelos de Datos (domain/models/)

## ¿Por qué NO usar Map en la UI?

La tarea dice explícitamente: **"No uses Map directamente en la UI"**.
Aquí está el por qué con un ejemplo real:

```dart
// ❌ CON MAP — peligroso
Map<String, dynamic> product = {
  'naem': 'AirPods',   // typo en 'name' — Dart no te avisa
  'price': '249.99',   // es String, no double — error en runtime
};

// El error aparece cuando el USUARIO ya usa la app:
Text(product['name'].toString())   // null — crash silencioso
```

```dart
// ✅ CON CLASE — seguro
class Product {
  final String name;
  final double price;
  const Product({required this.name, required this.price});
}

// El error aparece cuando TÚ escribes el código:
Product(naem: 'AirPods')  // ← ERROR inmediato en el editor, antes de correr
```

> El compilador es tu aliado. Las clases hacen que los errores aparezcan
> mientras escribes, no cuando el usuario ya usa tu app.

---

## Anatomía de una clase Dart

```dart
class UserProfile {
  //  ↓ final: el valor NO puede cambiar después de asignarse
  final String id;
  final String name;
  final String role;

  // Constructor con parámetros nombrados
  //        ↓ const: se crea en compilación, más eficiente
  const UserProfile({
    //  ↓ required: obligatorio — no puedes crear un UserProfile sin esto
    required this.id,
    //           ↑ this.id es un shortcut:
    //             equivale a escribir: required String id) { this.id = id; }
    required this.name,
    required this.role,
  });
}
```

---

## Crear un objeto desde el modelo

```dart
// Con datos hardcodeados (NIVEL 1 — sin backend)
const UserProfile _profile = UserProfile(
  id: '001',
  name: 'Alex Rivera',
  role: 'Flutter Developer',
);

// Acceder a los datos
Text(_profile.name)    // "Alex Rivera"
Text(_profile.role)    // "Flutter Developer"
```

---

## Modelo 1 — UserProfile

**Archivo:** `lib/domain/models/user_profile.dart`

```dart
class UserProfile {
  final String id;
  final String name;
  final String role;
  final String company;
  final String email;
  final String phone;
  final String location;
  final String avatarUrl;
  final String linkedIn;
  final String github;
  final String website;

  const UserProfile({
    required this.id,
    required this.name,
    required this.role,
    required this.company,
    required this.email,
    required this.phone,
    required this.location,
    required this.avatarUrl,
    required this.linkedIn,
    required this.github,
    required this.website,
  });
}
```

---

## Modelo 2 — Product (con getter)

**Archivo:** `lib/domain/models/product.dart`

```dart
class Product {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final String category;
  final double rating;
  final int reviewCount;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.rating,
    required this.reviewCount,
  });

  // getter: propiedad calculada
  // No guarda datos, los DERIVA de los datos que ya tiene
  // Uso: product.formattedPrice → "$249.99"
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
  //                                        ↑ siempre 2 decimales
}
```

**¿Qué es un getter?**

```dart
// Sin getter — tienes que calcular cada vez que lo usas en la UI
Text('\$${product.price.toStringAsFixed(2)}')  // feo y repetitivo

// Con getter — limpio y reutilizable
Text(product.formattedPrice)  // limpio
```

---

## Modelo 3 — InstagramPost (con valor por defecto)

**Archivo:** `lib/domain/models/instagram_post.dart`

```dart
class InstagramPost {
  final String id;
  final String username;
  final String userAvatarUrl;
  final String imageUrl;
  final String caption;
  final int likes;
  final int commentsCount;
  final String timeAgo;
  final bool isLiked;   // ← tiene valor por defecto
  final bool isSaved;   // ← tiene valor por defecto

  const InstagramPost({
    required this.id,
    required this.username,
    required this.userAvatarUrl,
    required this.imageUrl,
    required this.caption,
    required this.likes,
    required this.commentsCount,
    required this.timeAgo,
    this.isLiked = false,  // opcional — si no se pasa, es false
    this.isSaved = false,  // opcional — si no se pasa, es false
  });

  // getter para formatear likes: 1247 → "1.2k"
  String get formattedLikes {
    if (likes >= 1000) return '${(likes / 1000).toStringAsFixed(1)}k';
    return likes.toString();
  }
}
```

**Parámetros opcionales con valor por defecto:**

```dart
// required = obligatorio
// this.isLiked = false → opcional, si no lo pasas vale false

InstagramPost(
  id: '1',
  username: 'ana.dev',
  // ... otros required ...
  // isLiked y isSaved NO son required, tienen default false
)
```

---

## Modelo 4 — InstagramStory

**Archivo:** `lib/domain/models/instagram_story.dart`

```dart
class InstagramStory {
  final String id;
  final String username;
  final String avatarUrl;
  final bool isSeen;   // ¿ya viste esta story?
  final bool isOwn;    // ¿es tu propia story?

  const InstagramStory({
    required this.id,
    required this.username,
    required this.avatarUrl,
    this.isSeen = false,
    this.isOwn = false,
  });
}
```

---

## Tabla resumen de conceptos

| Concepto | Qué significa | Ejemplo |
|---|---|---|
| `class` | Define un nuevo tipo de dato | `class Product { ... }` |
| `final` | El valor no cambia después de asignarse | `final String name;` |
| `const` constructor | El objeto se crea en compilación | `const Product({...})` |
| `required this.x` | Parámetro obligatorio con shortcut | `required this.name` |
| `this.x = false` | Parámetro opcional con valor por defecto | `this.isLiked = false` |
| `get x =>` | Propiedad calculada (getter) | `String get formattedPrice` |

---

## ¿Cómo usar los modelos en la UI?

```dart
// 1. Importar el modelo
import '../../domain/models/product.dart';

// 2. Crear instancia con datos hardcodeados
const Product miProducto = Product(
  id: '1',
  name: 'AirPods Pro',
  price: 249.99,
  imageUrl: 'https://...',
  category: 'Electrónica',
  rating: 4.8,
  reviewCount: 2341,
);

// 3. Usar en la UI con acceso tipado
Text(miProducto.name)              // "AirPods Pro"
Text(miProducto.formattedPrice)    // "$249.99"
Text(miProducto.category)          // "Electrónica"
```
