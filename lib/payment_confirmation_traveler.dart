import 'package:flutter/material.dart';
import 'supabase_service.dart';

class PaymentConfirmationTravelerScreen extends StatefulWidget {
  final String orderId;
  final String travelerId;
  final String customerName;
  final double rewardAmount;
  final String currency;

  const PaymentConfirmationTravelerScreen({
    super.key,
    required this.orderId,
    required this.travelerId,
    required this.customerName,
    required this.rewardAmount,
    required this.currency,
  });

  @override
  State<PaymentConfirmationTravelerScreen> createState() =>
      _PaymentConfirmationTravelerScreenState();
}

class _PaymentConfirmationTravelerScreenState
    extends State<PaymentConfirmationTravelerScreen> {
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
                color: Colors.orange[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.payments_outlined,
                size: 48,
                color: Colors.orange[600],
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Подтверждение оплаты',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            Text(
              'Получили ли вы вознаграждение в сумме\n${widget.rewardAmount.toStringAsFixed(2)} $currencySymbol за заказ покупателя\n${widget.customerName}?',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[700],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _confirmPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Да',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _rejectPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Нет',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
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

  void _confirmPayment() async {
    setState(() => _isLoading = true);

    final supabaseService = SupabaseService();
    final success = await supabaseService.confirmPaymentByTraveler(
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

  void _rejectPayment() async {
    setState(() => _isLoading = true);

    final supabaseService = SupabaseService();
    final success = await supabaseService.rejectPaymentByTraveler(
      widget.orderId,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.pop(context);
      _showRejectDialog();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка'), backgroundColor: Colors.red),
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

  void _showRejectDialog() {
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
                      color: Colors.red[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_outlined,
                      size: 60,
                      color: Colors.red[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Вы не получили оплату',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Мы уведомим покупателя о необходимости оплаты.',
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
