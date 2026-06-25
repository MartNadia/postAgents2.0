import 'package:flutter/material.dart';
import 'personal_account_screen.dart';
import 'orders_market_screen.dart';
import 'supabase_service.dart';
import 'models/trip_model.dart';

class CreateTripScreen extends StatefulWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;

  const CreateTripScreen({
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
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  void _createTrip() async {
    if (_fromController.text.isEmpty) {
      _showError('Укажите откуда');
      return;
    }
    if (_toController.text.isEmpty) {
      _showError('Укажите куда');
      return;
    }
    if (_dateController.text.isEmpty) {
      _showError('Укажите дату прибытия');
      return;
    }

    final dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!dateRegex.hasMatch(_dateController.text)) {
      _showError('Используйте формат даты: ГГГГ-ММ-ДД (например, 2026-06-26)');
      return;
    }

    final trip = TripModel(
      id: DateTime.now().millisecondsSinceEpoch,
      userId: widget.userId,
      fromLocation: _fromController.text,
      toLocation: _toController.text,
      arrivalDate: _dateController.text,
      status: 'active',
      createdAt: DateTime.now(),
    );

    final supabaseService = SupabaseService();
    final success = await supabaseService.createTrip(trip);

    if (success && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => TripCreatedSuccessScreen(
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
    } else if (mounted) {
      _showError('Ошибка создания путешествия');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Укажите детали нового путешествия,',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            const Text(
              'чтобы мы подобрали вам актуальные заказы!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 32),

            const Text('Откуда', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _fromController,
              decoration: _buildDecoration('Китай, Пекин', Icons.location_on_outlined),
            ),

            const SizedBox(height: 20),

            const Text('Куда', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _toController,
              decoration: _buildDecoration('Россия, Москва', Icons.location_on_outlined),
            ),

            const SizedBox(height: 20),

            const Text('Дата прибытия', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _dateController,
              decoration: _buildDecoration('ГГГГ-ММ-ДД (например, 2026-06-26)', Icons.calendar_today_outlined),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _createTrip,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Создать путешествие', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
      prefixIcon: Icon(icon, color: Colors.blue[700]),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.blue[700]!)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _dateController.dispose();
    super.dispose();
  }
}

class TripCreatedSuccessScreen extends StatelessWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String patronymic;
  final String country;
  final String city;

  const TripCreatedSuccessScreen({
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.green[50], shape: BoxShape.circle),
                  child: Icon(Icons.check_circle_outline, size: 80, color: Colors.green[600]),
                ),
                const SizedBox(height: 32),
                const Text('Ваше путешествие создано!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                const Text('Ваше путешествие создано, ищем для вас\nподходящие заказы!', style: TextStyle(fontSize: 16, color: Colors.grey), textAlign: TextAlign.center),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OrdersMarketScreen(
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
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                    child: const Text('К бирже заказов', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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
                  child: Text('На главную', style: TextStyle(color: Colors.grey[600])),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}