import 'package:cloud_firestore/cloud_firestore.dart';

class LineItem {
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;

  LineItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
  }

  factory LineItem.fromMap(Map<String, dynamic> map) {
    return LineItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      quantity: map['quantity'] ?? 0,
      unitPrice: (map['unitPrice'] ?? 0.0).toDouble(),
    );
  }
}

class Order {
  final String? id;
  final String clientId;
  final String clientName;
  final DateTime orderDate;
  final List<LineItem> lineItems;
  final double totalAmount;
  final String status;

  Order({
    this.id,
    required this.clientId,
    required this.clientName,
    required this.orderDate,
    required this.lineItems,
    required this.totalAmount,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'clientName': clientName,
      'orderDate': Timestamp.fromDate(orderDate),
      'lineItems': lineItems.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'status': status,
    };
  }

  factory Order.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Order(
      id: doc.id,
      clientId: data['clientId'] ?? '',
      clientName: data['clientName'] ?? '',
      orderDate: (data['orderDate'] as Timestamp).toDate(),
      lineItems: (data['lineItems'] as List<dynamic>?)
              ?.map((item) => LineItem.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      totalAmount: (data['totalAmount'] ?? 0.0).toDouble(),
      status: data['status'] ?? 'Unknown',
    );
  }
}
