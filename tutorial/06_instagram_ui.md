# 06 — Instagram UI

## ¿Qué construimos aquí?

Un clon de la pantalla principal de Instagram con:
- App bar fija con ícono de la app
- Stories en scroll horizontal
- Feed de posts que hace scroll junto con todo lo demás

**Conceptos que aprenderás:**
- Por qué dividir en widgets pequeños (`StoryBubble`, `PostCard`)
- `CustomScrollView` con Slivers
- `SliverAppBar` que se queda fija al hacer scroll
- `SliverList` para el feed de posts
- `AspectRatio` para imágenes cuadradas
- `RichText` y `TextSpan` para texto con estilos mixtos

---

## Paso 1 — Los modelos

### InstagramPost — `lib/domain/models/instagram_post.dart`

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
  final bool isLiked;   // valor por defecto = false
  final bool isSaved;   // valor por defecto = false

  const InstagramPost({
    required this.id,
    required this.username,
    required this.userAvatarUrl,
    required this.imageUrl,
    required this.caption,
    required this.likes,
    required this.commentsCount,
    required this.timeAgo,
    this.isLiked = false,
    this.isSaved = false,
  });

  // 1247 → "1.2k"   /   892 → "892"
  String get formattedLikes {
    if (likes >= 1000) return '${(likes / 1000).toStringAsFixed(1)}k';
    return likes.toString();
  }
}
```

### InstagramStory — `lib/domain/models/instagram_story.dart`

```dart
class InstagramStory {
  final String id;
  final String username;
  final String avatarUrl;
  final bool isSeen;   // ¿ya viste esta story? → borde gris
  final bool isOwn;   // ¿es tu story? → muestra botón "+"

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

## Paso 2 — Arquitectura de la pantalla

El truco de Instagram es que las stories y el feed hacen scroll **juntos**.
Para eso usamos `CustomScrollView` con Slivers:

```
CustomScrollView
├── SliverAppBar         ← barra que se queda fija arriba
├── SliverToBoxAdapter   ← envuelve el row de stories (widget normal)
│     └── ListView horizontal (las stories)
│           └── StoryBubble × 6
└── SliverList           ← el feed de posts (eficiente)
      └── PostCard × 4
```

**¿Qué son los Slivers?**

Un Sliver es un trozo de área scrolleable. `CustomScrollView` combina varios
Slivers para que todo haga scroll como una sola unidad.

```
Sin Slivers:
  [Stories fijas] + [ListView de posts]
  → No puedes hacer scroll junto con las stories

Con Slivers:
  [CustomScrollView]
    → [SliverAppBar] + [SliverToBoxAdapter(stories)] + [SliverList(posts)]
  → TODO hace scroll como uno solo ✓
```

---

## Paso 3 — Los datos hardcodeados

En `lib/features/instagram_ui/instagram_screen.dart`,
**fuera de la clase**:

```dart
const List<InstagramStory> _stories = [
  InstagramStory(id: '0', username: 'tu_historia', avatarUrl: 'https://i.pravatar.cc/150?img=12', isOwn: true),
  InstagramStory(id: '1', username: 'ana.dev',    avatarUrl: 'https://i.pravatar.cc/150?img=47'),
  InstagramStory(id: '2', username: 'mario_art',  avatarUrl: 'https://i.pravatar.cc/150?img=33'),
  InstagramStory(id: '3', username: 'sara.codes', avatarUrl: 'https://i.pravatar.cc/150?img=25', isSeen: true),
  InstagramStory(id: '4', username: 'luisbr',     avatarUrl: 'https://i.pravatar.cc/150?img=8'),
  InstagramStory(id: '5', username: 'foto.mx',    avatarUrl: 'https://i.pravatar.cc/150?img=15', isSeen: true),
];

const List<InstagramPost> _posts = [
  InstagramPost(
    id: '1',
    username: 'ana.dev',
    userAvatarUrl: 'https://i.pravatar.cc/150?img=47',
    imageUrl: 'https://picsum.photos/seed/ig1/600/600',
    caption: 'Nuevo proyecto Flutter terminado 🚀 #flutter #dart #mobile',
    likes: 1247,
    commentsCount: 34,
    timeAgo: 'hace 2 horas',
    isLiked: true,
  ),
  InstagramPost(
    id: '2',
    username: 'mario_art',
    userAvatarUrl: 'https://i.pravatar.cc/150?img=33',
    imageUrl: 'https://picsum.photos/seed/ig2/600/600',
    caption: 'Atardecer en la ciudad 🌆 Los colores de la tarde son únicos.',
    likes: 892,
    commentsCount: 21,
    timeAgo: 'hace 5 horas',
  ),
  // agrega más posts aquí...
];
```

---

## Paso 4 — La pantalla principal

```dart
class InstagramScreen extends StatelessWidget {
  const InstagramScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context),      // SliverAppBar
            _buildStoriesSection(),     // SliverToBoxAdapter
            const SliverToBoxAdapter(   // divisor
              child: Divider(color: Colors.white12, height: 1),
            ),
            _buildPostsFeed(),          // SliverList
          ],
        ),
      ),
    );
  }
}
```

### SliverAppBar

```dart
SliverAppBar _buildAppBar(BuildContext context) {
  return SliverAppBar(
    backgroundColor: Colors.black,
    elevation: 0,
    pinned: true,         // ← se queda fija al hacer scroll
    leading: IconButton(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Colors.white),
    ),
    title: const Text(
      'Instagram',
      style: TextStyle(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,  // ← cursiva como Instagram
      ),
    ),
    actions: [
      IconButton(onPressed: () {}, icon: const Icon(Icons.favorite_border_rounded, color: Colors.white, size: 26)),
      IconButton(onPressed: () {}, icon: const Icon(Icons.send_outlined, color: Colors.white, size: 24)),
    ],
  );
}
```

### SliverToBoxAdapter para las Stories

```dart
SliverToBoxAdapter _buildStoriesSection() {
  return SliverToBoxAdapter(
    // SliverToBoxAdapter convierte un widget normal en un Sliver
    child: SizedBox(
      height: 96,   // alto fijo para el row de stories
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        scrollDirection: Axis.horizontal,   // scroll horizontal
        itemCount: _stories.length,
        itemBuilder: (context, index) => StoryBubble(story: _stories[index]),
      ),
    ),
  );
}
```

### SliverList para el Feed

```dart
SliverList _buildPostsFeed() {
  return SliverList(
    delegate: SliverChildBuilderDelegate(
      (context, index) => PostCard(post: _posts[index]),
      childCount: _posts.length,
    ),
  );
}
```

---

## Paso 5 — Widget StoryBubble

**Archivo:** `lib/features/instagram_ui/widgets/story_bubble.dart`

Este widget muestra un avatar de story. Tiene dos variantes:
- Tu propia story (con botón "+")
- Story de otra persona (con anillo de gradiente o gris)

```dart
import 'package:flutter/material.dart';
import '../../../domain/models/instagram_story.dart';

class StoryBubble extends StatelessWidget {
  final InstagramStory story;

  const StoryBubble({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // muestra una variante u otra según isOwn
          story.isOwn ? _buildOwnAvatar() : _buildOtherAvatar(),
          const SizedBox(height: 5),
          Text(
            story.isOwn ? 'Tu historia' : story.username,
            style: const TextStyle(color: Colors.white70, fontSize: 11.5),
          ),
        ],
      ),
    );
  }

  // Tu propia story — avatar + botón "+" en la esquina
  Widget _buildOwnAvatar() {
    return Stack(
      children: [
        Container(
          width: 64, height: 64,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24),
          ),
          child: ClipOval(
            child: Image.network(
              story.avatarUrl, fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: const Color(0xFF2A2A2A),
                child: const Icon(Icons.person, color: Colors.white38),
              ),
            ),
          ),
        ),
        // Botón "+" en la esquina inferior derecha
        Positioned(
          bottom: 0, right: 0,
          child: Container(
            width: 22, height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFF0095F6),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: 2),
            ),
            child: const Icon(Icons.add, size: 12, color: Colors.white),
          ),
        ),
      ],
    );
  }

  // Story de otra persona — anillo de gradiente o gris
  Widget _buildOtherAvatar() {
    return Container(
      width: 64, height: 64,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // si ya se vio: borde gris   /   si no: gradiente de colores
        gradient: story.isSeen
            ? null
            : const LinearGradient(
                colors: [Color(0xFFFED373), Color(0xFFF6690A), Color(0xFFD0279B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        color: story.isSeen ? Colors.grey.withValues(alpha: 0.4) : null,
      ),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black),
        child: ClipOval(
          child: Image.network(
            story.avatarUrl, fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: const Color(0xFF2A2A2A),
              child: const Icon(Icons.person, color: Colors.white38),
            ),
          ),
        ),
      ),
    );
  }
}
```

---

## Paso 6 — Widget PostCard

**Archivo:** `lib/features/instagram_ui/widgets/post_card.dart`

Este widget muestra un post completo. Se divide en métodos `_buildX()`:

```dart
import 'package:flutter/material.dart';
import '../../../domain/models/instagram_post.dart';

class PostCard extends StatelessWidget {
  final InstagramPost post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),    // avatar + username + "..."
        _buildImage(),     // foto del post
        _buildActionBar(), // corazón, comentario, enviar, guardar
        _buildLikes(),     // "1.2k me gusta"
        _buildCaption(),   // "username texto del caption"
        _buildComments(),  // "Ver los 34 comentarios"
        _buildTime(),      // "HACE 2 HORAS"
        const SizedBox(height: 12),
      ],
    );
  }
}
```

### Header del post

```dart
Widget _buildHeader() {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      children: [
        // Avatar pequeño con anillo de gradiente
        Container(
          width: 36, height: 36,
          padding: const EdgeInsets.all(1.5),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFFFED373), Color(0xFFF6690A), Color(0xFFD0279B)],
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(1.5),
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black),
            child: ClipOval(
              child: Image.network(post.userAvatarUrl, fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(color: const Color(0xFF2A2A2A))),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(post.username,
            style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600)),
        ),
        const Icon(Icons.more_horiz, color: Colors.white),
      ],
    ),
  );
}
```

### Imagen cuadrada con AspectRatio

```dart
Widget _buildImage() {
  return AspectRatio(
    aspectRatio: 1,   // 1:1 = cuadrado perfecto
    //            ↑ también puedes usar 4/5 para formato retrato
    child: Image.network(
      post.imageUrl, fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        color: const Color(0xFF1A1A1A),
        child: const Icon(Icons.image_outlined, color: Colors.white24, size: 60),
      ),
    ),
  );
}
```

### Caption con texto mixto usando RichText

```dart
Widget _buildCaption() {
  return Padding(
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
    child: RichText(
      // RichText permite mezclar estilos en la misma línea
      text: TextSpan(
        children: [
          // Username en negrita
          TextSpan(
            text: '${post.username} ',
            style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
          // Caption en normal
          TextSpan(
            text: post.caption,
            style: const TextStyle(color: Colors.white, fontSize: 13.5),
          ),
        ],
      ),
    ),
  );
}
```

---

## ¿Por qué widgets separados y no todo en un método?

```dart
// ❌ Todo en un método — difícil de leer y mantener
Widget build(BuildContext context) {
  return Column(children: [
    // 300 líneas de código aquí
  ]);
}

// ✅ Dividido en widgets — cada uno tiene una sola responsabilidad
Widget build(BuildContext context) {
  return Column(children: [
    StoryBubble(story: story),  // sabe cómo dibujar una story
    PostCard(post: post),       // sabe cómo dibujar un post
  ]);
}
```

La regla es: **si un widget puede reutilizarse o si tiene sentido por sí solo,
extráelo a su propio archivo**.

---

## Conceptos de este archivo

| Concepto | Qué hace |
|---|---|
| `CustomScrollView` | Scroll que combina múltiples Slivers como uno solo |
| `SliverAppBar` | AppBar que puede fijarse o esconderse al scrollear |
| `pinned: true` | La SliverAppBar se queda visible al hacer scroll |
| `SliverToBoxAdapter` | Convierte un widget normal en un Sliver |
| `SliverList` | Lista eficiente dentro de CustomScrollView |
| `SliverChildBuilderDelegate` | Construye items de SliverList bajo demanda |
| `AspectRatio` | Fuerza una proporción ancho:alto en su hijo |
| `RichText` + `TextSpan` | Texto con múltiples estilos en la misma línea |
| `story.isOwn ? A : B` | Operador ternario — si isOwn muestra A, si no muestra B |
| `mainAxisSize: MainAxisSize.min` | La Column ocupa solo el espacio que necesitan sus hijos |
