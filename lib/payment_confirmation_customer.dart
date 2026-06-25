import 'package:flutter/material.dart';
import 'supabase_service.dart';

class PaymentConfirmationCustomerScreen extends StatefulWidget {
  final String orderId;
  final String customerId;
  final String travelerName;
  final double productPrice;
  final double rewardAmount;
  final double totalAmount;
  final String currency;

  const PaymentConfirmationCustomerScreen({
    super.key,
    required this.orderId,
    required this.customerId,
    required this.travelerName,
    required this.productPrice,
    required this.rewardAmount,
    required this.totalAmount,
    required this.currency,
  });

  @override
  State<PaymentConfirmationCustomerScreen> createState() =>
      _PaymentConfirmationCustomerScreenState();
}

class _PaymentConfirmationCustomerScreenState
    extends State<PaymentConfirmationCustomerScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final currencySymbols = {
      '₽': '₽',
      '\$': '\$',
      '€': '€',
      '¥': '¥',
      '£': '£',
      'Br': 'Br',
    };
    String currencySymbol = currencySymbols[widget.currency] ?? widget.currency;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: MediaQuery.of(context).size.width * 0.85,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 48,
                color: Colors.blue[600],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Итоговая сумма заказа',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                children: [
                  _buildPriceRow(
                    'Цена товара:',
                    widget.productPrice,
                    currencySymbol,
                  ),
                  const Divider(height: 16),
                  _buildPriceRow(
                    'Вознаграждение:',
                    widget.rewardAmount,
                    currencySymbol,
                    color: Colors.blue,
                  ),
                  const Divider(height: 16),
                  _buildPriceRow(
                    'Итого:',
                    widget.totalAmount,
                    currencySymbol,
                    bold: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Заказ будет закрыт после того как будет подтверждена оплата путешественнику\n${widget.travelerName}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _confirmPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Подтвердить оплату',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(
    String label,
    double amount,
    String currency, {
    bool bold = false,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 16 : 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: color ?? Colors.black87,
          ),
        ),
        Text(
          '${amount.toStringAsFixed(2)} $currency',
          style: TextStyle(
            fontSize: bold ? 16 : 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: color ?? Colors.black87,
          ),
        ),
      ],
    );
  }

  void _confirmPayment() async {
    setState(() => _isLoading = true);

    final supabaseService = SupabaseService();
    final success = await supabaseService.confirmPaymentByCustomer(
      widget.orderId,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.pop(context);
      _showSuccessDialog();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ошибка подтверждения'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 60,
                      color: Colors.green[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Оплата подтверждена!',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Спасибо за использование сервиса!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                      ),
                      child: const Text('Продолжить'),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
