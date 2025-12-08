import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:uuid/uuid.dart';
import '../../services/supabase_service.dart';
import '../../services/twilio_service.dart';
import '../../services/auth_service.dart';
import '../../state/session_model.dart';
import '../../core/app_theme.dart';
import 'shop_screen.dart';

class PhoneAuthScreen extends StatefulWidget {
  final bool returnToCaller;
  final Map<String, dynamic>? rentalDetails;
  final String? toyId;
  final double? toyPrice;
  
  const PhoneAuthScreen({
    super.key,
    this.returnToCaller = false,
    this.rentalDetails,
    this.toyId,
    this.toyPrice,
  });

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  
  bool _isVerifying = false;
  bool _isVerified = false;
  bool _codeSent = false;
  bool _checkingDevice = true;
  String _errorMessage = '';
  String _displayPhone = ''; // Store phone for display after OTP sent
  
  // Resend OTP timer
  int _resendTimer = 0;
  Timer? _timer;
  
  final SupabaseService _supabaseService = SupabaseService();
  final TwilioService _twilioService = TwilioService();
  
  // Regex to validate phone number (10 digits)
  final _phoneRegex = RegExp(r'^\d{10}$');
  
  @override
  void initState() {
    super.initState();
    _checkDeviceAuthorization();
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }
  
  Future<void> _checkDeviceAuthorization() async {
    try {
      // Check if device is already authorized
      final authService = AuthService(supabaseService: _supabaseService);
      final userData = await authService.checkDeviceAuthorization();
      
      if (userData != null && mounted) {
        // Device is authorized, check user status
        final status = userData['status'] ?? 'pending';
        
        if (status == 'active') {
          // User is active, auto-login
          final sessionModel = Provider.of<SessionModel>(context, listen: false);
          sessionModel.setUser(
            uid: userData['id'],
            email: userData['email'],
            phone: userData['phone'],
            childName: userData['full_name'] ?? 'User',
          );
          
          // Navigate to shop
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ShopScreen()),
          );
          return;
        } else {
          // User exists but not active
          setState(() {
            _errorMessage = status == 'pending' 
                ? 'Your account is pending deposit confirmation. Please contact admin.'
                : status == 'deposit_paid'
                ? 'Your deposit is confirmed. Waiting for admin to activate your account.'
                : 'Your account is blocked. Please contact admin.';
            _checkingDevice = false;
          });
          return;
        }
      }
    } catch (e) {
      print('Error checking device authorization: $e');
    }
    
    // No authorization found, proceed with normal login
    setState(() => _checkingDevice = false);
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
    // Get phone from rental details if available, otherwise use controller
    final phone = widget.rentalDetails?['phone'] ?? _phoneController.text;
    if (phone.isEmpty) {
      setState(() => _errorMessage = 'Please enter a phone number');
      return;
    }
    
    if (phone.isEmpty) {
      setState(() => _errorMessage = 'Please enter a valid 10-digit phone number');
      return;
    }
    
    if (!_phoneRegex.hasMatch(phone)) {
      setState(() => _errorMessage = 'Please enter a valid 10-digit phone number');
      return;
    }
    
    setState(() {
      _errorMessage = '';
      _isVerifying = true;
    });
    
    try {
      // Send OTP via Twilio SMS (use phone variable, not controller)
      final success = await _twilioService.sendOTP(phone);
      
      if (success) {
        setState(() {
          _codeSent = true;
          _isVerifying = false;
          _displayPhone = phone; // Store phone for display
        });
        
        // Start the resend timer
        _startResendTimer();
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('OTP sent to +91 $phone'),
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
    
    // Get phone from rental details if available
    final phone = widget.rentalDetails?['phone'] ?? _phoneController.text;
    
    setState(() {
      _errorMessage = '';
      _isVerifying = true;
    });
    
    try {
      // Verify OTP with Twilio service
      final isValid = _twilioService.verifyOTP(phone, _otpController.text);
      
      print('📱 OTP Verification: Phone=$phone, OTP=${_otpController.text}, Valid=$isValid');
      
      if (!isValid) {
        setState(() {
          _errorMessage = 'Invalid OTP. Please check and try again.';
          _isVerifying = false;
        });
        return;
      }
      
      // OTP is valid - now authenticate with Supabase using email
      final phoneEmail = '${phone}@phone.vcare.app';
      
      // We need to auto-verify since we already verified via Twilio
      // For simplicity, we'll create the user session directly
      // Check if user exists in our database
      final userId = await _createOrGetUser(phoneEmail);
      
      print('👤 User ID: $userId');
      
      if (userId != null) {
        // Save device token
        final authService = AuthService(supabaseService: _supabaseService);
        await authService.saveDeviceToken(userId);
        
        // Check user status
        final userStatus = await authService.getUserStatus(userId);
        
        if (userStatus != 'active') {
          setState(() {
            _errorMessage = userStatus == 'pending' 
                ? 'Your account is pending deposit confirmation. Please contact admin.'
                : userStatus == 'deposit_paid'
                ? 'Your deposit is confirmed. Waiting for admin to activate your account.'
                : 'Your account is blocked. Please contact admin.';
            _isVerifying = false;
          });
          return;
        }
        
        // Set session user with phone as childName (will be updated if user provides one later)
        final sessionModel = Provider.of<SessionModel>(context, listen: false);
        sessionModel.setUser(
          uid: userId,
          email: phoneEmail,
          phone: phone,
          childName: 'User',  // Default - will be stored properly if needed
        );
        
        // ✨ NOW: Create rental order AFTER OTP verification and user session set
        bool rentalCreated = false;
        if (widget.rentalDetails != null && widget.toyId != null) {
          try {
            print('💾 Creating rental order with OTP-verified user...');
            
            // Check if user has deposit
            final userDeposit = await _supabaseService.client
                .from('users')
                .select('deposit_amount')
                .eq('id', userId)
                .single();
            
            final depositAmount = (userDeposit['deposit_amount'] ?? 0) as int;
            if (depositAmount <= 0) {
              print('⚠️ User has no deposit');
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please add a deposit to rent toys'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
              setState(() => _isVerifying = false);
              return;
            }
            
            // Check 3-toy limit first
            final rows = await _supabaseService.client
                .from('rental_orders')
                .select('toy_id')
                .filter('status', 'in', '("pending","confirmed")')
                .eq('user_id', userId);
            
            final currentRentals = rows as List;
            if (currentRentals.length >= 3) {
              print('⚠️ User already has 3 active rentals');
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('You can only rent up to 3 toys at a time'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
              setState(() => _isVerifying = false);
              return;
            }
            
            // Create rental order with complete details
            // Use phone from verified phone auth since child_name and phone are no longer in rentalDetails
            await _supabaseService.client.from('rental_orders').insert({
              'user_id': userId,
              'toy_id': widget.toyId,
              'child_name': 'User',
              'phone': phone,
              'rental_start_date': widget.rentalDetails!['start_date'],
              'rental_end_date': widget.rentalDetails!['end_date'],
              'pickup_time_slot': '${widget.rentalDetails!['pickup_time']} to ${widget.rentalDetails!['return_time']}',
              'total_amount': widget.toyPrice,
              'status': 'pending',
            });
            
            print('✅ Rental order created successfully!');
            rentalCreated = true;
          } catch (e) {
            print('❌ Error creating rental: $e');
            // Continue with OTP verification even if rental creation fails
            // User can retry from My Orders
          }
        }
        
        setState(() {
          _isVerified = true;
          _isVerifying = false;
        });
        
        print('✅ Session set successfully. Redirecting...');
        
        // After verifying, either return to caller or go to shop
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          if (widget.returnToCaller) {
            // Return with success info including rental creation status
            Navigator.pop(context, {
              'success': true,
              'userId': userId,
              'rentalCreated': rentalCreated,
            });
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
        'full_name': 'User',  // Default - can be updated later
        'phone': _phoneController.text,  // Use phone from auth screen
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
          child: _checkingDevice
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 100),
                      CircularProgressIndicator(),
                      SizedBox(height: 20),
                      Text('Checking device authorization...'),
                    ],
                  ),
                )
              : _isVerified 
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
                            ? "Enter your phone number"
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
                            'Sent to: +91 $_displayPhone',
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