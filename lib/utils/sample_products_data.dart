import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';

/// Sample Products Data with Image URLs
class SampleProductsData {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirestoreService _firestoreService = FirestoreService();

  /// All sample products with complete details
  static final List<Map<String, dynamic>> sampleProducts = [
    {
      'name': 'LED Headlight',
      'category': 'Headlights',
      'price': 3500.0,
      'description': 'Bright LED headlight with excellent visibility and long lifespan.',
      'imageUrl': 'https://picsum.photos/300/300?q=headlight&w=300&h=300',
    },
    {
      'name': 'Alloy Wheel',
      'category': 'Wheels & Rims',
      'price': 8500.0,
      'description': 'Premium alloy wheel with lightweight design.',
      'imageUrl': 'https://picsum.photos/300/300?q=wheel&w=300&h=300&random=1',
    },
    {
      'name': 'Motorcycle Chain',
      'category': 'Chains & Sprockets',
      'price': 2800.0,
      'description': 'Heavy-duty motorcycle chain with corrosion resistance.',
      'imageUrl': 'https://picsum.photos/300/300?q=chain&w=300&h=300&random=2',
    },
    {
      'name': 'Engine Cylinder',
      'category': 'Engine Parts',
      'price': 15000.0,
      'description': 'Original quality engine cylinder with precision engineering.',
      'imageUrl': 'https://picsum.photos/300/300?q=engine&w=300&h=300&random=3',
    },
    {
      'name': 'Fuel Tank',
      'category': 'Fuel System',
      'price': 5500.0,
      'description': 'Durable fuel tank with rust-resistant coating.',
      'imageUrl': 'https://picsum.photos/300/300?q=fuel&w=300&h=300&random=4',
    },
    {
      'name': 'Brake Pads Set',
      'category': 'Braking System',
      'price': 1800.0,
      'description': 'Premium brake pads for smooth and safe braking.',
      'imageUrl': 'https://picsum.photos/300/300?q=brake&w=300&h=300&random=5',
    },
    {
      'name': 'Suspension Spring',
      'category': 'Suspension',
      'price': 4200.0,
      'description': 'Heavy-duty suspension spring for smooth riding.',
      'imageUrl': 'https://picsum.photos/300/300?q=suspension&w=300&h=300&random=6',
    },
    {
      'name': 'Ignition Switch',
      'category': 'Electrical',
      'price': 1200.0,
      'description': 'Reliable ignition switch for easy engine start.',
      'imageUrl': 'https://picsum.photos/300/300?q=electrical&w=300&h=300&random=7',
    },
    {
      'name': 'Speedometer',
      'category': 'Instruments',
      'price': 2500.0,
      'description': 'Accurate digital speedometer with fuel gauge.',
      'imageUrl': 'https://picsum.photos/300/300?q=speedometer&w=300&h=300&random=8',
    },
    {
      'name': 'Seat Cover',
      'category': 'Seating',
      'price': 2200.0,
      'description': 'Comfortable seat cover with premium material.',
      'imageUrl': 'https://picsum.photos/300/300?q=seat&w=300&h=300&random=9',
    },
    {
      'name': 'Tire Assembly',
      'category': 'Tires',
      'price': 6500.0,
      'description': 'Durable tire assembly with excellent grip and durability.',
      'imageUrl': 'https://picsum.photos/300/300?q=tire&w=300&h=300&random=10',
    },
    {
      'name': 'Clutch Plate',
      'category': 'Clutch System',
      'price': 3800.0,
      'description': 'Precision-engineered clutch plate for smooth gear shifting.',
      'imageUrl': 'https://picsum.photos/300/300?q=clutch&w=300&h=300&random=11',
    },
  ];

  /// Add all sample products to Firebase
  static Future<void> addAllSampleProducts() async {
    try {
      print('🔄 Starting to add sample products to Firebase...');
      
      for (var product in sampleProducts) {
        // Check if product already exists
        final existing = await _db
            .collection('products')
            .where('name', isEqualTo: product['name'])
            .get();

        if (existing.docs.isEmpty) {
          // Create ProductModel
          ProductModel productModel = ProductModel(
            id: '',
            name: product['name'],
            price: product['price'],
            description: product['description'],
            category: product['category'],
            imageUrl: product['imageUrl'],
            createdAt: DateTime.now(),
          );

          // Add to Firestore
          await _firestoreService.addProduct(productModel);
          print('✅ Added: ${product['name']}');
        } else {
          print('⏭️  Already exists: ${product['name']}');
        }
      }

      print('✅ All products added successfully!');
    } catch (e) {
      print('❌ Error adding products: $e');
    }
  }

  /// Add single product
  static Future<void> addProduct(Map<String, dynamic> product) async {
    try {
      ProductModel productModel = ProductModel(
        id: '',
        name: product['name'],
        price: product['price'],
        description: product['description'],
        category: product['category'],
        imageUrl: product['imageUrl'],
        createdAt: DateTime.now(),
      );

      await _firestoreService.addProduct(productModel);
      print('✅ Product added: ${product['name']}');
    } catch (e) {
      print('❌ Error: $e');
    }
  }
}
