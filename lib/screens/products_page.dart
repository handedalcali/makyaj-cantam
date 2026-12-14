import 'package:flutter/material.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

class ProductsPage extends StatefulWidget {
  final List<Product> products;
  final String initialCategory;
  const ProductsPage({super.key, required this.products, this.initialCategory = 'Tümü'});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final List<String> categories = ['Tümü', 'Yüz', 'Göz', 'Dudak', 'Cilt Bakımı', 'Saç Bakımı'];
  late String selectedCategory;
  String search = '';

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.initialCategory;
  }

  // Türkçe harfler kullanılmadan yazılan kelimeler de bulunabilsin.
  String searchText(String text) {
    return text.trim()
        .replaceAll('İ', 'i')
        .toLowerCase()
        .replaceAll('ı', 'i')
        .replaceAll('ş', 's')
        .replaceAll('ç', 'c')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ö', 'o');
  }

  @override
  Widget build(BuildContext context) {
    // Ekran genişliğine göre sütun sayısı ve kenar boşluğu.
    final width = MediaQuery.sizeOf(context).width;
    int columns = 2;
    if (width < 330) {
      columns = 1;
    } else if (width >= 900) {
      columns = 4;
    } else if (width >= 600) {
      columns = 3;
    }
    final sidePadding = width > 1100 ? (width - 1100) / 2 + 12 : 12.0;

    // Arama ve kategori filtresi aynı anda uygulanır.
    final filteredProducts = widget.products.where((product) {
      final categoryMatch = selectedCategory == 'Tümü' || product.category == selectedCategory;
      final searchMatch = searchText(product.name).contains(searchText(search));
      return categoryMatch && searchMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ürünler'),
        actions: [
          IconButton(
            tooltip: 'Sepet',
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: sidePadding, vertical: 12),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Ürün ara',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => search = value),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Kategori: '),
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: selectedCategory,
                    items: categories.map((category) => DropdownMenuItem(
                      value: category, child: Text(category),
                    )).toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => selectedCategory = value);
                    },
                  ),
                ),
              ],
            ),
            Align(alignment: Alignment.centerLeft, child: Text('${filteredProducts.length} ürün bulundu')),
            const SizedBox(height: 8),
            Expanded(
              child: filteredProducts.isEmpty
                  ? const Center(child: Text('Aradığın ürün bulunamadı.'))
                  : GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        mainAxisExtent: width >= 600 ? 280 : 230,
                      ),
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];
                        return ProductCard(
                          product: product,
                          onTap: () => Navigator.pushNamed(context, '/detail', arguments: product),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
