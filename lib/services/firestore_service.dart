// @deprecated - This file is no longer used in the application.
// Firebase functionality has been replaced by Supabase implementation.
// See supabase_service.dart for the current implementation.

/// @deprecated - This service has been replaced by SupabaseService
class FirestoreService {
  FirestoreService() {
    throw UnsupportedError(
      'FirestoreService is deprecated. Use SupabaseService instead.'
    );
  }
  
  // All methods throw exceptions since this service is deprecated
  dynamic noSuchMethod(Invocation invocation) {
    throw UnsupportedError('FirestoreService is deprecated. Use SupabaseService instead.');
  }
}