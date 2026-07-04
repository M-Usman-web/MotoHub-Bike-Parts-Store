import 'package:flutter/material.dart';
import '../models/product.dart';
import 'product_card.dart';
import '../theme/colors.dart';
import 'filter_drawer.dart';
import '../services/firestore_service.dart';
import '../models/product_model.dart';
class ProductGrid extends StatefulWidget {
  final bool isDesktop;
  final String? selectedCategory;
  final String? searchQuery;

  const ProductGrid({
    super.key,
    this.isDesktop = true,
    this.selectedCategory,
    this.searchQuery,
  });

  @override
  _ProductGridState createState() => _ProductGridState();
}

class _ProductGridState extends State<ProductGrid> {
  List<Product> displayedProducts = [];
  double _maxPriceFilter = double.infinity;
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    // Filters are applied inside StreamBuilder now
  }

  @override
  void didUpdateWidget(covariant ProductGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedCategory != widget.selectedCategory) {
      setState(() {});
    }
  }

  String _normalizeCategory(String value) {
    String normalized = value.toLowerCase().trim();
    
    // Apply same mapping as ProductModel.fromMap for consistency
    if (normalized == 'indicator' || normalized == 'backlight' || normalized == 'headlight' || 
        normalized == 'led lights and indicators' || normalized == 'headlights' || 
        normalized == 'led lights' || normalized == 'electrical') {
      return 'led light indicator';
    }
    else if (normalized == 'alloy rim' || normalized == 'alloy rims' || normalized == 'wheels & rims' ||
             normalized == 'rims' || normalized == 'alloy wheel') {
      return 'alloy rims';
    }
    else if (normalized == 'seat' || normalized == 'seating' || normalized == 'seat cover' ||
             normalized == 'seats') {
      return 'seat';
    }
    else if (normalized == 'meter' || normalized == 'speedometer digital' || normalized == 'speedometer' ||
             normalized == 'instruments' || normalized == 'odometer') {
      return 'meter';
    }
    else if (normalized == 'chain cover' || normalized == 'chain set' || normalized == 'motorcycle chain sprocket set' ||
             normalized == 'chains & sprockets' || normalized == 'chain' || normalized == 'sprocket' ||
             normalized == 'chains' || normalized == 'clutch system') {
      return 'chain set';
    }
    else if (normalized == 'wheel front rear' || normalized == 'tyre' || normalized == 'tire' || 
             normalized == 'front tyre' || normalized == 'front rear wheel' || normalized == 'tires' ||
             normalized == 'wheels' || normalized == 'tire assembly' || normalized == 'rear wheel' ||
             normalized == 'front wheel') {
      return 'front rear wheel';
    }
    else if (normalized == 'fuel tank' || normalized == 'tank' || normalized == 'fuel system' ||
             normalized == 'fuel') {
      return 'fuel tank';
    }
    else if (normalized == 'battery' || normalized == 'batteries') {
      return 'battery';
    }
    else if (normalized == 'mirror' || normalized == 'mirrors') {
      return 'mirror';
    }
    
    return normalized.replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _matchesCategory(Product product) {
    final selectedCategory = widget.selectedCategory;
    if (selectedCategory == null || selectedCategory.trim().isEmpty) {
      return true;
    }

    final normalizedSelected = _normalizeCategory(selectedCategory);
    final normalizedProductCategory = _normalizeCategory(product.category);

    return normalizedProductCategory == normalizedSelected;
  }

  bool _matchesSearch(Product product) {
    final query = widget.searchQuery?.toLowerCase().trim() ?? '';
    if (query.isEmpty) return true;
    
    return product.title.toLowerCase().contains(query);
  }

  void _showFilterDrawer(BuildContext context) async {
    final dynamic result;

    if (widget.isDesktop) {
      result = await showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Dismiss',
        barrierColor: Colors.black54,
        transitionDuration: Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Material(
              color: Colors.white,
              child: SizedBox(
                width: 320,
                height: double.infinity,
                child: FilterDrawer(products: displayedProducts),
              ),
            ),
          );
        },
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: Offset(-1, 0), end: Offset.zero).animate(animation),
            child: child,
          );
        },
      );
    } else {
      result = await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return FractionallySizedBox(
            heightFactor: 0.72,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              child: Material(
                color: Colors.white,
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    child: FilterDrawer(products: displayedProducts),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _maxPriceFilter = result['maxPrice'] ?? 9500.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Grid Controls Layout
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => _showFilterDrawer(context),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Icon(Icons.filter_alt_outlined, color: AppColors.textGrey, size: 20),
                    SizedBox(width: 5),
                    Text('Filter', style: TextStyle(color: AppColors.textGrey)),
                  ],
                ),
              ),
              
              SizedBox.shrink(),
            ],
          ),
        ),

        // Product Grid
        StreamBuilder<List<ProductModel>>(
          stream: _firestoreService.getProductsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Padding(
                padding: const EdgeInsets.all(40.0),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
               // Fallback to sampleProducts if Firestore is empty (useful during setup)
               displayedProducts = sampleProducts.where((product) {
                 return _matchesCategory(product) && 
                        _matchesSearch(product) && 
                        product.currentPrice <= _maxPriceFilter;
               }).toList();
               
               if (displayedProducts.isEmpty) {
                 return Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Text('No products found for this category.', style: TextStyle(color: Colors.grey, fontSize: 16)),
                  );
               }
            } else {
               // Convert ProductModel to existing Product UI model to avoid breaking Cart/Wishlist
               List<Product> fetchedProducts = snapshot.data!.map((pm) => Product(
                 id: pm.id,
                 title: pm.name,
                 category: pm.category,
                 url: pm.imageUrl,
                 currentPrice: pm.price,
                 stock: pm.stock,
                 description: pm.description,
               )).toList();
               
               displayedProducts = fetchedProducts.where((product) {
                 return _matchesCategory(product) && 
                        _matchesSearch(product) && 
                        product.currentPrice <= _maxPriceFilter;
               }).toList();
               
               if (displayedProducts.isEmpty) {
                 return Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Text('No products found for this category.', style: TextStyle(color: Colors.grey, fontSize: 16)),
                  );
               }
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: widget.isDesktop ? 3 : 2,
                childAspectRatio: widget.isDesktop ? 0.85 : 0.65,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
              ),
              itemCount: displayedProducts.length,
              itemBuilder: (context, index) {
                return ProductCard(
                  product: displayedProducts[index],
                  isDesktop: widget.isDesktop,
                );
              },
            );
          },
        ),
      ],
    );
  }
}
