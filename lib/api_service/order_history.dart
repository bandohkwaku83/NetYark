import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class OrderHistoryService {
  static Future<List<Map<String, dynamic>>> fetchOrderHistory() async {
    final headers = await AuthService.getAuthHeaders();
    final result =
        await ApiClient.get('/guest/order-history', headers: headers);

    if (result.isSuccess && result.data != null) {
      final data = result.data!;
      final orders = data['data'] ?? data;
      if (orders is! List) return [];

      return List<Map<String, dynamic>>.from(orders.map((order) {
        String? productImage;
        if (order['order_items'] != null &&
            order['order_items'] is List &&
            (order['order_items'] as List).isNotEmpty) {
          final firstItem = (order['order_items'] as List).first;
          if (firstItem is Map &&
              firstItem['product'] != null &&
              firstItem['product']['image'] != null) {
            productImage = firstItem['product']['image'] as String?;
          }
        }

        int itemsCount = 0;
        if (order['order_items'] != null && order['order_items'] is List) {
          itemsCount = (order['order_items'] as List).fold<int>(
            0,
            (sum, item) =>
                sum +
                ((item is Map && item['quantity'] != null)
                    ? item['quantity'] as int
                    : 0),
          );
        }

        return {
          'orderNumber': order['order_number'],
          'status': _mapStatus(order['order_status']?.toString()),
          'purchaseDate': order['order_date'],
          'items': itemsCount,
          'isDelivered':
              order['order_status']?.toString().toLowerCase() == 'delivered',
          'productImage': productImage,
          'totalAmount': order['total_amount'] ?? 0.0,
          'paymentMethod': order['payment_method'] ?? 'N/A',
          'deliveryMethod': order['delivery_method'] ?? 'N/A',
          'orderItems': order['order_items'] ?? [],
        };
      }));
    }
    throw Exception(
        result.message.isNotEmpty ? result.message : 'Failed to load orders');
  }

  static String _mapStatus(String? apiStatus) {
    switch (apiStatus?.toLowerCase()) {
      case 'delivered':
        return 'Delivered';
      case 'shipped':
        return 'In delivery';
      case 'pending':
        return 'Pending';
      case 'processing':
        return 'Processing';
      case 'cancelled':
        return 'Cancelled';
      default:
        return apiStatus ?? 'Unknown';
    }
  }
}
