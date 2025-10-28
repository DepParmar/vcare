import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:uuid/uuid.dart';
import '../../services/supabase_service.dart';
import '../../services/twilio_service.dart';
import '../../state/session_model.dart';
import '../../core/app_theme.dart';
import 'shop_screen.dart';

class PhoneAuthScreen extends StatefulWidget {
  final bool returnToCaller;
  const PhoneAuthScreen({super.key, this.returnToCaller = false});

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final _phoneController = TextEditingController();
  final _childNameController = TextEditingController();
  final _otpController = TextEditingController();
  
  bool _isVerifying = false;
  bool _isVerified = false;
  bool _codeSent = false;
  String _errorMessage = '';
  
  // Resend OTP timer
  int _resendTimer = 0;
  Timer? _timer;
  
  final SupabaseService _supabaseService = SupabaseService();
  final TwilioService _twilioService = TwilioService();
  
  // Regex to validate phone number (10 digits)
  final _phoneRegex = RegExp(r'^\d{10}$');
  
  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    _childNameController.dispose();
    _otpController.dispose();
    super.dispose();
  }
  
  void _startResendTimer() {
    setState(() => _resendTimer = 60); // 60 seconds countdown
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer > 0) {
        setState(() => _resendTimer--);
      } else {
        timer.cancel();
      }
    });
  }
  
  Future<void> _sendOtp() async {
    if (_childNameController.text.isEmpty) {
      setState(() => _errorMessage = "Please enter your child's name");
      return;
    }
    
    if (!_phoneRegex.hasMatch(_phoneController.text)) {
      setState(() => _errorMessage = 'Please enter a valid 10-digit phone number');
      return;
    }
    
    setState(() {
      _errorMessage = '';
      _isVerifying = true;
    });
    
    try {
      // Send OTP via Twilio SMS
      final success = await _twilioService.sendOTP(_phoneController.text);
      
      if (success) {
        setState(() {
          _codeSent = true;
          _isVerifying = false;
        });
        
        // Start the resend timer
        _startResendTimer();
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('OTP sent to +91 ${_phoneController.text}'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to send OTP. Please try again.';
          _isVerifying = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error sending OTP: ${e.toString()}';
        _isVerifying = false;
      });
    }
  }
  
  Future<void> _verifyOtp() async {
    if (_otpController.text.isEmpty || _otpController.text.length < 6) {
      setState(() => _errorMessage = 'Please enter a valid 6-digit OTP code');
      return;
    }
    
    setState(() {
      _errorMessage = '';
      _isVerifying = true;
    });
    
    try {
      // Verify OTP with Twilio service
      final isValid = _twilioService.verifyOTP(_phoneController.text, _otpController.text);
      
      print('📱 OTP Verification: Phone=${_phoneController.text}, OTP=${_otpController.text}, Valid=$isValid');
      
      if (!isValid) {
        setState(() {
          _errorMessage = 'Invalid OTP. Please check and try again.';
          _isVerifying = false;
        });
        return;
      }
      
      // OTP is valid - now authenticate with Supabase using email
      final phoneEmail = '${_phoneController.text}@phone.vcare.app';
      
      // We need to auto-verify since we already verified via Twilio
      // For simplicity, we'll create the user session directly
      // Check if user exists in our database
      final userId = await _createOrGetUser(phoneEmail);
      
      print('👤 User ID: $userId');
      
      if (userId != null) {
        // Set session user
        final sessionModel = Provider.of<SessionModel>(context, listen: false);
        sessionModel.setUser(
          uid: userId,
          email: phoneEmail,
          phone: _phoneController.text,
          childName: _childNameController.text,
        );
        
        setState(() {
          _isVerified = true;
          _isVerifying = false;
        });
        
        print('✅ Session set successfully. Redirecting...');
        
        // After verifying, either return to caller or go to shop
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          if (widget.returnToCaller) {
            Navigator.pop(context, true);
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ShopScreen()),
            );
          }
        }
      } else {
        print('❌ User ID is null - showing error to user');
        setState(() {
          _errorMessage = 'Failed to create user account. Please check console logs and run database migrations.';
          _isVerifying = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error verifying OTP: ${e.toString()}';
        _isVerifying = false;
      });
      print('Error during verification: $e');
    }
  }
  
  /// Create or get existing user from database
  Future<String?> _createOrGetUser(String email) async {
    try {
      print('🔍 Checking for existing user with email: $email');
      
      // Try to get existing user
      final existingUsers = await _supabaseService.client
          .from('users')
          .select()
          .eq('email', email)
          .limit(1);
      
      if (existingUsers.isNotEmpty) {
        final userId = existingUsers.first['id'] as String;
        print('✅ Found existing user: $userId');
        return userId;
      }
      
      print('📝 Creating new user...');
      
      // Generate a unique user ID
      final userId = await _generateUniqueUserId();
      print('🆔 Generated UUID: $userId');
      
      // Create new user record - simple structure without role/disclaimer
      // Admin login is separate (PIN-based), so this is only for regular users
      final newUserData = {
        'id': userId,
        'email': email,
        'full_name': _childNameController.text.isEmpty ? 'User' : _childNameController.text,
        'phone': _phoneController.text,
      };
      
      print('💾 Inserting user data: $newUserData');
      
      final response = await _supabaseService.client
          .from('users')
          .insert(newUserData)
          .select()
          .single();
      
      print('✅ User created successfully: ${response['id']}');
      return response['id'] as String;
    } catch (e) {
      print('❌ Error creating/getting user: $e');
      print('📋 Error type: ${e.runtimeType}');
      print('📋 Error details: ${e.toString()}');
      
      // Check for common errors
      if (e.toString().contains('foreign key') || e.toString().contains('violates')) {
        print('⚠️ SOLUTION: Users table has constraint issues');
        print('⚠️ Run docs/create_users_table.sql to recreate table');
      } else if (e.toString().contains('relation') || e.toString().contains('does not exist')) {
        print('⚠️ SOLUTION: Users table does not exist!');
        print('⚠️ Run docs/create_users_table.sql to create it');
      } else if (e.toString().contains('duplicate key')) {
        print('⚠️ User with this email or phone already exists');
      }
      
      return null;
    }
  }
  
  /// Generate a unique user ID (UUID v4)
  Future<String> _generateUniqueUserId() async {
    const uuid = Uuid();
    return uuid.v4();
  }
  
  // Show the success animation when verification is complete
  Widget _buildSuccessAnimation() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Lottie.network(
          'https://assets9.lottiefiles.com/packages/lf20_jbrw3hcz.json',
          width: 150,
          height: 150,
          repeat: false,
        ),
        const SizedBox(height: 20),
        Text(
          'Verification Successful!',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Redirecting to the shop...',
          style: TextStyle(
            fontSize: 16,
            color: AppTheme.textSecondaryLight,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Sign In',
          style: TextStyle(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: _isVerified 
              ? _buildSuccessAnimation()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Center(
                      child: Image.asset(
                        'assets/logo.png',
                        width: 150,
                        height: 150,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundLight,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.toys,
                              size: 60,
                              color: AppTheme.primaryColor,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // Title
                    Center(
                      child: Text(
                        !_codeSent
                            ? 'Welcome to V Care'
                            : 'Verify Your Phone',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Description
                    Center(
                      child: Text(
                        !_codeSent
                            ? "Enter your child's name and phone number"
                            : 'Enter the 6-digit code sent to your phone',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppTheme.textSecondaryLight,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 40),
                    
                    // Error message
                    if (_errorMessage.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.error.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: AppTheme.error),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _errorMessage,
                                style: TextStyle(color: AppTheme.error),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.2, end: 0),
                    
                    if (_errorMessage.isNotEmpty) const SizedBox(height: 20),
                    
                    // Child name field (visible only in the first step)
                    if (!_codeSent)
                      TextField(
                        controller: _childNameController,
                        decoration: InputDecoration(
                          labelText: "Child's Name",
                          hintText: "Enter your child's name",
                          prefixIcon: const Icon(Icons.child_care),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: AppTheme.primaryColor.withOpacity(0.3)),
                          ),
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                    
                    if (!_codeSent) const SizedBox(height: 20),
                    
                    // Phone field (visible only in the first step)
                    if (!_codeSent)
                      TextField(
                        controller: _phoneController,
                        decoration: InputDecoration(
                          labelText: 'Phone Number',
                          hintText: '10-digit phone number',
                          prefixIcon: const Icon(Icons.phone),
                          prefixText: '+91 ',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: AppTheme.primaryColor.withOpacity(0.3)),
                          ),
                        ),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                      ),
                    
                    // OTP field (visible only in the second step)
                    if (_codeSent) 
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sent to: +91 ${_phoneController.text}',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _otpController,
                            decoration: InputDecoration(
                              labelText: 'OTP Code',
                              hintText: '6-digit code',
                              prefixIcon: const Icon(Icons.lock),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: AppTheme.primaryColor.withOpacity(0.3)),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: _resendTimer > 0
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.timer_outlined,
                                          size: 18,
                                          color: AppTheme.textSecondaryLight,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Resend in $_resendTimer s',
                                          style: TextStyle(
                                            color: AppTheme.textSecondaryLight,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : TextButton(
                                    onPressed: _isVerifying ? null : _sendOtp,
                                    child: Text(
                                      'Resend Code',
                                      style: TextStyle(
                                        color: AppTheme.primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    
                    const SizedBox(height: 30),
                    
                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isVerifying 
                            ? null 
                            : () {
                                if (!_codeSent) {
                                  _sendOtp();
                                } else {
                                  _verifyOtp();
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 27, 93, 154),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isVerifying
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                !_codeSent ? 'Send Verification Code' : 'Verify & Continue',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    
                    if (!_codeSent) 
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Center(
                          child: Text(
                            'A verification code will be sent to your phone',
                            style: TextStyle(
                              color: AppTheme.textSecondaryLight,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}