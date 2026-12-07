import 'package:decimal/decimal.dart';

class MenuItem {
  final String id;
  final String name;
  final String description;
  final String category;
  final double prices;
  final bool available;
  final String? khmerName;
  final String? subtitle;
  final String? imageUrl;
  final double? priceUsd;
  final int? priceKhr;
  final String? categoryId;

  const MenuItem({
    required this.id,
    required this.name,
    this.description = '',
    this.category = '',
    this.prices = 0,
    this.available = true,
    this.khmerName,
    this.subtitle,
    this.imageUrl,
    this.priceUsd,
    this.priceKhr,
    this.categoryId,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: (json['id'] ?? json['_id']).toString(),
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      // follows API 'price' field
      prices: (json['price'] as num?)?.toDouble() ?? 0,
      available: json['available'] as bool? ?? true,
      khmerName: json['khmerName'] as String?,
      subtitle: json['subtitle'] as String?,
      imageUrl: json['imageUrl'] as String?,
      priceUsd: (json['priceUsd'] as num?)?.toDouble(),
      priceKhr: (json['priceKhr'] as num?)?.toInt(),
      categoryId: json['categoryId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category,
    'price': prices,
    'available': available,
    if (khmerName != null) 'khmerName': khmerName,
    if (subtitle != null) 'subtitle': subtitle,
    if (imageUrl != null) 'imageUrl': imageUrl,
    if (priceUsd != null) 'priceUsd': priceUsd,
    if (priceKhr != null) 'priceKhr': priceKhr,
    if (categoryId != null) 'categoryId': categoryId,
  };
}
