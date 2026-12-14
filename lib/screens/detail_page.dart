import 'package:flutter/material.dart';
import '../models/product.dart';

class DetailPage extends StatefulWidget {
  final List<Product> cart;
  const DetailPage({super.key, required this.cart});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final sidePadding = width > 700 ? (width - 700) / 2 + 16 : 16.0;

    // Önceki sayfadan Route Arguments ile gönderilen ürün.
    final product = ModalRoute.of(context)!.settings.arguments as Product;
    final count = widget.cart.where((item) => item.id == product.id).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Ürün Detayı')),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: sidePadding, vertical: 16),
        children: [
          Image.asset(product.image, height: 260, fit: BoxFit.contain),
          const SizedBox(height: 16),
          Text(product.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(product.category),
          const SizedBox(height: 12),
          Text(product.priceText, style: TextStyle(fontSize: 22,
            fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
          const Divider(height: 32),
          const Text('Ürün açıklaması', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(product.description),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              setState(() => widget.cart.add(product));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ürün sepete eklendi.')),
              );
            },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Sepete ekle'),
          ),
          if (count > 0) Center(child: Text('Bu üründen sepette $count adet var.')),
          TextButton(
            onPressed: () async {
              await Navigator.pushNamed(context, '/cart');
              if (mounted) setState(() {});
            },
            child: const Text('Sepete git'),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Ürünlere dön')),
        ],
      ),
    );
  }
}
