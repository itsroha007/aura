import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  // Used when GPS is off or permission is denied
  static const fallbackCity = 'Gujrat';
  static const fallbackLat = 32.573;
  static const fallbackLon = 74.100;

  late final weather = _load();

  Future<(double, double, bool)> _position() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return (fallbackLat, fallbackLon, false);

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return (fallbackLat, fallbackLon, false);
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return (pos.latitude, pos.longitude, true);
    } catch (_) {
      return (fallbackLat, fallbackLon, false);
    }
  }

  Future<String> _cityName(double lat, double lon) async {
    try {
      final url = Uri.parse(
          'https://api.bigdatacloud.net/data/reverse-geocode-client'
          '?latitude=$lat&longitude=$lon&localityLanguage=en');
      final res = await http.get(url).timeout(const Duration(seconds: 8));
      final j = jsonDecode(res.body);
      final name = (j['city'] ?? j['locality'] ?? '') as String;
      return name.isEmpty ? 'Your location' : name;
    } catch (_) {
      return 'Your location';
    }
  }

  Future<(int, int, String)> _load() async {
    final (lat, lon, live) = await _position();

    final url = Uri.parse('https://api.open-meteo.com/v1/forecast'
        '?latitude=$lat&longitude=$lon&current=temperature_2m,weather_code');
    final res = await http.get(url).timeout(const Duration(seconds: 10));
    final now = jsonDecode(res.body)['current'];

    final city = live ? await _cityName(lat, lon) : fallbackCity;
    return (
      (now['temperature_2m'] as num).round(),
      (now['weather_code'] as num).toInt(),
      city,
    );
  }

  String _text(int code) {
    if (code == 0) return 'Clear';
    if (code <= 3) return 'Cloudy';
    if (code <= 48) return 'Fog';
    if (code >= 95) return 'Thunderstorm';
    if (code >= 71 && code <= 77) return 'Snow';
    return 'Rain';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(int, int, String)>(
      future: weather,
      builder: (context, snap) {
        final data = snap.data;
        return Card(
          color: const Color(0xFFEAF1FC),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const Icon(Icons.wb_cloudy_outlined,
                color: Color(0xFFEFA020), size: 40),
            title: Text(data == null ? '--°C' : '${data.$1}°C',
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w700)),
            subtitle: Text(data != null
                ? '${_text(data.$2)}, ${data.$3}'
                : snap.hasError
                    ? 'Weather could not load'
                    : 'Getting your location...'),
          ),
        );
      },
    );
  }
}