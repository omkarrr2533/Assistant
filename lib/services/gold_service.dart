import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/constants.dart';

class GoldService {
  static Future<Map<String, dynamic>> getGoldPrice() async {
    try {
      final response = await http.get(
        Uri.parse('https://www.goldapi.io/api/XAU/INR'),
        headers: {
          'x-access-token': Constants.goldApiKey,
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final pricePerGram = data['price_gram_24k'];
        if (pricePerGram != null) {
          final per10g = (pricePerGram * 10).toStringAsFixed(0);
          return {
            'success': true,
            'price': '₹$per10g/10g (24K)',
          };
        }
      }
      return {'success': false, 'error': 'Failed to fetch'};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
}