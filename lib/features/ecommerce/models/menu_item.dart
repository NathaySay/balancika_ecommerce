class MenuItemModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final double price;
  final String imageUrl;
  final bool available;
  final String ingredients;
  final int preparationTime;
  final double weightGrams;
  final String? tag;
  final double rating;

  const MenuItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.available = true,
    this.ingredients = '',
    this.preparationTime = 0,
    this.weightGrams = 0.0,
    this.tag,
    this.rating = 4.8,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] ?? json['prices'] as num?)?.toDouble() ?? 0.0,
      imageUrl: (json['imageUrl'] ?? json['image'] as String?) ?? '',
      available: json['available'] as bool? ?? true,
      ingredients: json['ingredients'] as String? ?? '',
      preparationTime:
          (json['preparationTime'] ?? json['preparationTimes'] as num?)
              ?.toInt() ??
          0,
      weightGrams:
          (json['weightGrams'] ?? json['weightGram'] as num?)?.toDouble() ??
          0.0,
      tag: json['tag'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'description': description,
    'price': price,
    'imageUrl': imageUrl,
    'available': available,
    'ingredients': ingredients,
    'preparationTime': preparationTime,
    'weightGrams': weightGrams,
    if (tag != null) 'tag': tag,
    'rating': rating,
  };
}
