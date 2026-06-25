import 'package:flutter/material.dart';
import 'history_screen.dart';
import 'travelers_market_screen.dart';
import 'orders_market_screen.dart';
import 'personal_account_screen.dart';
import 'create_trip_screen.dart';
import 'create_order_step1_screen.dart';
import 'tracking_orders_list_screen.dart';
import 'chat_list_screen.dart';
import 'trips_history_screen.dart';

class CustomDrawer extends StatelessWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;
  final String? avatarUrl;

  const CustomDrawer({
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
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              decoration: BoxDecoration(
                color: Colors.blue[700],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      shape: BoxShape.circle,
                      image:
                          avatarUrl != null && avatarUrl!.isNotEmpty
                              ? DecorationImage(
                                image: NetworkImage(avatarUrl!),
                                fit: BoxFit.cover,
                              )
                              : null,
                    ),
                    child:
                        avatarUrl == null || avatarUrl!.isEmpty
                            ? const Icon(
                              Icons.person,
                              size: 30,
                              color: Colors.grey,
                            )
                            : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$firstName $lastName',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (role == 'traveler') ...[
              _buildMenuItem(
                context,
                icon: Icons.add_circle_outline,
                title: 'Добавить',
                onTap: () {
                  Navigator.pop(context);
                  _navigateToAdd(context);
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.travel_explore_outlined,
                title: 'Мои путешествия',
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => TripsHistoryScreen(
                            userId: userId,
                            firstName: firstName,
                            lastName: lastName,
                            email: email,
                            phone: phone,
                            role: role,
                            patronymic: patronymic,
                            country: country,
                            city: city,
                          ),
                    ),
                  );
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.track_changes_outlined,
                title: 'Трекинг заказов',
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => TrackingOrdersListScreen(
                            userId: userId,
                            firstName: firstName,
                            lastName: lastName,
                            email: email,
                            phone: phone,
                            role: role,
                            patronymic: patronymic,
                            country: country,
                            city: city,
                          ),
                    ),
                  );
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.chat_bubble_outline,
                title: 'Чаты',
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => ChatListScreen(
                            userId: userId,
                            firstName: firstName,
                            lastName: lastName,
                            email: email,
                            phone: phone,
                            role: role,
                            patronymic: patronymic,
                            country: country,
                            city: city,
                          ),
                    ),
                  );
                },
              ),
              const Divider(
                height: 32,
                thickness: 1,
                indent: 20,
                endIndent: 20,
              ),
              _buildMenuItem(
                context,
                icon: Icons.shopping_bag_outlined,
                title: 'Биржа заказов',
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => OrdersMarketScreen(
                            userId: userId,
                            firstName: firstName,
                            lastName: lastName,
                            email: email,
                            phone: phone,
                            role: role,
                            patronymic: patronymic,
                            country: country,
                            city: city,
                          ),
                    ),
                  );
                },
              ),
            ],

            if (role == 'customer') ...[
              _buildMenuItem(
                context,
                icon: Icons.add_circle_outline,
                title: 'Добавить',
                onTap: () {
                  Navigator.pop(context);
                  _navigateToAdd(context);
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.history_outlined,
                title: 'История',
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => HistoryScreen(
                            userId: userId,
                            firstName: firstName,
                            lastName: lastName,
                            email: email,
                            phone: phone,
                            role: role,
                            patronymic: patronymic,
                            country: country,
                            city: city,
                          ),
                    ),
                  );
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.track_changes_outlined,
                title: 'Трекинг заказов',
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => TrackingOrdersListScreen(
                            userId: userId,
                            firstName: firstName,
                            lastName: lastName,
                            email: email,
                            phone: phone,
                            role: role,
                            patronymic: patronymic,
                            country: country,
                            city: city,
                          ),
                    ),
                  );
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.chat_bubble_outline,
                title: 'Чаты',
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => ChatListScreen(
                            userId: userId,
                            firstName: firstName,
                            lastName: lastName,
                            email: email,
                            phone: phone,
                            role: role,
                            patronymic: patronymic,
                            country: country,
                            city: city,
                          ),
                    ),
                  );
                },
              ),
              const Divider(
                height: 32,
                thickness: 1,
                indent: 20,
                endIndent: 20,
              ),
              _buildMenuItem(
                context,
                icon: Icons.people_outline,
                title: 'Биржа путешественников',
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => TravelersMarketScreen(
                            userId: userId,
                            firstName: firstName,
                            lastName: lastName,
                            email: email,
                            phone: phone,
                            role: role,
                            patronymic: patronymic,
                            country: country,
                            city: city,
                          ),
                    ),
                  );
                },
              ),
            ],

            const Spacer(),

            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: Icon(Icons.person_outline, color: Colors.blue[700]),
                title: const Text(
                  'Личный кабинет',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey[400],
                ),
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => PersonalAccountScreen(
                            userId: userId,
                            firstName: firstName,
                            lastName: lastName,
                            patronymic: patronymic,
                            country: country,
                            city: city,
                            email: email,
                            phone: phone,
                            role: role,
                          ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue[700], size: 24),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey[400],
      ),
      onTap: onTap,
    );
  }

  void _navigateToAdd(BuildContext context) {
    if (role == 'traveler') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => CreateTripScreen(
                userId: userId,
                firstName: firstName,
                lastName: lastName,
                email: email,
                phone: phone,
                role: role,
                patronymic: patronymic,
                country: country,
                city: city,
              ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => CreateOrderStep1Screen(
                userId: userId,
                firstName: firstName,
                lastName: lastName,
                email: email,
                phone: phone,
                role: role,
                patronymic: patronymic,
                country: country,
                city: city,
              ),
        ),
      );
    }
  }
}
