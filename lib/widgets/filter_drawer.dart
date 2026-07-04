import 'package:flutter/material.dart';
import '../models/product.dart';
import '../theme/colors.dart';

class FilterDrawer extends StatefulWidget {
  final List<Product> products;

  const FilterDrawer({super.key, this.products = const []});

  @override
  _FilterDrawerState createState() => _FilterDrawerState();
}

class _FilterDrawerState extends State<FilterDrawer> {
  bool inStock = false;
  double priceValue = 9500.00;

  int _getInStockCount() {
    return widget.products.where((p) => p.stock > 0).length;
  }

  int _getOutOfStockCount() {
    return widget.products.where((p) => p.stock == 0).length;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'FILTER',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              IconButton(
                icon: Icon(Icons.close, color: AppColors.textDark),
                onPressed: () => Navigator.of(context).pop(),
                splashRadius: 20,
              )
            ],
          ),
        ),
        Divider(height: 1, color: Colors.grey.shade300),
        
        // Availability Section
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.black, width: 2))
                ),
                padding: EdgeInsets.only(bottom: 4),
                child: Text(
                  'Availability',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark),
                ),
              ),
              SizedBox(height: 15),
              Row(
                children: [
                  SizedBox(
                    height: 24, width: 24,
                    child: Checkbox(
                      value: inStock,
                      onChanged: (val) => setState(() => inStock = val ?? false),
                      activeColor: Colors.black,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text('In Stock (${_getInStockCount()})', style: TextStyle(color: AppColors.textDark, fontSize: 14)),
                ],
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(
                    height: 24, width: 24,
                    child: Checkbox(
                      value: false,
                      onChanged: null,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text('Out Of Stock (${_getOutOfStockCount()})', style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 1, color: Colors.grey.shade300),
        
        // Price Section
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.black, width: 2))
                ),
                padding: EdgeInsets.only(bottom: 4),
                child: Text(
                  'Price',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark),
                ),
              ),
              SizedBox(height: 25),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: AppColors.primaryRed,
                  inactiveTrackColor: Colors.grey.shade300,
                  thumbColor: AppColors.primaryRed,
                  trackHeight: 4,
                  overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
                  thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
                ),
                child: Slider(
                  value: priceValue,
                  min: 0,
                  max: 9500,
                  onChanged: (val) => setState(() => priceValue = val),
                ),
              ),
              SizedBox(height: 15),
              RichText(
                text: TextSpan(
                  style: TextStyle(color: AppColors.textGrey, fontSize: 14),
                  children: [
                    TextSpan(text: 'Price: '),
                    TextSpan(text: 'Rs.0.00', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    TextSpan(text: ' — '),
                    TextSpan(
                      text: 'Rs.${priceValue.toStringAsFixed(2)}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark)
                    ),
                  ]
                ),
              ),
              SizedBox(height: 20),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop({
                    'maxPrice': priceValue,
                    'inStock': inStock,
                  });
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.black, width: 2),
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  foregroundColor: Colors.black,
                ),
                child: Text('FILTER', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
