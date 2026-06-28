# 04 — Tarjeta Digital

## ¿Qué construimos aquí?

Una tarjeta de presentación digital. Una pantalla estática con datos de un perfil.

**Conceptos que aprenderás:**
- Cómo usar un modelo (`UserProfile`) en una pantalla
- Datos `const` hardcodeados a nivel de archivo
- `SingleChildScrollView` para contenido largo
- `Stack` y `Positioned` para superponer elementos
- `ClipOval` para avatar circular
- `Image.network` con `errorBuilder`
- Extraer código en métodos `_buildX()`

---

## Paso 1 — El modelo UserProfile

Primero crea el modelo en `lib/domain/models/user_profile.dart`:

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

## Paso 2 — Los datos hardcodeados

En `lib/features/tarjeta_digital/tarjeta_digital_screen.dart`,
**fuera de la clase** (a nivel de archivo), defines los datos:

```dart
import 'package:flutter/material.dart';
import '../../domain/models/user_profile.dart';

// La _ al inicio significa "privado a este archivo"
// const porque los datos no cambian nunca
const UserProfile _profile = UserProfile(
  id: '001',
  name: 'Alex Rivera',
  role: 'Flutter Developer',
  company: 'TechStudio LATAM',
  email: 'alex.rivera@techstudio.dev',
  phone: '+52 55 1234 5678',
  location: 'Ciudad de México, MX',
  avatarUrl: 'https://i.pravatar.cc/200?img=12',
  linkedIn: 'linkedin.com/in/alexrivera',
  github: 'github.com/alexrivera',
  website: 'alexrivera.dev',
);
```

> **¿Por qué fuera de la clase?**
> Los datos pertenecen al archivo, no al widget.
> El widget solo los lee y los muestra.

---

## Paso 3 — El esqueleto de la pantalla

```dart
class TarjetaDigitalScreen extends StatelessWidget {
  const TarjetaDigitalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080C14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,  // sin color de fondo
        elevation: 0,                          // sin sombra
        leading: IconButton(
          onPressed: () => Navigator.pop(context),  // botón de regreso
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20),
        ),
        title: const Text('Tarjeta Digital', style: TextStyle(color: Colors.white70, fontSize: 16)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        // SingleChildScrollView permite scroll cuando el contenido no cabe en pantalla
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _buildCard(),         // la tarjeta principal
              const SizedBox(height: 20),
              _buildActionButtons(), // botones de abajo
            ],
          ),
        ),
      ),
    );
  }
}
```

---

## Paso 4 — El método `_buildCard()`

```dart
Widget _buildCard() {
  return Container(
    width: double.infinity,  // ocupa todo el ancho disponible
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: const LinearGradient(
        colors: [Color(0xFF141D2E), Color(0xFF1A1035)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      border: Border.all(
        color: const Color(0xFF6C63FF).withValues(alpha: 0.2),
      ),
      // sombra debajo de la tarjeta
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
          blurRadius: 40,
          offset: const Offset(0, 20),  // desplazamiento x:0, y:20
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          _buildAvatar(),
          const SizedBox(height: 20),
          _buildNameSection(),
          const SizedBox(height: 28),
          _buildDivider(),
          const SizedBox(height: 28),
          _buildContactInfo(),
          const SizedBox(height: 28),
          _buildDivider(),
          const SizedBox(height: 28),
          _buildSocialLinks(),
        ],
      ),
    ),
  );
}
```

---

## Paso 5 — El avatar con `Stack`

`Stack` superpone widgets. El orden importa: el último está "encima".

```dart
Widget _buildAvatar() {
  return Stack(
    alignment: Alignment.center,  // centra todos los hijos por defecto
    children: [

      // 1. El anillo de gradiente (el más grande, va abajo)
      Container(
        width: 108,
        height: 108,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF3D5A80)],
          ),
        ),
      ),

      // 2. La foto del avatar (encima del anillo)
      Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF141D2E), width: 3),
        ),
        child: ClipOval(  // ClipOval recorta en forma circular
          child: Image.network(
            _profile.avatarUrl,
            fit: BoxFit.cover,   // la imagen llena el espacio sin deformarse
            errorBuilder: (_, _, _) => Container(  // si falla la red
              color: const Color(0xFF2A2A4A),
              child: const Icon(Icons.person, size: 48, color: Colors.white54),
            ),
          ),
        ),
      ),

      // 3. El punto verde de "en línea" (Positioned lo ubica exactamente)
      Positioned(
        bottom: 4,
        right: 4,
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xFF10B981),  // verde
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF141D2E), width: 2),
          ),
        ),
      ),

    ],
  );
}
```

**¿Cómo funciona `Stack` + `Positioned`?**

```
┌────────────────────┐
│  Container grande  │  ← hijo normal (centrado por alignment)
│   ┌────────────┐   │
│   │  ClipOval  │   │  ← hijo normal (centrado por alignment)
│   │   imagen   │   │
│   └────────────┘  🟢│  ← Positioned (bottom:4, right:4)
└────────────────────┘
```

---

## Paso 6 — Sección de nombre y rol

```dart
Widget _buildNameSection() {
  return Column(
    children: [
      Text(
        _profile.name,   // accede al modelo
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 8),

      // Badge con el rol
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          _profile.role,
          style: const TextStyle(color: Color(0xFF9C8FFF), fontSize: 14),
        ),
      ),

      const SizedBox(height: 10),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.business_rounded, size: 14, color: Colors.white38),
          const SizedBox(width: 6),
          Text(_profile.company, style: const TextStyle(color: Colors.white54, fontSize: 14)),
        ],
      ),
    ],
  );
}
```

---

## Paso 7 — Filas de contacto

Para evitar repetir código, crea una clase auxiliar privada:

```dart
// Al final del archivo
class _InfoRow {
  final IconData icon;
  final String value;
  const _InfoRow(this.icon, this.value);  // constructor posicional (sin nombres)
}
```

Luego úsala en el método:

```dart
Widget _buildContactInfo() {
  // Lista de datos de contacto
  final items = [
    _InfoRow(Icons.email_outlined, _profile.email),
    _InfoRow(Icons.phone_outlined, _profile.phone),
    _InfoRow(Icons.location_on_outlined, _profile.location),
  ];

  // .map() transforma cada item en un widget
  // .toList() convierte el resultado en una lista
  return Column(
    children: items.map((item) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, size: 18, color: const Color(0xFF9C8FFF)),
          ),
          const SizedBox(width: 14),
          Text(item.value, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    )).toList(),
  );
}
```

---

## Paso 8 — Botones de redes sociales

Crea otro widget privado reutilizable:

```dart
class _SocialButton extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _SocialButton({required this.label, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 12)),
      ],
    );
  }
}
```

Úsalo en el método:

```dart
Widget _buildSocialLinks() {
  return const Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      _SocialButton(label: 'LinkedIn', color: Color(0xFF0A66C2), icon: Icons.link_rounded),
      _SocialButton(label: 'GitHub', color: Colors.white70, icon: Icons.code_rounded),
      _SocialButton(label: 'Website', color: Color(0xFF10B981), icon: Icons.language_rounded),
    ],
  );
}
```

---

## Conceptos de este archivo

| Concepto | Qué hace |
|---|---|
| `SingleChildScrollView` | Hace scrolleable un solo hijo cuando no cabe en pantalla |
| `Stack` | Superpone widgets — el último va encima |
| `Positioned` | Ubica un widget en una posición exacta dentro de un Stack |
| `ClipOval` | Recorta su hijo en forma circular |
| `Image.network` | Carga y muestra una imagen desde una URL |
| `errorBuilder` | Widget alternativo si la imagen falla en cargar |
| `BoxFit.cover` | La imagen cubre el espacio sin deformarse |
| `double.infinity` | Ocupa todo el ancho/alto disponible |
| `_ClasePrivada` | Clase que empieza con `_` solo se usa en el mismo archivo |
| `.map().toList()` | Transforma cada elemento de una lista en un widget |
