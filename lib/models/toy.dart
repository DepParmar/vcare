class Toy {
  final String id;
  final String name;
  final String description;
  final int price;
  final String imageUrl;
  final List<String> imageUrls;
  final int stock;
  final String category;
  final int ageMin;
  final int ageMax;

  Toy({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.imageUrls = const [],
    required this.stock,
    this.category = 'General',
    this.ageMin = 0,
    this.ageMax = 12,
  });

  factory Toy.fromMap(String id, Map<String, dynamic> data) {
    final rawImage = data['image_url'] ?? '';
    // Support legacy single image or multiple images joined with '||'
    final images = <String>[];
    if (rawImage is String && rawImage.isNotEmpty) {
      if (rawImage.contains('||')) {
        images.addAll(rawImage.split('||').map((s) => s.trim()).where((s) => s.isNotEmpty));
      } else {
        images.add(rawImage);
      }
    }

    return Toy(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0) is int ? (data['price'] as int) : int.tryParse('${data['price']}') ?? 0,
      imageUrl: images.isNotEmpty ? images.first : '', // primary image for backward compatibility
      imageUrls: images,
      stock: (data['stock'] ?? 0) is int ? (data['stock'] as int) : int.tryParse('${data['stock']}') ?? 0,
      category: data['category'] ?? 'General',
      ageMin: (data['age_min'] ?? 0) is int ? (data['age_min'] as int) : int.tryParse('${data['age_min']}') ?? 0,
      ageMax: (data['age_max'] ?? 12) is int ? (data['age_max'] as int) : int.tryParse('${data['age_max']}') ?? 12,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'price': price,
    // store multiple images joined by '||' for backward compatibility
    'image_url': imageUrls.isNotEmpty ? imageUrls.join('||') : imageUrl,
        'stock': stock,
        'category': category,
        'age_min': ageMin, // snake_case for database
        'age_max': ageMax, // snake_case for database
      };

  /// Returns the primary image (first) or empty string
  String get primaryImage => imageUrls.isNotEmpty ? imageUrls.first : imageUrl;
}
