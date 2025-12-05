import 'package:flutter/material.dart';
import '../../../services/domain/models/sub_service.dart';

/// Item in the shopping cart
class CartItem {
  final SubService service;
  final int quantity;
  final DateTime date;
  final TimeOfDay time;
  final String? recurrence; // 'Weekly', 'Monthly' etc.

  const CartItem({
    required this.service,
    this.quantity = 1,
    required this.date,
    required this.time,
    this.recurrence,
  });

  double get totalPrice => service.price * quantity;
  
  int get totalDuration => service.durationMinutes * quantity;

  CartItem copyWith({
    SubService? service,
    int? quantity,
    DateTime? date,
    TimeOfDay? time,
    String? recurrence,
  }) {
    return CartItem(
      service: service ?? this.service,
      quantity: quantity ?? this.quantity,
      date: date ?? this.date,
      time: time ?? this.time,
      recurrence: recurrence ?? this.recurrence,
    );
  }
}
