class ProductModel {
  final String id;
  final String name;
  final double price;
  final String description;
  final String category;
  final String imageUrl;
  final int stock;
  final DateTime? createdAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.category,
    required this.imageUrl,
    this.stock = 20,
    this.createdAt,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map, String documentId) {
    String rawCategory = map['category'] ?? '';
    String catLower = rawCategory.toLowerCase().trim();
    String normalizedCat = rawCategory;

    if (catLower == 'indicator' || catLower == 'backlight' || catLower == 'headlight' || catLower == 'led lights and indicators') {
      normalizedCat = 'Led Light Indicator';
    } else if (catLower == 'alloy rim' || catLower == 'alloy rims') {
      normalizedCat = 'Alloy Rims';
    } else if (catLower == 'seat') {
      normalizedCat = 'Seat';
    } else if (catLower == 'meter' || catLower == 'speedometer digital') {
      normalizedCat = 'Meter';
    } else if (catLower == 'chain cover' || catLower == 'chain set' || catLower == 'motorcycle chain sprocket set') {
      normalizedCat = 'Chain Set';
    } else if (catLower == 'wheel front rear' || catLower == 'tyre' || catLower == 'front tyre' || catLower == 'front rear wheel') {
      normalizedCat = 'Front Rear Wheel';
    } else if (catLower == 'fuel tank' || catLower == 'tank') {
      normalizedCat = 'Fuel Tank';
    } else if (catLower == 'battery') {
      normalizedCat = 'Battery';
    } else if (catLower == 'mirror') {
      normalizedCat = 'Mirror';
    }

    // Fix 1: Windows-style backslash paths → convert to forward slashes
    String rawImageUrl = (map['imageUrl'] ?? map['url'] ?? '') as String;
    String fixedImageUrl = rawImageUrl.replaceAll('\\', '/');

    // Fix 2: Android is case-sensitive — lowercase the filename to match actual asset files
    // e.g. "assets/images/Gold.png" → "assets/images/gold.png"
    if (fixedImageUrl.startsWith('assets/')) {
      final parts = fixedImageUrl.split('/');
      // Lowercase only the filename (last part), keep folder structure intact
      parts[parts.length - 1] = parts.last.toLowerCase();
      fixedImageUrl = parts.join('/');
    }

    return ProductModel(
      id: documentId,
      name: map['name'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      description: map['description'] ?? '',
      category: normalizedCat,
      imageUrl: fixedImageUrl,
      stock: map['stock'] ?? 20,
      createdAt: map['createdAt'] != null 
        ? DateTime.parse(map['createdAt'])
        : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'stock': stock,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }
}
