import 'package:cloud_firestore/cloud_firestore.dart';

class Order {
  final String? id;
  final String clientId;
  final DateTime orderDate;
  final String status;
  final String paymentStatus;
  final String? paymentMethod;
  final double subTotal;
  final double vatAmount;
  final double totalAmount;
  final String invoiceType;

  Order({
    this.id,
    required this.clientId,
    required this.orderDate,
    required this.status,
    required this.paymentStatus,
    this.paymentMethod,
    required this.subTotal,
    required this.vatAmount,
    required this.totalAmount,
    required this.invoiceType,
  });

  factory Order.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Order(
      id: doc.id,
      clientId: data['clientId'] ?? '',
      orderDate: (data['orderDate'] as Timestamp).toDate(),
      status: data['status'] ?? '',
      paymentStatus: data['paymentStatus'] ?? '',
      paymentMethod: data['paymentMethod'] as String?,
      subTotal: (data['subTotal'] as num?)?.toDouble() ?? 0.0,
      vatAmount: (data['vatAmount'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
      invoiceType: data['invoiceType'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'orderDate': Timestamp.fromDate(orderDate),
      'status': status,
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'subTotal': subTotal,
      'vatAmount': vatAmount,
      'totalAmount': totalAmount,
      'invoiceType': invoiceType,
    };
  }
}
