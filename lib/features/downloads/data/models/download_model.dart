import '../../../catalog/data/models/product_model.dart';
import '../../domain/entities/download_entity.dart';

class MyProductAccessModel extends MyProductAccessEntity {
  const MyProductAccessModel({
    required super.id,
    required super.userId,
    required super.productId,
    required super.grantedAt,
    super.product,
  });

  factory MyProductAccessModel.fromJson(Map<String, dynamic> json) {
    return MyProductAccessModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      grantedAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      product: json['product'] != null
          ? ProductModel.fromJson(json['product'] as Map<String, dynamic>)
          : null,
    );
  }
}
