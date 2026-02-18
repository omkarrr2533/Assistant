import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static Future<Map<String, dynamic>> getCurrent() async {
    try {
      // Using wttr.in - FREE, No API key needed!
      final response = await http.get(
        Uri.parse('https://wttr.in/Mumbai?format=j1'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final current = data['current_condition'][0];
        final temp = current['temp_C'];
        final condition = current['weatherDesc'][0]['value'];
        final humidity = current['humidity'];
        final feelsLike = current['FeelsLikeC'];

        String emoji;
        final desc = condition.toString().toLowerCase();
        if (desc.contains('sun') || desc.contains('clear')) {
          emoji = '☀️';
        } else if (desc.contains('cloud') || desc.contains('overcast')) {
          emoji = '☁️';
        } else if (desc.contains('rain') || desc.contains('drizzle')) {
          emoji = '🌧️';
        } else if (desc.contains('thunder')) {
          emoji = '⛈️';
        } else if (desc.contains('snow')) {
          emoji = '❄️';
        } else if (desc.contains('fog') || desc.contains('mist') || desc.contains('haze')) {
          emoji = '🌫️';
        } else {
          emoji = '🌤️';
        }

        return {
          'success': true,
          'temp': temp,
          'feelsLike': feelsLike,
          'condition': condition,
          'humidity': humidity,
          'emoji': emoji,
          'city': 'Mumbai',
        };
      }
      return {'success': false, 'error': 'Failed to fetch'};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
}