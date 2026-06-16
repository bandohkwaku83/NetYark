import 'package:netyark/api_service/api_client.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/model/billing_address.dart';

class BillingAddressService {
  Future<List<BillingAddress>> getBillingAddresses() async {
    final headers = await AuthService.getAuthHeaders();
    final result =
        await ApiClient.get('/guest/billing-address', headers: headers);

    if (result.isSuccess && result.data != null) {
      final data = result.data!;
      final addressesData = data['data']?['billing_addresses'] ??
          data['billing_addresses'] ??
          data['data'] ??
          [];
      final list = addressesData is List ? addressesData : [];
      return list
          .map((json) => BillingAddress.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    throw Exception(result.message.isNotEmpty
        ? result.message
        : 'Failed to load addresses');
  }

  Future<Map<String, dynamic>> editOrCreateBillingAddress({
    required String addressLine1,
    required String city,
    required String country,
    required String phone,
    String? addressLine2,
    String? fullName,
    bool? isDefault,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    final body = <String, dynamic>{
      'address_line1': addressLine1,
      'city': city,
      'country': country,
      'phone': phone,
    };
    if (addressLine2 != null) body['address_line2'] = addressLine2;
    if (fullName != null) body['full_name'] = fullName;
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

  Future<Map<String, dynamic>> removeBillingAddress(
      int billingAddressId) async {
    final headers = await AuthService.getAuthHeaders();
    final result = await ApiClient.post(
      '/guest/remove-billing-address',
      body: {'billing_address_id': billingAddressId},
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
}
