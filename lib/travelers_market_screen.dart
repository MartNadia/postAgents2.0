import 'package:flutter/material.dart';
import 'supabase_service.dart';
import 'custom_drawer.dart';
import 'traveler_details_screen.dart';

class TravelersMarketScreen extends StatefulWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;

  const TravelersMarketScreen({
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
  State<TravelersMarketScreen> createState() => _TravelersMarketScreenState();
}

class _TravelersMarketScreenState extends State<TravelersMarketScreen> {
  List<Map<String, dynamic>> _travelers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllMatchingTravelers();
  }

  Future<void> _loadAllMatchingTravelers() async {
    setState(() {
      _isLoading = true;
    });

    final supabaseService = SupabaseService();

    final userOrders = await supabaseService.getUserOrders(widget.userId);
    final activeOrders =
        userOrders.where((o) => o['status'] == 'active').toList();

    print('🔵 Активных заказов: ${activeOrders.length}');
    for (var order in activeOrders) {
      print(
        '  Заказ: ${order['product_name']} (${order['purchase_location']} -> ${order['delivery_country_city']})',
      );
    }

    if (activeOrders.isEmpty) {
      setState(() {
        _travelers = [];
        _isLoading = false;
      });
      return;
    }

    final allTravelers = await supabaseService.getAllTravelers();
    print('🔵 Всего путешественников: ${allTravelers.length}');

    List<Map<String, dynamic>> allMatchingTrips = [];

    for (var traveler in allTravelers) {
      final travelerId =
          traveler['id'] is int
              ? traveler['id']
              : int.tryParse(traveler['id'].toString()) ?? 0;
      if (travelerId == 0) continue;

      final travelerTrips = await supabaseService.getUserTrips(travelerId);
      print(
        '🔵 Путешественник ${traveler['first_name']} ${traveler['last_name']}, путешествий: ${travelerTrips.length}',
      );

      for (var trip in travelerTrips) {
        final tripFrom = trip['from_location']?.split(',')[0]?.trim();
        final tripTo = trip['to_location']?.split(',')[1]?.trim();
        final tripDate = DateTime.tryParse(trip['arrival_date'] ?? '');

        print(
          '  Путешествие: $tripFrom -> $tripTo, дата: ${trip['arrival_date']}',
        );

        for (final order in activeOrders) {
          final orderFrom = order['purchase_location']?.split(',')[0]?.trim();
          final orderTo = order['delivery_country_city']?.split(',')[1]?.trim();

          print(
            '    Проверка заказа: ${order['product_name']} ($orderFrom -> $orderTo)',
          );

          bool locationMatch = (tripFrom == orderFrom && tripTo == orderTo);
          if (!locationMatch) {
            print(
              '      Локации не совпадают: $tripFrom != $orderFrom или $tripTo != $orderTo',
            );
            continue;
          }

          print('      Локации совпадают!');

          bool dateMatch = true;
          if (order['delivery_start_date'] != null &&
              order['delivery_end_date'] != null &&
              tripDate != null) {
            final orderStart = DateTime.tryParse(order['delivery_start_date']);
            final orderEnd = DateTime.tryParse(order['delivery_end_date']);
            if (orderStart != null && orderEnd != null) {
              dateMatch =
                  tripDate.isAfter(orderStart) && tripDate.isBefore(orderEnd);
              print(
                '      Проверка даты: tripDate=$tripDate, нужно между $orderStart и $orderEnd -> $dateMatch',
              );
            }
          }

          if (dateMatch) {
            print('      ✅ НАЙДЕНО ПОДХОДЯЩЕЕ ПУТЕШЕСТВИЕ!');
            allMatchingTrips.add({
              'id': travelerId,
              'first_name': traveler['first_name'],
              'last_name': traveler['last_name'],
              'patronymic': traveler['patronymic'] ?? '',
              'avatar_url': traveler['avatar_url'],
              'from_location': trip['from_location'],
              'to_location': trip['to_location'],
              'arrival_date': trip['arrival_date'],
              'country': traveler['country'],
              'city': traveler['city'],
              'order_id': order['id'].toString(),
              'order_name': order['product_name'],
            });
          }
        }
      }
    }

    print(
      '🔵 Всего найдено подходящих путешествий: ${allMatchingTrips.length}',
    );

    setState(() {
      _travelers = allMatchingTrips;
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
              : _travelers.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _travelers.length,
                itemBuilder: (context, index) {
                  final traveler = _travelers[index];
                  return _buildTravelerCard(traveler);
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
              Icons.people_outline,
              size: 60,
              color: Colors.blue[300],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Пока нет подходящих путешественников',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Как появятся — увидите здесь и получите письмо на почту',
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTravelerCard(Map<String, dynamic> traveler) {
    String formattedDate = traveler['arrival_date'] ?? '';
    if (formattedDate.length == 10 && formattedDate.contains('-')) {
      final parts = formattedDate.split('-');
      formattedDate = '${parts[2]}.${parts[1]}.${parts[0]}';
    }

    final String firstName = traveler['first_name'] ?? '';
    final String lastName = traveler['last_name'] ?? '';
    final String patronymic = traveler['patronymic'] ?? '';
    final String fullName = '$lastName $firstName $patronymic'.trim();

    final String? avatarUrl = traveler['avatar_url'];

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
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(30),
                    image:
                        avatarUrl != null && avatarUrl.isNotEmpty
                            ? DecorationImage(
                              image: NetworkImage(avatarUrl),
                              fit: BoxFit.cover,
                            )
                            : null,
                  ),
                  child:
                      avatarUrl == null || avatarUrl.isEmpty
                          ? Icon(
                            Icons.person_outline,
                            size: 30,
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
                        fullName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 12,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              traveler['from_location'] ?? '',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.arrow_forward,
                            size: 12,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              traveler['to_location'] ?? '',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        formattedDate,
                        style: const TextStyle(
                          fontSize: 11,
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
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () {
                    _showTravelerDetails(traveler);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Узнать больше'),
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
              orderId: traveler['order_id'],
              travelerId: traveler['id'].toString(),
            ),
      ),
    );
  }
}
