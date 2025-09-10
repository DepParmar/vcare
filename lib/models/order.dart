import 'package:cloud_firestore/cloud_firestore.dart';

class RentalOrder {
  final String id;
  final String userId;
  final String childName;
  final String phone;
  final List<String> toyIds;
  final String status;
  final Timestamp createdAt;
  final Timestamp? pickupDate;
  final bool notifyWhenAvailable;

  RentalOrder({
    required this.id,
    required this.userId,
    required this.childName,
    required this.phone,
    required this.toyIds,
    required this.status,
    required this.createdAt,
    this.pickupDate,
    this.notifyWhenAvailable = false,
  });

  factory RentalOrder.fromMap(String id, Map<String, dynamic> data) => RentalOrder(
        id: id,
        userId: data['userId'] ?? '',
        childName: data['childName'] ?? '',
        phone: data['phone'] ?? '',
        toyIds: List<String>.from(data['toyIds'] ?? []),
        status: data['status'] ?? 'pending',
        createdAt: data['createdAt'] ?? Timestamp.now(),
        pickupDate: data['pickupDate'],
        notifyWhenAvailable: data['notifyWhenAvailable'] ?? false,
      );

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'childName': childName,
        'phone': phone,
        'toyIds': toyIds,
        'status': status,
        'createdAt': createdAt,
        'pickupDate': pickupDate,
        'notifyWhenAvailable': notifyWhenAvailable,
      };
}
