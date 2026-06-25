import 'package:flutter/material.dart';
import 'supabase_service.dart';
import 'receipt_upload_screen.dart';
import 'payment_confirmation_traveler.dart';
import 'payment_confirmation_customer.dart';
import 'rating_dialog.dart';

class OrderTrackerScreen extends StatefulWidget {
  final Map<String, dynamic> order;
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;

  const OrderTrackerScreen({
    super.key,
    required this.order,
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
  State<OrderTrackerScreen> createState() => _OrderTrackerScreenState();
}

class _OrderTrackerScreenState extends State<OrderTrackerScreen> {
  late Map<String, dynamic> _order;
  bool _isLoading = false;
  bool _hasShownRatingDialog = false;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForPaymentConfirmation();
    });
  }

  void _checkForPaymentConfirmation() {
    final bool isTraveler = widget.role == 'traveler';
    final paymentStatus = _order['payment_status'] ?? '';
    final orderStatus = _order['status'] ?? '';
    final travelerConfirmed = _order['traveler_confirmed'] ?? false;

    if (isTraveler &&
        paymentStatus == 'customer_confirmed' &&
        orderStatus == 'payment_confirmed' &&
        !travelerConfirmed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showPaymentConfirmationTraveler();
      });
    }
  }

  Future<void> _updateStage(String stage, String displayName) async {
    setState(() => _isLoading = true);

    final supabaseService = SupabaseService();
    final success = await supabaseService.updateOrderStage(
      _order['id'].toString(),
      stage,
      true,
    );

    if (success) {
      setState(() {
        _order[stage] = true;
      });

      if (stage == 'customer_confirmed') {
        final completeSuccess = await supabaseService.completeOrder(
          _order['id'].toString(),
        );
        if (completeSuccess && mounted) {
          _showOrderCompletedDialog();
          return;
        }
      }

      if (stage == 'product_purchased' && mounted) {
        _showReceiptUploadDialog();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$displayName подтверждён!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ошибка, попробуйте позже'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => _isLoading = false);
  }

  void _showOrderCompletedDialog() {
    final bool isTraveler = widget.role == 'traveler';
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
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
                'Заказ завершён!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                isTraveler
                    ? 'Заказ успешно доставлен!'
                    : 'Спасибо за использование сервиса!',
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
                    
                    if (!isTraveler && !_hasShownRatingDialog) {
                      _hasShownRatingDialog = true;
                      _showRatingDialog();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                  ),
                  child: const Text('К трекингу'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRatingDialog() {
    final String travelerId = _order['selected_traveler_id'] ?? '';
    if (travelerId.isEmpty) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => RatingDialog(
        orderId: _order['id'].toString(),
        travelerId: travelerId,
        travelerName: _order['traveler_name'] ?? 'Путешественник',
      ),
    );
  }

  void _showReceiptUploadDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Загрузка чека'),
        content: const Text('Хотите загрузить чек о покупке?'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Позже'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReceiptUploadScreen(
                    order: _order,
                    orderId: _order['id'].toString(),
                    travelerId: widget.userId.toString(),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[700],
            ),
            child: const Text('Загрузить'),
          ),
        ],
      ),
    );
  }

  void _showReceiptDialog(String receiptUrl) {
    print('🔵 Показ диалога чека, URL: $receiptUrl');

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Чек о покупке',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  receiptUrl,
                  height: 400,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 400,
                      color: Colors.grey[200],
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    print('❌ Ошибка загрузки изображения: $error');
                    return Container(
                      height: 400,
                      color: Colors.grey[200],
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image,
                              size: 50,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text('Изображение недоступно'),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                ),
                child: const Text('Закрыть'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refreshOrder() async {
    final supabaseService = SupabaseService();
    final updatedOrder = await supabaseService.getOrderById(
      _order['id'].toString(),
    );
    if (updatedOrder != null && mounted) {
      print('🔵 Обновлённый заказ:');
      print('   receipt_photo_url: ${updatedOrder['receipt_photo_url']}');
      print(
        '   actual_purchase_price: ${updatedOrder['actual_purchase_price']}',
      );
      print('   payment_status: ${updatedOrder['payment_status']}');
      setState(() {
        _order = updatedOrder;
      });

      _checkForPaymentConfirmation();
    }
  }

  void _showPaymentConfirmationTraveler() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentConfirmationTravelerScreen(
        orderId: _order['id'].toString(),
        travelerId: widget.userId.toString(),
        customerName: _order['customer_name'] ?? 'Покупатель',
        rewardAmount: _getRewardAmount(),
        currency: _order['product_currency'] ?? '₽',
      ),
    );
  }

  void _showPaymentConfirmationCustomer() {
    final productPrice = (_order['product_price'] ?? 0).toDouble();
    final rewardAmount = _getRewardAmount();
    final totalAmount = productPrice + rewardAmount + productPrice * 0.03;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentConfirmationCustomerScreen(
        orderId: _order['id'].toString(),
        customerId: widget.userId.toString(),
        travelerName: _order['traveler_name'] ?? 'Путешественник',
        productPrice: productPrice,
        rewardAmount: rewardAmount,
        totalAmount: totalAmount,
        currency: _order['product_currency'] ?? '₽',
      ),
    );
  }

  double _getRewardAmount() {
    final productPrice = (_order['product_price'] ?? 0).toDouble();
    final totalAmount = (_order['total_amount'] ?? 0).toDouble();
    final reward = totalAmount - productPrice;
    return reward > 0 ? reward : productPrice * 0.07;
  }

  @override
  Widget build(BuildContext context) {
    final bool isTraveler = widget.role == 'traveler';

    final bool orderAccepted = true;
    final bool productPurchased = _order['product_purchased'] ?? false;
    final bool orderInTransit = _order['order_in_transit'] ?? false;
    final bool orderDelivered = _order['order_delivered'] ?? false;
    final bool customerConfirmed = _order['customer_confirmed'] ?? false;

    final paymentStatus = _order['payment_status'] ?? '';
    final bool paymentConfirmed = paymentStatus == 'completed' ||
        paymentStatus == 'paid' ||
        paymentStatus == 'paid_by_traveler';

    final bool hasReceipt =
        _order['receipt_photo_url'] != null &&
        _order['receipt_photo_url'].isNotEmpty;
    final String? receiptUrl = _order['receipt_photo_url'];
    final double? actualPrice =
        _order['actual_purchase_price'] != null
            ? (_order['actual_purchase_price'] as num).toDouble()
            : null;
    final String? actualCurrency = _order['actual_purchase_currency'];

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
          RefreshIndicator(
            onRefresh: _refreshOrder,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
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
                        Text(
                          _order['product_name'] ?? 'Без названия',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Откуда: ${_order['purchase_location'] ?? 'Не указано'}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          'Куда: ${_order['delivery_country_city'] ?? 'Не указано'}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Заказ принят',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isTraveler
                        ? 'Не забывайте отмечать этапы доставки — так покупатель увидит, где его заказ.'
                        : 'Путешественник принял ваш заказ!',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),

                  const SizedBox(height: 24),

                  _buildStageCard(
                    icon: Icons.check_circle_outline,
                    title: 'Заказ принят',
                    subtitle:
                        isTraveler
                            ? 'Вы согласились на выполнение заказа'
                            : 'Путешественник принял ваш заказ!',
                    isCompleted: orderAccepted,
                    isLast: false,
                    canConfirm: false,
                    onConfirm: () {},
                  ),

                  _buildConnector(isCompleted: productPurchased),

                  _buildStageCard(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Товар куплен',
                    subtitle:
                        isTraveler
                            ? 'Подтвердите, что вы купили товар'
                            : 'Путешественник купил заказанный вами товар!',
                    isCompleted: productPurchased,
                    isLast: false,
                    canConfirm: isTraveler && !productPurchased,
                    onConfirm:
                        () => _updateStage('product_purchased', 'Товар куплен'),
                    hasReceipt: hasReceipt,
                    receiptUrl: receiptUrl,
                    actualPrice: actualPrice,
                    actualCurrency: actualCurrency,
                    showReceiptButton: !isTraveler && hasReceipt,
                    showUploadButton:
                        isTraveler && productPurchased && !hasReceipt,
                    onUploadReceipt: () => _showReceiptUploadDialog(),
                    onViewReceipt:
                        () =>
                            receiptUrl != null
                                ? _showReceiptDialog(receiptUrl)
                                : null,
                  ),

                  _buildConnector(isCompleted: orderInTransit),

                  _buildStageCard(
                    icon: Icons.local_shipping_outlined,
                    title: 'Заказ в пути',
                    subtitle:
                        isTraveler
                            ? 'Подтвердите, что вы отправили заказ'
                            : 'Путешественник и ваш заказ в дороге и скоро прибудут на точку!',
                    isCompleted: orderInTransit,
                    isLast: false,
                    canConfirm:
                        isTraveler && !orderInTransit && productPurchased,
                    onConfirm:
                        () => _updateStage('order_in_transit', 'Заказ в пути'),
                  ),

                  _buildConnector(isCompleted: orderDelivered),

                  _buildStageCard(
                    icon: Icons.home_outlined,
                    title: 'Заказ доставлен',
                    subtitle:
                        isTraveler
                            ? 'Подтвердите, что вы доставили заказ'
                            : 'Ваш заказ доставлен и передан вам!',
                    isCompleted: orderDelivered,
                    isLast: true,
                    canConfirm: isTraveler && !orderDelivered && orderInTransit,
                    onConfirm:
                        () =>
                            _updateStage('order_delivered', 'Заказ доставлен'),
                  ),

                  const SizedBox(height: 32),

                  if (!isTraveler && orderDelivered && !customerConfirmed)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed:
                            () =>
                                _updateStage('customer_confirmed', 'Доставка'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Подтвердить доставку',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                  if (!isTraveler && customerConfirmed && !paymentConfirmed)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green[600]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Заказ завершён! Ожидайте подтверждения оплаты.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.green[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (!isTraveler &&
                      orderDelivered &&
                      customerConfirmed &&
                      !paymentConfirmed)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _showPaymentConfirmationCustomer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Оплатить заказ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                  if (paymentConfirmed)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green[600]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Заказ полностью завершён! Спасибо!',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.green[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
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

  Widget _buildConnector({required bool isCompleted}) {
    return Container(
      margin: const EdgeInsets.only(left: 10),
      width: 2,
      height: 30,
      color: isCompleted ? Colors.green : Colors.grey[300],
    );
  }

  Widget _buildStageCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isCompleted,
    required bool isLast,
    required bool canConfirm,
    required VoidCallback onConfirm,
    bool hasReceipt = false,
    String? receiptUrl,
    double? actualPrice,
    String? actualCurrency,
    bool showReceiptButton = false,
    bool showUploadButton = false,
    VoidCallback? onUploadReceipt,
    VoidCallback? onViewReceipt,
  }) {
    final currencySymbols = {
      '₽': '₽',
      '\$': '\$',
      '€': '€',
      '¥': '¥',
      '£': '£',
      'Br': 'Br',
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted ? Colors.green : Colors.grey[200],
          ),
          child: Icon(
            isCompleted ? Icons.check : icon,
            color: isCompleted ? Colors.white : Colors.grey[500],
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isCompleted ? Colors.green : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  height: 1.3,
                ),
              ),

              if (actualPrice != null && actualPrice > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Фактическая цена: ${actualPrice.toStringAsFixed(2)} ${currencySymbols[actualCurrency] ?? actualCurrency}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.blue[700],
                    ),
                  ),
                ),

              if (showReceiptButton && onViewReceipt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton(
                    onPressed: onViewReceipt,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                    ),
                    child: Text(
                      'Посмотреть чек',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[700],
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),

              if (showUploadButton && onUploadReceipt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton(
                    onPressed: onUploadReceipt,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      backgroundColor: Colors.blue[50],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Загрузить чек',
                      style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                    ),
                  ),
                ),

              if (canConfirm) ...[
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextButton(
                    onPressed: onConfirm,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      minimumSize: Size.zero,
                    ),
                    child: Text(
                      'Подтвердить',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue[700],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}