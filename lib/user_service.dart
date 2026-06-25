import 'package:supabase_flutter/supabase_flutter.dart';
import 'models/user_model.dart';

class UserService {
  final supabase = Supabase.instance.client;

  Future<bool> addUser(UserModel user) async {
    try {
      print('🔵 [addUser] Начало сохранения: ${user.email}');

      final response = await supabase.from('users').insert({
        'id': user.id,
        'email': user.email,
        'password': user.password,
        'last_name': user.lastName,
        'first_name': user.firstName,
        'patronymic': user.patronymic,
        'country': user.country,
        'city': user.city,
        'phone': user.phone,
        'role': 'traveler',
        'created_at': user.createdAt.toIso8601String(),
      });

      print('✅ [addUser] Успешно сохранён: ${user.email}');
      return true;
    } catch (e) {
      print('❌ [addUser] Ошибка: $e');
      return false;
    }
  }

  Future<LoginResult> checkLogin(String email, String password) async {
    try {
      final response =
          await supabase
              .from('users')
              .select()
              .eq('email', email)
              .eq('password', password)
              .maybeSingle();

      if (response != null) {
        final user = UserModel(
          id:
              response['id'] is String
                  ? int.parse(response['id'])
                  : response['id'],
          lastName: response['last_name'],
          firstName: response['first_name'],
          patronymic: response['patronymic'] ?? '',
          country: response['country'],
          city: response['city'],
          phone: response['phone'],
          email: response['email'],
          password: response['password'],
          createdAt: DateTime.parse(response['created_at']),
        );
        return LoginResult(success: true, user: user);
      }
      return LoginResult(
        success: false,
        errorMessage: 'Неверный адрес эл. почты или пароль',
      );
    } catch (e) {
      return LoginResult(
        success: false,
        errorMessage: 'Ошибка подключения к базе данных',
      );
    }
  }

  Future<void> loadSampleData() async {}
  Future<void> printAllUsers() async {
    final response = await supabase.from('users').select();
    print('📋 [printAllUsers] Всего пользователей: ${response.length}');
    for (var user in response) {
      print('   - ${user['email']}');
    }
  }

  Future<void> printDatabasePath() async {
    print('🌐 Данные хранятся в Supabase Cloud');
  }
}

class LoginResult {
  final bool success;
  final UserModel? user;
  final String? errorMessage;

  LoginResult({required this.success, this.user, this.errorMessage});
}
