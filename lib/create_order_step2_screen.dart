import 'package:flutter/material.dart';
import 'create_order_step3_screen.dart';
import 'supabase_service.dart';
import 'models/order_model.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;

class CreateOrderStep2Screen extends StatefulWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;
  final String productName;
  final String productModel;
  final String quantity;
  final String color;
  final String purchaseLocation;
  final String whereToBuy;
  final String productPrice;
  final String productCurrency; 
  final File? productImage;
  final Uint8List? productImageBytes;

  const CreateOrderStep2Screen({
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
    required this.productName,
    required this.productModel,
    required this.quantity,
    required this.color,
    required this.purchaseLocation,
    required this.whereToBuy,
    required this.productPrice,
    required this.productCurrency,
    this.productImage,
    this.productImageBytes,
  });

  @override
  State<CreateOrderStep2Screen> createState() => _CreateOrderStep2ScreenState();
}

class _CreateOrderStep2ScreenState extends State<CreateOrderStep2Screen> {
  final TextEditingController _deliveryCountryCityController =
      TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  String _selectedCurrency = '₽';
  double _productPriceInRUB = 0;
  double _totalReward = 0;
  double _travelerReward = 0;
  double _serviceFee = 0;
  double _totalAmount = 0;
  bool _isLoading = false;

  final Map<String, double> _exchangeRates = {
    '₽': 1.0, // RUB
    '\$': 91.5, // USD to RUB
    '€': 99.0, // EUR to RUB
    '¥': 12.8, // CNY to RUB
    '£': 116.5, // GBP to RUB
    'Br': 2.5, // BYN to RUB
  };

  final Map<String, String> _currencySymbols = {
    '₽': '₽',
    '\$': '\$',
    '€': '€',
    '¥': '¥',
    '£': '£',
    'Br': 'Br',
  };

  @override
  void initState() {
    super.initState();
    _updateCalculations();
  }

  void _updateCalculations() {
    double priceInUserCurrency = double.tryParse(widget.productPrice) ?? 0;
    double userCurrencyRate = _exchangeRates[widget.productCurrency] ?? 1.0;
    _productPriceInRUB = priceInUserCurrency * userCurrencyRate;
    double displayRate = _exchangeRates[_selectedCurrency]!;
    double priceInSelectedCurrency = _productPriceInRUB / displayRate;
    double totalRewardInRUB = _productPriceInRUB * 0.1;
    _totalReward = totalRewardInRUB / displayRate;
    _travelerReward = _totalReward * 0.7;
    _serviceFee = _totalReward * 0.3;
    _totalAmount = priceInSelectedCurrency + _totalReward;
  }

  void _createOrder() async {
    if (_deliveryCountryCityController.text.isEmpty) {
      _showError('Укажите страну и город доставки');
      return;
    }
    if (_startDateController.text.isEmpty) {
      _showError('Укажите желаемую дату получения (от)');
      return;
    }
    if (_endDateController.text.isEmpty) {
      _showError('Укажите желаемую дату получения (до)');
      return;
    }

    setState(() => _isLoading = true);

    final imageUrl = await _uploadProductImage();
    print('🔵 [create_order_step2] imageUrl: $imageUrl');

    final order = OrderModel(
      id: DateTime.now().millisecondsSinceEpoch,
      userId: widget.userId,
      productName: widget.productName,
      productModel: widget.productModel,
      quantity: int.tryParse(widget.quantity) ?? 1,
      color: widget.color,
      purchaseLocation: widget.purchaseLocation,
      whereToBuy: widget.whereToBuy,
      productPrice: double.tryParse(widget.productPrice) ?? 0,
      productCurrency: widget.productCurrency,
      deliveryCountryCity: _deliveryCountryCityController.text,
      deliveryStartDate: _startDateController.text,
      deliveryEndDate: _endDateController.text,
      totalAmount: _totalAmount,
      status: 'active',
      createdAt: DateTime.now(),
      productImageUrl: imageUrl,
    );

    print(
      '🔵 [create_order_step2] order.productImageUrl: ${order.productImageUrl}',
    ); 

    final supabaseService = SupabaseService();
    final success = await supabaseService.createOrder(order);

    setState(() => _isLoading = false);

    if (success && mounted) {
      print('✅ Заказ создан с фото: ${order.productImageUrl}'); // 👈 ДОБАВЛЯЕМ
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) => OrderCreatedSuccessScreen(
                userId: widget.userId,
                firstName: widget.firstName,
                lastName: widget.lastName,
                email: widget.email,
                phone: widget.phone,
                role: widget.role,
                patronymic: widget.patronymic,
                country: widget.country,
                city: widget.city,
                productImageUrl: imageUrl,
              ),
        ),
      );
    } else if (mounted) {
      _showError('Ошибка создания заказа');
    }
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

  String _formatPrice(double price) {
    return '${_currencySymbols[_selectedCurrency]} ${price.toStringAsFixed(2)}';
  }

  String _getOriginalCurrencySymbol() {
    return _currencySymbols[widget.productCurrency] ?? widget.productCurrency;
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
              'Укажите информацию о том куда и когда нужно',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'доставить ваш заказ для того чтобы мы подобрали',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'вам подходящего путешественника!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              'Страна, Город',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _deliveryCountryCityController,
              decoration: _buildDecoration('Россия, Москва'),
            ),

            const SizedBox(height: 20),

            const Text(
              'Желаемая дата получения',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _startDateController,
                    decoration: _buildDecoration('ГГГГ-ММ-ДД'),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  '-',
                  style: TextStyle(fontSize: 18, color: Colors.black87),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _endDateController,
                    decoration: _buildDecoration('ГГГГ-ММ-ДД'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: Colors.blue[700],
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Цена товара указана в ${_getOriginalCurrencySymbol()}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Отображать в валюте',
                        style: TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCurrency,
                            icon: Icon(
                              Icons.arrow_drop_down,
                              color: Colors.grey[600],
                            ),
                            iconSize: 24,
                            elevation: 16,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                            ),
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedCurrency = newValue!;
                                _updateCalculations();
                              });
                            },
                            items:
                                <String>[
                                  '₽',
                                  '\$',
                                  '€',
                                  '¥',
                                  '£',
                                  'Br',
                                ].map<DropdownMenuItem<String>>((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Text(value),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Цена товара',
                        style: TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                      Text(
                        _formatPrice(
                          _productPriceInRUB /
                              _exchangeRates[_selectedCurrency]!,
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Вознаграждение (10%)',
                        style: TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                      Text(
                        _formatPrice(_totalReward),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: const Text(
                          'Путешественнику (7%)',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      Text(
                        _formatPrice(_travelerReward),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: const Text(
                          'Сервису (3%)',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      Text(
                        _formatPrice(_serviceFee),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Итоговая сумма',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        _formatPrice(_totalAmount),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 20, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Комиссия сервиса составляет 3% от стоимости заказа',
                      style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _createOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Создать заказ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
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
    _deliveryCountryCityController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  Future<String?> _uploadProductImage() async {
    if (widget.productImage == null && widget.productImageBytes == null)
      return null;

    final fileName =
        'product_${widget.userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    try {
      final supabaseService = SupabaseService();
      if (kIsWeb && widget.productImageBytes != null) {
        return await supabaseService.uploadImageWeb(
          bucket: 'products',
          path: fileName,
          bytes: widget.productImageBytes!,
        );
      } else if (widget.productImage != null) {
        return await supabaseService.uploadImage(
          bucket: 'products',
          path: fileName,
          file: widget.productImage!,
        );
      }
    } catch (e) {
      print('Ошибка загрузки фото товара: $e');
    }
    return null;
  }
}
