import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/desktop_header.dart';
import '../widgets/mobile_header.dart';
import '../widgets/cart_drawer.dart';

import 'home_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../models/user_profile_model.dart';
import '../models/order_model.dart';
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool showOrders = false;
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    bool isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      endDrawer: CartDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Navigation Bar
            isDesktop ? DesktopHeader() : MobileHeader(),
            
            // Sub-navigation (Orders / Profile)
            Container(
              color: Colors.white,
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() { showOrders = true; });
                    }, 
                    child: Text("Orders", style: TextStyle(color: showOrders ? Colors.red : Colors.grey, fontWeight: FontWeight.bold, fontSize: 16))
                  ),
                  SizedBox(width: 20),
                  TextButton(
                    onPressed: () {
                      setState(() { showOrders = false; });
                    }, 
                    child: Text("Profile", style: TextStyle(color: !showOrders ? Colors.red : Colors.grey, fontWeight: FontWeight.bold, fontSize: 16))
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 20),

            // Content Area
            Center(
              child: Container(
                constraints: BoxConstraints(maxWidth: 800),
                padding: EdgeInsets.all(20),
                child: showOrders ? _buildOrdersView() : _buildProfileView(user),
              ),
            ),
            
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileView(User? user) {
    String displayName = user?.displayName ?? "";
    if (displayName.isEmpty) {
      displayName = "Enter your name";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Profile", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        SizedBox(height: 30),

        // Name Field with Edit Icon
        Row(
          children: [
            Text("Name", style: TextStyle(color: Colors.grey, fontSize: 14)),
            SizedBox(width: 8),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => _showEditProfileDialog(context, user),
                child: Icon(Icons.edit, color: Colors.blue, size: 16),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        _buildInfoField(displayName),

        SizedBox(height: 20),

        // Email Field
        Text("EMAIL", style: TextStyle(color: Colors.grey, fontSize: 12)),
        SizedBox(height: 8),
        _buildInfoField(user?.email ?? "no-email@gmail.com"),

        SizedBox(height: 30),

        // Addresses Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("ADDRESSES", style: TextStyle(color: Colors.grey, fontSize: 12)),
            TextButton(
              onPressed: () => _showAddAddressDialog(context), 
              child: Text("+ Add", style: TextStyle(color: Colors.red))
            ),
          ],
        ),
        StreamBuilder<QuerySnapshot>(
          stream: _firestoreService.getAddressesStream(user?.uid ?? ''),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Container(
                width: double.infinity,
                padding: EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text("No addresses added", style: TextStyle(color: Colors.grey))
                ),
              );
            }

            final addressDocs = snapshot.data!.docs;
            return Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: addressDocs.map((doc) {
                  final addressData = doc.data() as Map<String, dynamic>;
                  return Container(
                    margin: EdgeInsets.only(bottom: 15),
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey.shade50,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.location_on, color: Colors.red, size: 20),
                            SizedBox(width: 10),
                            Text(
                              addressData['addressType'] ?? 'Address',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ],
                        ),  
                        // Form
                        SizedBox(height: 12),
                        _buildAddressField('Full Name', addressData['fullName'] ?? ''),
                        _buildAddressField('Email', addressData['email'] ?? ''),
                        _buildAddressField('Phone', addressData['phoneNumber'] ?? ''),
                        _buildAddressField('Address', addressData['address'] ?? ''),
                        if (addressData['apartment'] != null && addressData['apartment']!.isNotEmpty)
                          _buildAddressField('Apartment/Suite', addressData['apartment'] ?? ''),
                        _buildAddressField('City', addressData['city'] ?? ''),
                        _buildAddressField('Postal Code', addressData['postalCode'] ?? ''),
                        _buildAddressField('Country', addressData['country'] ?? ''),
                      ],
                    ),
                  );
                }).toList(),
              ),
            );
          },
        ),

        SizedBox(height: 40),

        // Sign Out Button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red, 
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => HomeScreen()),
                  (route) => false,
                );
              }
            },
            child: Text("Sign Out", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildOrdersView() {
    final user = FirebaseAuth.instance.currentUser;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Orders", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        SizedBox(height: 30),
        if (user == null)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 80, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Text("Please log in to view your orders", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        else
          StreamBuilder<List<OrderModel>>(
            stream: _firestoreService.getUserOrdersStream(user.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
              if (snapshot.hasError) {
                return Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                  child: Text('Error loading orders: ${snapshot.error}', style: TextStyle(color: Colors.red)),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 80, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Text("No orders yet", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 10),
                      Text("Go to store to place an order.", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }

              final orders = snapshot.data!;
              return ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.all(16),
                      childrenPadding: EdgeInsets.symmetric(horizontal: 16),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Order #${order.id.substring(0, 8)}...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              SizedBox(height: 4),
                              Text(order.createdAt.toString().split('.')[0], style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _getStatusColor(order.status).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(order.status, style: TextStyle(color: _getStatusColor(order.status), fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ],
                      ),
                      children: [
                        Divider(color: Colors.grey.shade200),
                        SizedBox(height: 12),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('Address:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey)),
                          Expanded(child: Text(order.address, textAlign: TextAlign.right, overflow: TextOverflow.ellipsis)),
                        ]),
                        SizedBox(height: 12),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('Total Price:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey)),
                          Text('Rs. ${order.totalPrice.toStringAsFixed(2)}')
                        ]),
                        SizedBox(height: 12),
                        Text('Items:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey)),
                        SizedBox(height: 8),
                        ...order.items.map((item) => Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text(item['name'] ?? 'Product', overflow: TextOverflow.ellipsis)),
                              SizedBox(width: 8),
                              Text('x${item['quantity'] ?? 1}', style: TextStyle(color: Colors.grey)),
                              SizedBox(width: 8),
                              Text('Rs. ${item['price'] ?? 0}', style: TextStyle(fontWeight: FontWeight.w600)),
                            ],
                          ),
                        )).toList(),
                        SizedBox(height: 12),
                      ],
                    ),
                  );
                },
              );
            },
          ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    if (status == 'Delivered') return Colors.green;
    if (status == 'Pending') return Colors.orange;
    return Colors.grey;
  }
 

  Widget _buildInfoField(String text) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildAddressField(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, User? user) {
    String currentFirst = "";
    String currentLast = "";
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      List<String> parts = user.displayName!.split(' ');
      currentFirst = parts.first;
      if (parts.length > 1) {
        currentLast = parts.sublist(1).join(' ');
      }
    }

    TextEditingController firstController = TextEditingController(text: currentFirst);
    TextEditingController lastController = TextEditingController(text: currentLast);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          titlePadding: EdgeInsets.only(left: 24, right: 10, top: 15, bottom: 10),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Edit profile", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              IconButton(
                icon: Icon(Icons.close, color: Colors.grey.shade600), 
                onPressed: () => Navigator.pop(context),
                splashRadius: 20,
              ),
            ],
          ),
          content: SizedBox(
            width: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: firstController,
                        decoration: InputDecoration(
                          labelText: "First name",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                        ),
                      ),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: TextField(
                        controller: lastController,
                        decoration: InputDecoration(
                          labelText: "Last name",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                TextFormField(
                  initialValue: user?.email ?? "no-email@gmail.com",
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                ),
                SizedBox(height: 20),
                Row(
                  children: [
                    SizedBox(
                      height: 24,
                      width: 24,
                      child: Checkbox(
                        value: false, 
                        onChanged: (val) {},
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                    SizedBox(width: 10),
                    Text("Email me with news and offers", style: TextStyle(fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
          actionsPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                side: BorderSide(color: Colors.grey.shade300),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15)
              ),
              child: Text("Cancel", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () async {
                String newName = "${firstController.text.trim()} ${lastController.text.trim()}".trim();
                if (newName.isNotEmpty && user != null) {
                  await user.updateDisplayName(newName);
                  
                  UserProfileModel updatedProfile = UserProfileModel(
                    uid: user.uid,
                    fullName: newName,
                    email: user.email ?? "",
                    phoneNumber: "", // We can add a phone controller later
                    addressList: [], 
                  );
                  await _firestoreService.saveUserProfile(updatedProfile);
                  
                  await user.reload(); // Reload user data
                  setState(() {}); // Refresh UI
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15)
              ),
              child: Text("Save", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      }
    );
  }

  void _showAddAddressDialog(BuildContext context) {
    String? selectedCountry = "Pakistan";
    String? selectedAddressType = "Home";
    bool isDefaultAddress = false;
    
    final TextEditingController firstNameController = TextEditingController();
    final TextEditingController lastNameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController addressController = TextEditingController();
    final TextEditingController apartmentController = TextEditingController();
    final TextEditingController cityController = TextEditingController();
    final TextEditingController postalCodeController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              titlePadding: EdgeInsets.only(left: 24, right: 10, top: 15, bottom: 10),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Add address", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.grey.shade600), 
                    onPressed: () => Navigator.pop(context),
                    splashRadius: 20,
                  ),
                ],
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: selectedAddressType,
                        items: ["Home", "Work", "Other"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) {
                          setDialogState(() => selectedAddressType = v);
                        },
                        decoration: InputDecoration(
                          labelText: "Address Type",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                        ),
                      ),
                      SizedBox(height: 15),
                      DropdownButtonFormField<String>(
                        initialValue: selectedCountry,
                        items: ["Pakistan", "USA", "UK"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) {
                          setDialogState(() => selectedCountry = v);
                        },
                        decoration: InputDecoration(
                          labelText: "Country/region",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                        ),
                      ),
                      SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: firstNameController,
                              decoration: InputDecoration(
                                labelText: "First name",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ),
                          SizedBox(width: 15),
                          Expanded(
                            child: TextField(
                              controller: lastNameController,
                              decoration: InputDecoration(
                                labelText: "Last name",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15),
                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: "Email",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      SizedBox(height: 15),
                      TextField(
                        controller: addressController,
                        decoration: InputDecoration(
                          labelText: "Address",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      SizedBox(height: 15),
                      TextField(
                        controller: apartmentController,
                        decoration: InputDecoration(
                          labelText: "Apartment, suite, etc (optional)",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: cityController,
                              decoration: InputDecoration(
                                labelText: "City",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ),
                          SizedBox(width: 15),
                          Expanded(
                            child: TextField(
                              controller: postalCodeController,
                              decoration: InputDecoration(
                                labelText: "Postal code",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15),
                      TextField(
                        controller: phoneController,
                        decoration: InputDecoration(
                          labelText: "Phone",
                          prefixText: "+92  ",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      SizedBox(height: 15),
                      Row(
                        children: [
                          SizedBox(
                            height: 24,
                            width: 24,
                            child: Checkbox(
                              value: isDefaultAddress, 
                              onChanged: (val) {
                                setDialogState(() => isDefaultAddress = val ?? false);
                              },
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                          ),
                          SizedBox(width: 10),
                          Text("This is my default address", style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actionsPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 15),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15)
                  ),
                  child: Text("Cancel", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      String? uid = FirebaseAuth.instance.currentUser?.uid;
                      if (uid != null && uid.isNotEmpty) {
                        String fullName = "${firstNameController.text.trim()} ${lastNameController.text.trim()}".trim();
                        
                        Map<String, dynamic> addressData = {
                          'addressType': selectedAddressType ?? 'Other',
                          'country': selectedCountry ?? 'Pakistan',
                          'fullName': fullName,
                          'email': emailController.text.trim(),
                          'address': addressController.text.trim(),
                          'apartment': apartmentController.text.trim(),
                          'city': cityController.text.trim(),
                          'postalCode': postalCodeController.text.trim(),
                          'phoneNumber': phoneController.text.trim(),
                          'isDefault': isDefaultAddress,
                          'createdAt': FieldValue.serverTimestamp(),
                        };
                        
                        print('📍 Saving Address: $addressData');
                        print('👤 User UID: $uid');
                        
                        await _firestoreService.addAddressMap(uid, addressData);
                        
                        print('✅ Address saved successfully!');
                        
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('✅ Address saved successfully!'), backgroundColor: Colors.green),
                          );
                          Navigator.pop(context);
                          setState(() {});
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('❌ User not logged in!'), backgroundColor: Colors.red),
                        );
                      }
                    } catch (e) {
                      print('❌ Error saving address: $e');
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15)
                  ),
                  child: Text("Save", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          }
        );
      }
    );
  }
}
