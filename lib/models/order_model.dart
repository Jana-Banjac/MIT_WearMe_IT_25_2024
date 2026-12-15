import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum OrderStatus {
  pending,
  processing,
  shipped,
  delivered,
  cancelled;

  String get label => switch (this) {
        OrderStatus.pending => 'Pending',
        OrderStatus.processing => 'Processing',
        OrderStatus.shipped => 'Shipped',
        OrderStatus.delivered => 'Delivered',
        OrderStatus.cancelled => 'Cancelled',
      };

  Color get color => switch (this) {
        OrderStatus.pending => Colors.orange,
        OrderStatus.processing => Colors.blue,
        OrderStatus.shipped => Colors.indigo,
        OrderStatus.delivered => Colors.green,
        OrderStatus.cancelled => Colors.red,
      };

  static OrderStatus fromString(String? value) => values.firstWhere(
        (status) => status.name == value,
        orElse: () => OrderStatus.pending,
      );
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.title,
    required this.image,
    required this.price,
    required this.size,
    required this.quantity,
  });

  final String productId;
  final String title;
  final String image;
  final double price;
  final String size;
  final int quantity;

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'title': title,
        'image': image,
        'price': price,
        'size': size,
        'quantity': quantity,
      };

  factory OrderItem.fromMap(Map<String, dynamic> data) => OrderItem(
        productId: data['productId'] as String? ?? '',
        title: data['title'] as String? ?? '',
        image: data['image'] as String? ?? '',
        price: (data['price'] as num?)?.toDouble() ?? 0,
        size: data['size'] as String? ?? '',
        quantity: (data['quantity'] as num?)?.toInt() ?? 0,
      );
}

class OrderModel {
  const OrderModel({
    required this.orderId,
    required this.userId,
    required this.userName,
    required this.items,
    required this.total,
    required this.status,
    required this.paymentStatus,
    required this.paymentLast4,
    required this.paymentBrand,
    required this.address,
    required this.createdAt,
  });

  final String orderId;
  final String userId;
  final String userName;
  final List<OrderItem> items;
  final double total;
  final OrderStatus status;
  final String paymentStatus;
  final String paymentLast4;
  final String paymentBrand;
  final String address;
  final Timestamp createdAt;

  factory OrderModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? const <String, dynamic>{};
    final rawItems = data['items'];
    return OrderModel(
      orderId: data['orderId'] as String? ?? document.id,
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map((item) => OrderItem.fromMap(Map<String, dynamic>.from(item)))
              .toList()
          : const [],
      total: (data['total'] as num?)?.toDouble() ?? 0,
      status: OrderStatus.fromString(data['status'] as String?),
      paymentStatus: data['paymentStatus'] as String? ?? 'paid',
      paymentLast4: data['paymentLast4'] as String? ?? '',
      paymentBrand: data['paymentBrand'] as String? ?? '',
      address: data['address'] as String? ?? '',
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'orderId': orderId,
        'userId': userId,
        'userName': userName,
        'items': items.map((item) => item.toMap()).toList(),
        'total': total,
        'status': status.name,
        'paymentStatus': paymentStatus,
        'paymentLast4': paymentLast4,
        'paymentBrand': paymentBrand,
        'address': address,
        'createdAt': createdAt,
      };
}
