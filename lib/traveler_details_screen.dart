import 'package:flutter/material.dart';
import 'supabase_service.dart';

class TravelerDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> traveler;
  final String customerName;
  final String orderId;
  final String travelerId;

  const TravelerDetailsScreen({
    super.key,
    required this.traveler,
    required this.customerName,
    required this.orderId,
    required this.travelerId,
  });

  @override
  State<TravelerDetailsScreen> createState() => _TravelerDetailsScreenState();
}

class _TravelerDetailsScreenState extends State<TravelerDetailsScreen> {
  bool _isLoading = false;
  int _totalOrders = 0;
  double _averageRating = 0;
  bool _isLoadingRating = true;

  @override
  void initState() {
    super.initState();
    _loadRatingData();
  }

  Future<void> _loadRatingData() async {
    final supabaseService = SupabaseService();
    final rating = await supabaseService.getTravelerRating(widget.travelerId);
    final avgRating = await supabaseService.getAverageRating(widget.travelerId);

    if (mounted) {
      setState(() {
        _totalOrders = rating['totalOrders'] ?? 0;
        _averageRating = avgRating;
        _isLoadingRating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String arrivalDate = widget.traveler['arrival_date'] ?? '';
    if (arrivalDate.length == 10 && arrivalDate.contains('-')) {
      final parts = arrivalDate.split('-');
      arrivalDate = '${parts[2]}.${parts[1]}.${parts[0]}';
    }

    final String firstName = widget.traveler['first_name'] ?? '';
    final String lastName = widget.traveler['last_name'] ?? '';
    final String patronymic = widget.traveler['patronymic'] ?? '';
    final String fullName = '$lastName $firstName $patronymic'.trim();

    final String country = widget.traveler['country'] ?? 'Россия';
    final String city = widget.traveler['city'] ?? 'Москва';

    final String fromLocation = widget.traveler['from_location'] ?? '';
    final String toLocation = widget.traveler['to_location'] ?? '';
    final String? avatarUrl = widget.traveler['avatar_url'];

    final String fromCountry =
        fromLocation.split(',').isNotEmpty
            ? fromLocation.split(',')[0].trim()
            : 'Китай';
    final String fromCity =
        fromLocation.split(',').length > 1
            ? fromLocation.split(',')[1].trim()
            : 'Пекин';
    final String toCountry =
        toLocation.split(',').isNotEmpty
            ? toLocation.split(',')[0].trim()
            : 'Россия';
    final String toCity =
        toLocation.split(',').length > 1
            ? toLocation.split(',')[1].trim()
            : 'Москва';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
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
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              shape: BoxShape.circle,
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
                                      size: 50,
                                      color: Colors.grey[400],
                                    )
                                    : null,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$country, $city',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const Divider(height: 32),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: Colors.blue[400],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    fromCountry,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    fromCity,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward, color: Colors.grey),
                            Expanded(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: Colors.blue[400],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    toCountry,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    toCity,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            arrivalDate,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text(
                              'Удачно переданных\nзаказов:',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isLoadingRating
                                  ? '...'
                                  : _totalOrders.toString(),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const Text(
                              'Оценка\nпутешественника:',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: List.generate(5, (index) {
                                final starValue = index + 1;
                                final isFilled = _averageRating >= starValue;
                                final isHalfFilled =
                                    _averageRating > index &&
                                    _averageRating < starValue;

                                return Icon(
                                  isFilled
                                      ? Icons.star
                                      : (isHalfFilled
                                          ? Icons.star_half
                                          : Icons.star_border),
                                  size: 20,
                                  color:
                                      isFilled || isHalfFilled
                                          ? Colors.amber
                                          : Colors.grey[400],
                                );
                              }),
                            ),
                            if (!_isLoadingRating)
                              Text(
                                '${_averageRating.toStringAsFixed(1)} / 5.0',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _approveTraveler,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Одобрить путешественника',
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
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  void _approveTraveler() async {
    setState(() => _isLoading = true);

    final supabaseService = SupabaseService();
    final success = await supabaseService.selectTravelerForOrder(
      widget.orderId,
      widget.travelerId,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      _showWaitingForApprovalDialog();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ошибка, попробуйте позже'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showWaitingForApprovalDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.hourglass_empty,
                    size: 60,
                    color: Colors.orange[600],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Ждем подтверждения от путешественника',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Вы выбрали путешественника для выполнения заказа!\nМы отправили ваш запрос путешественнику,\nи ждем от него подтверждения',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Продолжить',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
