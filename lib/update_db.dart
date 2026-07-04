import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  final db = FirebaseFirestore.instance;
  final snapshot = await db.collection('products').get();
  
  for (var doc in snapshot.docs) {
    String category = doc['category'] ?? '';
    String newCat = category;
    
    final catLower = category.toLowerCase().trim();
    if (catLower == 'indicator' || catLower == 'backlight' || catLower == 'headlight' || catLower == 'led lights and indicators') {
      newCat = 'Led Light Indicator';
    } else if (catLower == 'alloy rim' || catLower == 'alloy rims') {
      newCat = 'Alloy Rims';
    } else if (catLower == 'seat') {
      newCat = 'Seat';
    } else if (catLower == 'meter' || catLower == 'speedometer digital') {
      newCat = 'Meter';
    } else if (catLower == 'chain cover' || catLower == 'chain set' || catLower == 'motorcycle chain sprocket set') {
      newCat = 'Chain Set';
    } else if (catLower == 'wheel front rear' || catLower == 'tyre' || catLower == 'front tyre' || catLower == 'front rear wheel') {
      newCat = 'Front Rear Wheel';
    } else if (catLower == 'fuel tank' || catLower == 'tank') {
      newCat = 'Fuel Tank';
    } else if (catLower == 'battery') {
      newCat = 'Battery';
    } else if (catLower == 'mirror') {
      newCat = 'Mirror';
    }
    
    if (newCat != category) {
      await doc.reference.update({'category': newCat});
      print('Updated ${doc['name']} from $category to $newCat');
    }
  }
  print('Update script finished.');
}
