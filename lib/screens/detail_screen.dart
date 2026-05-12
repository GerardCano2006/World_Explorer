import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/country.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class DetailScreen extends StatefulWidget {
  final Country country;
  final bool isCelsius;

  const DetailScreen({super.key, required this.country, required this.isCelsius});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList('favorites') ?? [];
    setState(() => _isFavorite = favs.contains(widget.country.name));
  }

  Future<void> _toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favs = prefs.getStringList('favorites') ?? [];
    if (_isFavorite) {
      favs.remove(widget.country.name);
    } else {
      favs.add(widget.country.name);
    }
    await prefs.setStringList('favorites', favs);
    setState(() => _isFavorite = !_isFavorite);
  }

  String _formatTemp(double celsius) {
    if (widget.isCelsius) return "${celsius.toStringAsFixed(1)}°C";
    return "${(celsius * 9 / 5 + 32).toStringAsFixed(1)}°F";
  }

  @override
  Widget build(BuildContext context) {
    final weatherService = WeatherService();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.country.name),
        actions: [
          IconButton(
            icon: Icon(_isFavorite ? Icons.star : Icons.star_border, color: Colors.yellow),
            onPressed: _toggleFavorite,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Image.network(widget.country.flagUrl, height: 80),
            const SizedBox(height: 10),
            Text(widget.country.officialName, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const Divider(),
            FutureBuilder<Weather>(
              future: weatherService.fetchWeather(widget.country.latitude, widget.country.longitude),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CircularProgressIndicator();
                final w = snapshot.data!;
                return Column(
                  children: [
                    Text("Actual: ${_formatTemp(w.temperature)}", style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 20),
                    const Text("Previsió 7 dies", style: TextStyle(fontWeight: FontWeight.bold)),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: w.dailyDates.length,
                      itemBuilder: (context, i) => ListTile(
                        title: Text(w.dailyDates[i]),
                        trailing: Text("${_formatTemp(w.minTemps[i])} / ${_formatTemp(w.maxTemps[i])}"),
                      ),
                    )
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}