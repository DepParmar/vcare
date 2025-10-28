class Toy {
  final String id;
  final String name;
  final String description;
  final int price;
  final String imageUrl;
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
    required this.stock,
    this.category = 'General',
    this.ageMin = 0,
    this.ageMax = 12,
  });

  factory Toy.fromMap(String id, Map<String, dynamic> data) => Toy(
        id: id,
        name: data['name'] ?? '',
        description: data['description'] ?? '',
        price: (data['price'] ?? 0) as int,
        imageUrl: data['image_url'] ?? '', // snake_case from database
        stock: (data['stock'] ?? 0) as int,
        category: data['category'] ?? 'General',
        ageMin: (data['age_min'] ?? 0) as int, // snake_case from database
        ageMax: (data['age_max'] ?? 12) as int, // snake_case from database
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'price': price,
        'image_url': imageUrl, // snake_case for database
        'stock': stock,
        'category': category,
        'age_min': ageMin, // snake_case for database
        'age_max': ageMax, // snake_case for database
      };
}
