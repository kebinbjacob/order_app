import 'package:cloud_firestore/cloud_firestore.dart';

class Client {
  final String? id;
  final String name;
  final String contactEmail;
  final String deliveryAddress;
  final double creditLimit;
  final String defaultPaymentTerms;

  Client({
    this.id,
    required this.name,
    required this.contactEmail,
    required this.deliveryAddress,
    required this.creditLimit,
    required this.defaultPaymentTerms,
  });

  factory Client.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Client(
      id: doc.id,
      name: data['name'] ?? '',
      contactEmail: data['contactEmail'] ?? '',
      deliveryAddress: data['deliveryAddress'] ?? '',
      creditLimit: (data['creditLimit'] as num?)?.toDouble() ?? 0.0,
      defaultPaymentTerms: data['defaultPaymentTerms'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'contactEmail': contactEmail,
      'deliveryAddress': deliveryAddress,
      'creditLimit': creditLimit,
      'defaultPaymentTerms': defaultPaymentTerms,
    };
  }
}
