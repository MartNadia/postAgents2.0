import 'package:flutter/material.dart';
import 'supabase_service.dart';

class OrderDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> order;
  final String travelerName;
  final String customerName;
  final String customerCity;
  final String travelerId;

  const OrderDetailsScreen({
    super.key,
    required this.order,
    required this.travelerName,
    required this.customerName,
    required this.customerCity,
    required this.travelerId,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    String currency = widget.order['product_currency'] ?? '₽';
    final currencySymbols = {
      '₽': '₽',
      '\$': '\$',
      '€': '€',
      '¥': '¥',
      '£': '£',
      'Br': 'Br',
    };
    String currencySymbol = currencySymbols[currency] ?? currency;

    double productPrice = (widget.order['product_price'] ?? 0).toDouble();
    double totalAmount = (widget.order['total_amount'] ?? 0).toDouble();
    
    double rewardAmount = totalAmount - productPrice - productPrice*0.03;
    if (rewardAmount <= 0) {
      rewardAmount = productPrice * 0.07;
    }

    String startDate = widget.order['delivery_start_date'] ?? '';
    String endDate = widget.order['delivery_end_date'] ?? '';
    if (startDate.length == 10 && startDate.contains('-')) {
      final parts = startDate.split('-');
      startDate = '${parts[2]}.${parts[1]}.${parts[0]}';
    }
    if (endDate.length == 10 && endDate.contains('-')) {
      final parts = endDate.split('-');
      endDate = '${parts[2]}.${parts[1]}.${parts[0]}';
    }

    final String? productImageUrl = widget.order['product_image_url'];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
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
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.1),
                        spreadRadius: 1,
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                          image: productImageUrl != null && productImageUrl.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(productImageUrl),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: productImageUrl == null || productImageUrl.isEmpty
                            ? Center(
                                child: Icon(
                                  Icons.image_outlined,
                                  size: 60,
                                  color: Colors.grey[400],
                                ),
                              )
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDetailRow('Название', widget.order['product_name']),
                            const SizedBox(height: 12),
                            _buildDetailRow('Модель', widget.order['product_model']),
                            const SizedBox(height: 12),
                            _buildDetailRow('Цвет', widget.order['color']),
                            const SizedBox(height: 12),
                            _buildDetailRow('Кол-во', widget.order['quantity'].toString()),
                            const SizedBox(height: 12),
                            _buildDetailRow('Откуда', widget.order['purchase_location']),
                            const SizedBox(height: 12),
                            _buildDetailRow('Куда', widget.order['delivery_country_city']),
                            const SizedBox(height: 12),
                            _buildDetailRow('Где купить?', widget.order['where_to_buy']),
                            const SizedBox(height: 12),
                            _buildDetailRow('Дата доставки', '$startDate – $endDate'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.1),
                        spreadRadius: 1,
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Заказчик:',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.customerName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.customerCity,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Вознаграждение:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue,
                          ),
                        ),
                        Text(
                          '${rewardAmount.toStringAsFixed(2)} $currencySymbol',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _proposeOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Предложить услуги',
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
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  void _proposeOrder() async {
    setState(() => _isLoading = true);

    final supabaseService = SupabaseService();
    final success = await supabaseService.travelerProposesOrder(
      widget.order['id'].toString(),
      widget.travelerId,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      _showProposalSentDialog();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка отправки предложения'), backgroundColor: Colors.red),
      );
    }
  }

  void _showProposalSentDialog() {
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
                const Text(
                  'Предложение отправлено!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ваше предложение отправлено заказчику.\nЖдем его подтверждения.',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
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
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                    child: const Text('Продолжить', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value ?? 'Не указано',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}