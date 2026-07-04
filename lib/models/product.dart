class Product {
  final String id;
  final String title;
  final String category;
  final String url;
  final double currentPrice;
  final double? originalPrice;
  final int? discountPercent;
  final int stock;
  final String description;

  Product({
    required this.id,
    required this.title,
    required this.category,
    required this.url,
    required this.currentPrice,
    this.originalPrice,
    this.discountPercent,
    this.stock = 20,
    this.description = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'url': url,
      'currentPrice': currentPrice,
      'originalPrice': originalPrice,
      'discountPercent': discountPercent,
      'stock': stock,
      'description': description,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      category: map['category'] ?? '',
      url: map['url'] ?? '',
      currentPrice: (map['currentPrice'] ?? 0.0).toDouble(),
      originalPrice: map['originalPrice']?.toDouble(),
      discountPercent: map['discountPercent'],
      stock: map['stock'] ?? 20,
      description: map['description'] ?? '',
    );
  }
}

final List<Product> sampleProducts = [
  Product(
    id: 'honda-gold-edition',
    title: '2025 Honda Self Start Gold edition',
    category: 'Fuel Tank',
    url: 'assets/images/gold.png',
    currentPrice: 11500,
    originalPrice: 12500,
    discountPercent: 10,
  ),
  Product(
    id: 'cd70-front-tyre',
    title: 'CD 70 Front Tyre',
    category: 'Front Rear Wheel',
    url: 'assets/images/fr.png',
    currentPrice: 2200,
  ),
  Product(
    id: 'cd70-digital-meter',
    title: 'CD 70 Digital Meter',
    category: 'Meter',
    url: 'assets/images/meter.jpg',
    currentPrice: 2000,
  ),
  Product(
    id: 'cd70-indicators-set',
    title: 'CD 70 Indicators Set',
    category: 'Led Light Indicator',
    url: 'assets/images/indi5.png',
    currentPrice: 1400,
  ),
  Product(
    id: 'cd70-head-light',
    title: 'CD 70 Head Light',
    category: 'Led Light Indicator',
    url: 'assets/images/70headlight.jpg',
    currentPrice: 1800,
  ),
  Product(
    id: 'cd70-chain-cover',
    title: 'CD 70 Chain Cover',
    category: 'Chain Set',
    url: 'assets/images/chainc.png',
    currentPrice: 1600,
  ),
 
  Product(
    id: 'cd70-seat',
    title: 'CD 70 Seat',
    category: 'Seat',
    url: 'assets/images/seat1.png',
    currentPrice: 3200,
  ),
Product(
  id: 'cd70-alloy-rim-set',
  title: "CD70 STAR SHAPE Alloy Rim Set",
  category: "Alloy Rims",
  url: "assets/images/alloy1.jpg",
  currentPrice: 25000,
),
];
