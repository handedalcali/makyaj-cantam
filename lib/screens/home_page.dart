import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product.dart';
import 'products_page.dart';
import '../widgets/product_card.dart';

class HomePage extends StatefulWidget {
  final List<Product> cart;
  const HomePage({super.key, required this.cart});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Product> products = [];
  final List<String> categories = ['Yüz', 'Göz', 'Dudak', 'Cilt Bakımı', 'Saç Bakımı'];
  bool loading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      // API yerine eğitim amaçlı yerel JSON dosyası okunuyor.
      final String data = await rootBundle.loadString('assets/products.json');
      final List<dynamic> jsonList = jsonDecode(data) as List<dynamic>;
      final loadedProducts = jsonList
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() {
        products = loadedProducts;
        loading = false;
        hasError = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        loading = false;
        hasError = true;
      });
    }
  }

  Future<void> openProducts(String category) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductsPage(
          products: products,
          initialCategory: category,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> openCart() async {
    await Navigator.pushNamed(context, '/cart');
    if (mounted) setState(() {});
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

    final featured = products.where((p) => [9, 5, 13, 17].contains(p.id)).toList();
    final colors = [
      const Color(0xFFB4363B),
      const Color(0xFF355E3B),
      const Color(0xFF8B5E3C),
    ];
    final icons = [Icons.face, Icons.remove_red_eye_outlined,
      Icons.favorite_border, Icons.water_drop_outlined, Icons.spa_outlined];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Makyaj Çantam',
            style: TextStyle(fontWeight: FontWeight.bold)),
        leading: const Icon(Icons.shopping_bag, color: Color(0xFFB4363B)),
        actions: [
          TextButton.icon(
            onPressed: openCart,
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text('${widget.cart.length}'),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : hasError
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Ürünler yüklenemedi.'),
                      TextButton(
                        onPressed: () {
                          setState(() => loading = true);
                          loadProducts();
                        },
                        child: const Text('Tekrar dene'),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: EdgeInsets.symmetric(horizontal: sidePadding, vertical: 12),
                  children: [
                    // Banner ve ürünlere geçiş butonu.
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFB4363B),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Yeni yıla güzellikle başla!',
                                      style: TextStyle(color: Colors.white,
                                          fontSize: 23, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFFF7F1E8),
                                      foregroundColor: const Color(0xFFB4363B),
                                    ),
                                    onPressed: () => openProducts('Tümü'),
                                    child: const Text('Keşfet'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Image.asset('assets/images/banner.png',
                                height: width >= 600 ? 230 : 176,
                                fit: width >= 600 ? BoxFit.contain : BoxFit.cover),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Kategoriler', style: TextStyle(fontSize: 20,
                        fontWeight: FontWeight.bold, color: Color(0xFF355E3B))),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 7,
                      runSpacing: 5,
                      children: List.generate(categories.length, (index) {
                        return ActionChip(
                          backgroundColor: colors[index % colors.length],
                          side: BorderSide.none,
                          avatar: Icon(icons[index], color: Colors.white, size: 18),
                          label: Text(categories[index],
                              style: const TextStyle(color: Colors.white)),
                          onPressed: () => openProducts(categories[index]),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(child: Text('Öne Çıkan Ürünler',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
                                color: Color(0xFF355E3B)))),
                        TextButton(onPressed: () => openProducts('Tümü'),
                            child: const Text('Tümünü gör')),
                      ],
                    ),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: featured.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: width >= 600 ? 260 : 190,
                      ),
                      itemBuilder: (context, index) {
                        final product = featured[index];
                        return ProductCard(product: product, onTap: () async {
                          await Navigator.pushNamed(context, '/detail', arguments: product);
                          if (mounted) setState(() {});
                        });
                      },
                    ),
                  ],
                ),
    );
  }
}
