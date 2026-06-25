import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'create_order_step2_screen.dart';

class CreateOrderStep1Screen extends StatefulWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;

  const CreateOrderStep1Screen({
    super.key,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.role,
    required this.patronymic,
    required this.country,
    required this.city,
  });

  @override
  State<CreateOrderStep1Screen> createState() => _CreateOrderStep1ScreenState();
}

class _CreateOrderStep1ScreenState extends State<CreateOrderStep1Screen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  final TextEditingController _countryCityController = TextEditingController();
  final TextEditingController _whereToBuyController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  String _selectedCurrency = '₽';

  // Для фото товара
  File? _productImage;
  Uint8List? _productImageBytes;
  bool _isImageLoading = false;

  Future<void> _pickProductImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() => _isImageLoading = true);

      try {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          setState(() {
            _productImageBytes = bytes;
          });
        } else {
          setState(() {
            _productImage = File(image.path);
          });
        }
      } catch (e) {
        print('Ошибка загрузки фото: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ошибка загрузки фото'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() => _isImageLoading = false);
      }
    }
  }

  void _nextStep() {
    if (_nameController.text.isEmpty) {
      _showError('Введите название товара');
      return;
    }
    if (_modelController.text.isEmpty) {
      _showError('Введите модель товара');
      return;
    }
    if (_quantityController.text.isEmpty) {
      _showError('Введите количество');
      return;
    }
    if (_colorController.text.isEmpty) {
      _showError('Введите цвет');
      return;
    }
    if (_countryCityController.text.isEmpty) {
      _showError('Введите страну и город покупки');
      return;
    }
    if (_whereToBuyController.text.isEmpty) {
      _showError('Укажите где можно купить товар');
      return;
    }
    if (_priceController.text.isEmpty) {
      _showError('Введите цену товара');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => CreateOrderStep2Screen(
              userId: widget.userId,
              firstName: widget.firstName,
              lastName: widget.lastName,
              email: widget.email,
              phone: widget.phone,
              role: widget.role,
              patronymic: widget.patronymic,
              country: widget.country,
              city: widget.city,
              productName: _nameController.text,
              productModel: _modelController.text,
              quantity: _quantityController.text,
              color: _colorController.text,
              purchaseLocation: _countryCityController.text,
              whereToBuy: _whereToBuyController.text,
              productPrice: _priceController.text,
              productCurrency: _selectedCurrency,
              productImage: _productImage,
              productImageBytes: _productImageBytes,
            ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Хотите купить что-то за рубежом?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            const Text(
              'Оформите заказ, и мы подберём путешественника.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Заполните информацию о товаре.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),

            const SizedBox(height: 32),

            // Фото товара
            const Text(
              'Фото товара',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _buildImagePicker(),

            const SizedBox(height: 20),

            const Text(
              'Название',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: _buildDecoration('iPhone 15 Pro'),
            ),

            const SizedBox(height: 20),
            const Text(
              'Модель',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _modelController,
              decoration: _buildDecoration('Pro Max'),
            ),

            const SizedBox(height: 20),
            const Text(
              'Кол-во',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: _buildDecoration('1'),
            ),

            const SizedBox(height: 20),
            const Text(
              'Цвет',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _colorController,
              decoration: _buildDecoration('Натуральный титан'),
            ),

            const SizedBox(height: 20),
            const Text(
              'Цена товара',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCurrency,
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: Colors.grey[600],
                      ),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedCurrency = newValue!;
                        });
                      },
                      items:
                          ['₽', '\$', '€', '¥', '£', 'Br']
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(e),
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: _buildDecoration('100000'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Text(
              'Страна, город покупки',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _countryCityController,
              decoration: _buildDecoration('Китай, Пекин'),
            ),

            const SizedBox(height: 20),
            const Text(
              'Где можно купить товар?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _whereToBuyController,
              decoration: _buildDecoration('Ссылка на сайт или адрес магазина'),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Далее',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickProductImage,
      child: Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child:
            _isImageLoading
                ? const Center(child: CircularProgressIndicator())
                : (_productImage != null || _productImageBytes != null)
                ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child:
                      kIsWeb && _productImageBytes != null
                          ? Image.memory(
                            _productImageBytes!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 150,
                          )
                          : Image.file(
                            _productImage!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 150,
                          ),
                )
                : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 40,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Нажмите, чтобы добавить фото товара',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                    Text(
                      'Необязательно',
                      style: TextStyle(color: Colors.grey[400], fontSize: 10),
                    ),
                  ],
                ),
      ),
    );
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _modelController.dispose();
    _quantityController.dispose();
    _colorController.dispose();
    _countryCityController.dispose();
    _whereToBuyController.dispose();
    _priceController.dispose();
    super.dispose();
  }
}
