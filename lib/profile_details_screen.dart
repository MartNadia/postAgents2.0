import 'package:flutter/material.dart';
import 'widgets/avatar_picker.dart';
import 'supabase_service.dart';

class ProfileDetailsScreen extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String patronymic;
  final String country;
  final String city;
  final String email;
  final String phone;
  final String userId;

  const ProfileDetailsScreen({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.patronymic,
    required this.country,
    required this.city,
    required this.email,
    required this.phone,
    required this.userId,
  });

  @override
  State<ProfileDetailsScreen> createState() => _ProfileDetailsScreenState();
}

class _ProfileDetailsScreenState extends State<ProfileDetailsScreen> {
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _loadAvatar();
  }

  Future<void> _loadAvatar() async {
    final supabaseService = SupabaseService();
    final user = await supabaseService.getUserWithAvatar(widget.userId);
    if (user != null && mounted) {
      setState(() {
        _avatarUrl = user['avatar_url'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        title: const Text(
          'Личные данные',
          style: TextStyle(color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            AvatarPicker(
              userId: widget.userId,
              currentAvatarUrl: _avatarUrl,
              onAvatarUpdated: (url) {
                setState(() {
                  _avatarUrl = url;
                });
              },
            ),
            const SizedBox(height: 24),
            
            Container(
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
                children: [
                  _buildInfoTile(
                    icon: Icons.person_outline,
                    label: 'Фамилия',
                    value: widget.lastName,
                  ),
                  _buildDivider(),
                  _buildInfoTile(
                    icon: Icons.person_outline,
                    label: 'Имя',
                    value: widget.firstName,
                  ),
                  _buildDivider(),
                  _buildInfoTile(
                    icon: Icons.person_outline,
                    label: 'Отчество',
                    value: widget.patronymic.isEmpty ? 'Не указано' : widget.patronymic,
                  ),
                  _buildDivider(),
                  _buildInfoTile(
                    icon: Icons.location_on_outlined,
                    label: 'Страна',
                    value: widget.country,
                  ),
                  _buildDivider(),
                  _buildInfoTile(
                    icon: Icons.location_city_outlined,
                    label: 'Город',
                    value: widget.city,
                  ),
                  _buildDivider(),
                  _buildInfoTile(
                    icon: Icons.email_outlined,
                    label: 'Эл. почта',
                    value: widget.email,
                  ),
                  _buildDivider(),
                  _buildInfoTile(
                    icon: Icons.phone_android_outlined,
                    label: 'Телефон',
                    value: widget.phone,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Функция редактирования профиля в разработке'),
                      backgroundColor: Colors.orange,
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
                  'Редактировать профиль',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: Colors.blue[700]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey[200],
    );
  }
}