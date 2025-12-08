/// Model for storing calculation history entries
class CalculationHistory {
  final String id;
  final String expression;
  final String result;
  final String? name;
  final DateTime timestamp;

  CalculationHistory({
    required this.id,
    required this.expression,
    required this.result,
    this.name,
    required this.timestamp,
  });

  /// Creates a copy with updated fields
  CalculationHistory copyWith({
    String? id,
    String? expression,
    String? result,
    String? name,
    DateTime? timestamp,
  }) {
    return CalculationHistory(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      result: result ?? this.result,
      name: name ?? this.name,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'expression': expression,
      'result': result,
      'name': name,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Creates from JSON
  factory CalculationHistory.fromJson(Map<String, dynamic> json) {
    return CalculationHistory(
      id: json['id'] as String,
      expression: json['expression'] as String,
      result: json['result'] as String,
      name: json['name'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  @override
  String toString() {
    return 'CalculationHistory(id: $id, expression: $expression, result: $result, name: $name, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CalculationHistory && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
