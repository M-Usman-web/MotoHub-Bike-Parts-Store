import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../models/wishlist.dart';
import '../theme/colors.dart';
import '../widgets/desktop_header.dart';
import '../widgets/mobile_header.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/sidebar.dart';
import '../widgets/cart_drawer.dart';
import '../services/firestore_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 1;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedTab = 0; // 0 for Description, 1 for Reviews
  int _rating = 5;
  final TextEditingController _reviewController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth > 800;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: Colors.white,
          drawer: MobileSidebar(),
          endDrawer: CartDrawer(),
          body: Column(
            children: [
              isDesktop ? DesktopHeader() : MobileHeader(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(isDesktop ? 40.0 : 16.0),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 1200),
                          child: isDesktop ? _buildDesktopContent() : _buildMobileContent(),
                        ),
                      ),
                      _buildBottomTabs(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: isDesktop ? null : MobileBottomNavBar(),
        );
      },
    );
  }

  Widget _buildDesktopContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Images Section
        Expanded(
          flex: 5,
          child: _buildImageGallery(isDesktop: true),
        ),
        SizedBox(width: 40),
        // Details Section
        Expanded(
          flex: 5,
          child: _buildProductDetails(),
        ),
      ],
    );
  }

  Widget _buildMobileContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildImageGallery(isDesktop: false),
        SizedBox(height: 20),
        _buildProductDetails(),
      ],
    );
  }

  Widget _buildImageGallery({required bool isDesktop}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Expanded(
          child: Stack(
            children: [
              Container(
                height: isDesktop ? 500 : 300,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Center(
                    child: widget.product.url.isNotEmpty
                        ? (widget.product.url.startsWith('assets/')
                            ? Image.asset(
                                widget.product.url,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(Icons.image, size: 100, color: Colors.grey.shade400),
                              )
                            : Image.network(
                                widget.product.url,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(Icons.image, size: 100, color: Colors.grey.shade400),
                              ))
                        : Icon(Icons.image, size: 100, color: Colors.grey.shade400),
                  ),
                ),
              ),
              if (widget.product.discountPercent != null)
                Positioned(
                  top: 15,
                  right: 15,
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFFFF5722),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '-${widget.product.discountPercent}%',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ),

            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.product.title,
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        SizedBox(height: 15),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (widget.product.originalPrice != null)
              Text(
                'Rs.${widget.product.originalPrice?.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.textGrey,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            if (widget.product.originalPrice != null) SizedBox(width: 10),
            Text(
              'Rs.${widget.product.currentPrice.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: widget.product.originalPrice != null ? AppColors.primaryRed : AppColors.textDark,
              ),
            ),
          ],
        ),
        SizedBox(height: 25),
        // Add to cart row
        Wrap(
          spacing: 15,
          runSpacing: 15,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Quantity Selector
            Container(
              height: 45,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 1.5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.remove, size: 18),
                    onPressed: () {
                      if (quantity > 1) setState(() => quantity--);
                    },
                  ),
                  Text('$quantity', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  IconButton(
                    icon: Icon(Icons.add, size: 18),
                    onPressed: () => setState(() => quantity++),
                  ),
                ],
              ),
            ),
            // Add To Cart Button
            ElevatedButton(
              onPressed: () {
                CartController.instance.addProduct(widget.product, quantity: quantity);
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
                backgroundColor: AppColors.primaryRed,
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                elevation: 0,
              ),
              child: Text('ADD TO CART', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            // Outlined Icons
            AnimatedBuilder(
              animation: WishlistController.instance,
              builder: (context, child) {
                final isWishlisted = WishlistController.instance.isWishlisted(widget.product);
                return _buildOutlinedIconButton(
                  isWishlisted ? Icons.favorite : Icons.favorite_border,
                  iconColor: isWishlisted ? Colors.red : Colors.black87,
                  onTap: () {
                    WishlistController.instance.toggleProduct(widget.product);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            isWishlisted
                                ? 'Item removed from Wishlist!'
                                : 'Item added to Wishlist!',
                          ),
                          duration: Duration(seconds: 2),
                          backgroundColor: AppColors.primaryRed,
                        ),
                      );
                  },
                );
              },
            ),
            _buildOutlinedIconButton(Icons.compare_arrows),
          ],
        ),
        SizedBox(height: 15),
        // 'BUY IT NOW' removed per request
        SizedBox(height: 30),
        // Meta Info
        _buildMetaRow('Availability:', 'In Stock'),
        SizedBox(height: 8),
        _buildMetaRow('Categories:', 'CD 70 Fuel Tanks, Cd 70 Model Fuel Tank'),
        SizedBox(height: 8),
        SizedBox(height: 25),
        // Social Media Icons
        Row(
          children: [
            Icon(Icons.facebook, color: Colors.black87), SizedBox(width: 15),
            Text('X', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)), SizedBox(width: 15), // Placeholder for X
            Icon(Icons.design_services, color: Colors.black87), SizedBox(width: 15), // Placeholder for Pinterest
            Text('t', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.black87)), SizedBox(width: 15), // Placeholder for Tumblr
            Icon(Icons.telegram, color: Colors.black87), SizedBox(width: 15),
            Icon(Icons.email_outlined, color: Colors.black87),
          ],
        )
      ],
    );
  }

  Widget _buildOutlinedIconButton(
    IconData icon, {
    Color iconColor = Colors.black87,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 1),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
    );
  }

  Widget _buildMetaRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: AppColors.textGrey, fontWeight: FontWeight.w500)),
        SizedBox(width: 5),
        Expanded(
          child: Text(value, style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.normal)),
        ),
      ],
    );
  }

  Widget _buildBottomTabs() {
    return Container(
      color: AppColors.lightGrey,
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _selectedTab = 0),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                      decoration: BoxDecoration(
                        border: _selectedTab == 0 ? Border.all(color: Colors.black87, width: 1.5) : null,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('Description', style: TextStyle(fontWeight: FontWeight.bold, color: _selectedTab == 0 ? Colors.black87 : AppColors.textGrey)),
                    ),
                  ),
                  SizedBox(width: 20),
                  GestureDetector(
                    onTap: () => setState(() => _selectedTab = 1),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                      decoration: BoxDecoration(
                        border: _selectedTab == 1 ? Border.all(color: Colors.black87, width: 1.5) : null,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('Reviews', style: TextStyle(fontWeight: FontWeight.bold, color: _selectedTab == 1 ? Colors.black87 : AppColors.textGrey)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30),
              _selectedTab == 0 ? _buildDescription() : _buildReviews(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Text(
      widget.product.description.isNotEmpty 
        ? widget.product.description 
        : 'No description available for this product.',
      style: TextStyle(color: AppColors.textGrey, height: 1.6, fontSize: 14),
      textAlign: TextAlign.justify,
    );
  }

  Widget _buildReviews() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAddReviewForm(),
        SizedBox(height: 30),
        StreamBuilder<QuerySnapshot>(
          stream: _firestoreService.getReviewsStream(widget.product.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Text('No reviews yet. Be the first to review!'));
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                var review = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                return _buildReviewItem(review);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildAddReviewForm() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Write a Review', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Row(
            children: List.generate(5, (index) {
              return IconButton(
                icon: Icon(
                  index < _rating ? Icons.star : Icons.star_border,
                  color: Colors.blue.shade700,
                ),
                onPressed: () => setState(() => _rating = index + 1),
              );
            }),
          ),
          SizedBox(height: 10),
          TextField(
            controller: _reviewController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Share your thoughts about this product...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          SizedBox(height: 15),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () async {
                if (_reviewController.text.trim().isEmpty) return;
                final user = FirebaseAuth.instance.currentUser;
                String userName = user?.displayName ?? user?.email ?? 'Anonymous';
                
                await _firestoreService.addReview(widget.product.id, {
                  'userName': userName,
                  'rating': _rating,
                  'comment': _reviewController.text.trim(),
                  'createdAt': FieldValue.serverTimestamp(),
                });
                
                _reviewController.clear();
                setState(() => _rating = 5);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Review added successfully!'), backgroundColor: Colors.green));
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryRed),
              child: Text('Submit Review', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(Map<String, dynamic> review) {
    Timestamp? timestamp = review['createdAt'] as Timestamp?;
    String dateStr = '';
    if (timestamp != null) {
      DateTime date = timestamp.toDate();
      dateStr = '${date.month}/${date.day}/${date.year.toString().substring(2)}';
    }
    
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.brown.shade400,
                child: Text(
                  review['userName'].toString().isNotEmpty ? review['userName'].toString()[0].toUpperCase() : 'A',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              SizedBox(width: 15),
              Text(review['userName'], style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              ...List.generate(5, (index) => Icon(
                index < (review['rating'] ?? 5) ? Icons.star : Icons.star_border,
                color: Colors.blue.shade700,
                size: 18,
              )),
              SizedBox(width: 10),
              Text(dateStr, style: TextStyle(color: Colors.grey)),
            ],
          ),
          SizedBox(height: 10),
          Text(review['comment'], style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.4)),
        ],
      ),
    );
  }
}
