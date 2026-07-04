import 'package:flutter/material.dart';
import '../widgets/desktop_header.dart';
import '../widgets/mobile_header.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/product_grid.dart';
import '../widgets/sidebar.dart';
import '../widgets/cart_drawer.dart';
import '../theme/colors.dart';

class SearchScreen extends StatefulWidget {
  final String initialQuery;

  const SearchScreen({super.key, this.initialQuery = ''});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController _searchController;
  late String _currentQuery;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _currentQuery = widget.initialQuery;
    _searchController = TextEditingController(text: _currentQuery);
  }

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
              
              // Search Input for Mobile (since Desktop has it in header)
              if (!isDesktop)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search for products...',
                        prefixIcon: Icon(Icons.search, color: AppColors.textGrey),
                        suffixIcon: _searchController.text.isNotEmpty 
                          ? IconButton(
                              icon: Icon(Icons.clear, color: AppColors.textGrey),
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                  _currentQuery = '';
                                });
                              },
                            )
                          : null,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      onChanged: (value) {
                        setState(() {}); // Update suffix icon visibility
                      },
                      onSubmitted: (value) {
                        setState(() {
                          _currentQuery = value;
                        });
                      },
                    ),
                  ),
                ),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Results Header
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isDesktop ? 40.0 : 16.0,
                          vertical: 20.0,
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Search Results',
                              style: TextStyle(
                                fontSize: isDesktop ? 32 : 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            if (_currentQuery.isNotEmpty) ...[
                              SizedBox(width: 12),
                              Text(
                                'for "$_currentQuery"',
                                style: TextStyle(
                                  fontSize: isDesktop ? 18 : 16,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Product Grid with filtering
                      ProductGrid(
                        isDesktop: isDesktop,
                        searchQuery: _currentQuery,
                      ),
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
}
