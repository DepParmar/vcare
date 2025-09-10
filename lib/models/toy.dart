class Toy {
  final String id;
  final String name;
  final String description;
  final int price;
  final String imageUrl;
  final int stock;
  final String category;

  Toy({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.stock,
    this.category = 'General',
  });

  factory Toy.fromMap(String id, Map<String, dynamic> data) => Toy(
        id: id,
        name: data['name'] ?? '',
        description: data['description'] ?? '',
        price: (data['price'] ?? 0) as int,
        imageUrl: data['imageUrl'] ?? '',
        stock: (data['stock'] ?? 0) as int,
        category: data['category'] ?? 'General',
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'stock': stock,
        'category': category,
      };
}
