import 'package:flutter_test/flutter_test.dart';
import 'package:makyaj_cantam/models/product.dart';

void main() {
  test('JSON verisi Product nesnesine dönüştürülür', () {
    final data = <String, dynamic>{
      'id': 1,
      'name': 'Ruj',
      'category': 'Dudak',
      'price': 100,
      'image': 'assets/images/lipstick.png',
      'description': 'Örnek ürün',
    };
    final product = Product.fromJson(data);
    expect(product.name, 'Ruj');
    expect(product.price, 100.0);
    expect(product.priceText, '100,00 TL');
    expect(product.toJson(), data);
  });
}
