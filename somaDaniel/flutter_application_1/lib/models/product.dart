class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category; // 'lanche' or 'pizza'
  final String imageUrl;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'].toString(),
        name: json['name'],
        description: json['description'] ?? '',
        price: (json['price'] as num).toDouble(),
        category: json['category'] ?? 'lanche',
        imageUrl: json['imageUrl'] ?? '',
      );
}
