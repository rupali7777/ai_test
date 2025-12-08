import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/calculator_provider.dart';
import '../services/calculation_history_service.dart';
import '../widgets/calc_button.dart';
import '../widgets/calculator_display.dart';
import '../widgets/calculation_history_view.dart';

/// General/Basic Calculator Screen
class GeneralCalculatorScreen extends StatelessWidget {
  const GeneralCalculatorScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CalculatorProvider(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Plain Calculator'),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.history),
              onPressed: () => _showHistory(context),
              tooltip: 'History',
            ),
          ],
        ),
        body: Consumer<CalculatorProvider>(
          builder: (context, calculator, child) {
            return Column(
              children: [
                // Display
                CalculatorDisplay(
                  expression: calculator.expression,
                  result: calculator.result,
                ),
                const SizedBox(height: 8),
                // Buttons
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.0),
                    child: Column(
                      children: [
                        // Row 1: C, (), %, ⌫
                        _buildButtonRow(
                          context,
                          calculator,
                          [
                            _ButtonConfig('C', Colors.grey[400]!, Colors.black87),
                            _ButtonConfig('()', Colors.grey[400]!, Colors.black87),
                            _ButtonConfig('%', Colors.grey[400]!, Colors.black87),
                            _ButtonConfig('⌫', Colors.red[400]!, Colors.white),
                          ],
                        ),
                        // Row 2: x², √, 00, ÷
                        _buildButtonRow(
                          context,
                          calculator,
                          [
                            _ButtonConfig('x²', Colors.grey[300]!, Colors.black87),
                            _ButtonConfig('√', Colors.grey[300]!, Colors.black87),
                             _ButtonConfig('x^y', Colors.grey[300]!, Colors.black87),
                          
                            _ButtonConfig('÷', Colors.orange[600]!, Colors.white),
                          ],
                        ),
                        // Row 3: 7, 8, 9, ×
                        _buildButtonRow(
                          context,
                          calculator,
                          [
                            _ButtonConfig('7', Colors.grey[200]!, Colors.black87),
                            _ButtonConfig('8', Colors.grey[200]!, Colors.black87),
                            _ButtonConfig('9', Colors.grey[200]!, Colors.black87),
                            _ButtonConfig('×', Colors.orange[600]!, Colors.white),
                          ],
                        ),
                        // Row 4: 4, 5, 6, -
                        _buildButtonRow(
                          context,
                          calculator,
                          [
                            _ButtonConfig('4', Colors.grey[200]!, Colors.black87),
                            _ButtonConfig('5', Colors.grey[200]!, Colors.black87),
                            _ButtonConfig('6', Colors.grey[200]!, Colors.black87),
                            _ButtonConfig('-', Colors.orange[600]!, Colors.white),
                          ],
                        ),
                        // Row 5: 1, 2, 3, +
                        _buildButtonRow(
                          context,
                          calculator,
                          [
                            _ButtonConfig('1', Colors.grey[200]!, Colors.black87),
                            _ButtonConfig('2', Colors.grey[200]!, Colors.black87),
                            _ButtonConfig('3', Colors.grey[200]!, Colors.black87),
                            _ButtonConfig('+', Colors.orange[600]!, Colors.white),
                          ],
                        ),
                        // Row 6: 0, ., x^y, =
                        _buildButtonRow(
                          context,
                          calculator,
                          [
                            _ButtonConfig('0', Colors.grey[200]!, Colors.black87),
                            _ButtonConfig('.', Colors.grey[200]!, Colors.black87),
                             _ButtonConfig('00', Colors.grey[300]!, Colors.black87),
                            _ButtonConfig('=', Colors.green[600]!, Colors.white),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 2),
              ],
            );
          },
        ),
      ),
    );
  }

  static void _showHistory(BuildContext context) {
    // Get the providers before showing the modal
    final historyService = CalculationHistoryService();
    final calcProvider = Provider.of<CalculatorProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => ChangeNotifierProvider.value(
        value: historyService,
        child: DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (sheetContext, scrollController) => Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'History',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Consumer<CalculationHistoryService>(
                        builder: (ctx, service, child) {
                          return TextButton.icon(
                            onPressed: () {
                              showDialog(
                                context: bottomSheetContext,
                                builder: (dialogContext) => AlertDialog(
                                  title: const Text('Clear History'),
                                  content: const Text(
                                    'Are you sure you want to clear all calculation history?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(dialogContext),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        service.clearHistory();
                                        Navigator.pop(dialogContext);
                                      },
                                      child: const Text(
                                        'Clear',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            icon: const Icon(Icons.delete_outline, size: 20),
                            label: const Text('Clear'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: CalculationHistoryView(
                    onSelectExpression: (expression) {
                      calcProvider.loadExpression(expression);
                      Navigator.pop(bottomSheetContext);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButtonRow(
    BuildContext context,
    CalculatorProvider calculator,
    List<_ButtonConfig> buttons,
  ) {
    return Expanded(
      child: Row(
        children: buttons.map((config) {
          return CalcButton(
            label: config.label,
            backgroundColor: config.backgroundColor,
            textColor: config.textColor,
            onTap: () => calculator.onButtonPressed(config.label),
          );
        }).toList(),
      ),
    );
  }
}

/// Helper class for button configuration
class _ButtonConfig {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  _ButtonConfig(this.label, this.backgroundColor, this.textColor);
}
