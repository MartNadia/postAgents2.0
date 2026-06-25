import 'package:supabase_flutter/supabase_flutter.dart';
import 'models/user_model.dart';
import 'models/trip_model.dart';
import 'models/order_model.dart';
import 'dart:io';
import 'dart:typed_data';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient get client => Supabase.instance.client;

  Future<bool> registerUser(UserModel user) async {
    try {
      await client.from('users').insert({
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
      return true;
    } catch (e) {
      print('❌ Ошибка регистрации: $e');
      return false;
    }
  }

  Future<UserModel?> loginUser(String email, String password) async {
    try {
      final response =
          await client
              .from('users')
              .select()
              .eq('email', email)
              .eq('password', password)
              .maybeSingle();

      if (response != null) {
        return UserModel(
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
      }
      return null;
    } catch (e) {
      print('❌ Ошибка входа: $e');
      return null;
    }
  }

  Future<bool> createTrip(TripModel trip) async {
    try {
      await client.from('trips').insert({
        'user_id': trip.userId,
        'from_location': trip.fromLocation,
        'to_location': trip.toLocation,
        'arrival_date': trip.arrivalDate,
        'status': trip.status,
        'created_at': trip.createdAt.toIso8601String(),
      });
      return true;
    } catch (e) {
      print('❌ Ошибка сохранения путешествия: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getUserTrips(int userId) async {
    try {
      final response = await client
          .from('trips')
          .select()
          .eq('user_id', userId.toString())
          .order('created_at', ascending: false);
      return response;
    } catch (e) {
      print('❌ Ошибка загрузки путешествий: $e');
      return [];
    }
  }

  Future<bool> createOrder(OrderModel order) async {
    try {
      print('🔵 [createOrder] Начало сохранения заказа');
      print('   productName: ${order.productName}');
      print('   productImageUrl: ${order.productImageUrl}');

      await client.from('orders').insert({
        'id': order.id,
        'user_id': order.userId,
        'product_name': order.productName,
        'product_model': order.productModel,
        'quantity': order.quantity,
        'color': order.color,
        'purchase_location': order.purchaseLocation,
        'where_to_buy': order.whereToBuy,
        'product_price': order.productPrice,
        'product_currency': order.productCurrency,
        'delivery_country_city': order.deliveryCountryCity,
        'delivery_start_date': order.deliveryStartDate,
        'delivery_end_date': order.deliveryEndDate,
        'total_amount': order.totalAmount,
        'status': order.status,
        'created_at': order.createdAt.toIso8601String(),
        'product_image_url': order.productImageUrl,
      });

      print('✅ Заказ сохранён с product_image_url: ${order.productImageUrl}');
      return true;
    } catch (e) {
      print('❌ Ошибка сохранения заказа: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getAllActiveOrders() async {
    try {
      final response = await client
          .from('orders')
          .select('''
          *,
          customer:users!user_id (first_name, last_name, patronymic, country, city)
        ''')
          .eq('status', 'active')
          .order('created_at', ascending: false);

      final formatted =
          response.map((order) {
            final customer = order['customer'] as Map<String, dynamic>?;
            return {
              ...order,
              'customer_name':
                  customer != null
                      ? '${customer['last_name']} ${customer['first_name']} ${customer['patronymic'] ?? ''}'
                          .trim()
                      : 'Не указан',
              'customer_city':
                  customer != null
                      ? '${customer['country']}, ${customer['city']}'
                      : 'Не указан',
            };
          }).toList();

      return formatted;
    } catch (e) {
      print('❌ Ошибка загрузки заказов: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getAllTravelers() async {
    try {
      final response = await client
          .from('users')
          .select(
            'id, first_name, last_name, patronymic, country, city, phone, email, avatar_url',
          )
          .eq('role', 'traveler');

      final formatted =
          response.map((user) {
            return {...user, 'patronymic': user['patronymic'] ?? ''};
          }).toList();

      return formatted;
    } catch (e) {
      print('❌ Ошибка загрузки путешественников: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getUserOrders(int userId) async {
    try {
      final response = await client
          .from('orders')
          .select()
          .eq('user_id', userId.toString())
          .order('created_at', ascending: false);

      final formatted =
          response.map((order) {
            return {...order, 'traveler_name': null};
          }).toList();

      return formatted;
    } catch (e) {
      print('❌ Ошибка загрузки заказов: $e');
      return [];
    }
  }

  Future<bool> selectTravelerForOrder(String orderId, String travelerId) async {
    try {
      final orderResponse =
          await client.from('orders').select().eq('id', orderId).maybeSingle();

      if (orderResponse == null) {
        print('❌ Заказ не найден');
        return false;
      }

      final productPrice =
          (orderResponse['product_price'] as num?)?.toDouble() ?? 0;
      final serviceFee = productPrice * 0.03;
      final travelerReward = productPrice * 0.07;
      final totalAmount = productPrice + serviceFee + travelerReward;

      await client
          .from('orders')
          .update({
            'selected_traveler_id': travelerId,
            'status': 'waiting_traveler_confirmation',
            'total_amount': totalAmount,
          })
          .eq('id', orderId);

      print('✅ Путешественник выбран для заказа $orderId.');
      print('   Цена товара: $productPrice');
      print('   Сервисный сбор (3%): $serviceFee');
      print('   Вознаграждение (7%): $travelerReward');
      print('   Итоговая сумма: $totalAmount');
      return true;
    } catch (e) {
      print('❌ Ошибка выбора путешественника: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getOrdersWhereTravelerSelected(
    String travelerId,
  ) async {
    try {
      final response = await client
          .from('orders')
          .select('''
            *,
            customer:users!user_id (first_name, last_name, patronymic, country, city)
          ''')
          .eq('selected_traveler_id', travelerId)
          .eq('status', 'waiting_traveler_confirmation');

      final formatted =
          response.map((order) {
            final customer = order['customer'] as Map<String, dynamic>?;
            return {
              ...order,
              'customer_name':
                  customer != null
                      ? '${customer['last_name']} ${customer['first_name']} ${customer['patronymic'] ?? ''}'
                          .trim()
                      : 'Не указан',
              'customer_city':
                  customer != null
                      ? '${customer['country']}, ${customer['city']}'
                      : 'Не указан',
            };
          }).toList();

      return formatted;
    } catch (e) {
      print('❌ Ошибка загрузки выбранных заказов: $e');
      return [];
    }
  }

  Future<bool> acceptOrderByTraveler(String orderId, String travelerId) async {
    try {
      final orderResponse =
          await client.from('orders').select().eq('id', orderId).maybeSingle();

      if (orderResponse == null) {
        print('❌ Заказ не найден');
        return false;
      }

      final totalAmount = orderResponse['total_amount'] ?? 0;

      await client
          .from('orders')
          .update({
            'status': 'traveler_accepted',
            'selected_traveler_id': travelerId,
          })
          .eq('id', orderId);

      print(
        '✅ Путешественник $travelerId согласился на заказ $orderId. Итоговая сумма: $totalAmount',
      );
      return true;
    } catch (e) {
      print('❌ Ошибка подтверждения заказа: $e');
      return false;
    }
  }

  Future<bool> proposePriceByTraveler(
    String orderId,
    String travelerId,
    double price,
    String currency,
  ) async {
    try {
      final orderResponse =
          await client.from('orders').select().eq('id', orderId).maybeSingle();

      if (orderResponse == null) return false;

      final productPrice =
          (orderResponse['product_price'] as num?)?.toDouble() ?? 0;

      final serviceFee = productPrice * 0.03;

      final newTotalAmount = productPrice + serviceFee + price;

      await client
          .from('orders')
          .update({
            'proposed_price': price,
            'proposed_currency': currency,
            'status': 'waiting_customer_price_approval',
            'selected_traveler_id': travelerId,
            'total_amount': newTotalAmount,
            'product_price':
                productPrice, 
          })
          .eq('id', orderId);

      print(
        '✅ Путешественник $travelerId предложил цену $price $currency для заказа $orderId',
      );
      print('   Цена товара: $productPrice');
      print('   Сервисный сбор (3%): $serviceFee');
      print('   Предложенное вознаграждение: $price');
      print('   Новая итоговая сумма: $newTotalAmount');
      return true;
    } catch (e) {
      print('❌ Ошибка отправки предложения цены: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getOrderById(String orderId) async {
    try {
      final response =
          await client
              .from('orders')
              .select()
              .eq('id', int.parse(orderId))
              .maybeSingle();

      if (response == null) return null;

      Map<String, dynamic>? customerData;
      if (response['user_id'] != null) {
        customerData =
            await client
                .from('users')
                .select('first_name, last_name, patronymic, country, city')
                .eq('id', response['user_id'])
                .maybeSingle();
      }

      Map<String, dynamic>? travelerData;
      if (response['selected_traveler_id'] != null) {
        travelerData =
            await client
                .from('users')
                .select('first_name, last_name, patronymic, country, city')
                .eq('id', response['selected_traveler_id'])
                .maybeSingle();
      }

      return {
        ...response,
        'customer_name':
            customerData != null
                ? '${customerData['last_name']} ${customerData['first_name']} ${customerData['patronymic'] ?? ''}'
                    .trim()
                : 'Не указан',
        'customer_city':
            customerData != null
                ? '${customerData['country']}, ${customerData['city']}'
                : 'Не указан',
        'traveler_name':
            travelerData != null
                ? '${travelerData['last_name']} ${travelerData['first_name']} ${travelerData['patronymic'] ?? ''}'
                    .trim()
                : 'Не указан',
        'traveler_city':
            travelerData != null
                ? '${travelerData['country']}, ${travelerData['city']}'
                : 'Не указан',
      };
    } catch (e) {
      print('❌ Ошибка загрузки заказа: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getUserById(String userId) async {
    try {
      final response =
          await client
              .from('users')
              .select(
                'first_name, last_name, patronymic, country, city, phone, email',
              )
              .eq('id', userId)
              .maybeSingle();

      print('🔵 getUserById: userId=$userId');
      print('   country=${response?['country']}');
      print('   city=${response?['city']}');

      return response;
    } catch (e) {
      print('❌ Ошибка загрузки пользователя: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getOrdersByTraveler(
    String travelerId,
  ) async {
    try {
      final response = await client
          .from('orders')
          .select()
          .eq('selected_traveler_id', travelerId);
      return response;
    } catch (e) {
      print('❌ Ошибка загрузки заказов: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getOrdersWithPriceProposal(
    String customerId,
  ) async {
    try {
      final response = await client
          .from('orders')
          .select()
          .eq('user_id', customerId)
          .eq('status', 'waiting_customer_price_approval');

      final List<Map<String, dynamic>> formattedOrders = [];

      for (var order in response) {
        String travelerName = 'Не указан';
        String travelerCity = 'Не указан';

        if (order['selected_traveler_id'] != null &&
            order['selected_traveler_id'].isNotEmpty) {
          final travelerResponse =
              await client
                  .from('users')
                  .select('first_name, last_name, patronymic, country, city')
                  .eq('id', order['selected_traveler_id'])
                  .maybeSingle();

          if (travelerResponse != null) {
            travelerName =
                '${travelerResponse['last_name']} ${travelerResponse['first_name']} ${travelerResponse['patronymic'] ?? ''}'
                    .trim();
            travelerCity =
                '${travelerResponse['country']}, ${travelerResponse['city']}';
          }
        }

        formattedOrders.add({
          ...order,
          'traveler_name': travelerName,
          'traveler_city': travelerCity,
        });
      }

      return formattedOrders;
    } catch (e) {
      print('❌ Ошибка загрузки заказов с предложением цены: $e');
      return [];
    }
  }

  Future<bool> acceptPriceProposal(String orderId, String travelerId) async {
    try {
      final orderResponse =
          await client.from('orders').select().eq('id', orderId).maybeSingle();

      if (orderResponse == null) {
        print('❌ Заказ не найден');
        return false;
      }

      final proposedPrice =
          (orderResponse['proposed_price'] as num?)?.toDouble() ?? 0;
      final productPrice =
          (orderResponse['product_price'] as num?)?.toDouble() ?? 0;
      final serviceFee = productPrice * 0.03;
      final newTotalAmount = productPrice + serviceFee + proposedPrice;

      await client
          .from('orders')
          .update({
            'status': 'traveler_accepted',
            'selected_traveler_id': travelerId,
            'total_amount': newTotalAmount,
            'proposed_price': null, 
            'proposed_currency': null,
          })
          .eq('id', orderId);

      print('✅ Заказчик принял предложение цены.');
      print('   Цена товара: $productPrice');
      print('   Сервисный сбор (3%): $serviceFee');
      print('   Вознаграждение: $proposedPrice');
      print('   Итоговая сумма: $newTotalAmount');
      return true;
    } catch (e) {
      print('❌ Ошибка принятия предложения: $e');
      return false;
    }
  }

  Future<bool> rejectPriceProposal(String orderId) async {
    try {
      await client
          .from('orders')
          .update({
            'status': 'active',
            'selected_traveler_id': null,
            'proposed_price': null,
            'proposed_currency': null,
          })
          .eq('id', orderId);

      print('✅ Заказчик отклонил предложение цены для заказа $orderId');
      return true;
    } catch (e) {
      print('❌ Ошибка отклонения предложения: $e');
      return false;
    }
  }

  Future<bool> rejectOrderByTraveler(String orderId) async {
    try {
      await client
          .from('orders')
          .update({
            'status': 'active',
            'selected_traveler_id': null,
            'proposed_price': null,
            'proposed_currency': null,
          })
          .eq('id', orderId);

      print('✅ Путешественник отказался от заказа $orderId');
      return true;
    } catch (e) {
      print('❌ Ошибка отказа от заказа: $e');
      return false;
    }
  }

  Future<bool> travelerProposesOrder(String orderId, String travelerId) async {
    try {
      await client
          .from('orders')
          .update({
            'proposed_traveler_id': travelerId,
            'status': 'waiting_traveler_approval', 
          })
          .eq('id', orderId);

      print('✅ Путешественник предложил свои услуги для заказа $orderId');
      return true;
    } catch (e) {
      print('❌ Ошибка: $e');
      return false;
    }
  }

  Future<bool> acceptTravelerProposal(String orderId, String travelerId) async {
    try {
      final orderResponse =
          await client.from('orders').select().eq('id', orderId).maybeSingle();

      if (orderResponse == null) return false;

      final productPrice =
          (orderResponse['product_price'] as num?)?.toDouble() ?? 0;
      final defaultReward = productPrice * 0.10;
      final totalAmount = productPrice + defaultReward;

      await client
          .from('orders')
          .update({
            'status': 'traveler_accepted',
            'selected_traveler_id': travelerId,
            'total_amount': totalAmount,
            'proposed_traveler_id': null,
          })
          .eq('id', orderId);

      print(
        '✅ Заказчик принял предложение путешественника для заказа $orderId',
      );
      return true;
    } catch (e) {
      print('❌ Ошибка: $e');
      return false;
    }
  }

  Future<bool> rejectTravelerProposal(String orderId) async {
    try {
      await client
          .from('orders')
          .update({'status': 'active', 'proposed_traveler_id': null})
          .eq('id', orderId);

      print(
        '✅ Заказчик отклонил предложение путешественника для заказа $orderId',
      );
      return true;
    } catch (e) {
      print('❌ Ошибка: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getOrdersWithTravelerProposal(
    String customerId,
  ) async {
    try {
      final response = await client
          .from('orders')
          .select()
          .eq('user_id', customerId)
          .eq('status', 'waiting_traveler_approval');

      final List<Map<String, dynamic>> formattedOrders = [];

      for (var order in response) {
        String travelerName = 'Не указан';
        String travelerCity = 'Не указан';

        if (order['proposed_traveler_id'] != null &&
            order['proposed_traveler_id'].isNotEmpty) {
          final travelerResponse =
              await client
                  .from('users')
                  .select('first_name, last_name, patronymic, country, city')
                  .eq('id', order['proposed_traveler_id'])
                  .maybeSingle();

          if (travelerResponse != null) {
            travelerName =
                '${travelerResponse['last_name']} ${travelerResponse['first_name']} ${travelerResponse['patronymic'] ?? ''}'
                    .trim();
            travelerCity =
                '${travelerResponse['country']}, ${travelerResponse['city']}';
          }
        }

        formattedOrders.add({
          ...order,
          'traveler_name': travelerName,
          'traveler_city': travelerCity,
        });
      }

      return formattedOrders;
    } catch (e) {
      print('❌ Ошибка: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getTravelerTrackingOrders(
    String travelerId,
  ) async {
    try {
      final response = await client
          .from('orders')
          .select()
          .eq('selected_traveler_id', travelerId)
          .eq('status', 'traveler_accepted');
      return response;
    } catch (e) {
      print('❌ Ошибка загрузки заказов для трекинга: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getCustomerTrackingOrders(
    String customerId,
  ) async {
    try {
      final response = await client
          .from('orders')
          .select()
          .eq('user_id', customerId)
          .eq('status', 'traveler_accepted');
      return response;
    } catch (e) {
      print('❌ Ошибка загрузки заказов для трекинга: $e');
      return [];
    }
  }

  Future<bool> updateOrderStage(
    String orderId,
    String stage,
    bool value,
  ) async {
    try {
      await client.from('orders').update({stage: value}).eq('id', orderId);

      print('✅ Этап $stage обновлён для заказа $orderId');
      return true;
    } catch (e) {
      print('❌ Ошибка обновления этапа: $e');
      return false;
    }
  }

  Future<bool> updatePurchaseInfo(
    String orderId,
    String receiptUrl,
    double actualPrice,
    String currency,
  ) async {
    try {
      print('🔵 updatePurchaseInfo: orderId=$orderId');
      print('🔵 receiptUrl=$receiptUrl');
      print('🔵 actualPrice=$actualPrice');

      final orderResponse =
          await client.from('orders').select().eq('id', orderId).maybeSingle();

      if (orderResponse == null) return false;

      final newReward = actualPrice * 0.10;
      final newTotalAmount = actualPrice + newReward;

      final response = await client
          .from('orders')
          .update({
            'receipt_photo_url': receiptUrl,
            'actual_purchase_price': actualPrice,
            'actual_purchase_currency': currency,
            'product_price': actualPrice,
            'total_amount': newTotalAmount,
          })
          .eq('id', orderId);

      print('✅ Информация о покупке обновлена');
      print('   URL чека: $receiptUrl');
      return true;
    } catch (e) {
      print('❌ Ошибка: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getReceiptInfo(String orderId) async {
    try {
      final response =
          await client
              .from('orders')
              .select(
                'receipt_photo_url, actual_purchase_price, actual_purchase_currency',
              )
              .eq('id', orderId)
              .maybeSingle();
      return response;
    } catch (e) {
      print('❌ Ошибка загрузки информации о чеке: $e');
      return null;
    }
  }

  Future<bool> completeOrder(String orderId) async {
    try {
      await client
          .from('orders')
          .update({'status': 'completed'})
          .eq('id', orderId);

      print('✅ Заказ $orderId завершён');
      return true;
    } catch (e) {
      print('❌ Ошибка завершения заказа: $e');
      return false;
    }
  }

  Future<bool> sendMessage({
    required String orderId,
    required String senderId,
    required String receiverId,
    String? message,
    String? fileUrl,
    String? fileType,
  }) async {
    try {
      final messageId = DateTime.now().millisecondsSinceEpoch.toString();

      await client.from('messages').insert({
        'id': messageId,
        'order_id': int.parse(orderId),
        'sender_id': int.parse(senderId),
        'receiver_id': int.parse(receiverId),
        'message': message,
        'file_url': fileUrl,
        'file_type': fileType,
        'created_at': DateTime.now().toIso8601String(),
      });

      print('✅ Сообщение отправлено');
      return true;
    } catch (e) {
      print('❌ Ошибка отправки сообщения: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getMessages(String orderId) async {
    try {
      final response = await client
          .from('messages')
          .select()
          .eq('order_id', int.parse(orderId))
          .order('created_at', ascending: true);

      return response;
    } catch (e) {
      print('❌ Ошибка загрузки сообщений: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getUserActiveChats(int userId) async {
    try {
      final response = await client
          .from('orders')
          .select()
          .or('user_id.eq.$userId,selected_traveler_id.eq.$userId')
          .neq('status', 'completed')
          .neq('status', 'cancelled');

      final List<Map<String, dynamic>> formatted = [];

      for (var order in response) {
        final isCustomer = order['user_id'] == userId;
        final otherPersonId =
            isCustomer ? order['selected_traveler_id'] : order['user_id'];

        String otherPersonName = 'Не указан';

        if (otherPersonId != null) {
          final userResponse =
              await client
                  .from('users')
                  .select('first_name, last_name')
                  .eq('id', otherPersonId)
                  .maybeSingle();

          if (userResponse != null) {
            otherPersonName =
                '${userResponse['first_name']} ${userResponse['last_name']}';
          }
        }

        formatted.add({
          'id': order['id'],
          'product_name': order['product_name'],
          'status': order['status'],
          'other_person_name': otherPersonName,
        });
      }

      return formatted;
    } catch (e) {
      print('❌ Ошибка загрузки чатов: $e');
      return [];
    }
  }

  Stream<List<Map<String, dynamic>>> subscribeToMessages(String orderId) {
    return client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('order_id', int.parse(orderId))
        .order('created_at', ascending: true)
        .map((event) => event as List<Map<String, dynamic>>);
  }

  Future<bool> markMessageAsRead(String messageId) async {
    try {
      await client
          .from('messages')
          .update({'is_read': true})
          .eq('id', messageId);

      return true;
    } catch (e) {
      print('❌ Ошибка отметки сообщения как прочитанного: $e');
      return false;
    }
  }

  Future<String?> uploadImage({
    required String bucket,
    required String path,
    required File file,
  }) async {
    try {
      await client.storage.from(bucket).upload(path, file);
      final publicUrl = client.storage.from(bucket).getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      print('❌ Ошибка загрузки изображения: $e');
      return null;
    }
  }

  Future<String?> uploadImageWeb({
    required String bucket,
    required String path,
    required Uint8List bytes,
  }) async {
    try {
      await client.storage.from(bucket).uploadBinary(path, bytes);
      final publicUrl = client.storage.from(bucket).getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      print('❌ Ошибка загрузки изображения: $e');
      return null;
    }
  }

  Future<bool> updateUserAvatar(String userId, String avatarUrl) async {
    try {
      await client
          .from('users')
          .update({'avatar_url': avatarUrl})
          .eq('id', int.parse(userId));

      print('✅ Аватар обновлён для пользователя $userId');
      return true;
    } catch (e) {
      print('❌ Ошибка обновления аватара: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getUserWithAvatar(String userId) async {
    try {
      final response =
          await client
              .from('users')
              .select('avatar_url')
              .eq('id', int.parse(userId))
              .maybeSingle();
      return response;
    } catch (e) {
      print('❌ Ошибка загрузки аватара: $e');
      return null;
    }
  }

  Future<bool> confirmPaymentByCustomer(String orderId) async {
    try {
      await client
          .from('orders')
          .update({
            'payment_status': 'waiting_traveler_confirmation',
            'status': 'waiting_traveler_payment_confirmation',
          })
          .eq('id', orderId);

      print('✅ Заказчик подтвердил оплату для заказа $orderId');
      return true;
    } catch (e) {
      print('❌ Ошибка: $e');
      return false;
    }
  }

  Future<bool> confirmPaymentByTraveler(String orderId) async {
    try {
      await client
          .from('orders')
          .update({
            'payment_status': 'completed',
            'status': 'completed',
            'traveler_confirmed': true,
          })
          .eq('id', orderId);

      print('✅ Путешественник подтвердил получение оплаты для заказа $orderId');
      return true;
    } catch (e) {
      print('❌ Ошибка: $e');
      return false;
    }
  }

  Future<bool> rejectPaymentByTraveler(String orderId) async {
    try {
      await client
          .from('orders')
          .update({
            'payment_status': 'payment_pending',
            'status': 'active',
            'selected_traveler_id': null,
            'traveler_confirmed': false,
          })
          .eq('id', orderId);

      print('✅ Путешественник не получил оплату для заказа $orderId');
      return true;
    } catch (e) {
      print('❌ Ошибка: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>>
  getOrdersWaitingForTravelerPaymentConfirmation(String travelerId) async {
    try {
      final response = await client
          .from('orders')
          .select('''
          *,
          customer:users!user_id (first_name, last_name, patronymic, country, city)
        ''')
          .eq('selected_traveler_id', travelerId)
          .eq('status', 'waiting_traveler_payment_confirmation');

      final formatted =
          response.map((order) {
            final customer = order['customer'] as Map<String, dynamic>?;
            return {
              ...order,
              'customer_name':
                  customer != null
                      ? '${customer['last_name']} ${customer['first_name']} ${customer['patronymic'] ?? ''}'
                          .trim()
                      : 'Не указан',
              'customer_city':
                  customer != null
                      ? '${customer['country']}, ${customer['city']}'
                      : 'Не указан',
            };
          }).toList();

      return formatted;
    } catch (e) {
      print('❌ Ошибка загрузки заказов для подтверждения оплаты: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getTravelerRating(String travelerId) async {
    try {
      final response =
          await client
              .from('users')
              .select('total_orders, total_rating, rating_count')
              .eq('id', int.parse(travelerId))
              .maybeSingle();

      if (response != null) {
        return {
          'totalOrders': response['total_orders'] ?? 0,
          'totalRating': response['total_rating'] ?? 0,
          'ratingCount': response['rating_count'] ?? 0,
        };
      }
      return {'totalOrders': 0, 'totalRating': 0, 'ratingCount': 0};
    } catch (e) {
      print('❌ Ошибка загрузки рейтинга: $e');
      return {'totalOrders': 0, 'totalRating': 0, 'ratingCount': 0};
    }
  }

  Future<bool> updateTravelerRating(String travelerId, int rating) async {
    try {
      final current = await getTravelerRating(travelerId);

      final newTotalRating = (current['totalRating'] ?? 0) + rating;
      final newRatingCount = (current['ratingCount'] ?? 0) + 1;
      final newTotalOrders = (current['totalOrders'] ?? 0) + 1;

      await client
          .from('users')
          .update({
            'total_orders': newTotalOrders,
            'total_rating': newTotalRating,
            'rating_count': newRatingCount,
          })
          .eq('id', int.parse(travelerId));

      print('✅ Рейтинг обновлён для путешественника $travelerId');
      return true;
    } catch (e) {
      print('❌ Ошибка обновления рейтинга: $e');
      return false;
    }
  }
  
  Future<double> getAverageRating(String travelerId) async {
    final data = await getTravelerRating(travelerId);
    final ratingCount = data['ratingCount'] ?? 0;
    final totalRating = data['totalRating'] ?? 0;

    if (ratingCount == 0) return 0;
    return totalRating / ratingCount;
  }
}
