import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:developer' as developer;

import 'package:netyark/api_service/base_url.dart';
import 'package:netyark/api_service/token.dart';

class PaymentCallbackService {
  /// Handle Paystack checkout callback
  Future<Map<String, dynamic>> handlePaystackCallback({
    required String checkoutId,
    required String reference,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/guest/paystack/checkout/callback/')
          .replace(queryParameters: {
        'checkout_id': checkoutId,
        'trxref': reference,
        'reference': reference,
      });

      if (kDebugMode) {
        developer.log('Calling Paystack callback: $uri',
            name: 'PaymentCallbackService');
      }

      final request = http.Request('POST', uri);
      request.headers['Content-Type'] = 'application/json';
      request.headers['X-API-KEY'] = apiKey;
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (kDebugMode) {
        developer.log('Paystack callback response: $responseBody',
            name: 'PaymentCallbackService');
      }

      if (response.statusCode == 200) {
        final data = json.decode(responseBody);
        return {
          'success': true,
          'data': data,
          'message': 'Payment callback processed successfully'
        };
      } else {
        return {
          'success': false,
          'message':
              'Failed to process payment callback: ${response.reasonPhrase}',
          'statusCode': response.statusCode
        };
      }
    } catch (e) {
      if (kDebugMode) {
        developer.log('Error in handlePaystackCallback: $e',
            name: 'PaymentCallbackService');
      }
      return {
        'success': false,
        'message':
            'Unable to verify payment. Please try again or contact support.'
      };
    }
  }

  /// Get payment webhook details
  Future<Map<String, dynamic>> getPaymentWebhook({
    required String webhookId,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final uri = Uri.parse('$baseUrl/guest/payments/webhook/$webhookId');

      if (kDebugMode) {
        developer.log('Calling payment webhook: $uri',
            name: 'PaymentCallbackService');
      }

      final request = http.Request('GET', uri);
      request.headers.addAll(headers);

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (kDebugMode) {
        developer.log('Payment webhook response: $responseBody',
            name: 'PaymentCallbackService');
      }

      if (response.statusCode == 200) {
        final data = json.decode(responseBody);
        return {
          'success': true,
          'data': data,
          'message': 'Payment webhook retrieved successfully'
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to get payment webhook: ${response.reasonPhrase}',
          'statusCode': response.statusCode
        };
      }
    } catch (e) {
      if (kDebugMode) {
        developer.log('Error in getPaymentWebhook: $e',
            name: 'PaymentCallbackService');
      }
      return {
        'success': false,
        'message':
            'Unable to verify payment. Please try again or contact support.'
      };
    }
  }

  /// Process complete payment flow (callback + webhook)
  Future<Map<String, dynamic>> processPaymentCompletion({
    required String checkoutId,
    required String reference,
    required String webhookId,
  }) async {
    try {
      // First, handle the Paystack callback
      final callbackResult = await handlePaystackCallback(
        checkoutId: checkoutId,
        reference: reference,
      );

      if (!callbackResult['success']) {
        return callbackResult;
      }

      // Then, get the payment webhook details
      final webhookResult = await getPaymentWebhook(webhookId: webhookId);

      if (!webhookResult['success']) {
        return webhookResult;
      }

      // Return combined result
      return {
        'success': true,
        'message': 'Payment processed successfully',
        'callbackData': callbackResult['data'],
        'webhookData': webhookResult['data'],
      };
    } catch (e) {
      if (kDebugMode) {
        developer.log('Error in processPaymentCompletion: $e',
            name: 'PaymentCallbackService');
      }
      return {
        'success': false,
        'message': 'Unable to complete payment verification. Please try again.'
      };
    }
  }
}
