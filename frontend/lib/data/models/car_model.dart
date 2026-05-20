class CarImageModel {
  final int id;
  final String imageUrl;

  CarImageModel({required this.id, required this.imageUrl});

  factory CarImageModel.fromJson(Map<String, dynamic> json) {
    return CarImageModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imageUrl': imageUrl,
    };
  }
}

class CarModel {
  final int id;
  final String brand;
  final String model;
  final int year;
  final double price;
  final String? description;
  final int? horsepower;
  final String? fuelType;
  final String? carCondition;
  final int? kilometrage;
  final int? maxSpeed;
  final String? transmission;
  final String? category;
  final int? sellerId;
  final List<CarImageModel> images;

  CarModel({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.price,
    this.description,
    this.horsepower,
    this.fuelType,
    this.carCondition,
    this.kilometrage,
    this.maxSpeed,
    this.transmission,
    this.category,
    this.sellerId,
    required this.images,
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    var rawImages = json['images'] as List?;
    List<CarImageModel> imageList = rawImages != null
        ? rawImages.map((i) => CarImageModel.fromJson(i)).toList()
        : [];

    final sellerMap = json['user'] as Map?;
    final parsedSellerId = sellerMap != null 
        ? (sellerMap['id'] is int ? sellerMap['id'] : int.parse(sellerMap['id'].toString())) 
        : null;

    return CarModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      brand: json['brand'] ?? '',
      model: json['model'] ?? '',
      year: json['year'] is int ? json['year'] : int.parse(json['year'].toString()),
      price: (json['price'] as num).toDouble(),
      description: json['description'],
      horsepower: json['horsepower'] is int? ? json['horsepower'] : (json['horsepower'] != null ? int.parse(json['horsepower'].toString()) : null),
      fuelType: json['fuelType'],
      carCondition: json['carCondition'],
      kilometrage: json['kilometrage'] is int? ? json['kilometrage'] : (json['kilometrage'] != null ? int.parse(json['kilometrage'].toString()) : null),
      maxSpeed: json['maxSpeed'] is int? ? json['maxSpeed'] : (json['maxSpeed'] != null ? int.parse(json['maxSpeed'].toString()) : null),
      transmission: json['transmission'],
      category: json['category'],
      sellerId: parsedSellerId,
      images: imageList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'year': year,
      'price': price,
      'description': description,
      'horsepower': horsepower,
      'fuelType': fuelType,
      'carCondition': carCondition,
      'kilometrage': kilometrage,
      'maxSpeed': maxSpeed,
      'transmission': transmission,
      'category': category,
      'sellerId': sellerId,
      'images': images.map((img) => img.toJson()).toList(),
    };
  }
}
