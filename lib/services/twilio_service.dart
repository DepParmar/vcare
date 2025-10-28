import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class TwilioService {
  static final TwilioService _instance = TwilioService._internal();
  factory TwilioService() => _instance;
  TwilioService._internal();

  // Get Twilio credentials from environment
  String get _accountSid => dotenv.env['TWILIO_ACCOUNT_SID'] ?? '';
  String get _authToken => dotenv.env['TWILIO_AUTH_TOKEN'] ?? '';
  String get _twilioPhoneNumber => dotenv.env['TWILIO_PHONE_NUMBER'] ?? '';

  // Store OTPs temporarily (in production, use a more secure method or Twilio Verify)
  final Map<String, String> _otpStorage = {};

  /// Generate a 6-digit OTP
  String _generateOTP() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  /// Send OTP via Twilio SMS
  Future<bool> sendOTP(String phoneNumber) async {
    try {
      // Validate Twilio configuration
      if (_accountSid.isEmpty || _authToken.isEmpty || _twilioPhoneNumber.isEmpty) {
        print('⚠️ Twilio not configured. Please set TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, and TWILIO_PHONE_NUMBER in .env file');
        // Fallback: Generate OTP but don't send (for testing)
        final otp = _generateOTP();
        _otpStorage[phoneNumber] = otp;
        print('📱 Test Mode - OTP for $phoneNumber: $otp');
        return true;
      }

      // Generate OTP
      final otp = _generateOTP();
      _otpStorage[phoneNumber] = otp;

      // Format phone number (ensure it starts with +)
      String formattedPhone = phoneNumber;
      if (!formattedPhone.startsWith('+')) {
        formattedPhone = '+91$phoneNumber'; // Add India country code
      }

      // Twilio API endpoint
      final url = Uri.parse(
        'https://api.twilio.com/2010-04-01/Accounts/$_accountSid/Messages.json',
      );

      // Create authorization header
      final auth = base64Encode(utf8.encode('$_accountSid:$_authToken'));

      // Send SMS
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Basic $auth',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'From': _twilioPhoneNumber,
          'To': formattedPhone,
          'Body': 'Your V Care verification code is: $otp\n\nValid for 10 minutes.',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ OTP sent successfully to $formattedPhone');
        return true;
      } else {
        print('❌ Failed to send OTP: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Error sending OTP: $e');
      // In development, still return true for testing
      if (_accountSid.isEmpty) {
        return true;
      }
      return false;
    }
  }

  /// Verify OTP
  bool verifyOTP(String phoneNumber, String enteredOTP) {
    final storedOTP = _otpStorage[phoneNumber];
    
    if (storedOTP == null) {
      print('❌ No OTP found for $phoneNumber');
      return false;
    }

    final isValid = storedOTP == enteredOTP;
    
    if (isValid) {
      // Remove OTP after successful verification
      _otpStorage.remove(phoneNumber);
      print('✅ OTP verified successfully for $phoneNumber');
    } else {
      print('❌ Invalid OTP for $phoneNumber. Expected: $storedOTP, Got: $enteredOTP');
    }

    return isValid;
  }

  /// Resend OTP (same as sendOTP)
  Future<bool> resendOTP(String phoneNumber) async {
    return await sendOTP(phoneNumber);
  }

  /// Clear stored OTP for a phone number
  void clearOTP(String phoneNumber) {
    _otpStorage.remove(phoneNumber);
  }

  /// Get stored OTP (for testing only - remove in production)
  String? getStoredOTP(String phoneNumber) {
    return _otpStorage[phoneNumber];
  }
}
