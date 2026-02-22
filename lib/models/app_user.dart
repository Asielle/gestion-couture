import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String? email;
  final String? phoneNumber;
  final DateTime firstLaunchDate;
  final String? lastPaymentReference;

  AppUser({
    required this.uid,
    this.email,
    this.phoneNumber,
    required this.firstLaunchDate,
    
    this.lastPaymentReference,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'phoneNumber': phoneNumber,
      'firstLaunchDate': Timestamp.fromDate(firstLaunchDate),
      
      'lastPaymentReference': lastPaymentReference,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map, String id) {
    return AppUser(
      uid: id,
      email: map['email'],
      phoneNumber: map['phoneNumber'],
      firstLaunchDate: (map['firstLaunchDate'] as Timestamp).toDate(),
      lastPaymentReference: map['lastPaymentReference'],
    );
  }

  AppUser copyWith({
    String? uid,
    String? email,
    String? phoneNumber,
    DateTime? firstLaunchDate,
    String? lastPaymentReference,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      firstLaunchDate: firstLaunchDate ?? this.firstLaunchDate,
      lastPaymentReference: lastPaymentReference ?? this.lastPaymentReference,
    );
  }
}
