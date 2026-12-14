import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  static const _timeout = Duration(seconds: 10);

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode == 429) {
      throw Exception('Too many requests, thori dair baad try karein');
    }
    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode})');
    }
    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) {
      throw Exception('Unexpected response');
    }
    return data;
  }

  Future<Weather> fetchWeather(String city) async {
    try {
      final geo = await _getJson(Uri.https(
        'geocoding-api.open-meteo.com',
        '/v1/search',
        {'name': city, 'count': '1', 'language': 'en'},
      ));
      final results = geo['results'] as List?;
      if (results == null || results.isEmpty) {
        throw Exception('City not found');
      }
      final place = results.first as Map<String, dynamic>;
      final lat = (place['latitude'] as num).toString();
      final lon = (place['longitude'] as num).toString();
      final name = (place['name'] as String?) ?? city;

      final forecast = await _getJson(Uri.https(
        'api.open-meteo.com',
        '/v1/forecast',
        {
          'latitude': lat,
          'longitude': lon,
          'current':
          'temperature_2m,apparent_temperature,relative_humidity_2m,is_day,weather_code,wind_speed_10m',
          'hourly': 'temperature_2m,weather_code,precipitation_probability',
          'daily': 'temperature_2m_max,temperature_2m_min',
          'timezone': 'auto',
          'forecast_days': '2',
        },
      ));

      Map<String, dynamic>? air;
      try {
        air = await _getJson(Uri.https(
          'air-quality-api.open-meteo.com',
          '/v1/air-quality',
          {
            'latitude': lat,
            'longitude': lon,
            'current': 'us_aqi',
            'timezone': 'auto',
          },
        ));
      } catch (_) {
        air = null;
      }

      return Weather.fromOpenMeteo(city: name, forecast: forecast, air: air);
    } on TimeoutException {
      throw Exception('Request time out ho gayi, dobara try karein');
    } on FormatException {
      throw Exception('Server ka jawab samajh nahi aaya');
    } on Exception {
      rethrow;
    } catch (_) {
      throw Exception('Internet connection check karein');
    }
  }
}