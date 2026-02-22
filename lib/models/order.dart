import 'package:flutter/material.dart';

enum OrderStatus {
  waiting,     // En attente
  cutting,     // Coupe
  tailoring,   // Couture
  finishing,   // Finitions
  ready,       // Prête
  delivered,   // Livrée
}

extension OrderStatusExtension on OrderStatus {
  String toLocalizedString() {
    switch (this) {
      case OrderStatus.waiting:
        return 'En attente';
      case OrderStatus.cutting:
        return 'Coupe';
      case OrderStatus.tailoring:
        return 'Couture';
      case OrderStatus.finishing:
        return 'Finitions';
      case OrderStatus.ready:
        return 'Prête';
      case OrderStatus.delivered:
        return 'Livrée';
    }
  }

  Color toColor() {
    switch (this) {
      case OrderStatus.waiting:
        return Colors.grey;
      case OrderStatus.cutting:
        return Colors.purple;
      case OrderStatus.tailoring:
        return Colors.orange;
      case OrderStatus.finishing:
        return Colors.pink;
      case OrderStatus.ready:
        return Colors.green;
      case OrderStatus.delivered:
        return Colors.blue;
    }
  }
}

class Order {
  final int? id;
  final int clientId;
  final int? measurementId;
  final String outfitType;
  final String? modelDescription;
  final String? modelPhotoPath;
  final String? fabricPhotoPath;
  final DateTime orderDate;
  final DateTime deliveryDate;
  final OrderStatus status;
  final double totalAmount;
  final double advancePayment;
  final double remainingAmount;
  final DateTime createdAt;
  final DateTime updatedAt;

  Order({
    this.id,
    required this.clientId,
    this.measurementId,
    required this.outfitType,
    this.modelDescription,
    this.modelPhotoPath,
    this.fabricPhotoPath,
    required this.orderDate,
    required this.deliveryDate,
    required this.status,
    required this.totalAmount,
    required this.advancePayment,
    required this.remainingAmount,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client_id': clientId,
      'measurement_id': measurementId,
      'outfit_type': outfitType,
      'model_description': modelDescription,
      'model_photo_path': modelPhotoPath,
      'fabric_photo_path': fabricPhotoPath,
      'order_date': orderDate.toIso8601String(),
      'delivery_date': deliveryDate.toIso8601String(),
      'status': status.name, // Store enum as string
      'total_amount': totalAmount,
      'advance_payment': advancePayment,
      'remaining_amount': remainingAmount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static Order fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'],
      clientId: map['client_id'],
      measurementId: map['measurement_id'],
      outfitType: map['outfit_type'],
      modelDescription: map['model_description'],
      modelPhotoPath: map['model_photo_path'],
      fabricPhotoPath: map['fabric_photo_path'],
      orderDate: DateTime.parse(map['order_date']),
      deliveryDate: DateTime.parse(map['delivery_date']),
      status: OrderStatus.values.firstWhere((e) => e.name == map['status']),
      totalAmount: map['total_amount'],
      advancePayment: map['advance_payment'],
      remainingAmount: map['remaining_amount'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Order copyWith({
    int? id,
    int? clientId,
    int? measurementId,
    String? outfitType,
    String? modelDescription,
    String? modelPhotoPath,
    String? fabricPhotoPath,
    DateTime? orderDate,
    DateTime? deliveryDate,
    OrderStatus? status,
    double? totalAmount,
    double? advancePayment,
    double? remainingAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      measurementId: measurementId ?? this.measurementId,
      outfitType: outfitType ?? this.outfitType,
      modelDescription: modelDescription ?? this.modelDescription,
      modelPhotoPath: modelPhotoPath ?? this.modelPhotoPath,
      fabricPhotoPath: fabricPhotoPath ?? this.fabricPhotoPath,
      orderDate: orderDate ?? this.orderDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      advancePayment: advancePayment ?? this.advancePayment,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
