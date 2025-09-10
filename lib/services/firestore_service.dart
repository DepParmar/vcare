import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/toy.dart';
import '../models/order.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  Stream<List<Toy>> watchToys() => _db.collection('toys').orderBy('name').snapshots().map((s) => s.docs.map((d) => Toy.fromMap(d.id, d.data() as Map<String, dynamic>)).toList());

  Future<void> addToy({required String name, required String description, required int price, required int stock, String imageUrl = ''}) async {
    await _db.collection('toys').add({
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'imageUrl': imageUrl,
      'category': 'General',
    });
  }

  Future<void> createOrder({required String userId, required String childName, required String phone, required List<String> toyIds, Timestamp? pickupDate}) async {
    final batch = _db.batch();
    for (final id in toyIds) {
      final ref = _db.collection('toys').doc(id);
      batch.update(ref, {'stock': FieldValue.increment(-1)});
    }
    final orderRef = _db.collection('orders').doc();
    batch.set(orderRef, {
      'userId': userId,
      'childName': childName,
      'phone': phone,
      'toyIds': toyIds,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'pickupDate': pickupDate,
      'notifyWhenAvailable': false,
    });
    await batch.commit();
  }

  Stream<List<RentalOrder>> watchOrders() => _db.collection('orders').orderBy('createdAt', descending: true).snapshots().map((s) => s.docs.map((d) => RentalOrder.fromMap(d.id, d.data() as Map<String, dynamic>)).toList());

  Future<void> setOrderStatus(String orderId, String status) async {
    await _db.collection('orders').doc(orderId).update({'status': status});
  }

  Future<void> setAcceptedDisclaimer(String uid) async {
    await _db.collection('users').doc(uid).update({'acceptedDisclaimer': true});
  }
}
