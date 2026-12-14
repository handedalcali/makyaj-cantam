import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:makyaj_cantam/models/product.dart';
import 'package:makyaj_cantam/screens/cart_page.dart';

void main() {
  testWidgets('Sepetten ürün silindiğinde toplam güncellenir', (tester) async {
    final cart = <Product>[
      const Product(id: 1, name: 'Ruj', category: 'Dudak', price: 100,
        image: 'assets/images/lipstick.png', description: 'Örnek'),
    ];
    await tester.pumpWidget(MaterialApp(home: CartPage(cart: cart)));
    expect(find.text('Toplam: 100,00 TL'), findsOneWidget);
    await tester.tap(find.byTooltip('Ürünü sil'));
    await tester.pumpAndSettle();
    expect(find.text('Sepetin boş.'), findsOneWidget);
    expect(find.text('Toplam: 0,00 TL'), findsOneWidget);
  });
}
