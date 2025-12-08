import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as path;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../core/result.dart';
import '../models/toy.dart';
import '../services/supabase_service.dart';
import 'toy_repository.dart';

/// Supabase implementation of the [ToyRepository]
class SupabaseToyRepository implements ToyRepository {
  final SupabaseService _supabaseService;
  final String _tableName = 'toys';
  final String _storageBucket = 'toy_images';
  final Uuid _uuid = const Uuid();
  
  /// Creates a new instance of [SupabaseToyRepository]
  SupabaseToyRepository({
    SupabaseService? supabaseService,
  }) : _supabaseService = supabaseService ?? SupabaseService();

  @override
  Stream<Result<List<Toy>>> watchToys() {
    try {
      return _supabaseService.client
          .from(_tableName)
          .stream(primaryKey: ['id'])
          .order('name')
          .map<Result<List<Toy>>>((data) {
            try {
              final toys = data.map((item) {
                final id = item['id'] as String;
                return Toy.fromMap(id, {
                  'name': item['name'],
                  'description': item['description'],
                  'price': item['price'],
                  'imageUrl': item['image_url'],
                  'stock': item['stock'],
                  'category': item['category'],
                });
              }).toList();
              return Result.success(toys);
            } catch (e) {
              return Result.failure(AppError.server(
                'Failed to parse toys from snapshot',
                originalError: e,
              ));
            }
          });
    } catch (e) {
      // Return a stream with an error result
      return Stream.value(Result.failure(AppError.network(
        'Failed to watch toys',
        originalError: e,
      )));
    }
  }

  @override
  Future<Result<String>> addToy({
    required String name,
    required String description,
    required int price,
    required int stock,
    required List<File>? imageFiles,
    String category = 'General',
  }) async {
    try {
      final uploadedUrls = <String>[];
      // Upload images if provided
      if (imageFiles != null && imageFiles.isNotEmpty) {
        for (final f in imageFiles) {
          try {
            final result = await _uploadImage(f);
            if (result.isFailure) {
              return Result.failure(result.error);
            }
            uploadedUrls.add(result.value);
          } catch (e) {
            return Result.failure(AppError.server(
              'Failed to upload image',
              originalError: e,
            ));
          }
        }
      }
      
      // Generate a UUID for the toy
      final toyId = _uuid.v4();
      
      // Create toy record
      await _supabaseService.client
          .from(_tableName)
          .insert({
            'id': toyId,
            'name': name,
            'description': description,
            'price': price,
            'stock': stock,
            // join multiple urls using '||' for backward compatibility
            'image_url': uploadedUrls.isNotEmpty ? uploadedUrls.join('||') : '',
            'category': category,
            'created_at': DateTime.now().toIso8601String(),
          });
      
      return Result.success(toyId);
    } catch (e) {
      return Result.failure(AppError.server(
        'Failed to add toy',
        originalError: e,
      ));
    }
  }

  @override
  Future<Result<void>> updateToy({
    required String id,
    String? name,
    String? description,
    int? price,
    int? stock,
    List<File>? imageFiles,
    String? category,
    String? imageUrl,
  }) async {
    try {
      final updates = <String, dynamic>{};
      
      if (name != null) updates['name'] = name;
      if (description != null) updates['description'] = description;
      if (price != null) updates['price'] = price;
      if (stock != null) updates['stock'] = stock;
      if (category != null) updates['category'] = category;
      
      // Upload new images if provided
      if (imageFiles != null && imageFiles.isNotEmpty) {
        final uploaded = <String>[];
        for (final f in imageFiles) {
          final r = await _uploadImage(f);
          if (r.isFailure) return Result.failure(r.error);
          uploaded.add(r.value);
        }
        updates['image_url'] = uploaded.join('||');
      } else if (imageUrl != null) {
        updates['image_url'] = imageUrl;
      }
      
      if (updates.isNotEmpty) {
        updates['updated_at'] = DateTime.now().toIso8601String();
        await _supabaseService.client
            .from(_tableName)
            .update(updates)
            .eq('id', id);
      }
      
      return Result.success(null);
    } catch (e) {
      return Result.failure(AppError.server(
        'Failed to update toy',
        originalError: e,
      ));
    }
  }

  @override
  Future<Result<void>> deleteToy(String id) async {
    try {
      // Get the toy to check if it has an image to delete
      final response = await _supabaseService.client
          .from(_tableName)
          .select('image_url')
          .eq('id', id)
          .single();
      
      if (response['image_url'] != null && response['image_url'].isNotEmpty) {
        try {
          // Extract the file name from the URL
          final uri = Uri.parse(response['image_url']);
          final fileName = path.basename(uri.path);
          
          // Delete the file from storage
          await _supabaseService.storage
              .from(_storageBucket)
              .remove([fileName]);
        } catch (e) {
          // Log error but continue with record deletion
          print('Error deleting image: $e');
        }
      }
      
      // Delete the toy record
      await _supabaseService.client
          .from(_tableName)
          .delete()
          .eq('id', id);
      
      return Result.success(null);
    } catch (e) {
      return Result.failure(AppError.server(
        'Failed to delete toy',
        originalError: e,
      ));
    }
  }

  @override
  Future<Result<Toy?>> getToy(String id) async {
    try {
      final response = await _supabaseService.client
          .from(_tableName)
          .select()
          .eq('id', id)
          .single();
      
      return Result.success(Toy.fromMap(id, {
        'name': response['name'],
        'description': response['description'],
        'price': response['price'],
        'imageUrl': response['image_url'],
        'stock': response['stock'],
        'category': response['category'],
      }));
    } catch (e) {
      return Result.failure(AppError.server(
        'Failed to get toy',
        originalError: e,
      ));
    }
  }
  
  /// Uploads an image to Supabase Storage and returns the public URL
  Future<Result<String>> _uploadImage(File imageFile) async {
    try {
      print('🖼️ Processing image: ${imageFile.path}');
      
      // Read the file as bytes
      var bytes = await imageFile.readAsBytes();
      print('📊 Original image size: ${bytes.length} bytes (${(bytes.length / 1024 / 1024).toStringAsFixed(2)} MB)');
      
      // If image is large, try to compress it
      if (bytes.length > 5 * 1024 * 1024) { // > 5MB
        print('⚠️ Image is large, attempting compression...');
        try {
          // Try importing flutter_image_compress if available
          // For now, at least warn the user
          print('⚠️ Image exceeds 5MB. Consider compressing before upload.');
        } catch (e) {
          print('Note: Could not compress, uploading original');
        }
      }
      
      // Generate a unique file name
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(imageFile.path)}';
      
      print('💾 Generated filename: $fileName');
      
      // Upload the file
      return await _uploadBytes(bytes, fileName);
    } catch (e) {
      final errorMsg = 'Failed to process image file: $e';
      print('❌ Error: $errorMsg');
      return Result.failure(AppError.server(
        errorMsg,
        originalError: e,
      ));
    }
  }
  
  /// Uploads bytes to Supabase Storage and returns the public URL
  Future<Result<String>> _uploadBytes(Uint8List bytes, String fileName) async {
    try {
      print('🖼️ Starting image upload: $fileName (${bytes.length} bytes)');
      
      // Validate bytes
      if (bytes.isEmpty) {
        return Result.failure(AppError.server(
          'Image file is empty',
          originalError: 'Bytes length is 0',
        ));
      }
      
      print('🖼️ Uploading to bucket: $_storageBucket');
      
      // Upload the bytes with error details
      try {
        await _supabaseService.storage
            .from(_storageBucket)
            .uploadBinary(
              fileName,
              bytes,
              fileOptions: const FileOptions(contentType: 'image/jpeg'),
            );
        print('✅ Upload successful: $fileName');
      } catch (uploadError) {
        print('❌ Upload failed: $uploadError');
        throw uploadError;
      }
      
      // Get the public URL
      final url = _supabaseService.storage
          .from(_storageBucket)
          .getPublicUrl(fileName);
      
      print('🔗 Generated URL: $url');
      return Result.success(url);
    } catch (e) {
      final errorMsg = 'Failed to upload image bytes: $e';
      print('❌ Error: $errorMsg');
      return Result.failure(AppError.server(
        errorMsg,
        originalError: e,
      ));
    }
  }
}