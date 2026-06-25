import 'package:flutter/material.dart';
import 'offer_price_screen.dart';
import 'supabase_service.dart';

class OrderDetailsForTravelerScreen extends StatefulWidget {
  final Map<String, dynamic> order;
  final String travelerId;

  const OrderDetailsForTravelerScreen({
    super.key,
    required this.order,
    required this.travelerId,
  });

  @override
  State<OrderDetailsForTravelerScreen> createState() => _OrderDetailsForTravelerScreenState();
}

class _OrderDetailsForTravelerScreenState extends State<OrderDetailsForTravelerScreen> {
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
    double serviceAmount = productPrice * 0.03;
    double rewardAmount = totalAmount - productPrice - serviceAmount;
    if (rewardAmount <= 0) {
      rewardAmount = productPrice * 0.07;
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
                _buildOrderCard(productImageUrl),
                const SizedBox(height: 16),
                _buildCustomerCard(),
                const SizedBox(height: 16),
                _buildRewardCard(currencySymbol, rewardAmount),
                const SizedBox(height: 24),
                _buildAcceptButton(),
                const SizedBox(height: 12),
                _buildRejectButton(),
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

  Widget _buildOrderCard(String? productImageUrl) {
    return Container(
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard() {
    return Container(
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
            const Text('Заказчик:', style: TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(
              widget.order['customer_name'] ?? 'Не указан',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              widget.order['customer_city'] ?? 'Россия, Москва',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardCard(String currencySymbol, double rewardAmount) {
    return Container(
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
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.blue),
            ),
            Text(
              '${rewardAmount.toStringAsFixed(2)} $currencySymbol',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue[700]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAcceptButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _acceptOrder,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[700],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text('Согласиться на заказ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildRejectButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: _showRejectOrOfferDialog,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text('Отказаться от заказа', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _acceptOrder() async {
    setState(() => _isLoading = true);

    final supabaseService = SupabaseService();
    final orderId = widget.order['id'].toString();
    final travelerId = widget.travelerId.toString();
    
    final success = await supabaseService.acceptOrderByTraveler(orderId, travelerId);

    setState(() => _isLoading = false);

    if (success && mounted) {
      final wasPriceProposal = widget.order['proposed_price'] != null;
      
      if (wasPriceProposal) {
        _showWaitingForApprovalDialog();
      } else {
        _showSuccessDialog();
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка, попробуйте позже'), backgroundColor: Colors.red),
      );
    }
  }

  void _showSuccessDialog() {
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
                  decoration: BoxDecoration(color: Colors.green[50], shape: BoxShape.circle),
                  child: Icon(Icons.celebration_outlined, size: 60, color: Colors.green[600]),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Поздравляем!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ваши пожелания с заказчиком совпали!\nВы получили новый заказ.',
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

  void _showRejectOrOfferDialog() {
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
                const Text(
                  'Хотите предложить свою сумму вознаграждения?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OfferPriceScreen(
                                order: widget.order,
                                travelerId: widget.travelerId.toString(),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Да'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _rejectOrder();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Нет, отказаться'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _rejectOrder() async {
    setState(() => _isLoading = true);

    final supabaseService = SupabaseService();
    final orderId = widget.order['id'].toString();
    
    final success = await supabaseService.rejectOrderByTraveler(orderId);

    setState(() => _isLoading = false);

    if (success && mounted) {
      _showRejectDialog();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка, попробуйте позже'), backgroundColor: Colors.red),
      );
    }
  }

  void _showWaitingForApprovalDialog() {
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
                  child: Icon(Icons.hourglass_empty, size: 60, color: Colors.orange[600]),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Ждем подтверждения от покупателя',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Мы отправили ваш запрос покупателю,\nи ждем от него подтверждения',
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

  void _showRejectDialog() {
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
                  decoration: BoxDecoration(color: Colors.red[50], shape: BoxShape.circle),
                  child: Icon(Icons.close_outlined, size: 60, color: Colors.red[600]),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Вы отказались от заказа',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Заказ возвращён в биржу заказов',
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
        SizedBox(width: 110, child: Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey))),
        Expanded(child: Text(value ?? 'Не указано', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
      ],
    );
  }
}