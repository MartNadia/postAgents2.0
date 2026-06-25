import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'widgets/phone_input_field.dart';
import 'email_phone_auth_screen.dart';
import 'supabase_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _currentStep = 0;
  
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _patronymicController = TextEditingController();
  bool _noPatronymic = false;
  
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  
  File? _avatarImage;
  Uint8List? _avatarImageBytes;
  bool _isAvatarLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Column(
                        children: [
                          Text(
                            'Вход',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(height: 2, color: Colors.transparent),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {},
                      child: Column(
                        children: [
                          Text(
                            'Регистрация',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(height: 2, color: Colors.blue[700]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  _buildStepIndicator(1, _currentStep >= 0),
                  Expanded(child: Container(height: 2, color: _currentStep >= 1 ? Colors.blue[700] : Colors.grey[300])),
                  _buildStepIndicator(2, _currentStep >= 1),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: _currentStep == 0 ? _buildStep1() : _buildStep2(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, bool isActive) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? Colors.blue[700] : Colors.grey[300],
      ),
      child: Center(
        child: Text(
          step.toString(),
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey[600],
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Фамилия',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _lastNameController,
          decoration: _buildDecoration('Иванов'),
        ),
        const SizedBox(height: 20),
        
        const Text(
          'Имя',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _firstNameController,
          decoration: _buildDecoration('Иван'),
        ),
        const SizedBox(height: 20),
        
        const Text(
          'Отчество',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _patronymicController,
          enabled: !_noPatronymic,
          decoration: InputDecoration(
            hintText: 'Иванович',
            hintStyle: TextStyle(color: Colors.grey[400]),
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
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            filled: _noPatronymic,
            fillColor: Colors.grey[100],
          ),
        ),
        const SizedBox(height: 12),
        
        Row(
          children: [
            Checkbox(
              value: _noPatronymic,
              onChanged: (bool? value) {
                setState(() {
                  _noPatronymic = value ?? false;
                  if (_noPatronymic) {
                    _patronymicController.clear();
                  }
                });
              },
              activeColor: Colors.blue[700],
            ),
            const Text('Нет отчества', style: TextStyle(fontSize: 14, color: Colors.black87)),
          ],
        ),
        
        const SizedBox(height: 32),
        
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              if (_validateStep1()) {
                setState(() {
                  _currentStep = 1;
                });
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[700],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Далее', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Фото профиля',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        _buildAvatarPicker(),
        const SizedBox(height: 20),
        
        const Text(
          'Страна проживания',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _countryController,
          decoration: _buildDecoration('Россия'),
        ),
        const SizedBox(height: 20),
        
        const Text(
          'Город проживания',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _cityController,
          decoration: _buildDecoration('Москва'),
        ),
        const SizedBox(height: 20),
        
        const Text(
          'Телефон',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        PhoneInputField(
          controller: _phoneController,
          onChanged: (value) {
            setState(() {});
          },
        ),
        const SizedBox(height: 20),
        
        const Text(
          'Эл. почта',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: _buildDecoration('contact@gmail.com'),
        ),
        
        const SizedBox(height: 32),
        
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _currentStep = 0;
                  });
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue[700],
                  side: BorderSide(color: Colors.blue[700]!),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Назад', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _goToAuth,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Продолжить', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAvatarPicker() {
    return GestureDetector(
      onTap: _pickAvatar,
      child: Container(
        height: 120,
        width: 120,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey[300]!, width: 2),
        ),
        child: _isAvatarLoading
            ? const Center(child: CircularProgressIndicator())
            : (_avatarImage != null || _avatarImageBytes != null)
                ? ClipOval(
                    child: kIsWeb && _avatarImageBytes != null
                        ? Image.memory(
                            _avatarImageBytes!,
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                          )
                        : Image.file(
                            _avatarImage!,
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                          ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo,
                        size: 40,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Добавить фото',
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Future<void> _pickAvatar() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 500,
      maxHeight: 500,
      imageQuality: 80,
    );
    
    if (image != null) {
      setState(() => _isAvatarLoading = true);
      try {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          setState(() {
            _avatarImageBytes = bytes;
          });
        } else {
          setState(() {
            _avatarImage = File(image.path);
          });
        }
      } catch (e) {
        print('Ошибка загрузки фото: $e');
      } finally {
        setState(() => _isAvatarLoading = false);
      }
    }
  }

  bool _validateStep1() {
    if (_lastNameController.text.isEmpty) {
      _showError('Введите фамилию');
      return false;
    }
    if (_firstNameController.text.isEmpty) {
      _showError('Введите имя');
      return false;
    }
    return true;
  }

  bool _validateStep2() {
    if (_countryController.text.isEmpty) {
      _showError('Введите страну проживания');
      return false;
    }
    if (_cityController.text.isEmpty) {
      _showError('Введите город проживания');
      return false;
    }
    if (_phoneController.text.isEmpty) {
      _showError('Введите номер телефона');
      return false;
    }
    if (_emailController.text.isEmpty) {
      _showError('Введите электронную почту');
      return false;
    }
    if (!_emailController.text.contains('@')) {
      _showError('Введите корректный email');
      return false;
    }
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _goToAuth() async {
    if (_validateStep2()) {
      String? avatarUrl;
      if (_avatarImage != null || _avatarImageBytes != null) {
        final supabaseService = SupabaseService();
        final fileName = 'avatar_temp_${DateTime.now().millisecondsSinceEpoch}.jpg';
        
        if (kIsWeb && _avatarImageBytes != null) {
          avatarUrl = await supabaseService.uploadImageWeb(
            bucket: 'avatars',
            path: fileName,
            bytes: _avatarImageBytes!,
          );
        } else if (_avatarImage != null) {
          avatarUrl = await supabaseService.uploadImage(
            bucket: 'avatars',
            path: fileName,
            file: _avatarImage!,
          );
        }
      }
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EmailPhoneAuthScreen(
            email: _emailController.text,
            phone: _phoneController.text,
            lastName: _lastNameController.text,
            firstName: _firstNameController.text,
            patronymic: _noPatronymic ? '' : _patronymicController.text,
            country: _countryController.text,
            city: _cityController.text,
            avatarUrl: avatarUrl,
          ),
        ),
      );
    }
  }

  InputDecoration _buildDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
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
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
    );
  }

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    _patronymicController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}