import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/calculation_history.dart';

/// Shared service for managing calculation history across the app
/// This can be used by any calculator component (general, scientific, etc.)
class CalculationHistoryService with ChangeNotifier {
  static final CalculationHistoryService _instance = CalculationHistoryService._internal();

  factory CalculationHistoryService() {
    return _instance;
  }

  CalculationHistoryService._internal() {
    _loadHistory();
  }

  final List<CalculationHistory> _history = [];
  static const String _storageKey = 'calculation_history';
  static const int _maxHistorySize = 100;

  List<CalculationHistory> get history => List.unmodifiable(_history);

  /// Adds a new calculation to history
  Future<void> addCalculation({
    required String expression,
    required String result,
    String? name,
  }) async {
    // Don't add if result is error or same as expression (no calculation)
    if (result == 'Error' || result == expression) return;

    final newEntry = CalculationHistory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      expression: expression,
      result: result,
      name: name,
      timestamp: DateTime.now(),
    );

    _history.insert(0, newEntry);

    // Limit history size
    if (_history.length > _maxHistorySize) {
      _history.removeRange(_maxHistorySize, _history.length);
    }

    await _saveHistory();
    notifyListeners();
  }

  /// Updates the name of a calculation
  Future<void> updateCalculationName(String id, String name) async {
    final index = _history.indexWhere((entry) => entry.id == id);
    if (index != -1) {
      _history[index] = _history[index].copyWith(name: name);
      await _saveHistory();
      notifyListeners();
    }
  }

  /// Removes a calculation from history
  Future<void> removeCalculation(String id) async {
    _history.removeWhere((entry) => entry.id == id);
    await _saveHistory();
    notifyListeners();
  }

  /// Clears all history
  Future<void> clearHistory() async {
    _history.clear();
    await _saveHistory();
    notifyListeners();
  }

  /// Gets saved calculations (those with names)
  List<CalculationHistory> get savedCalculations {
    return _history.where((entry) => entry.name != null && entry.name!.isNotEmpty).toList();
  }

  /// Gets recent calculations (all, including unnamed)
  List<CalculationHistory> get recentCalculations {
    return _history;
  }

  /// Loads history from persistent storage
  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? historyJson = prefs.getString(_storageKey);

      if (historyJson != null) {
        final List<dynamic> decoded = json.decode(historyJson);
        _history.clear();
        _history.addAll(
          decoded.map((item) => CalculationHistory.fromJson(item as Map<String, dynamic>)),
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading calculation history: $e');
    }
  }

  /// Saves history to persistent storage
  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String historyJson = json.encode(
        _history.map((entry) => entry.toJson()).toList(),
      );
      await prefs.setString(_storageKey, historyJson);
    } catch (e) {
      debugPrint('Error saving calculation history: $e');
    }
  }
}
