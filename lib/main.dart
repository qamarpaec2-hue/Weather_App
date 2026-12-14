import 'package:flutter/material.dart';
import 'models/weather.dart';
import 'services/weather_service.dart';

void main() => runApp(const WeatherApp());

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      home: WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
final _service = WeatherService();
Weather? _weather;
bool _loading = true;
String? _error;

  @override
  void initState() {
    super.initState();
    _load('Islamabad');
  }

Future<void> _load(String city) async {
setState(() {
_loading = true;
_error = null;
});
try {
final w = await _service.fetchWeather(city);
setState(() => _weather = w);
} catch (e) {
setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
} finally {
setState(() => _loading = false);
}
}

Future<void> _askCity() async {
final c = TextEditingController();
final city = await showDialog<String>(
context: context,
builder: (ctx) => AlertDialog(
title: const Text('Search city'),
content: TextField(
controller: c,
autofocus: true,
decoration: const InputDecoration(hintText: 'e.g. Karachi'),
onSubmitted: (v) => Navigator.pop(ctx, v),
),
actions: [
TextButton(
onPressed: () => Navigator.pop(ctx),
child: const Text('Cancel')),
TextButton(
onPressed: () => Navigator.pop(ctx, c.text),
child: const Text('Search')),
],
),
);
if (city != null && city.trim().isNotEmpty) _load(city.trim());
}

List<Color> _colors(Weather? w) {
if (w == null) return const [Color(0xFF2E86DE), Color(0xFF87CEFA)];
final t = w.condition.toLowerCase();
if (!w.isDay) return const [Color(0xFF0F2027), Color(0xFF2C5364)];
if (t.contains('rain') || t.contains('drizzle') || t.contains('shower')) {
return const [Color(0xFF4B6C7C), Color(0xFF8FC1C4)];
}
if (t.contains('cloud') ||
t.contains('overcast') ||
t.contains('mist') ||
t.contains('fog')) {
return const [Color(0xFF6F8FA6), Color(0xFFB0C4D4)];
}
return const [Color(0xFF2E86DE), Color(0xFF87CEFA)];
}

String _aqiText(int? a) {
switch (a) {
case 1:
return 'Good';
case 2:
return 'Moderate';
case 3:
return 'Unhealthy for sensitive groups';
case 4:
return 'Unhealthy';
case 5:
return 'Very unhealthy';
case 6:
return 'Hazardous';
default:
return 'Not available';
}
}

Widget _card({required Widget child}) {
return Container(
width: double.infinity,
margin: const EdgeInsets.only(top: 16),
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color: Colors.white.withOpacity(0.18),
borderRadius: BorderRadius.circular(24),
),
child: child,
);
}

@override
Widget build(BuildContext context) {
return Container(
decoration: BoxDecoration(
gradient: LinearGradient(
begin: Alignment.topCenter,
end: Alignment.bottomCenter,
colors: _colors(_weather),
),
),
child: Scaffold(
backgroundColor: Colors.transparent,
body: SafeArea(child: _body()),
),
);
}

Widget _body() {
if (_loading) {
return const Center(
child: CircularProgressIndicator(color: Colors.white));
}
final w = _weather;
if (_error != null || w == null) {
return Center(
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
Text(_error ?? 'Something went wrong',
style: const TextStyle(color: Colors.white, fontSize: 18)),
TextButton(
onPressed: _askCity, child: const Text('Search another city')),
],
),
);
}

const white = TextStyle(color: Colors.white);

return RefreshIndicator(
onRefresh: () => _load(w.city),
child: ListView(
padding: const EdgeInsets.all(20),
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(w.city,
style: white.copyWith(
fontSize: 28, fontWeight: FontWeight.w600)),
IconButton(
icon: const Icon(Icons.search, color: Colors.white),
onPressed: _askCity,
),
],
),
Text('${w.temp.round()}°',
style: white.copyWith(fontSize: 96, fontWeight: FontWeight.w300)),
Row(
children: [
Text(w.icon, style: const TextStyle(fontSize: 32)),
const SizedBox(width: 6),
Text(w.condition, style: white.copyWith(fontSize: 22)),
],
),
const SizedBox(height: 8),
Text('↑${w.maxTemp.round()}° / ↓${w.minTemp.round()}°',
style: white.copyWith(fontSize: 15)),
Text('Feels like ${w.feelsLike.round()}°',
style: white.copyWith(fontSize: 15)),
Text(w.localTime, style: white.copyWith(fontSize: 15)),
_card(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('Hourly forecast',
style: white.copyWith(fontWeight: FontWeight.w600)),
const SizedBox(height: 12),
SizedBox(
height: 120,
child: ListView.builder(
scrollDirection: Axis.horizontal,
itemCount: w.hours.length,
itemBuilder: (context, i) {
final h = w.hours[i];
return Container(
width: 64,
alignment: Alignment.center,
child: Column(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(h.time, style: white.copyWith(fontSize: 12)),
Text(h.icon, style: const TextStyle(fontSize: 24)),
Text('${h.rainChance}%',
style: white.copyWith(fontSize: 12)),
Text('${h.temp.round()}°',
style: white.copyWith(fontSize: 16)),
],
),
);
},
),
),
],
),
),
_card(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('Air quality',
style: white.copyWith(fontWeight: FontWeight.w600)),
const SizedBox(height: 8),
Text(_aqiText(w.aqi), style: white.copyWith(fontSize: 18)),
if (w.aqi != null) ...[
const SizedBox(height: 10),
LinearProgressIndicator(
value: w.aqi! / 6,
minHeight: 8,
borderRadius: BorderRadius.circular(8),
backgroundColor: Colors.white24,
color: Colors.white,
),
],
],
),
),
  _card(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Column(children: [
          const Icon(Icons.water_drop, color: Colors.white),
          Text('${w.humidity}%', style: white.copyWith(fontSize: 18)),
          Text('Humidity', style: white),
        ]),
        Column(children: [
          const Icon(Icons.air, color: Colors.white),
          Text('${w.windKph.round()} km/h',
              style: white.copyWith(fontSize: 18)),
          Text('Wind', style: white),
        ]),
      ],
    ),
  ),
],
),
);
}
}