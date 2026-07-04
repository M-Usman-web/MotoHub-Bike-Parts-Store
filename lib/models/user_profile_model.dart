class UserProfileModel {
  final String uid;
  final String fullName;
  final String email;
  final String phoneNumber;
  final List<String> addressList;
  final String role; // 'admin' or 'user'

  UserProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.addressList,
    this.role = 'user',
  });

  factory UserProfileModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserProfileModel(
      uid: documentId,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      addressList: List<String>.from(map['addressList'] ?? []),
      role: map['role'] ?? 'user',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'addressList': addressList,
      'role': role,
    };
  }
}
