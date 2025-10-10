// @deprecated - This file is no longer used in the application.
// Firebase functionality has been replaced by Supabase implementation.
// See supabase_toy_repository.dart for the current implementation.

import 'dart:io';
import '../core/result.dart';
import '../models/toy.dart';
import 'toy_repository.dart';

/// @deprecated Firebase implementation of [ToyRepository] - replaced by [SupabaseToyRepository]
class FirebaseToyRepository implements ToyRepository {
  FirebaseToyRepository({dynamic firestore, dynamic storage}) {
    throw UnsupportedError(
      'FirebaseToyRepository is deprecated. Use SupabaseToyRepository instead.'
    );
  }

  @override
  Stream<Result<List<Toy>>> watchToys() {
    throw UnsupportedError('Use SupabaseToyRepository instead');
  }

  @override
  Future<Result<String>> addToy({
    required String name,
    required String description,
    required int price,
    required int stock,
    required File? imageFile,
    String category = 'General',
  }) {
    throw UnsupportedError('Use SupabaseToyRepository instead');
  }

  @override
  Future<Result<void>> updateToy({
    required String id,
    String? name,
    String? description,
    int? price,
    int? stock,
    File? imageFile,
    String? category,
    String? imageUrl,
  }) {
    throw UnsupportedError('Use SupabaseToyRepository instead');
  }

  @override
  Future<Result<void>> deleteToy(String id) {
    throw UnsupportedError('Use SupabaseToyRepository instead');
  }

  @override
  Future<Result<Toy?>> getToy(String id) {
    throw UnsupportedError('Use SupabaseToyRepository instead');
  }
}