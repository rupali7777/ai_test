/// Converter mode enumeration
enum ConverterMode {
  unit,
  currency,
  tip,
}

/// Unit category enumeration
enum UnitCategory {
  length,
  mass,
  temperature,
  speed,
  volume,
  area,
}

/// Unit definition
class UnitDefinition {
  final String name;
  final String symbol;
  final double? toBase;
  final double? fromBase;

  const UnitDefinition({
    required this.name,
    required this.symbol,
    this.toBase,
    this.fromBase,
  });
}

/// Unit category configuration
class UnitCategoryConfig {
  final UnitCategory category;
  final String name;
  final bool specialConversion;
  final Map<String, UnitDefinition> units;

  const UnitCategoryConfig({
    required this.category,
    required this.name,
    this.specialConversion = false,
    required this.units,
  });

  static const Map<UnitCategory, UnitCategoryConfig> configs = {
    UnitCategory.length: UnitCategoryConfig(
      category: UnitCategory.length,
      name: 'Length',
      units: {
        'meter': UnitDefinition(name: 'Meter', symbol: 'm', toBase: 1, fromBase: 1),
        'kilometer': UnitDefinition(name: 'Kilometer', symbol: 'km', toBase: 1000, fromBase: 0.001),
        'centimeter': UnitDefinition(name: 'Centimeter', symbol: 'cm', toBase: 0.01, fromBase: 100),
        'millimeter': UnitDefinition(name: 'Millimeter', symbol: 'mm', toBase: 0.001, fromBase: 1000),
        'mile': UnitDefinition(name: 'Mile', symbol: 'mi', toBase: 1609.344, fromBase: 0.000621371),
        'yard': UnitDefinition(name: 'Yard', symbol: 'yd', toBase: 0.9144, fromBase: 1.09361),
        'foot': UnitDefinition(name: 'Foot', symbol: 'ft', toBase: 0.3048, fromBase: 3.28084),
        'inch': UnitDefinition(name: 'Inch', symbol: 'in', toBase: 0.0254, fromBase: 39.3701),
      },
    ),
    UnitCategory.mass: UnitCategoryConfig(
      category: UnitCategory.mass,
      name: 'Mass',
      units: {
        'kilogram': UnitDefinition(name: 'Kilogram', symbol: 'kg', toBase: 1, fromBase: 1),
        'gram': UnitDefinition(name: 'Gram', symbol: 'g', toBase: 0.001, fromBase: 1000),
        'milligram': UnitDefinition(name: 'Milligram', symbol: 'mg', toBase: 0.000001, fromBase: 1000000),
        'ton': UnitDefinition(name: 'Metric Ton', symbol: 't', toBase: 1000, fromBase: 0.001),
        'pound': UnitDefinition(name: 'Pound', symbol: 'lb', toBase: 0.453592, fromBase: 2.20462),
        'ounce': UnitDefinition(name: 'Ounce', symbol: 'oz', toBase: 0.0283495, fromBase: 35.274),
      },
    ),
    UnitCategory.temperature: UnitCategoryConfig(
      category: UnitCategory.temperature,
      name: 'Temperature',
      specialConversion: true,
      units: {
        'celsius': UnitDefinition(name: 'Celsius', symbol: '°C'),
        'fahrenheit': UnitDefinition(name: 'Fahrenheit', symbol: '°F'),
        'kelvin': UnitDefinition(name: 'Kelvin', symbol: 'K'),
      },
    ),
    UnitCategory.speed: UnitCategoryConfig(
      category: UnitCategory.speed,
      name: 'Speed',
      units: {
        'meter_per_second': UnitDefinition(name: 'Meter per Second', symbol: 'm/s', toBase: 1, fromBase: 1),
        'kilometer_per_hour': UnitDefinition(name: 'Kilometer per Hour', symbol: 'km/h', toBase: 0.277778, fromBase: 3.6),
        'mile_per_hour': UnitDefinition(name: 'Mile per Hour', symbol: 'mph', toBase: 0.44704, fromBase: 2.23694),
        'knot': UnitDefinition(name: 'Knot', symbol: 'kn', toBase: 0.514444, fromBase: 1.94384),
      },
    ),
    UnitCategory.volume: UnitCategoryConfig(
      category: UnitCategory.volume,
      name: 'Volume',
      units: {
        'liter': UnitDefinition(name: 'Liter', symbol: 'L', toBase: 1, fromBase: 1),
        'milliliter': UnitDefinition(name: 'Milliliter', symbol: 'mL', toBase: 0.001, fromBase: 1000),
        'cubic_meter': UnitDefinition(name: 'Cubic Meter', symbol: 'm³', toBase: 1000, fromBase: 0.001),
        'gallon': UnitDefinition(name: 'Gallon (US)', symbol: 'gal', toBase: 3.78541, fromBase: 0.264172),
        'quart': UnitDefinition(name: 'Quart', symbol: 'qt', toBase: 0.946353, fromBase: 1.05669),
        'pint': UnitDefinition(name: 'Pint', symbol: 'pt', toBase: 0.473176, fromBase: 2.11338),
        'cup': UnitDefinition(name: 'Cup', symbol: 'cup', toBase: 0.24, fromBase: 4.16667),
      },
    ),
    UnitCategory.area: UnitCategoryConfig(
      category: UnitCategory.area,
      name: 'Area',
      units: {
        'square_meter': UnitDefinition(name: 'Square Meter', symbol: 'm²', toBase: 1, fromBase: 1),
        'square_kilometer': UnitDefinition(name: 'Square Kilometer', symbol: 'km²', toBase: 1000000, fromBase: 0.000001),
        'square_centimeter': UnitDefinition(name: 'Square Centimeter', symbol: 'cm²', toBase: 0.0001, fromBase: 10000),
        'hectare': UnitDefinition(name: 'Hectare', symbol: 'ha', toBase: 10000, fromBase: 0.0001),
        'acre': UnitDefinition(name: 'Acre', symbol: 'ac', toBase: 4046.86, fromBase: 0.000247105),
        'square_mile': UnitDefinition(name: 'Square Mile', symbol: 'mi²', toBase: 2589988.11, fromBase: 3.861e-7),
        'square_foot': UnitDefinition(name: 'Square Foot', symbol: 'ft²', toBase: 0.092903, fromBase: 10.7639),
      },
    ),
  };

  static UnitCategoryConfig get(UnitCategory category) => configs[category]!;
}

/// Tip preset
class TipPreset {
  final String emoji;
  final int percentage;
  final String label;

  const TipPreset({
    required this.emoji,
    required this.percentage,
    required this.label,
  });

  static const List<TipPreset> presets = [
    TipPreset(emoji: '😞', percentage: 5, label: 'Poor Service'),
    TipPreset(emoji: '😐', percentage: 10, label: 'Okay Service'),
    TipPreset(emoji: '😊', percentage: 15, label: 'Good Service'),
    TipPreset(emoji: '😃', percentage: 20, label: 'Great Service'),
    TipPreset(emoji: '🤩', percentage: 25, label: 'Excellent Service'),
  ];
}

/// Currency
class Currency {
  final String code;
  final String name;
  final String symbol;

  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
  });

  static const List<Currency> supported = [
    Currency(code: 'USD', name: 'US Dollar', symbol: '\$'),
    Currency(code: 'EUR', name: 'Euro', symbol: '€'),
    Currency(code: 'GBP', name: 'British Pound', symbol: '£'),
    Currency(code: 'INR', name: 'Indian Rupee', symbol: '₹'),
    Currency(code: 'JPY', name: 'Japanese Yen', symbol: '¥'),
    Currency(code: 'AUD', name: 'Australian Dollar', symbol: 'A\$'),
    Currency(code: 'CAD', name: 'Canadian Dollar', symbol: 'C\$'),
    Currency(code: 'CHF', name: 'Swiss Franc', symbol: 'CHF'),
    Currency(code: 'CNY', name: 'Chinese Yuan', symbol: '¥'),
  ];

  static Currency? findByCode(String code) {
    try {
      return supported.firstWhere((c) => c.code == code);
    } catch (e) {
      return null;
    }
  }
}
