import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../models/wishlist.dart';
import '../theme/colors.dart';
import '../screens/product_detail_screen.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final bool isDesktop;

  const ProductCard({super.key, required this.product, this.isDesktop = true});

  @override
  _ProductCardState createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailScreen(product: widget.product),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
          ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                   Container(
                    width: double.infinity,
                    color: Color(0xFFF5F5F5),
                    child: Center(
                      child: widget.product.url.isNotEmpty
                        ? (widget.product.url.startsWith('assets/')
                            ? Image.asset(
                                widget.product.url, 
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => _buildFallbackImage()
                              )
                            : Image.network(
                                widget.product.url, 
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => _buildFallbackImage()
                              ))
                        : _buildFallbackImage(),
                    ),
                  ),
                  if (widget.product.discountPercent != null)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color(0xFFFF5722), // Orange red shade for discount
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '-${widget.product.discountPercent}%',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ),
                  if (_isHovered)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: AnimatedBuilder(
                        animation: WishlistController.instance,
                        builder: (context, child) {
                          final isWishlisted = WishlistController.instance.isWishlisted(widget.product);

                          return GestureDetector(
                            onTap: () {
                              final isAlreadyWishlisted = WishlistController.instance.isWishlisted(widget.product);
                              WishlistController.instance.toggleProduct(widget.product);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isAlreadyWishlisted
                                          ? 'Item removed from Wishlist!'
                                          : 'Item added to Wishlist!',
                                    ),
                                    duration: Duration(seconds: 2),
                                    backgroundColor: AppColors.primaryRed,
                                  ),
                                );
                            },
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isWishlisted ? Icons.favorite : Icons.favorite_border,
                                color: isWishlisted ? Colors.red : Colors.black54,
                                size: 20,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  if (_isHovered)
                    Positioned.fill(
                      child: Center(
                        child: ElevatedButton(
                          onPressed: () {
                            CartController.instance.addProduct(widget.product);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text('Item added to your Cart!'),
                                  duration: Duration(seconds: 2),
                                  backgroundColor: AppColors.primaryRed,
                                ),
                              );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.textDark,
                            elevation: 10,
                            shadowColor: Colors.black38,
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: Text('Add to cart', style: TextStyle(fontSize: 15)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textDark,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 5),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (widget.product.originalPrice != null)
                        Text(
                          'Rs.${widget.product.originalPrice?.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: AppColors.textGrey,
                            decoration: TextDecoration.lineThrough,
                            fontSize: 12,
                          ),
                        ),
                      if (widget.product.originalPrice != null) SizedBox(width: 5),
                      Text(
                        'Rs.${widget.product.currentPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: widget.product.originalPrice != null ? AppColors.primaryRed : AppColors.textGrey,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildFallbackImage() {
    final colors = [Colors.blue.shade100, Colors.pink.shade100, Colors.orange.shade100, Colors.green.shade100];
    final randomColor = colors[widget.product.title.length % colors.length];
    
    return Container(
      color: randomColor,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag, size: 50, color: Colors.grey.shade600),
          SizedBox(height: 8),
          Text(
            widget.product.title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
