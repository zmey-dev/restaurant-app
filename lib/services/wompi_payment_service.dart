import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Wompi Payment Service for El Salvador
/// Handles OAuth authentication and 3DS payment transactions
class WompiPaymentService {
  // Wompi API credentials
  static const String _appId = '440dcdb5-14d3-4870-9214-0f8a7746e23b';
  static const String _apiSecret = '2eb910cb-5696-400c-8262-e66db686c3ad';

  // Wompi API endpoints
  static const String _authUrl = 'https://id.wompi.sv/connect/token';
  static const String _apiBaseUrl = 'https://api.wompi.sv';

  // Singleton pattern
  static final WompiPaymentService _instance = WompiPaymentService._internal();
  factory WompiPaymentService() => _instance;
  WompiPaymentService._internal();

  // Cached access token
  String? _accessToken;
  DateTime? _tokenExpiry;

  /// Get OAuth access token
  /// Caches the token until it expires
  Future<String> _getAccessToken() async {
    // Check if we have a valid cached token
    if (_accessToken != null && _tokenExpiry != null) {
      if (DateTime.now().isBefore(_tokenExpiry!.subtract(const Duration(minutes: 5)))) {
        return _accessToken!;
      }
    }

    try {
      final response = await http.post(
        Uri.parse(_authUrl),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'grant_type': 'client_credentials',
          'audience': 'wompi_api',
          'client_id': _appId,
          'client_secret': _apiSecret,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _accessToken = data['access_token'];
        final expiresIn = data['expires_in'] as int;
        _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn));

        debugPrint('Wompi: Access token obtained successfully');
        return _accessToken!;
      } else {
        debugPrint('Wompi Auth Error: ${response.statusCode} - ${response.body}');
        throw WompiException('Authentication failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Wompi Auth Exception: $e');
      throw WompiException('Failed to authenticate with Wompi: $e');
    }
  }

  /// Create a 3DS purchase transaction
  /// Returns a WompiTransactionResult with the 3DS URL for customer verification
  Future<WompiTransactionResult> createPurchaseTransaction({
    required String cardNumber,
    required String cvv,
    required int expiryMonth,
    required int expiryYear,
    required double amount,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String address,
    required String city,
    required String postalCode,
    String countryCode = 'SV', // El Salvador
    String regionCode = 'SV-SM', // San Miguel
    required String redirectUrl,
    String? webhookUrl,
    Map<String, String>? additionalData,
  }) async {
    try {
      final token = await _getAccessToken();

      // Build request body according to Wompi API spec
      final Map<String, dynamic> requestBody = {
        'tarjetaCreditoDebido': {
          'numeroTarjeta': cardNumber.replaceAll(' ', ''),
          'cvv': cvv,
          'mesVencimiento': expiryMonth,
          'anioVencimiento': expiryYear,
        },
        'monto': amount,
        'nombre': firstName,
        'apellido': lastName,
        'email': email,
        'telefono': phone,
        'direccion': address,
        'ciudad': city,
        'codigoPostal': postalCode,
        'idPais': countryCode,
        'idRegion': regionCode,
        'urlRedirect': redirectUrl,
      };

      // Add optional configuration
      final Map<String, dynamic> configuracion = {};
      if (webhookUrl != null) {
        configuracion['urlWebhook'] = webhookUrl;
      }
      configuracion['notificarTransaccionCliente'] = true;

      if (configuracion.isNotEmpty) {
        requestBody['configuracion'] = configuracion;
      }

      // Add additional data if provided
      if (additionalData != null && additionalData.isNotEmpty) {
        requestBody['datosAdicionales'] = additionalData.entries
            .map((e) => {'llave': e.key, 'valor': e.value})
            .toList();
      }

      debugPrint('Wompi: Creating 3DS transaction for amount: \$$amount');

      final response = await http.post(
        Uri.parse('$_apiBaseUrl/TransaccionCompra/3DS'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);

        debugPrint('Wompi: Transaction created successfully');
        debugPrint('Wompi Response: $data');

        return WompiTransactionResult(
          transactionId: data['idTransaccion'] ?? '',
          isReal: data['esReal'] ?? false,
          threeDsUrl: data['urlCompletarPago3Ds'] ?? '',
          amount: (data['monto'] ?? amount).toDouble(),
          success: true,
        );
      } else {
        debugPrint('Wompi Transaction Error: ${response.statusCode} - ${response.body}');

        String errorMessage = 'Transaction failed';
        try {
          final errorData = json.decode(response.body);
          errorMessage = errorData['message'] ?? errorData['error'] ?? errorMessage;
        } catch (_) {}

        return WompiTransactionResult(
          transactionId: '',
          isReal: false,
          threeDsUrl: '',
          amount: amount,
          success: false,
          errorMessage: errorMessage,
        );
      }
    } catch (e) {
      debugPrint('Wompi Transaction Exception: $e');
      return WompiTransactionResult(
        transactionId: '',
        isReal: false,
        threeDsUrl: '',
        amount: amount,
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Parse redirect URL parameters after 3DS verification
  /// Returns transaction status from URL query parameters
  static WompiRedirectResult parseRedirectUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final params = uri.queryParameters;

      return WompiRedirectResult(
        transactionId: params['idTransaccion'] ?? params['transactionId'] ?? '',
        status: params['estado'] ?? params['status'] ?? 'unknown',
        amount: double.tryParse(params['monto'] ?? '0') ?? 0,
        isSuccess: (params['estado'] ?? params['status'] ?? '').toLowerCase() == 'aprobada' ||
                   (params['estado'] ?? params['status'] ?? '').toLowerCase() == 'approved',
      );
    } catch (e) {
      debugPrint('Error parsing redirect URL: $e');
      return WompiRedirectResult(
        transactionId: '',
        status: 'error',
        amount: 0,
        isSuccess: false,
      );
    }
  }

  /// Clear cached token (useful for logout or refresh)
  void clearToken() {
    _accessToken = null;
    _tokenExpiry = null;
  }
}

/// Result of a Wompi transaction creation
class WompiTransactionResult {
  final String transactionId;
  final bool isReal;
  final String threeDsUrl;
  final double amount;
  final bool success;
  final String? errorMessage;

  WompiTransactionResult({
    required this.transactionId,
    required this.isReal,
    required this.threeDsUrl,
    required this.amount,
    required this.success,
    this.errorMessage,
  });

  @override
  String toString() {
    return 'WompiTransactionResult(id: $transactionId, success: $success, amount: $amount, 3dsUrl: $threeDsUrl)';
  }
}

/// Result from parsing redirect URL after 3DS verification
class WompiRedirectResult {
  final String transactionId;
  final String status;
  final double amount;
  final bool isSuccess;

  WompiRedirectResult({
    required this.transactionId,
    required this.status,
    required this.amount,
    required this.isSuccess,
  });

  @override
  String toString() {
    return 'WompiRedirectResult(id: $transactionId, status: $status, success: $isSuccess)';
  }
}

/// Custom exception for Wompi errors
class WompiException implements Exception {
  final String message;
  WompiException(this.message);

  @override
  String toString() => 'WompiException: $message';
}
