class Product {
  final int? id;
  final int brandId;
  final String? brandName;
  final String name;
  final String serialNumber;
  final double price;

  Product({
    this.id,
    required this.brandId,
    this.brandName,
    required this.name,
    required this.serialNumber,
    required this.price,
  });
 
  factory Product.fromMap(Map<String, dynamic> json) => Product(
        id: json['id'],
        brandId: json['brand_id'],
        brandName: json['brand_name'],
        name: json['name'],
        serialNumber: json['serial_number'],
        price: json['price'],
      );

}