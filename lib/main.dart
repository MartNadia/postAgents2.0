import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'loading_screen.dart';
import 'user_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  print('🔵 [main] Инициализация Supabase...');
  
  try {
    await Supabase.initialize(
      url: 'https://yosexvklsntedionudrk.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inlvc2V4dmtsc250ZWRpb251ZHJrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODAwMTQ2ODgsImV4cCI6MjA5NTU5MDY4OH0.FTDgnkO2WRwc18LGucKDXhudvYU25jn9jAd5cRsGUec',
    );
    print('✅ [main] Supabase инициализирован');
  } catch (e) {
    print('❌ [main] Ошибка инициализации Supabase: $e');
  }
  
  try {
    final userService = UserService();
    await userService.printAllUsers();
  } catch (e) {
    print('❌ [main] Ошибка при получении пользователей: $e');
    print('⚠️ Продолжаем запуск приложения без загрузки пользователей');
  }
  
  print('🔵 Шаг 4: Запуск приложения');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Post Agents',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoadingScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}