import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart';

/// Currency conversion service
/// Uses ExchangeRate.host API for live currency rates
class CurrencyService {
  final AppConfig _config = AppConfig();

  // Cache for exchange rates (valid for 1 hour)
  Map<String, CurrencyRate>? _cachedRates;
  DateTime? _lastFetchTime;

  /// Get exchange rates for a base currency
  Future<Map<String, double>> getExchangeRates(String baseCurrency) async {
    try {
      // Check cache
      if (_cachedRates != null &&
          _lastFetchTime != null &&
          DateTime.now().difference(_lastFetchTime!).inHours < 1) {
        return _convertRatesToMap(_cachedRates!);
      }

      // Fetch fresh rates
      final response = await http.get(
        Uri.parse('${_config.exchangeRateBaseUrl}/latest?base=$baseCurrency'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _cachedRates = _parseRatesResponse(data);
        _lastFetchTime = DateTime.now();
        return _convertRatesToMap(_cachedRates!);
      } else {
        throw Exception('Failed to fetch exchange rates: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Currency conversion error: $e');
    }
  }

  /// Convert amount from one currency to another
  Future<double> convertCurrency({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
  }) async {
    if (fromCurrency == toCurrency) return amount;

    try {
      final rates = await getExchangeRates(fromCurrency);
      final rate = rates[toCurrency];

      if (rate == null) {
        throw Exception('Exchange rate not found for $toCurrency');
      }

      return amount * rate;
    } catch (e) {
      throw Exception('Failed to convert currency: $e');
    }
  }

  /// Get multiple currency conversions at once
  Future<Map<String, double>> convertToMultipleCurrencies({
    required double amount,
    required String fromCurrency,
    required List<String> toCurrencies,
  }) async {
    final conversions = <String, double>{};

    try {
      final rates = await getExchangeRates(fromCurrency);

      for (var currency in toCurrencies) {
        if (currency == fromCurrency) {
          conversions[currency] = amount;
        } else {
          final rate = rates[currency];
          if (rate != null) {
            conversions[currency] = amount * rate;
          }
        }
      }

      return conversions;
    } catch (e) {
      throw Exception('Failed to convert to multiple currencies: $e');
    }
  }

  /// Detect currency from text (e.g., $, €, £, ¥)
  String? detectCurrency(String text) {
    if (text.contains('\$') || text.contains('USD')) return 'USD';
    if (text.contains('€') || text.contains('EUR')) return 'EUR';
    if (text.contains('£') || text.contains('GBP')) return 'GBP';
    if (text.contains('¥') && text.contains('JPY')) return 'JPY';
    if (text.contains('¥') && text.contains('CNY')) return 'CNY';
    if (text.contains('₹') || text.contains('INR')) return 'INR';
    if (text.contains('₽') || text.contains('RUB')) return 'RUB';
    if (text.contains('R\$') || text.contains('BRL')) return 'BRL';
    return null;
  }

  /// Parse rates response
  Map<String, CurrencyRate> _parseRatesResponse(Map<String, dynamic> data) {
    final rates = data['rates'] as Map<String, dynamic>;
    final baseCurrency = data['base'] as String;
    final date = data['date'] as String;

    return rates.map((currency, rate) => MapEntry(
          currency,
          CurrencyRate(
            currency: currency,
            rate: (rate as num).toDouble(),
            baseCurrency: baseCurrency,
            date: DateTime.parse(date),
          ),
        ));
  }

  /// Convert rates map to simple double map
  Map<String, double> _convertRatesToMap(Map<String, CurrencyRate> rates) {
    return rates.map((currency, rate) => MapEntry(currency, rate.rate));
  }

  /// Get list of supported currencies
  static const List<String> supportedCurrencies = [
    'USD', // US Dollar
    'EUR', // Euro
    'GBP', // British Pound
    'JPY', // Japanese Yen
    'CNY', // Chinese Yuan
    'INR', // Indian Rupee
    'CAD', // Canadian Dollar
    'AUD', // Australian Dollar
    'CHF', // Swiss Franc
    'NZD', // New Zealand Dollar
    'SEK', // Swedish Krona
    'NOK', // Norwegian Krone
    'DKK', // Danish Krone
    'SGD', // Singapore Dollar
    'HKD', // Hong Kong Dollar
    'KRW', // South Korean Won
    'MXN', // Mexican Peso
    'BRL', // Brazilian Real
    'RUB', // Russian Ruble
    'ZAR', // South African Rand
  ];

  /// Get currency symbol
  static String getCurrencySymbol(String currencyCode) {
    switch (currencyCode) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'JPY':
      case 'CNY':
        return '¥';
      case 'INR':
        return '₹';
      case 'RUB':
        return '₽';
      case 'BRL':
        return 'R\$';
      default:
        return currencyCode;
    }
  }
}

/// Currency rate model
class CurrencyRate {
  final String currency;
  final double rate;
  final String baseCurrency;
  final DateTime date;

  CurrencyRate({
    required this.currency,
    required this.rate,
    required this.baseCurrency,
    required this.date,
  });
}
