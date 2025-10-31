import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String? id;
  final String sku;
  final String name;
  final String unit;
  final double price;
  final String? description;

  Product({
    this.id,
    required this.sku,
    required this.name,
    required this.unit,
    required this.price,
    this.description,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      sku: data['sku'] ?? '',
      name: data['name'] ?? '',
      unit: data['unit'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      description: data['description'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sku': sku,
      'name': name,
      'unit': unit,
      'price': price,
      'description': description,
    };
  }
}
