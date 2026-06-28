# 05 — Catálogo Fijo

## ¿Qué construimos aquí?

Una tienda con 8 productos en un grid de 2 columnas.
El usuario puede filtrar por categoría con chips horizontales.

**Conceptos que aprenderás:**
- `StatefulWidget` y `setState`
- `GridView.builder` para grids eficientes
- Filtrar listas con `List.where()`
- `ListView.builder` horizontal para los chips
- `AnimatedContainer` para transiciones suaves
- Pasar el modelo `Product` a un widget hijo (`ProductCard`)

---

## Paso 1 — El modelo Product

Crea `lib/domain/models/product.dart`:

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

  // getter: transforma 249.99 → "$249.99"
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
}
```

---

## Paso 2 — Los datos hardcodeados

En `lib/features/catalogo/catalogo_screen.dart`,
**fuera de la clase**, define los productos y categorías:

```dart
// Lista constante de todos los productos
const List<Product> _allProducts = [
  Product(
    id: '1',
    name: 'AirPods Pro 2da Gen',
    price: 249.99,
    imageUrl: 'https://picsum.photos/seed/ap1/400/400',
    category: 'Electrónica',
    rating: 4.8,
    reviewCount: 2341,
  ),
  Product(id: '2', name: 'Nike Air Max 270', price: 119.99, imageUrl: 'https://picsum.photos/seed/nk2/400/400', category: 'Deportes', rating: 4.6, reviewCount: 892),
  Product(id: '3', name: 'Laptop Stand Pro', price: 49.99, imageUrl: 'https://picsum.photos/seed/ls3/400/400', category: 'Hogar', rating: 4.4, reviewCount: 156),
  Product(id: '4', name: 'Sudadera Oversized', price: 39.99, imageUrl: 'https://picsum.photos/seed/sw4/400/400', category: 'Ropa', rating: 4.2, reviewCount: 445),
  Product(id: '5', name: 'Teclado Mecánico RGB', price: 89.99, imageUrl: 'https://picsum.photos/seed/kb5/400/400', category: 'Electrónica', rating: 4.7, reviewCount: 1203),
  Product(id: '6', name: 'Set Cojines Nórdicos', price: 34.99, imageUrl: 'https://picsum.photos/seed/cj6/400/400', category: 'Hogar', rating: 4.3, reviewCount: 78),
  Product(id: '7', name: 'Smartwatch Series X', price: 199.99, imageUrl: 'https://picsum.photos/seed/sw7/400/400', category: 'Electrónica', rating: 4.5, reviewCount: 567),
  Product(id: '8', name: 'Mochila Táctica 40L', price: 59.99, imageUrl: 'https://picsum.photos/seed/mc8/400/400', category: 'Deportes', rating: 4.4, reviewCount: 234),
];

// Las categorías posibles
const List<String> _categories = ['Todos', 'Electrónica', 'Deportes', 'Hogar', 'Ropa'];
```

---

## Paso 3 — ¿Por qué StatefulWidget aquí?

La categoría seleccionada **cambia** cuando el usuario toca un chip.
Eso requiere estado:

```
Usuario toca "Deportes"
    → _selectedCategory cambia
    → setState() avisa a Flutter
    → Flutter reconstruye la pantalla
    → _filteredProducts ahora solo tiene productos de Deportes
    → El grid se redibuja con 2 productos
```

```dart
// StatelessWidget NO puede hacer esto (no tiene estado interno)
// StatefulWidget SÍ puede

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
  //                                     ↑ crea el objeto de estado
}

class _CatalogoScreenState extends State<CatalogoScreen> {

  // EL ESTADO — esta variable puede cambiar
  String _selectedCategory = 'Todos';

  // getter que filtra los productos según la categoría seleccionada
  List<Product> get _filteredProducts {
    if (_selectedCategory == 'Todos') return _allProducts;
    //                ↓ where() filtra: solo los que cumplan la condición
    return _allProducts.where((p) => p.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    // build() se llama cada vez que setState() se ejecuta
    return Scaffold( ... );
  }
}
```

---

## Paso 4 — La estructura del body

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: const Color(0xFF0D0D0D),
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAppBar(context),      // encabezado personalizado
          const SizedBox(height: 12),
          _buildCategoryFilter(),     // chips de categoría
          const SizedBox(height: 4),
          Expanded(
            child: _buildGrid(),      // el grid de productos
          ),
        ],
      ),
    ),
  );
}
```

---

## Paso 5 — El filtro de categorías

Un `ListView.builder` horizontal con `AnimatedContainer`:

```dart
Widget _buildCategoryFilter() {
  return SizedBox(
    height: 40,
    child: ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      scrollDirection: Axis.horizontal,  // scroll de izquierda a derecha
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final category = _categories[index];
        final isSelected = category == _selectedCategory;

        return GestureDetector(
          onTap: () => setState(() => _selectedCategory = category),
          //             ↑ setState actualiza el estado y redibuja

          child: AnimatedContainer(
            // AnimatedContainer anima los cambios automáticamente
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              // cambia de color según si está seleccionado
              color: isSelected
                  ? const Color(0xFF10B981)           // verde si seleccionado
                  : Colors.white.withValues(alpha: 0.06),  // oscuro si no
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF10B981)
                    : Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: Text(
              category,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        );
      },
    ),
  );
}
```

**¿Cómo funciona `setState`?**

```dart
// SIN setState — el valor cambia pero la pantalla NO se actualiza
onTap: () { _selectedCategory = category; }

// CON setState — el valor cambia Y Flutter redibuja la pantalla
onTap: () => setState(() { _selectedCategory = category; })
```

---

## Paso 6 — El GridView

```dart
Widget _buildGrid() {
  return GridView.builder(
    padding: const EdgeInsets.all(16),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,        // 2 columnas
      crossAxisSpacing: 12,     // espacio horizontal entre cards
      mainAxisSpacing: 12,      // espacio vertical entre cards
      childAspectRatio: 0.72,   // ancho/alto de cada card (más alto que ancho)
    ),
    itemCount: _filteredProducts.length,
    //          ↑ usa el getter — cambia cuando cambia la categoría
    itemBuilder: (context, index) {
      return ProductCard(product: _filteredProducts[index]);
      //      ↑ widget separado en widgets/product_card.dart
    },
  );
}
```

**¿Por qué `builder` y no `children`?**

```dart
// children — construye TODOS los items aunque no sean visibles
// Malo para listas largas (usa más memoria)
GridView(children: [card1, card2, card3, ...card100])

// builder — solo construye los items visibles en pantalla
// Eficiente para cualquier tamaño de lista
GridView.builder(
  itemCount: 100,
  itemBuilder: (context, index) => Card(index),  // construye uno a uno
)
```

---

## Paso 7 — El widget ProductCard

**Archivo:** `lib/features/catalogo/widgets/product_card.dart`

Este es un widget separado porque una card de producto puede reutilizarse
en otras pantallas (búsqueda, favoritos, etc.).

```dart
import 'package:flutter/material.dart';
import '../../../domain/models/product.dart';

class ProductCard extends StatelessWidget {
  // Recibe un Product tipado — NO un Map
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          Expanded(flex: 5, child: _buildImage()),   // 5/9 del alto
          Expanded(flex: 4, child: _buildInfo()),    // 4/9 del alto
        ],
      ),
    );
  }

  Widget _buildImage() {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            product.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: const Color(0xFF2A2A2A),
              child: const Icon(Icons.image_outlined, color: Colors.white24, size: 40),
            ),
          ),
          // Badge de categoría encima de la imagen
          Positioned(
            top: 8, left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                product.category,
                style: const TextStyle(color: Colors.white70, fontSize: 10),
              ),
            ),
          ),
          // Corazón de favorito
          Positioned(
            top: 8, right: 8,
            child: Container(
              width: 30, height: 30,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite_border_rounded, size: 16, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfo() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nombre del producto
          Text(
            product.name,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,  // "..." si el texto es muy largo
          ),
          const SizedBox(height: 5),

          // Rating con estrella
          Row(
            children: [
              const Icon(Icons.star_rounded, size: 13, color: Color(0xFFFBBF24)),
              const SizedBox(width: 3),
              Text(product.rating.toString(), style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Text(' (${product.reviewCount})', style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),

          const Spacer(),  // empuja el precio y botón hacia abajo

          // Precio y botón de agregar
          Row(
            children: [
              Expanded(
                child: Text(
                  product.formattedPrice,   // usa el getter del modelo
                  style: const TextStyle(color: Color(0xFF10B981), fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                width: 30, height: 30,
                decoration: BoxDecoration(color: const Color(0xFF10B981), borderRadius: BorderRadius.circular(9)),
                child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

**¿Por qué `Expanded` con `flex`?**

```dart
Column(children: [
  Expanded(flex: 5, child: imagen),  // 5/(5+4) = 55% del alto
  Expanded(flex: 4, child: info),    // 4/(5+4) = 45% del alto
])
```

---

## Conceptos de este archivo

| Concepto | Qué hace |
|---|---|
| `StatefulWidget` | Widget con estado interno que puede cambiar |
| `setState(() { })` | Cambia el estado Y avisa a Flutter que redibuje |
| `get filteredList =>` | Getter que filtra la lista según el estado |
| `List.where()` | Filtra una lista, retorna solo los que cumplen la condición |
| `GridView.builder` | Grid que construye items bajo demanda (eficiente) |
| `SliverGridDelegateWithFixedCrossAxisCount` | Configura el grid (columnas, espacios, proporción) |
| `ListView.builder` horizontal | Lista con scroll horizontal |
| `AnimatedContainer` | Container que anima sus cambios automáticamente |
| `scrollDirection: Axis.horizontal` | Hace el scroll de izquierda a derecha |
| `Expanded(flex: N)` | Ocupa N/(suma de flex) del espacio disponible |
| `TextOverflow.ellipsis` | Muestra "..." cuando el texto no cabe |
| `const Spacer()` | Espacio flexible que empuja otros widgets |
