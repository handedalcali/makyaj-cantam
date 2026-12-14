import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product.dart';
import 'products_page.dart';

class CartPage extends StatefulWidget {
  final List<Product> cart;
  const CartPage({super.key, required this.cart});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  String fiyatYaz(double fiyat) {
    return '${fiyat.toStringAsFixed(2).replaceAll('.', ',')} TL';
  }

  Future<void> urunlereDon() async {
    try {
      final data = await rootBundle.loadString('assets/products.json');
      final List<dynamic> jsonList = jsonDecode(data) as List<dynamic>;
      final products = jsonList
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();

      if (!mounted) return;
      // Ana sayfayı koruyup ürün listesini açıyoruz.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => ProductsPage(products: products),
        ),
        (route) => route.isFirst,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ürünler yüklenemedi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final sidePadding = width > 760 ? (width - 760) / 2 : 0.0;

    double total = 0;
    final List<Product> products = [];

    // Aynı ürün sepette birden fazla varsa tek kart gösteriyoruz.
    for (final product in widget.cart) {
      total += product.price;
      if (!products.any((item) => item.id == product.id)) {
        products.add(product);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Sepetim')),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          children: [
            Expanded(
              child: products.isEmpty
                  ? const Center(child: Text('Sepetin boş.'))
                  : ListView.builder(
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        final count = widget.cart
                            .where((item) => item.id == product.id)
                            .length;

                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          child: Column(
                            children: [
                              ListTile(
                                leading: Image.asset(product.image,
                                    width: 52, height: 52),
                                title: Text(product.name),
                                subtitle: Text('Birim fiyat: ${product.priceText}'),
                                trailing: IconButton(
                                  tooltip: 'Ürünü sil',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => setState(() {
                                    widget.cart.removeWhere(
                                        (item) => item.id == product.id);
                                  }),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                                child: Row(
                                  children: [
                                    IconButton(
                                      tooltip: 'Adedi azalt',
                                      icon: const Icon(Icons.remove_circle_outline,
                                          color: Color(0xFFB4363B)),
                                      onPressed: () => setState(() {
                                        final i = widget.cart.indexWhere(
                                            (item) => item.id == product.id);
                                        if (i != -1) widget.cart.removeAt(i);
                                      }),
                                    ),
                                    Text('$count',
                                        style: const TextStyle(
                                            fontSize: 16, fontWeight: FontWeight.bold)),
                                    IconButton(
                                      tooltip: 'Adedi artır',
                                      icon: const Icon(Icons.add_circle_outline,
                                          color: Color(0xFF355E3B)),
                                      onPressed: () => setState(() {
                                        widget.cart.add(product);
                                      }),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(fiyatYaz(product.price * count),
                                          textAlign: TextAlign.end,
                                          style: const TextStyle(
                                              color: Color(0xFFB4363B),
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('Toplam: ${fiyatYaz(total)}',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: widget.cart.isEmpty
                          ? null
                          : () => setState(() => widget.cart.clear()),
                      child: const Text('Sepeti boşalt'),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF355E3B),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: urunlereDon,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Ürünlere dön'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
