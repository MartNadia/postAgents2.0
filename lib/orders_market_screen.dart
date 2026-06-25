import 'package:flutter/material.dart';
import 'supabase_service.dart';
import 'custom_drawer.dart';
import 'order_details_screen.dart';

class OrdersMarketScreen extends StatefulWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;

  const OrdersMarketScreen({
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
  State<OrdersMarketScreen> createState() => _OrdersMarketScreenState();
}

class _OrdersMarketScreenState extends State<OrdersMarketScreen> {
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMatchingOrders();
  }

  Future<void> _loadMatchingOrders() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final supabaseService = SupabaseService();

      print(
        '🔵 [1] Загрузка путешествий для userId: ${widget.userId} (тип: ${widget.userId.runtimeType})',
      );
      final userTrips = await supabaseService.getUserTrips(widget.userId);
      print('🔵 [2] Загружено путешествий: ${userTrips.length}');

      if (userTrips.isEmpty) {
        print('🔵 [3] Путешествий нет, показываем пустой экран');
        setState(() {
          _orders = [];
          _isLoading = false;
        });
        return;
      }
      for (int i = 0; i < userTrips.length; i++) {
        final trip = userTrips[i];
        print(
          '🔵 [4] Путешествие ${i + 1}: from=${trip['from_location']}, to=${trip['to_location']}, date=${trip['arrival_date']}',
        );
      }

      print('🔵 [5] Загрузка активных заказов...');
      final allOrders = await supabaseService.getAllActiveOrders();
      print('🔵 [6] Загружено заказов: ${allOrders.length}');

      for (int i = 0; i < allOrders.length; i++) {
        final order = allOrders[i];
        print(
          '🔵 [7] Заказ ${i + 1}: from=${order['purchase_location']}, to=${order['delivery_country_city']}, startDate=${order['delivery_start_date']}, endDate=${order['delivery_end_date']}',
        );
      }

      List<Map<String, dynamic>> allMatchingOrders = [];
      Set<String> addedOrderIds = {};

      for (int tripIndex = 0; tripIndex < userTrips.length; tripIndex++) {
        final trip = userTrips[tripIndex];
        print(
          '🔵 [8] Проверка путешествия ${tripIndex + 1}: ${trip['from_location']} -> ${trip['to_location']}',
        );

        final matchingOrders =
            allOrders.where((order) {
              if (addedOrderIds.contains(order['id'].toString())) return false;

              final orderCountry =
                  order['purchase_location']?.split(',')[0]?.trim();
              final tripFrom = trip['from_location']?.split(',')[0]?.trim();

              final orderCity =
                  order['delivery_country_city']?.split(',')[1]?.trim();
              final tripTo = trip['to_location']?.split(',')[1]?.trim();

              print(
                '  Сравнение локаций: orderCountry="$orderCountry" vs tripFrom="$tripFrom", orderCity="$orderCity" vs tripTo="$tripTo"',
              );

              bool locationMatch =
                  (orderCountry == tripFrom && orderCity == tripTo);
              print('  locationMatch = $locationMatch');

              bool dateMatch = true;
              if (order['delivery_start_date'] != null &&
                  order['delivery_end_date'] != null) {
                final orderStart = DateTime.tryParse(
                  order['delivery_start_date'],
                );
                final orderEnd = DateTime.tryParse(order['delivery_end_date']);
                final tripDate = DateTime.tryParse(trip['arrival_date']);

                print(
                  '  Даты: orderStart=$orderStart, orderEnd=$orderEnd, tripDate=$tripDate',
                );

                if (orderStart != null &&
                    orderEnd != null &&
                    tripDate != null) {
                  dateMatch =
                      tripDate.isAfter(orderStart) &&
                      tripDate.isBefore(orderEnd);
                  print('  dateMatch = $dateMatch');
                }
              }

              return locationMatch && dateMatch;
            }).toList();

        print(
          '🔵 [9] Найдено подходящих заказов для путешествия ${tripIndex + 1}: ${matchingOrders.length}',
        );

        for (final order in matchingOrders) {
          if (!addedOrderIds.contains(order['id'].toString())) {
            addedOrderIds.add(order['id'].toString());
            allMatchingOrders.add(order);
            print('🔵 [10] Добавлен заказ: ${order['product_name']}');
          }
        }
      }

      print('🔵 [11] Всего уникальных заказов: ${allMatchingOrders.length}');

      setState(() {
        _orders = allMatchingOrders;
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      print('❌ Ошибка в _loadMatchingOrders: $e');
      print(stackTrace);
      setState(() {
        _orders = [];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        title: Image.asset(
          'assets/images/Logo.png',
          height: 40,
          width: 120,
          fit: BoxFit.contain,
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Builder(
          builder:
              (context) => IconButton(
                icon: const Icon(Icons.menu, color: Colors.black87),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
        ),
      ),
      drawer: CustomDrawer(
        userId: widget.userId,
        firstName: widget.firstName,
        lastName: widget.lastName,
        email: widget.email,
        phone: widget.phone,
        role: widget.role,
        patronymic: widget.patronymic,
        country: widget.country,
        city: widget.city,
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _orders.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _orders.length,
                itemBuilder: (context, index) {
                  final order = _orders[index];
                  return _buildOrderCard(order);
                },
              ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              size: 60,
              color: Colors.blue[300],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Пока нет подходящих заказов',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Как появятся — увидите здесь',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    String currency = order['product_currency'] ?? '₽';

    final currencySymbols = {
      '₽': '₽',
      '\$': '\$',
      '€': '€',
      '¥': '¥',
      '£': '£',
      'Br': 'Br',
    };
    String currencySymbol = currencySymbols[currency] ?? currency;

    double productPrice = (order['product_price'] ?? 0).toDouble();
    double rewardAmount = productPrice * 0.07;

    final String? productImageUrl = order['product_image_url'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    image:
                        productImageUrl != null && productImageUrl!.isNotEmpty
                            ? DecorationImage(
                              image: NetworkImage(productImageUrl!),
                              fit: BoxFit.cover,
                            )
                            : null,
                  ),
                  child:
                      productImageUrl == null || productImageUrl!.isEmpty
                          ? Icon(
                            Icons.image_outlined,
                            size: 40,
                            color: Colors.grey[400],
                          )
                          : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order['product_name'] ?? 'Без названия',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Откуда: ${order['purchase_location'] ?? 'Не указано'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        'Куда: ${order['delivery_country_city'] ?? 'Не указано'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Вознаграждение: ${rewardAmount.toStringAsFixed(2)} $currencySymbol',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    _showOrderDetails(order);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'Узнать больше',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(Map<String, dynamic> order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => OrderDetailsScreen(
              order: order,
              travelerName: '${widget.firstName} ${widget.lastName}',
              customerName: order['customer_name'] ?? 'Не указан',
              customerCity: order['customer_city'] ?? 'Не указан',
              travelerId: widget.userId.toString(),
            ),
      ),
    );
  }

  void _proposeOrder(Map<String, dynamic> order) async {
    setState(() {
      _isLoading = true;
    });

    final supabaseService = SupabaseService();
    final success = await supabaseService.travelerProposesOrder(
      order['id'].toString(),
      widget.userId.toString(),
    );

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      _showProposalSentDialog();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ошибка отправки предложения'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showProposalSentDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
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
                    color: Colors.orange[50],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.send_outlined,
                    size: 60,
                    color: Colors.orange[600],
                  ),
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
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                    ),
                    child: const Text(
                      'Продолжить',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showOfferDialog(Map<String, dynamic> order) {
    String currency = order['product_currency'] ?? '₽';

    final currencySymbols = {
      '₽': '₽',
      '\$': '\$',
      '€': '€',
      '¥': '¥',
      '£': '£',
      'Br': 'Br',
    };
    String currencySymbol = currencySymbols[currency] ?? currency;

    double productPrice = (order['product_price'] ?? 0).toDouble();
    double rewardAmount = productPrice * 0.07;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Предложение'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Вы уверены, что хотите предложить свои услуги для этого заказа?',
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Заказ: ${order['product_name']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Вознаграждение: ${rewardAmount.toStringAsFixed(2)} $currencySymbol',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Отмена'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Предложение отправлено заказчику!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                ),
                child: const Text('Отправить'),
              ),
            ],
          ),
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value ?? 'Не указано',
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
