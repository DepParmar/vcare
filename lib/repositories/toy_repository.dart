import 'dart:io';

import '../core/result.dart';
import '../models/toy.dart';

/// Repository interface for toy-related operations
abstract class ToyRepository {
  /// Stream of toys from the data source
  Stream<Result<List<Toy>>> watchToys();
  
  /// Add a new toy to the data source
  /// Returns the ID of the newly created toy
  Future<Result<String>> addToy({
    required String name,
    required String description,
    required int price,
    required int stock,
    required List<File>? imageFiles,
    String category = 'General',
  });
  
  /// Update an existing toy in the data source
  Future<Result<void>> updateToy({
    required String id,
    String? name,
    String? description,
    int? price,
    int? stock,
    List<File>? imageFiles,
    String? category,
    String? imageUrl,
  });
  
  /// Delete a toy from the data source
  Future<Result<void>> deleteToy(String id);
  
  /// Get a single toy by ID
  Future<Result<Toy?>> getToy(String id);
}