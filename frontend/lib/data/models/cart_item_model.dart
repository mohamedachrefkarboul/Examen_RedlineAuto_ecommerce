class CartItemModel {
  final int itemId;
  final int carId;
  final String brand;
  final String model;
  final double price;
  final int quantity;

  CartItemModel({
    required this.itemId,
    required this.carId,
    required this.brand,
    required this.model,
    required this.price,
    required this.quantity,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      itemId: json['itemId'] is int ? json['itemId'] : int.parse(json['itemId'].toString()),
      carId: json['carId'] is int ? json['carId'] : int.parse(json['carId'].toString()),
      brand: json['brand'] ?? '',
      model: json['model'] ?? '',
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] is int ? json['quantity'] : int.parse(json['quantity'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'carId': carId,
      'brand': brand,
      'model': model,
      'price': price,
      'quantity': quantity,
    };
  }
}
