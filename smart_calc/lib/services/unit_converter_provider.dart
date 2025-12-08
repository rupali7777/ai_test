import 'package:flutter/foundation.dart';
import '../models/unit_converter_models.dart';
import 'unit_converter_engine.dart';

class UnitConverterProvider extends ChangeNotifier {
  final UnitConverterEngine _engine = UnitConverterEngine();

  // Current mode
  ConverterMode _mode = ConverterMode.unit;

  // Unit conversion state
  UnitCategory _category = UnitCategory.length;
  double _inputValue = 1;
  String _fromUnit = 'meter';
  String _toUnit = 'kilometer';
  double? _unitResult;

  // Currency conversion state
  double _currencyAmount = 100;
  String _fromCurrency = 'USD';
  String _toCurrency = 'INR';
  double? _currencyResult;
  bool _isLoadingCurrency = false;
  String? _currencyError;

  // Tip calculator state
  double _billAmount = 1000;
  double _tipPercentage = 15;
  int _numberOfPeople = 1;
  Map<String, double>? _tipResult;

  // Getters
  ConverterMode get mode => _mode;
  UnitCategory get category => _category;
  double get inputValue => _inputValue;
  String get fromUnit => _fromUnit;
  String get toUnit => _toUnit;
  double? get unitResult => _unitResult;
  double get currencyAmount => _currencyAmount;
  String get fromCurrency => _fromCurrency;
  String get toCurrency => _toCurrency;
  double? get currencyResult => _currencyResult;
  bool get isLoadingCurrency => _isLoadingCurrency;
  String? get currencyError => _currencyError;
  double get billAmount => _billAmount;
  double get tipPercentage => _tipPercentage;
  int get numberOfPeople => _numberOfPeople;
  Map<String, double>? get tipResult => _tipResult;

  UnitCategoryConfig get currentCategoryConfig => UnitCategoryConfig.get(_category);

  // Mode switching
  void setMode(ConverterMode newMode) {
    _mode = newMode;
    notifyListeners();
  }

  // Unit conversion methods
  void setCategory(UnitCategory newCategory) {
    _category = newCategory;
    final config = UnitCategoryConfig.get(newCategory);
    _fromUnit = config.units.keys.first;
    _toUnit = config.units.keys.elementAt(1);
    _convertUnit();
  }

  void setInputValue(double value) {
    _inputValue = value;
    _convertUnit();
  }

  void setFromUnit(String unit) {
    _fromUnit = unit;
    _convertUnit();
  }

  void setToUnit(String unit) {
    _toUnit = unit;
    _convertUnit();
  }

  void swapUnits() {
    final temp = _fromUnit;
    _fromUnit = _toUnit;
    _toUnit = temp;
    _convertUnit();
  }

  void _convertUnit() {
    try {
      _unitResult = _engine.convertUnit(
        value: _inputValue,
        category: _category,
        fromUnit: _fromUnit,
        toUnit: _toUnit,
      );
    } catch (e) {
      _unitResult = null;
    }
    notifyListeners();
  }

  // Currency conversion methods
  void setCurrencyAmount(double amount) {
    _currencyAmount = amount;
    convertCurrency();
  }

  void setFromCurrency(String currency) {
    _fromCurrency = currency;
    convertCurrency();
  }

  void setToCurrency(String currency) {
    _toCurrency = currency;
    convertCurrency();
  }

  void swapCurrencies() {
    final temp = _fromCurrency;
    _fromCurrency = _toCurrency;
    _toCurrency = temp;
    convertCurrency();
  }

  Future<void> convertCurrency() async {
    _isLoadingCurrency = true;
    _currencyError = null;
    notifyListeners();

    try {
      _currencyResult = await _engine.convertCurrency(
        amount: _currencyAmount,
        fromCurrency: _fromCurrency,
        toCurrency: _toCurrency,
      );
    } catch (e) {
      _currencyError = e.toString();
      _currencyResult = null;
    } finally {
      _isLoadingCurrency = false;
      notifyListeners();
    }
  }

  // Tip calculator methods
  void setBillAmount(double amount) {
    _billAmount = amount;
    _calculateTip();
  }

  void setTipPercentage(double percentage) {
    _tipPercentage = percentage;
    _calculateTip();
  }

  void setNumberOfPeople(int people) {
    _numberOfPeople = people;
    _calculateTip();
  }

  void _calculateTip() {
    _tipResult = _engine.calculateTip(
      billAmount: _billAmount,
      tipPercentage: _tipPercentage,
      numberOfPeople: _numberOfPeople,
    );
    notifyListeners();
  }

  // Utility
  String formatNumber(double value) {
    return _engine.formatNumber(value);
  }

  // Initialize
  UnitConverterProvider() {
    _convertUnit();
    _calculateTip();
  }
}
