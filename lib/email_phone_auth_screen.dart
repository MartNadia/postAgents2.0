import 'package:flutter/material.dart';
import 'dart:math';
import 'password_screen.dart';

class EmailPhoneAuthScreen extends StatefulWidget {
  final String email;
  final String phone;
  final String lastName;
  final String firstName;
  final String patronymic;
  final String country;
  final String city;
  final String? avatarUrl;
  
  const EmailPhoneAuthScreen({
    super.key, 
    required this.email, 
    required this.phone,
    required this.lastName,
    required this.firstName,
    required this.patronymic,
    required this.country,
    required this.city,
    this.avatarUrl,
  });

  @override
  State<EmailPhoneAuthScreen> createState() => _EmailPhoneAuthScreenState();
}

class _EmailPhoneAuthScreenState extends State<EmailPhoneAuthScreen> {
  final TextEditingController _emailCodeController = TextEditingController();
  final TextEditingController _phoneCodeController = TextEditingController();
  
  String _emailCode = '';
  String _phoneCode = '';
  
  bool _isEmailCodeSent = false;
  bool _isPhoneCodeSent = false;
  bool _isEmailVerified = false;
  bool _isPhoneVerified = false;
  bool _isEmailError = false;
  bool _isPhoneError = false;
  String _emailErrorMessage = '';
  String _phoneErrorMessage = '';
  
  int _resendCooldown = 30;
  bool _canResendEmail = true;
  bool _canResendPhone = true;

  @override
  void initState() {
    super.initState();
    _sendEmailCode();
    _sendPhoneCode();
  }

  String _generateCode() {
    Random random = Random();
    int code = 100000 + random.nextInt(900000);
    return code.toString();
  }

  Future<void> _sendEmailCode() async {
    setState(() {
      _isEmailCodeSent = false;
      _canResendEmail = false;
    });
    
    _emailCode = _generateCode();
    print('Код для почты ${widget.email}: $_emailCode');
    
    await Future.delayed(const Duration(seconds: 2));
    
    setState(() {
      _isEmailCodeSent = true;
    });
    
    _startResendTimer('email');
  }

  Future<void> _sendPhoneCode() async {
    setState(() {
      _isPhoneCodeSent = false;
      _canResendPhone = false;
    });
    
    _phoneCode = _generateCode();
    print('Код для телефона ${widget.phone}: $_phoneCode');
    
    await Future.delayed(const Duration(seconds: 2));
    
    setState(() {
      _isPhoneCodeSent = true;
    });
    
    _startResendTimer('phone');
  }

  void _startResendTimer(String type) {
    int countdown = 30;
    Future.delayed(Duration.zero, () async {
      while (countdown > 0) {
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          setState(() {
            _resendCooldown = countdown;
            if (type == 'email') {
              _canResendEmail = countdown == 0;
            } else {
              _canResendPhone = countdown == 0;
            }
          });
        }
        countdown--;
      }
    });
  }

  void _verifyEmailCode() {
    if (_emailCodeController.text == _emailCode) {
      setState(() {
        _isEmailVerified = true;
        _isEmailError = false;
        _emailErrorMessage = '';
      });
    } else {
      setState(() {
        _isEmailError = true;
        _emailErrorMessage = 'Код введен неверно!';
      });
      _sendEmailCode();
    }
  }

  void _verifyPhoneCode() {
    if (_phoneCodeController.text == _phoneCode) {
      setState(() {
        _isPhoneVerified = true;
        _isPhoneError = false;
        _phoneErrorMessage = '';
      });
    } else {
      setState(() {
        _isPhoneError = true;
        _phoneErrorMessage = 'Код введен неверно!';
      });
      _sendPhoneCode();
    }
  }

  void _verifyAll() {
    if (!_isEmailVerified && _emailCodeController.text.isNotEmpty) {
      _verifyEmailCode();
    }
    if (!_isPhoneVerified && _phoneCodeController.text.isNotEmpty) {
      _verifyPhoneCode();
    }
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_isEmailVerified && _isPhoneVerified) {
        _goToPasswordScreen();
      }
    });
  }

  void _goToPasswordScreen() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PasswordScreen(
          email: widget.email,
          phone: widget.phone,
          lastName: widget.lastName,
          firstName: widget.firstName,
          patronymic: widget.patronymic,
          country: widget.country,
          city: widget.city,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Подтверждение'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildAuthCard(
                  title: 'Введите код из почтового сообщения',
                  email: widget.email,
                  controller: _emailCodeController,
                  isVerified: _isEmailVerified,
                  isError: _isEmailError,
                  errorMessage: _emailErrorMessage,
                  onVerify: _verifyEmailCode,
                  onResend: _canResendEmail ? _sendEmailCode : null,
                  resendCooldown: _resendCooldown,
                  canResend: _canResendEmail,
                  icon: Icons.email_outlined,
                ),
                
                const SizedBox(height: 20),
                
                _buildAuthCard(
                  title: 'Введите код из смс',
                  email: widget.phone,
                  controller: _phoneCodeController,
                  isVerified: _isPhoneVerified,
                  isError: _isPhoneError,
                  errorMessage: _phoneErrorMessage,
                  onVerify: _verifyPhoneCode,
                  onResend: _canResendPhone ? _sendPhoneCode : null,
                  resendCooldown: _resendCooldown,
                  canResend: _canResendPhone,
                  icon: Icons.phone_android_outlined,
                ),
                
                const SizedBox(height: 20),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _verifyAll,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Подтвердить',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthCard({
    required String title,
    required String email,
    required TextEditingController controller,
    required bool isVerified,
    required bool isError,
    required String errorMessage,
    required VoidCallback onVerify,
    required VoidCallback? onResend,
    required int resendCooldown,
    required bool canResend,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: isError 
            ? Border.all(color: Colors.red, width: 2)
            : (isVerified ? Border.all(color: Colors.green, width: 2) : null),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blue[700], size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            email,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              hintText: 'Введите 6-значный код',
              hintStyle: TextStyle(color: Colors.grey[400]),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.blue[700]!)),
              errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onChanged: (value) {
              if (value.length == 6 && !isVerified) {
                onVerify();
              }
            },
          ),
          if (isError) ...[
            const SizedBox(height: 8),
            Text(errorMessage, style: const TextStyle(color: Colors.red, fontSize: 12)),
          ],
          if (isVerified) ...[
            const SizedBox(height: 8),
            const Text('✓ Код подтвержден', style: TextStyle(color: Colors.green, fontSize: 12)),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Не пришел код?', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              if (canResend)
                TextButton(
                  onPressed: onResend,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                  child: const Text('Отправить повторно', style: TextStyle(color: Colors.blue, fontSize: 12)),
                )
              else
                Text('Отправить повторно через ${resendCooldown}с', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailCodeController.dispose();
    _phoneCodeController.dispose();
    super.dispose();
  }
}