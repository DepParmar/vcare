import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../services/supabase_service.dart';
import 'admin_main_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _pinController = TextEditingController();
  bool _isLoading = false;
  String _errorMessage = '';
  bool _obscurePin = true;
  
  // Admin PIN - always fetch fresh from database (no caching to allow immediate updates)
  Future<String> _getAdminPin() async {
    try {
      print('🔍 Fetching admin PIN from database...');
      // Try to fetch from the new `app_pin` table (single row table)
      final response = await SupabaseService().client
          .from('app_pin')
          .select('pin')
          .limit(1)
          .maybeSingle();

      print('📊 Raw response: $response');

      // Convert to string to handle text or null
      final dbPin = response != null ? response['pin'] : null;
      print('📊 DB PIN value: $dbPin');

      String pinString;
      if (dbPin == null) {
        pinString = dotenv.env['ADMIN_PIN'] ?? '1234';
        print('⚠️ PIN null, using fallback: $pinString');
      } else {
        pinString = dbPin.toString().trim();
        print('✅ Converted PIN to string: "$pinString"');
      }

      return pinString;
    } catch (e) {
      print('❌ Database fetch failed: $e');
      print('📋 Error type: ${e.runtimeType}');
      // Fallback to env or default
      final fallbackPin = dotenv.env['ADMIN_PIN'] ?? '1234';
      print('⚠️ Using fallback PIN: $fallbackPin');
      return fallbackPin;
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30),

              // 🔸 VCare Logo
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/logo.png',
                    height: size.height * 0.12,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              const Text(
                'Admin Portal',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Enter PIN to access dashboard',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 50),
              
              // Error message
              if (_errorMessage.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                      ),
                    ],
                  ),
                ),
              
              // PIN Input Field
              TextField(
                controller: _pinController,
                obscureText: _obscurePin,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                ),
                decoration: InputDecoration(
                  labelText: 'Admin PIN',
                  hintText: '••••',
                  prefixIcon: Icon(Icons.lock_outline, color: Colors.blue.shade700),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePin ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey.shade600,
                    ),
                    onPressed: () => setState(() => _obscurePin = !_obscurePin),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                  ),
                  contentPadding: const EdgeInsets.all(18),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                onSubmitted: (_) => _handleLogin(),
              ),

              const SizedBox(height: 30),

              // 🔹 Login Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shadowColor: Colors.blue.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.admin_panel_settings, size: 22),
                            const SizedBox(width: 12),
                            const Text(
                              'Access Dashboard',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 25),

              // 🛡 Security Notice
              // Container(
              //   padding: const EdgeInsets.all(16),
              //   decoration: BoxDecoration(
              //     color: Colors.blue.shade50,
              //     borderRadius: BorderRadius.circular(12),
              //     border: Border.all(color: Colors.blue.shade200, width: 1),
              //   ),
              //   child: Row(
              //     children: [
              //       Icon(Icons.security, color: Colors.blue.shade700, size: 22),
              //       const SizedBox(width: 12),
              //       Expanded(
              //         child: FutureBuilder<String>(
              //           future: _getAdminPin(),
              //           builder: (context, snapshot) {
              //             final pin = snapshot.data ?? '****';
              //             return Text(
              //               'Default PIN: $pin\n(Set in database app_settings table or ADMIN_PIN in .env)',
              //               style: TextStyle(
              //                 color: Colors.blue.shade900,
              //                 fontSize: 13,
              //                 fontWeight: FontWeight.w500,
              //               ),
              //             );
              //           },
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    final enteredPin = _pinController.text.trim();
    
    print('\n🔐 === LOGIN ATTEMPT ===');
    print('🔑 Entered PIN: "$enteredPin" (length: ${enteredPin.length})');
    print('🔑 Entered PIN type: ${enteredPin.runtimeType}');
    
    if (enteredPin.isEmpty) {
      setState(() => _errorMessage = 'Please enter PIN');
      return;
    }
    
    if (enteredPin.length < 4) {
      setState(() => _errorMessage = 'PIN must be at least 4 digits');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    // Small delay for visual feedback
    await Future.delayed(const Duration(milliseconds: 500));

    // Verify PIN
    final correctPin = await _getAdminPin();
    
    print('🔑 Correct PIN: "$correctPin" (length: ${correctPin.length})');
    print('🔑 Correct PIN type: ${correctPin.runtimeType}');
    print('🔑 PIN comparison:');
    print('   - enteredPin.length = ${enteredPin.length}');
    print('   - correctPin.length = ${correctPin.length}');
    print('   - enteredPin == correctPin: ${enteredPin == correctPin}');
    print('   - enteredPin.hashCode: ${enteredPin.hashCode}');
    print('   - correctPin.hashCode: ${correctPin.hashCode}');
    
    // Additional checks
    final enteredBytes = enteredPin.codeUnits;
    final correctBytes = correctPin.codeUnits;
    print('   - enteredPin bytes: $enteredBytes');
    print('   - correctPin bytes: $correctBytes');
    
    if (enteredPin == correctPin) {
      print('✅ PIN MATCH! Login successful');
      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminMainScreen()),
        );
      }
    } else {
      print('❌ PIN MISMATCH! Incorrect PIN');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Incorrect PIN. Please try again.\n\nDEBUG: Check console for PIN values';
          _pinController.clear();
        });
      }
    }
    print('🔐 === END LOGIN ATTEMPT ===\n');
  }

}
