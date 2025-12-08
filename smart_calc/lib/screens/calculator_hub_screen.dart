import 'package:flutter/material.dart';
import '../models/calculator_type.dart';
import 'general_calculator_screen.dart';
import 'scientific_calculator_screen.dart';
import 'sip_calculator_screen.dart';
import 'interest_calculator_screen.dart';
import 'unit_converter_screen.dart';

/// Calculator Hub Screen - Main landing page showing all calculator types
class CalculatorHubScreen extends StatelessWidget {
  const CalculatorHubScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Calculator Hub'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.blue[700],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'Calculator Hub',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose your calculator type',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Settings Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Implement settings
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Settings coming soon!')),
                    );
                  },
                  icon: const Icon(Icons.settings),
                  label: const Text('Settings'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Calculator Type Cards
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildCalculatorCard(
                    context,
                    type: CalculatorType.general,
                    color: Colors.purple,
                  ),
                  _buildCalculatorCard(
                    context,
                    type: CalculatorType.sip,
                    color: Colors.green,
                  ),
                  _buildCalculatorCard(
                    context,
                    type: CalculatorType.earlyRetirement,
                    color: Colors.orange,
                  ),
                  _buildCalculatorCard(
                    context,
                    type: CalculatorType.interest,
                    color: Colors.red,
                  ),
                  _buildCalculatorCard(
                    context,
                    type: CalculatorType.scientific,
                    color: Colors.teal,
                  ),
                  _buildCalculatorCard(
                    context,
                    type: CalculatorType.unitConverter,
                    color: Colors.indigo,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculatorCard(
    BuildContext context, {
    required CalculatorType type,
    required MaterialColor color,
  }) {
    final bool isImplemented = type == CalculatorType.general ||
                                type == CalculatorType.scientific ||
                                type == CalculatorType.sip ||
                                type == CalculatorType.interest ||
                                type == CalculatorType.unitConverter;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: isImplemented
            ? () => _navigateToCalculator(context, type)
            : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${type.title} coming soon!'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color[400]!, color[600]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    type.icon,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      type.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              // Arrow icon
              Icon(
                isImplemented ? Icons.arrow_forward_ios : Icons.lock,
                color: Colors.white.withOpacity(0.8),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToCalculator(BuildContext context, CalculatorType type) {
    Widget? screen;

    switch (type) {
      case CalculatorType.general:
        screen = const GeneralCalculatorScreen();
        break;
      case CalculatorType.scientific:
        screen = const ScientificCalculatorScreen();
        break;
      case CalculatorType.interest:
        screen = const InterestCalculatorScreen();
        break;
      case CalculatorType.earlyRetirement:
        // TODO: Implement Early Retirement Calculator
        break;
      case CalculatorType.sip:
        screen = const SipCalculatorScreen();
        break;
      case CalculatorType.unitConverter:
        screen = const UnitConverterScreen();
        break;
    }

    if (screen != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen!),
      );
    }
  }
}
