import 'dart:io';

import '../core/result.dart';
import '../models/toy.dart';
import '../repositories/toy_repository.dart';

/// Use case for adding a new toy
class AddToyUseCase {
  final ToyRepository _repository;

  AddToyUseCase(this._repository);

  /// Execute the use case
  /// Returns the ID of the newly created toy
  Future<Result<String>> execute({
    required String name,
    required String description,
    required String price,
    required String stock,
    required List<File>? imageFiles,
    String category = 'General',
  }) async {
    // Validate input
    try {
      // Handle business rules
      if (name.isEmpty) {
        return Result.failure(AppError.validation('Toy name cannot be empty'));
      }
      
      if (description.isEmpty) {
        return Result.failure(AppError.validation('Toy description cannot be empty'));
      }
      
      // Validate numeric values
      final validatedPriceResult = _validatePrice(price);
      if (validatedPriceResult.isFailure) {
        return Result.failure(validatedPriceResult.error);
      }
      final validatedPrice = validatedPriceResult.value;
      
      final validatedStockResult = _validateStock(stock);
      if (validatedStockResult.isFailure) {
        return Result.failure(validatedStockResult.error);
      }
      final validatedStock = validatedStockResult.value;
      
      // Call repository
      return await _repository.addToy(
        name: name,
        description: description,
        price: validatedPrice,
        stock: validatedStock,
        imageFiles: imageFiles,
        category: category,
      );
    } catch (e) {
      return Result.failure(AppError.unknown(
        'An unexpected error occurred',
        originalError: e,
      ));
    }
  }
  
  /// Validates and parses the price input
  Result<int> _validatePrice(String price) {
    if (price.isEmpty) {
      return Result.success(0);
    }
    
    final parsedPrice = int.tryParse(price);
    if (parsedPrice == null) {
      return Result.failure(AppError.validation('Invalid price format'));
    }
    
    if (parsedPrice < 0) {
      return Result.failure(AppError.validation('Price cannot be negative'));
    }
    
    return Result.success(parsedPrice);
  }
  
  /// Validates and parses the stock input
  Result<int> _validateStock(String stock) {
    if (stock.isEmpty) {
      return Result.success(1);
    }
    
    final parsedStock = int.tryParse(stock);
    if (parsedStock == null) {
      return Result.failure(AppError.validation('Invalid stock format'));
    }
    
    if (parsedStock < 0) {
      return Result.failure(AppError.validation('Stock cannot be negative'));
    }
    
    return Result.success(parsedStock);
  }
}

/// Use case for getting a stream of toys
class WatchToysUseCase {
  final ToyRepository _repository;

  WatchToysUseCase(this._repository);

  /// Execute the use case
  Stream<Result<List<Toy>>> execute() {
    return _repository.watchToys();
  }
}

/// Use case for updating a toy
class UpdateToyUseCase {
  final ToyRepository _repository;

  UpdateToyUseCase(this._repository);

  /// Execute the use case
  Future<Result<void>> execute({
    required String id,
    String? name,
    String? description,
    String? price,
    String? stock,
    List<File>? imageFiles,
    String? category,
  }) async {
    try {
      // Parse numeric values if provided
      int? parsedPrice;
      int? parsedStock;
      
      if (price != null && price.isNotEmpty) {
        final priceResult = _validatePrice(price);
        if (priceResult.isFailure) {
          return Result.failure(priceResult.error);
        }
        parsedPrice = priceResult.value;
      }
      
      if (stock != null && stock.isNotEmpty) {
        final stockResult = _validateStock(stock);
        if (stockResult.isFailure) {
          return Result.failure(stockResult.error);
        }
        parsedStock = stockResult.value;
      }
      
      return await _repository.updateToy(
        id: id,
        name: name,
        description: description,
        price: parsedPrice,
        stock: parsedStock,
        imageFiles: imageFiles,
        category: category,
      );
    } catch (e) {
      return Result.failure(AppError.unknown(
        'An unexpected error occurred',
        originalError: e,
      ));
    }
  }
  
  /// Validates and parses the price input
  Result<int> _validatePrice(String price) {
    if (price.isEmpty) {
      return Result.success(0);
    }
    
    final parsedPrice = int.tryParse(price);
    if (parsedPrice == null) {
      return Result.failure(AppError.validation('Invalid price format'));
    }
    
    if (parsedPrice < 0) {
      return Result.failure(AppError.validation('Price cannot be negative'));
    }
    
    return Result.success(parsedPrice);
  }
  
  /// Validates and parses the stock input
  Result<int> _validateStock(String stock) {
    if (stock.isEmpty) {
      return Result.success(1);
    }
    
    final parsedStock = int.tryParse(stock);
    if (parsedStock == null) {
      return Result.failure(AppError.validation('Invalid stock format'));
    }
    
    if (parsedStock < 0) {
      return Result.failure(AppError.validation('Stock cannot be negative'));
    }
    
    return Result.success(parsedStock);
  }
}

/// Use case for deleting a toy
class DeleteToyUseCase {
  final ToyRepository _repository;

  DeleteToyUseCase(this._repository);

  /// Execute the use case
  Future<Result<void>> execute(String id) {
    return _repository.deleteToy(id);
  }
}

/// Use case for getting a single toy by ID
class GetToyUseCase {
  final ToyRepository _repository;

  GetToyUseCase(this._repository);

  /// Execute the use case
  Future<Result<Toy?>> execute(String id) {
    return _repository.getToy(id);
  }
}