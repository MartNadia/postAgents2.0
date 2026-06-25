import 'package:flutter/material.dart';
import 'supabase_service.dart';
import 'custom_drawer.dart';
import 'traveler_details_screen.dart';

class HistoryScreen extends StatefulWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;

  const HistoryScreen({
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
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
    });

    final supabaseService = SupabaseService();
    final orders = await supabaseService.getUserOrders(widget.userId);

    final List<Map<String, dynamic>> ordersWithTraveler = [];

    for (var order in orders) {
      String travelerName = 'Не выбран';
      Color travelerColor = Colors.orange;
      Map<String, dynamic>? travelerData;

      final bool isCompleted = order['status'] == 'completed';

      if (isCompleted) {
        travelerName = 'Завершён';
        travelerColor = Colors.red;
      } else if (order['selected_traveler_id'] != null &&
          order['selected_traveler_id'].isNotEmpty) {
        final traveler = await supabaseService.getUserById(
          order['selected_traveler_id'],
        );
        if (traveler != null) {
          travelerName =
              '${traveler['last_name']} ${traveler['first_name']} ${traveler['patronymic'] ?? ''}'
                  .trim();
          travelerColor = Colors.green;

          final travelerTrips = await supabaseService.getUserTrips(
            int.parse(order['selected_traveler_id']),
          );
          Map<String, dynamic>? matchingTrip;

          for (var trip in travelerTrips) {
            final tripFrom = trip['from_location']?.split(',')[0]?.trim();
            final orderFrom = order['purchase_location']?.split(',')[0]?.trim();
            final tripTo = trip['to_location']?.split(',')[1]?.trim();
            final orderTo =
                order['delivery_country_city']?.split(',')[1]?.trim();

            if (tripFrom == orderFrom && tripTo == orderTo) {
              matchingTrip = trip;
              break;
            }
          }

          travelerData = {
            'id': order['selected_traveler_id'],
            'first_name': traveler['first_name'],
            'last_name': traveler['last_name'],
            'patronymic': traveler['patronymic'] ?? '',
            'country': traveler['country'],
            'city': traveler['city'],
            'from_location': matchingTrip?['from_location'] ?? '',
            'to_location': matchingTrip?['to_location'] ?? '',
            'arrival_date': matchingTrip?['arrival_date'] ?? '',
          };
        }
      }

      ordersWithTraveler.add({
        ...order,
        'traveler_name': travelerName,
        'traveler_color': travelerColor,
        'traveler_data': travelerData,
        'is_completed': isCompleted,
        'product_image_url': order['product_image_url'],
      });
    }

    setState(() {
      _orders = ordersWithTraveler;
      _isLoading = false;
    });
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
              Icons.history_outlined,
              size: 60,
              color: Colors.blue[300],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Пока нет истории заказов',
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

    double totalAmount = (order['total_amount'] ?? 0).toDouble();
    final bool isCompleted = order['is_completed'] ?? false;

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
                        productImageUrl != null && productImageUrl.isNotEmpty
                            ? DecorationImage(
                              image: NetworkImage(productImageUrl),
                              fit: BoxFit.cover,
                            )
                            : null,
                  ),
                  child:
                      productImageUrl == null || productImageUrl.isEmpty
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
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            isCompleted ? 'Статус: ' : 'Путешественник: ',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          if (isCompleted)
                            Text(
                              order['traveler_name'] ?? 'Завершён',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.red,
                                fontWeight: FontWeight.w500,
                              ),
                            )
                          else
                            GestureDetector(
                              onTap: () {
                                if (order['traveler_data'] != null &&
                                    !isCompleted) {
                                  _showTravelerDetails(order['traveler_data']);
                                }
                              },
                              child: Text(
                                order['traveler_name'] ?? 'Не выбран',
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      order['traveler_color'] ?? Colors.orange,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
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
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'Сумма заказа: ',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  '${totalAmount.toStringAsFixed(2)} $currencySymbol',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showTravelerDetails(Map<String, dynamic> traveler) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => TravelerDetailsScreen(
              traveler: traveler,
              customerName: '${widget.firstName} ${widget.lastName}',
              orderId: '',
              travelerId: traveler['id'].toString(),
            ),
      ),
    );
  }
}
