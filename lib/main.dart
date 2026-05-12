import 'package:flutter/material.dart';
import 'screens/search_screen.dart';

void main() => runApp(const WorldExplorerApp());

class WorldExplorerApp extends StatefulWidget {
  const WorldExplorerApp({super.key});

  @override
  State<WorldExplorerApp> createState() => _WorldExplorerAppState();
}

class _WorldExplorerAppState extends State<WorldExplorerApp> {
  bool _isDarkMode = false;
  bool _isCelsius = true;

  void _toggleTheme() => setState(() => _isDarkMode = !_isDarkMode);
  void _toggleUnits() => setState(() => _isCelsius = !_isCelsius);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WorldExplorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      ),
      home: SearchScreen(
        isDarkMode: _isDarkMode,
        isCelsius: _isCelsius,
        onThemeChanged: _toggleTheme,
        onUnitChanged: _toggleUnits,
      ),
    );
  }
}