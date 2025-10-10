import '../repositories/supabase_toy_repository.dart';
import '../repositories/toy_repository.dart';
import '../services/supabase_service.dart';
import '../usecases/toy_usecases.dart';

/// Service locator for dependency injection
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  
  factory ServiceLocator() => _instance;
  
  ServiceLocator._internal();
  
  // Lazy initialized repositories
  late ToyRepository _toyRepository;
  
  // Lazy initialized use cases
  late AddToyUseCase _addToyUseCase;
  late WatchToysUseCase _watchToysUseCase;
  late UpdateToyUseCase _updateToyUseCase;
  late DeleteToyUseCase _deleteToyUseCase;
  late GetToyUseCase _getToyUseCase;
  
  /// Initialize the service locator
  void initialize({
    SupabaseService? supabaseService,
  }) {
    // Initialize repositories
    _toyRepository = SupabaseToyRepository(
      supabaseService: supabaseService,
    );
    
    // Initialize use cases
    _addToyUseCase = AddToyUseCase(_toyRepository);
    _watchToysUseCase = WatchToysUseCase(_toyRepository);
    _updateToyUseCase = UpdateToyUseCase(_toyRepository);
    _deleteToyUseCase = DeleteToyUseCase(_toyRepository);
    _getToyUseCase = GetToyUseCase(_toyRepository);
  }
  
  /// Get the toy repository
  ToyRepository get toyRepository => _toyRepository;
  
  /// Get the add toy use case
  AddToyUseCase get addToyUseCase => _addToyUseCase;
  
  /// Get the watch toys use case
  WatchToysUseCase get watchToysUseCase => _watchToysUseCase;
  
  /// Get the update toy use case
  UpdateToyUseCase get updateToyUseCase => _updateToyUseCase;
  
  /// Get the delete toy use case
  DeleteToyUseCase get deleteToyUseCase => _deleteToyUseCase;
  
  /// Get the get toy use case
  GetToyUseCase get getToyUseCase => _getToyUseCase;
}