import '../../domain/entities/product_entity.dart';

class ProductsModel extends Product {
  ProductsModel({
    required super.id,
    required super.name,
    required super.details,
    required super.price,
    required super.image,
    required super.quantity,
    required super.categoryId,
    super.like = false,
  });

  factory ProductsModel.fromFirestore(Map<String, dynamic> data, String id) {
    final rawPrice = data['price'];
    final rawQuantity = data['quantity'];
    return ProductsModel(
      id: id,
      name: (data['name'] ?? '').toString(),
      categoryId: (data['categoryId'] ?? '').toString(),
      details: (data['details'] ?? '').toString(),
      price: rawPrice is num ? rawPrice.toDouble() : 0,
      image: (data['image'] ?? data['imageUrl'] ?? '').toString(),
      quantity: rawQuantity is num ? rawQuantity.toDouble() : 0,
      like: data['like'] == true,
    );
  }

  ProductsModel copyWith({
    String? id,
    String? name,
    String? details,
    String? image,
    String? categoryId,
    double? quantity,
    double? price,
    bool? like,
  }) {
    return ProductsModel(
      id: id ?? this.id,
      name: name ?? this.name,
      details: details ?? this.details,
      image: image ?? this.image,
      categoryId: categoryId ?? this.categoryId,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      like: like ?? this.like,
    );
  }
}
