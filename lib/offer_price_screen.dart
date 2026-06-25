import 'package:flutter/material.dart';
import 'supabase_service.dart';

class OfferPriceScreen extends StatefulWidget {
  final Map<String, dynamic> order;
  final String travelerId;

  const OfferPriceScreen({
    super.key,
    required this.order,
    required this.travelerId,
  });

  @override
  State<OfferPriceScreen> createState() => _OfferPriceScreenState();
}

class _OfferPriceScreenState extends State<OfferPriceScreen> {
  final TextEditingController _priceController = TextEditingController();
  String _selectedCurrency = '₽';
  bool _isLoading = false;

  final Map<String, String> _currencySymbols = {
    '₽': '₽',
    '\$': '\$',
    '€': '€',
    '¥': '¥',
    '£': '£',
    'Br': 'Br',
  };

  @override
  Widget build(BuildContext context) {
    double productPrice = (widget.order['product_price'] ?? 0).toDouble();
    double currentReward = productPrice * 0.07;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        title: Image.asset('assets/images/Logo.png', height: 35, width: 100, fit: BoxFit.contain),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.blue[50], shape: BoxShape.circle),
                  child: Icon(Icons.attach_money, size: 50, color: Colors.blue[700]),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Введите желаемую сумму вознаграждения:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Текущее вознаграждение: ${currentReward.toStringAsFixed(2)} ${_currencySymbols[widget.order['product_currency']] ?? '₽'}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(height: 24),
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
                          icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                          onChanged: (String? newValue) => setState(() => _selectedCurrency = newValue!),
                          items: ['₽', '\$', '€', '¥', '£', 'Br']
                              .map((e) => DropdownMenuItem(value: e, child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(e),
                              )))
                              .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Сумма',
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
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _sendOffer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Отправить предложение', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  void _sendOffer() async {
    if (_priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите сумму вознаграждения'), backgroundColor: Colors.red),
      );
      return;
    }

    double price = double.tryParse(_priceController.text) ?? 0;
    String currency = _selectedCurrency;
    String orderId = widget.order['id'].toString();
    String travelerId = widget.travelerId.toString();

    double productPrice = (widget.order['product_price'] ?? 0).toDouble();
    double currentReward = productPrice * 0.07;
    
    if (price < currentReward) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Предложенная сумма не может быть меньше текущей (${currentReward.toStringAsFixed(2)})'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final supabaseService = SupabaseService();
    final success = await supabaseService.proposePriceByTraveler(
      orderId,
      travelerId,
      price,
      currency,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      _showSuccessDialog(price, currency);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка отправки предложения'), backgroundColor: Colors.red),
      );
    }
  }

  void _showSuccessDialog(double price, String currency) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.orange[50], shape: BoxShape.circle),
                  child: Icon(Icons.send_outlined, size: 60, color: Colors.orange[600]),
                ),
                const SizedBox(height: 24),
                const Text('Предложение отправлено!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(
                  'Вы предложили ${price.toStringAsFixed(2)} $currency\nЖдем ответа от покупателя',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                    child: const Text('К бирже заказов', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}