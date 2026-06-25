import 'package:flutter/material.dart';
import 'order_details_for_traveler_screen.dart';

class TravelerChoiceDialog extends StatelessWidget {
  final Map<String, dynamic> order;
  final String travelerId;

  const TravelerChoiceDialog({
    super.key,
    required this.order,
    required this.travelerId,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.celebration_outlined, size: 60, color: Colors.green[600]),
            ),
            const SizedBox(height: 16),
            const Text(
              'Поздравляю!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Покупатель ${order['customer_name']} выбрал вас для доставки его заказа!\nПосмотрите информацию о его заказе и примите решение.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderDetailsForTravelerScreen(
                        order: order,
                        travelerId: travelerId,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('К заказу'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}