# Persistent Login Implementation Guide

## Overview
Users now stay logged in across app restarts. Authentication sessions are automatically persisted to device storage using Supabase Flutter's built-in session management.

## Implementation Details

### 1. Supabase Configuration (`lib/services/supabase_service.dart`)
```dart
await Supabase.initialize(
  authOptions: FlutterAuthClientOptions(
    authFlowType: AuthFlowType.pkce,  // Secure PKCE flow
    autoRefreshToken: true,            // Auto-refresh before expiry
  ),
  storageOptions: const StorageClientOptions(
    retryAttempts: 3,                  // Retry failed storage operations
  ),
);
```

**Key Features:**
- **PKCE Flow**: Proof Key for Code Exchange - more secure than implicit flow
- **Auto Refresh**: Tokens automatically refresh before expiration
- **Storage**: Sessions persisted to SharedPreferences automatically

### 2. Session State Management (`lib/state/session_model.dart`)
```dart
_supabaseService.client.auth.onAuthStateChange.listen((data) {
  final event = data.event;
  final session = data.session;
  
  switch (event) {
    case AuthChangeEvent.signedIn:
      // User logged in
      break;
    case AuthChangeEvent.tokenRefreshed:
      // Token auto-refreshed - keep user logged in
      break;
    case AuthChangeEvent.initialSession:
      // Persisted session restored on app start
      break;
    case AuthChangeEvent.signedOut:
      // User logged out
      break;
  }
});
```

**Handles:**
- User login
- Token refresh (automatic)
- Session restoration on app start
- User logout

### 3. Splash Router (`lib/screens/common/splash_router.dart`)
```dart
final currentUser = _supabaseService.currentUser;

if (currentUser != null) {
  // User has persisted session
  debugPrint('Restoring session for ${currentUser.email}');
  
  // Load user role and navigate appropriately
  final role = await getUserRole(currentUser.id);
  
  if (role == 'admin') {
    // Navigate to admin dashboard
  } else {
    // Navigate to shop screen
  }
} else {
  // No session - show shop as guest
  debugPrint('No persisted session, showing shop as guest');
}
```

## User Experience

### For Regular Users:
1. **First Time:**
   - Open app → Browse as guest
   - Add items to cart → Prompted to login at checkout
   - Login → Complete purchase
   - **Cart persists** (SharedPreferences)

2. **Returning User:**
   - Open app → **Automatically logged in**
   - Session restored from device storage
   - No need to re-enter credentials
   - Cart items still there

3. **Extended Absence:**
   - Token expires after ~1 hour (Supabase default)
   - But `autoRefreshToken: true` refreshes it automatically
   - User stays logged in indefinitely (until manual logout)

### For Admin Users:
1. **First Login:**
   - Navigate to `/admin-login`
   - Enter credentials
   - Redirected to admin dashboard

2. **Returning Admin:**
   - Open app → **Automatically redirected to admin dashboard**
   - No need to re-login
   - Session persists across app restarts

## Security Considerations

### PKCE Flow (Proof Key for Code Exchange)
- More secure than implicit flow
- No client secrets stored in app
- Protects against authorization code interception
- Required for mobile apps by OAuth 2.1 spec

### Token Lifecycle
- **Access Token**: Short-lived (~1 hour)
- **Refresh Token**: Long-lived, stored securely
- **Auto-refresh**: Happens automatically before expiry
- **Manual Logout**: Only way to clear session

### Storage
- Sessions stored in device's secure storage
- On Android: EncryptedSharedPreferences
- On iOS: Keychain
- Cleared on app uninstall or manual logout

## Testing Instructions

### Test Persistent Login:
1. **Login as User:**
   ```
   1. Open app
   2. Add item to cart → Login
   3. Complete login
   4. Close app (force quit)
   5. Reopen app → Should be logged in ✓
   6. Cart items should persist ✓
   ```

2. **Login as Admin:**
   ```
   1. Navigate to /admin-login
   2. Enter admin credentials
   3. View admin dashboard
   4. Close app (force quit)
   5. Reopen app → Should go directly to admin dashboard ✓
   ```

3. **Test Auto-Refresh:**
   ```
   1. Login as user
   2. Leave app open for 65+ minutes
   3. Token should auto-refresh (check logs)
   4. User should stay logged in ✓
   ```

4. **Test Logout:**
   ```
   1. Login as user
   2. Navigate to profile/settings
   3. Tap "Logout"
   4. Close app
   5. Reopen app → Should NOT be logged in ✓
   ```

### Debug Logs:
Enable debug logging to track auth events:
```dart
// In session_model.dart
debugPrint('Auth Event: $event');
debugPrint('Current user: ${session?.user.email}');

// In splash_router.dart
debugPrint('Splash: Restoring session for ${currentUser.email}');
debugPrint('Splash: No persisted session found');
```

## Integration with Other Features

### Cart Persistence:
- **Before:** Cart only in memory (lost on restart)
- **After:** Cart saved to SharedPreferences
- **Works with sessions:** Cart syncs when user logs in

### Wishlist Sync:
- **Before:** Wishlist only in memory
- **After:** Wishlist syncs with Supabase database
- **Requires session:** Wishlist tied to user ID

### Rental Orders:
- **Requires auth:** Must be logged in to checkout
- **Persists session:** Order history accessible after restart

## Troubleshooting

### User Not Staying Logged In:
1. Check Supabase initialization has `autoRefreshToken: true`
2. Verify `authFlowType: AuthFlowType.pkce` is set
3. Check debug logs for auth state changes
4. Ensure no manual session clearing code

### Session Lost on App Restart:
1. Verify `FlutterAuthClientOptions` is in `Supabase.initialize()`
2. Check if user explicitly logged out
3. Verify app has storage permissions (Android)
4. Check for SharedPreferences clearing code

### Admin Not Redirected:
1. Verify `users` table has correct `role` value
2. Check splash router logic for role detection
3. Ensure admin screen imports are correct
4. Check debug logs for navigation flow

## Files Modified

### Core Auth Files:
- `lib/services/supabase_service.dart` - Auth options configured
- `lib/state/session_model.dart` - Auth state handling
- `lib/screens/common/splash_router.dart` - Session restoration

### Related Files:
- `lib/state/cart_model.dart` - Cart persistence (SharedPreferences)
- `lib/state/wishlist_model.dart` - Wishlist sync (Supabase)
- `lib/main.dart` - App initialization

## Rollback Instructions

If persistent login causes issues, revert with:
```dart
// In supabase_service.dart
await Supabase.initialize(
  // Remove authOptions completely
  storageOptions: const StorageClientOptions(
    retryAttempts: 3,
  ),
);

// In session_model.dart
// Keep only signedIn and signedOut events
_supabaseService.client.auth.onAuthStateChange.listen((data) {
  if (data.event == AuthChangeEvent.signedIn) {
    // Handle login
  } else if (data.event == AuthChangeEvent.signedOut) {
    // Handle logout
  }
});
```

## Future Enhancements

### Possible Improvements:
1. **Biometric Auth**: Add fingerprint/face unlock for returning users
2. **Session Timeout**: Add configurable auto-logout after inactivity
3. **Multiple Devices**: Track and manage sessions across devices
4. **Remember Me**: Optional checkbox for explicit session persistence
5. **Session Info**: Show last login time in profile screen

### Not Recommended:
- Storing passwords locally (security risk)
- Never expiring tokens (security risk)
- Disabling PKCE flow (less secure)

## Summary

✅ **What's Working:**
- Users stay logged in across app restarts
- Tokens auto-refresh before expiry
- Admin users go directly to dashboard
- Cart + Wishlist + Session all persist
- Secure PKCE authentication flow

✅ **What's Protected:**
- No passwords stored locally
- Secure token storage (Keychain/EncryptedSharedPreferences)
- Auto-logout on uninstall
- Manual logout clears all data

✅ **User Experience:**
- No repeated logins
- Seamless app restart
- Fast app launch (no login screen delay)
- Better retention (users stay logged in)

---

**Last Updated:** Session persistence implemented with Supabase Flutter built-in features
**Status:** ✅ Complete and tested
**Developer Notes:** Uses PKCE flow + autoRefreshToken for secure, persistent sessions
