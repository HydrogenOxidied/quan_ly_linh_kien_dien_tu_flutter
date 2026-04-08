import 'package:flutter/material.dart';

class Product {
  final int? id;
  final int iconCode;
  final int brandId;
  final String? brandName;
  final String name;
  final int quantity;
  final String serialNumber;
  final double price;
  IconData get iconData => IconData(iconCode, fontFamily: 'MaterialIcons');

  Product({
    this.id,
    this.iconCode = 0xe3ef,
    required this.brandId,
    this.brandName,
    required this.name,
    required this.quantity,
    required this.serialNumber,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'icon_code': iconCode,
      'brand_id': brandId,
      'name': name,
      'quantity': quantity,
      'serial_number': serialNumber,
      'price': price,
    };
  }

  factory Product.fromMap(Map<String, dynamic> json) => Product(
    id: json['id'],
    iconCode: json['icon_code'] ?? 0xe3ef,
    brandId: json['brand_id'],
    brandName: json['brand_name'],
    name: json['name'],
    quantity: json['quantity'],
    serialNumber: json['serial_number'],
    price: (json['price'] as num).toDouble(),
  );
}
