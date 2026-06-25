import 'package:flutter/material.dart';
import 'personal_account_screen.dart';
import 'travelers_market_clean_screen.dart';

class OrderCreatedSuccessScreen extends StatelessWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;
  final String? productImageUrl;
  
  const OrderCreatedSuccessScreen({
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
    this.productImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    print('🔵 [success_screen] productImageUrl: $productImageUrl');

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (productImageUrl != null && productImageUrl!.isNotEmpty)
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: NetworkImage(productImageUrl!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                if (productImageUrl != null && productImageUrl!.isNotEmpty)
                  const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    size: 80,
                    color: Colors.green[600],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                const Text(
                  'Ваш заказ создан!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 16),
                
                const Text(
                  'Ваш заказ создан, ищем для вас\nподходящего путешественника!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 48),
                
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TravelersMarketCleanScreen(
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'К списку путешественников',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                TextButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PersonalAccountScreen(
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
                      (route) => false,
                    );
                  },
                  child: Text(
                    'На главную',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}