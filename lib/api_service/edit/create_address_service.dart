import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';

class CreateAddressService {
  Future<Map<String, dynamic>> editOrCreateBillingAddress({
    required String fullName,
    required String addressLine1,
    String? addressLine2,
    required String city,
    required String country,
    required String phone,
    bool? isDefault,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    final body = <String, dynamic>{
      'address_line1': addressLine1,
      'city': city,
      'country': country,
      'phone': phone,
    };
    if (fullName.isNotEmpty) body['full_name'] = fullName;
    if (addressLine2 != null && addressLine2.isNotEmpty) {
      body['address_line2'] = addressLine2;
    }
    if (isDefault != null) body['is_default'] = isDefault;

    final result = await ApiClient.post(
      '/guest/edit-create-billing-address',
      body: body,
      headers: headers,
    );

    if (result.isSuccess) {
      return {'success': true, 'data': result.data};
    }
    return {
      'success': false,
      'error': result.data?['message'] ?? result.message,
      'statusCode': result.statusCode,
    };
  }

  static Future<Map<String, dynamic>> fetchSavedAddresses() async {
    final headers = await AuthService.getAuthHeaders();
    final result =
        await ApiClient.get('/guest/billing-address', headers: headers);

    if (result.isSuccess && result.data != null) {
      final data = result.data!;
      dynamic addressesData;
      if (data['data'] is Map && data['data']['billing_addresses'] != null) {
        addressesData = data['data']['billing_addresses'];
      } else if (data['data'] is List) {
        addressesData = data['data'];
      } else if (data['billing_addresses'] != null) {
        addressesData = data['billing_addresses'];
      } else {
        addressesData = data['data'] ?? [];
      }
      final list = addressesData is List ? addressesData : [];
      return {
        'success': true,
        'data': {'billing_addresses': list},
        'message': result.data?['message'] ?? 'Addresses fetched successfully',
      };
    }
    return {
      'success': false,
      'error': result.message,
      'statusCode': result.statusCode,
    };
  }

  static Future<Map<String, dynamic>> removeBillingAddress(
      int addressId) async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.post(
      '/guest/remove-billing-address',
      body: {'billing_address_id': addressId},
      headers: headers,
    );

    if (result.isSuccess) {
      return {
        'success': true,
        'data': result.data,
        'message': result.data?['message'] ?? 'Address removed successfully',
      };
    }
    return {
      'success': false,
      'error': result.data?['message'] ?? result.message,
      'statusCode': result.statusCode,
    };
  }
}
