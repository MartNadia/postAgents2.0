import 'package:flutter/material.dart';
import 'user_service.dart';
import 'models/user_model.dart';
import 'login_screen.dart';

class PasswordScreen extends StatefulWidget {
  final String email;
  final String phone;
  final String lastName;
  final String firstName;
  final String patronymic;
  final String country;
  final String city;
  final String? avatarUrl;

  const PasswordScreen({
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
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  String _passwordError = '';
  String _confirmPasswordError = '';

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _validatePassword(String password) {
    setState(() {
      if (password.isEmpty) {
        _passwordError = '';
      } else if (password.length < 6) {
        _passwordError = 'Пароль слишком короткий!';
      } else if (!RegExp(r'[a-z]').hasMatch(password)) {
        _passwordError = 'Пароль должен содержать строчные буквы!';
      } else if (!RegExp(r'[A-Z]').hasMatch(password)) {
        _passwordError = 'Пароль должен содержать заглавные буквы!';
      } else if (!RegExp(r'[0-9]').hasMatch(password)) {
        _passwordError = 'Пароль должен содержать цифры!';
      } else {
        _passwordError = '';
      }

      if (_confirmPasswordController.text.isNotEmpty) {
        _validateConfirmPassword(_confirmPasswordController.text);
      }
    });
  }

  void _validateConfirmPassword(String confirmPassword) {
    setState(() {
      if (confirmPassword.isEmpty) {
        _confirmPasswordError = '';
      } else if (confirmPassword != _passwordController.text) {
        _confirmPasswordError = 'Пароли не совпадают!';
      } else {
        _confirmPasswordError = '';
      }
    });
  }

  bool _isPasswordValid() {
    String password = _passwordController.text;
    return password.length >= 6 &&
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password) &&
        _confirmPasswordController.text == password;
  }

  void _register() async {
    print('🔵 [PasswordScreen] Начало регистрации');
    
    if (!_isPasswordValid()) {
      print('❌ [PasswordScreen] Пароль не валиден');
      if (_passwordController.text.isEmpty) {
        _showError('Введите пароль');
      } else if (_confirmPasswordController.text.isEmpty) {
        _showError('Подтвердите пароль');
      }
      return;
    }

    print('✅ [PasswordScreen] Пароль валиден');

    final newUser = UserModel(
      id:0,
      lastName: widget.lastName,
      firstName: widget.firstName,
      patronymic: widget.patronymic,
      country: widget.country,
      city: widget.city,
      phone: widget.phone,
      email: widget.email,
      password: _passwordController.text,
      createdAt: DateTime.now(),
      avatarUrl: widget.avatarUrl,
    );

    print('👤 [PasswordScreen] Пользователь: ${newUser.email}');

    final userService = UserService();
    final success = await userService.addUser(newUser);

    print('💾 [PasswordScreen] Результат сохранения: $success');
    print('🎯 [PasswordScreen] mounted: $mounted');

    if (success && mounted) {
      print('✅ [PasswordScreen] Успех! Показываем экран успеха');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const RegistrationSuccessScreen(),
        ),
      );
    } else {
      print('❌ [PasswordScreen] Ошибка! success=$success, mounted=$mounted');
      _showError('Пользователь с таким email уже существует или ошибка подключения');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Image.asset(
          'assets/images/Logo.png',
          height: 35,
          width: 100,
          fit: BoxFit.contain,
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Придумайте надежный пароль',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 32),

              const Text(
                'Введите пароль',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                onChanged: _validatePassword,
                decoration: InputDecoration(
                  hintText: '●●●●●●●●●●',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  errorText: _passwordError.isNotEmpty ? _passwordError : null,
                  errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey[600],
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.blue[700]!),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.red),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Продублируйте пароль',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                onChanged: _validateConfirmPassword,
                decoration: InputDecoration(
                  hintText: '●●●●●●●●●●',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  errorText: _confirmPasswordError.isNotEmpty ? _confirmPasswordError : null,
                  errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey[600],
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.blue[700]!),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.red),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Завершить регистрацию',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}

class RegistrationSuccessScreen extends StatelessWidget {
  const RegistrationSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_outline,
                  size: 80,
                  color: Colors.green[600],
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Регистрация прошла успешно!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Теперь вы можете войти в приложение,\nиспользуя свой email и пароль',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Войти',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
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