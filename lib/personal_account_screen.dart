import 'package:flutter/material.dart';
import 'profile_details_screen.dart';
import 'create_trip_screen.dart';
import 'create_order_step1_screen.dart';
import 'custom_drawer.dart';
import 'main_screen.dart';
import 'history_screen.dart';
import 'trips_history_screen.dart';
import 'travelers_market_screen.dart';
import 'orders_market_screen.dart';
import 'traveler_choice_dialog.dart';
import 'price_proposal_dialog.dart';
import 'traveler_proposal_dialog.dart';
import 'tracking_orders_list_screen.dart';
import 'chat_list_screen.dart';
import 'supabase_service.dart';
import 'payment_confirmation_traveler.dart';

class PersonalAccountScreen extends StatefulWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;

  const PersonalAccountScreen({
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
  State<PersonalAccountScreen> createState() => _PersonalAccountScreenState();
}

class _PersonalAccountScreenState extends State<PersonalAccountScreen> {
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _loadAvatar();
    if (widget.role == 'traveler') {
      _checkForSelectedOrders();
      _checkForPaymentConfirmation();
    } else if (widget.role == 'customer') {
      _checkForPriceProposals();
      _checkForTravelerProposals();
    }
  }

  Future<void> _checkForPaymentConfirmation() async {
    final supabaseService = SupabaseService();
    final orders = await supabaseService
        .getOrdersWaitingForTravelerPaymentConfirmation(
          widget.userId.toString(),
        );

    if (orders.isNotEmpty && mounted) {
      _showPaymentConfirmationDialog(orders.first);
    }
  }

  void _showPaymentConfirmationDialog(Map<String, dynamic> order) {
    final productPrice = (order['product_price'] ?? 0).toDouble();
    final totalAmount = (order['total_amount'] ?? 0).toDouble();
    final rewardAmount = totalAmount - productPrice;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => PaymentConfirmationTravelerScreen(
            orderId: order['id'].toString(),
            travelerId: widget.userId.toString(),
            customerName: order['customer_name'] ?? 'Покупатель',
            rewardAmount: rewardAmount,
            currency: order['product_currency'] ?? '₽',
          ),
    );
  }

  Future<void> _loadAvatar() async {
    final supabaseService = SupabaseService();
    final user = await supabaseService.getUserWithAvatar(
      widget.userId.toString(),
    );
    if (user != null && mounted) {
      setState(() {
        _avatarUrl = user['avatar_url'];
      });
    }
  }

  Future<void> _checkForSelectedOrders() async {
    final supabaseService = SupabaseService();
    final selectedOrders = await supabaseService.getOrdersWhereTravelerSelected(
      widget.userId.toString(),
    );

    if (selectedOrders.isNotEmpty && mounted) {
      _showTravelerChoiceDialog(selectedOrders.first);
    }
  }

  void _showTravelerChoiceDialog(Map<String, dynamic> order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => TravelerChoiceDialog(
            order: order,
            travelerId: widget.userId.toString(),
          ),
    );
  }

  Future<void> _checkForPriceProposals() async {
    final supabaseService = SupabaseService();
    final proposals = await supabaseService.getOrdersWithPriceProposal(
      widget.userId.toString(),
    );

    if (proposals.isNotEmpty && mounted) {
      _showPriceProposalDialog(proposals.first);
    }
  }

  void _showPriceProposalDialog(Map<String, dynamic> order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => PriceProposalDialog(
            order: order,
            customerId: widget.userId.toString(),
          ),
    );
  }

  Future<void> _checkForTravelerProposals() async {
    final supabaseService = SupabaseService();
    final proposals = await supabaseService.getOrdersWithTravelerProposal(
      widget.userId.toString(),
    );

    if (proposals.isNotEmpty && mounted) {
      _showTravelerProposalDialog(proposals.first);
    }
  }

  void _showTravelerProposalDialog(Map<String, dynamic> order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => TravelerProposalDialog(
            order: order,
            customerId: widget.userId.toString(),
          ),
    );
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
        avatarUrl: _avatarUrl,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => ProfileDetailsScreen(
                                firstName: widget.firstName,
                                lastName: widget.lastName,
                                patronymic: widget.patronymic,
                                country: widget.country,
                                city: widget.city,
                                email: widget.email,
                                phone: widget.phone,
                                userId: widget.userId.toString(),
                              ),
                        ),
                      );
                      _refreshAvatar();
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        shape: BoxShape.circle,
                      ),
                      child:
                          _avatarUrl != null && _avatarUrl!.isNotEmpty
                              ? ClipOval(
                                child: Image.network(
                                  _avatarUrl!,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) => Icon(
                                        Icons.person,
                                        size: 30,
                                        color: Colors.blue[700],
                                      ),
                                ),
                              )
                              : Icon(
                                Icons.person,
                                size: 30,
                                color: Colors.blue[700],
                              ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => ProfileDetailsScreen(
                                  firstName: widget.firstName,
                                  lastName: widget.lastName,
                                  patronymic: widget.patronymic,
                                  country: widget.country,
                                  city: widget.city,
                                  email: widget.email,
                                  phone: widget.phone,
                                  userId: widget.userId.toString(),
                                ),
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.firstName} ${widget.lastName}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              widget.role == 'customer'
                                  ? 'Заказчик'
                                  : 'Путешественник',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.notifications_outlined,
                      color: Colors.grey[600],
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildLargeButton(
                    text: 'Добавить',
                    icon: Icons.add_circle_outline,
                    onPressed: () {
                      if (widget.role == 'traveler') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => CreateTripScreen(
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
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => CreateOrderStep1Screen(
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
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 16),

                  if (widget.role == 'customer')
                    _buildLargeButton(
                      text: 'История',
                      icon: Icons.history_outlined,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => HistoryScreen(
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
                          ),
                        );
                      },
                    ),

                  if (widget.role == 'traveler')
                    _buildLargeButton(
                      text: 'Мои путешествия',
                      icon: Icons.travel_explore_outlined,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => TripsHistoryScreen(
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
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: 16),

                  _buildLargeButton(
                    text: 'Трекинг заказов',
                    icon: Icons.track_changes_outlined,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => TrackingOrdersListScreen(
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
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  _buildLargeButton(
                    text: 'Чаты',
                    icon: Icons.chat_bubble_outline,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => ChatListScreen(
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
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  if (widget.role == 'traveler')
                    _buildSmallButton(
                      text: 'Биржа заказов',
                      icon: Icons.shopping_bag_outlined,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => OrdersMarketScreen(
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
                          ),
                        );
                      },
                    ),

                  if (widget.role == 'customer')
                    _buildSmallButton(
                      text: 'Биржа путешественников',
                      icon: Icons.people_outline,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => TravelersMarketScreen(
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
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 40),

                  Center(
                    child: TextButton(
                      onPressed: () {
                        _showLogoutDialog(context);
                      },
                      child: Text(
                        'Выйти из аккаунта',
                        style: TextStyle(color: Colors.red[400], fontSize: 14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLargeButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.blue[700], size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey[400],
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmallButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.blue[700], size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey[400],
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Выход'),
            content: const Text('Вы уверены, что хотите выйти из аккаунта?'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Отмена'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const MainScreen()),
                    (route) => false,
                  );
                },
                child: const Text('Выйти', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
  }

  Future<void> _refreshAvatar() async {
    final supabaseService = SupabaseService();
    final user = await supabaseService.getUserWithAvatar(
      widget.userId.toString(),
    );
    if (user != null && mounted) {
      setState(() {
        _avatarUrl = user['avatar_url'];
      });
    }
  }
}
