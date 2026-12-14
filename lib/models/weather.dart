class HourWeather {
  final String time;
  final double temp;
  final String icon;
  final int rainChance;

  HourWeather({
    required this.time,
    required this.temp,
    required this.icon,
    required this.rainChance,
  });
}

class Weather {
  final String city;
  final double temp;
  final double feelsLike;
  final double maxTemp;
  final double minTemp;
  final String condition;
  final String icon;
  final bool isDay;
  final int humidity;
  final double windKph;
  final int? aqi;
  final String localTime;
  final List<HourWeather> hours;

  Weather({
    required this.city,
    required this.temp,
    required this.feelsLike,
    required this.maxTemp,
    required this.minTemp,
    required this.condition,
    required this.icon,
    required this.isDay,
    required this.humidity,
    required this.windKph,
    required this.aqi,
    required this.localTime,
    required this.hours,
  });

  static String conditionText(int code) {
    if (code == 0) return 'Clear sky';
    if (code == 1) return 'Mainly clear';
    if (code == 2) return 'Partly cloudy';
    if (code == 3) return 'Overcast';
    if (code == 45 || code == 48) return 'Fog';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain showers';
    if (code == 85 || code == 86) return 'Snow showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Unknown';
  }

  static String conditionEmoji(int code, bool isDay) {
    if (code == 0 || code == 1) return isDay ? '☀️' : '🌙';
    if (code == 2) return isDay ? '⛅' : '☁️';
    if (code == 3) return '☁️';
    if (code == 45 || code == 48) return '🌫️';
    if (code >= 51 && code <= 57) return '🌦️';
    if (code >= 61 && code <= 67) return '🌧️';
    if (code >= 71 && code <= 77) return '❄️';
    if (code >= 80 && code <= 82) return '🌧️';
    if (code == 85 || code == 86) return '❄️';
    if (code >= 95) return '⛈️';
    return '🌡️';
  }

  static int? _aqiIndex(num? v) {
    if (v == null) return null;
    if (50 >= v) return 1;
    if (100 >= v) return 2;
    if (150 >= v) return 3;
    if (200 >= v) return 4;
    if (300 >= v) return 5;
    return 6;
  }

  factory Weather.fromOpenMeteo({
    required String city,
    required Map<String, dynamic> forecast,
    Map<String, dynamic>? air,
  }) {
    final cur = (forecast['current'] as Map<String, dynamic>?) ?? {};
    final hourly = (forecast['hourly'] as Map<String, dynamic>?) ?? {};
    final daily = (forecast['daily'] as Map<String, dynamic>?) ?? {};

    final isDay = (cur['is_day'] as num?) == 1;
    final code = (cur['weather_code'] as num?)?.toInt() ?? -1;
    final nowStr = (cur['time'] as String?) ?? '';
    final nowHour = nowStr.length >= 13 ? '${nowStr.substring(0, 13)}:00' : '';

    final times = (hourly['time'] as List?) ?? [];
    final temps = (hourly['temperature_2m'] as List?) ?? [];
    final codes = (hourly['weather_code'] as List?) ?? [];
    final rains = (hourly['precipitation_probability'] as List?) ?? [];

    final hours = <HourWeather>[];
    var i = 0;
    while (times.length > i) {
      final t = times[i] as String;
      final idx = i;
      i++;
      if (nowHour.isNotEmpty && 0 > t.compareTo(nowHour)) continue;
      if (idx >= temps.length) break;
      final hc =
      codes.length > idx ? (codes[idx] as num?)?.toInt() ?? -1 : -1;
      final hourNum = int.tryParse(t.substring(11, 13)) ?? 12;
      hours.add(HourWeather(
        time: t.substring(11, 16),
        temp: (temps[idx] as num?)?.toDouble() ?? 0,
        icon: conditionEmoji(hc, hourNum >= 6 && 18 > hourNum),
        rainChance:
        rains.length > idx ? (rains[idx] as num?)?.toInt() ?? 0 : 0,
      ));
      if (hours.length == 24) break;
    }

    final maxList = (daily['temperature_2m_max'] as List?) ?? [];
    final minList = (daily['temperature_2m_min'] as List?) ?? [];
    final airCur = (air?['current'] as Map<String, dynamic>?) ?? {};

    return Weather(
      city: city,
      temp: (cur['temperature_2m'] as num?)?.toDouble() ?? 0,
      feelsLike: (cur['apparent_temperature'] as num?)?.toDouble() ?? 0,
      maxTemp: maxList.isNotEmpty ? (maxList[0] as num?)?.toDouble() ?? 0 : 0,
      minTemp: minList.isNotEmpty ? (minList[0] as num?)?.toDouble() ?? 0 : 0,
      condition: conditionText(code),
      icon: conditionEmoji(code, isDay),
      isDay: isDay,
      humidity: (cur['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      windKph: (cur['wind_speed_10m'] as num?)?.toDouble() ?? 0,
      aqi: _aqiIndex(airCur['us_aqi'] as num?),
      localTime: nowStr.replaceFirst('T', ' '),
      hours: hours,
    );
  }
}