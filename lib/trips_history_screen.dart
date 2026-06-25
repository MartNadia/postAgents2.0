import 'package:flutter/material.dart';
import 'supabase_service.dart';
import 'custom_drawer.dart';
import 'order_details_screen.dart';

class TripsHistoryScreen extends StatefulWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;

  const TripsHistoryScreen({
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
  State<TripsHistoryScreen> createState() => _TripsHistoryScreenState();
}

class _TripsHistoryScreenState extends State<TripsHistoryScreen> {
  List<Map<String, dynamic>> _trips = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() {
      _isLoading = true;
    });

    final supabaseService = SupabaseService();
    final trips = await supabaseService.getUserTrips(widget.userId);

    final allOrders = await supabaseService.getOrdersByTraveler(
      widget.userId.toString(),
    );

    final List<Map<String, dynamic>> tripsWithOrders = [];

    for (var trip in trips) {
      String orderInfo = 'Ожидает заказа';
      Color orderColor = Colors.grey;
      Map<String, dynamic>? orderData;

      final tripFrom = trip['from_location']?.split(',')[0]?.trim();
      final tripTo = trip['to_location']?.split(',')[1]?.trim();

      for (var order in allOrders) {
        final orderFrom = order['purchase_location']?.split(',')[0]?.trim();
        final orderTo = order['delivery_country_city']?.split(',')[1]?.trim();

        if (tripFrom == orderFrom &&
            tripTo == orderTo &&
            order['status'] == 'traveler_accepted') {
          orderInfo = order['product_name'] ?? 'Заказ';
          orderColor = Colors.green;
          final fullOrder = await supabaseService.getOrderById(
            order['id'].toString(),
          );
          orderData = fullOrder;
          break;
        }
      }

      tripsWithOrders.add({
        ...trip,
        'order_info': orderInfo,
        'order_color': orderColor,
        'order_data': orderData,
      });
    }

    setState(() {
      _trips = tripsWithOrders;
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
              : _trips.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _trips.length,
                itemBuilder: (context, index) {
                  final trip = _trips[index];
                  return _buildTripCard(trip);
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
            'Пока нет истории путешествий',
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

  Widget _buildTripCard(Map<String, dynamic> trip) {
    String formattedDate = trip['arrival_date'] ?? '';
    if (formattedDate.length == 10 && formattedDate.contains('-')) {
      final parts = formattedDate.split('-');
      formattedDate = '${parts[2]}.${parts[1]}.${parts[0]}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              formattedDate,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.blue[400]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trip['from_location'] ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trip['to_location'] ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Статус:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.blue,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (trip['order_data'] != null) {
                        _showOrderDetails(trip['order_data']);
                      }
                    },
                    child: Text(
                      trip['order_info'] ?? 'Ожидает заказа',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: trip['order_color'] ?? Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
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
}
