import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase_service.dart';
import '../../state/session_model.dart';
import '../../core/app_theme.dart';
import 'shop_screen.dart';

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key});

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
  
  final SupabaseService _supabaseService = SupabaseService();
  
  // Regex to validate phone number (10 digits)
  final _phoneRegex = RegExp(r'^\d{10}$');
  
  @override
  void dispose() {
    _phoneController.dispose();
    _childNameController.dispose();
    _otpController.dispose();
    super.dispose();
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
      // For phone auth, we need to use email as Supabase doesn't directly support phone OTP
      // We'll create a virtual email using the phone number
      final phoneEmail = '${_phoneController.text}@phone.vcare.app';
      
      await _supabaseService.auth.signInWithOtp(
        email: phoneEmail,
      );
      
      setState(() {
        _codeSent = true;
        _isVerifying = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error sending OTP: ${e.toString()}';
        _isVerifying = false;
      });
    }
  }
  
  Future<void> _verifyOtp() async {
    if (_otpController.text.isEmpty || _otpController.text.length < 6) {
      setState(() => _errorMessage = 'Please enter a valid OTP code');
      return;
    }
    
    setState(() {
      _errorMessage = '';
      _isVerifying = true;
    });
    
    try {
      // Use the same virtual email for verification
      final phoneEmail = '${_phoneController.text}@phone.vcare.app';
      
      final response = await _supabaseService.auth.verifyOTP(
        email: phoneEmail,
        token: _otpController.text,
        type: OtpType.email,
      );
      
      if (response.user != null) {
        // Check if user profile exists, if not create it
        try {
          await _supabaseService.client
            .from('users')
            .select()
            .eq('id', response.user!.id)
            .single();
          
          // User exists - profile already created
            
        } catch (e) {
          // No record found or other error - create a new user profile
          if (e is PostgrestException && e.code == 'PGRST116') {
            await _supabaseService.client
              .from('users')
              .insert({
                'id': response.user!.id,
                'email': response.user!.email ?? '',
                'full_name': _childNameController.text, // Add child's name
                'phone': _phoneController.text, // Add phone number
                'role': 'user',
                'accepted_disclaimer': false,
              });
          } else {
            print('Error checking user profile: $e');
          }
        }
        
        // Set session user (phone and childName stored temporarily for checkout)
        final sessionModel = Provider.of<SessionModel>(context, listen: false);
        sessionModel.setUser(
          uid: response.user!.id,
          email: response.user!.email,
          phone: _phoneController.text,
          childName: _childNameController.text,
        );
        
        setState(() {
          _isVerified = true;
          _isVerifying = false;
        });
        
        // Navigate to the shop screen after a short delay
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ShopScreen()),
          );
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error verifying OTP: ${e.toString()}';
        _isVerifying = false;
      });
    }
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
                        width: 120,
                        height: 120,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 120,
                            height: 120,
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
                            child: TextButton(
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
                          backgroundColor: AppTheme.primaryColor,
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