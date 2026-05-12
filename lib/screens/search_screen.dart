import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:io';
import '../services/countries_service.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final bool isDarkMode;
  final bool isCelsius;
  final VoidCallback onThemeChanged;
  final VoidCallback onUnitChanged;

  const SearchScreen({
    super.key,
    required this.isDarkMode,
    required this.isCelsius,
    required this.onThemeChanged,
    required this.onUnitChanged,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final CountriesService _countriesService = CountriesService();
  bool _isLoading = false;
  List<String> _history = [];
  List<String> _favorites = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _history = prefs.getStringList('history') ?? [];
      _favorites = prefs.getStringList('favorites') ?? [];
    });
  }

  void _search(String query) async {
    if (query.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final country = await _countriesService.fetchCountryByName(query);
      if (country != null) {
        _saveHistory(country.name);
        if (!mounted) return;
        Navigator.push(context, MaterialPageRoute(
            builder: (context) => DetailScreen(country: country, isCelsius: widget.isCelsius)
        )).then((_) => _loadData()); // Recarregar favorits en tornar
      } else {
        _showError("País no trobat (404)");
      }
    } catch (e) {
      _showError("Error de connexió");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveHistory(String name) async {
    if (!_history.contains(name)) {
      _history.insert(0, name);
      if (_history.length > 5) _history.removeLast();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('history', _history);
      setState(() {});
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WorldExplorer 🌍'),
        actions: [
          IconButton(icon: Icon(widget.isCelsius ? Icons.thermostat : Icons.ac_unit), onPressed: widget.onUnitChanged),
          IconButton(icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode), onPressed: widget.onThemeChanged),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Cerca un país (ex: Japan)',
                suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: () => _search(_controller.text)),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: _search,
            ),
            const SizedBox(height: 20),
            if (_isLoading) const Center(child: CircularProgressIndicator()),

            if (_favorites.isNotEmpty) ...[
              const Text("⭐ Favorits", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Wrap(spacing: 8, children: _favorites.map((f) => ActionChip(label: Text(f), onPressed: () => _search(f))).toList()),
              const SizedBox(height: 20),
            ],

            const Text("🕒 Recents", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Wrap(spacing: 8, children: _history.map((h) => ActionChip(label: Text(h), onPressed: () => _search(h))).toList()),
          ],
        ),
      ),
    );
  }
}