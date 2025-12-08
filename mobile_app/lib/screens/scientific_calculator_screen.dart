import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/scientific_calculator_provider.dart';
import '../services/calculation_history_service.dart';
import '../widgets/calculation_history_view.dart';

class ScientificCalculatorScreen extends StatelessWidget {
  const ScientificCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ScientificCalculatorProvider(),
      child: const _ScientificCalculatorContent(),
    );
  }
}

class _ScientificCalculatorContent extends StatelessWidget {
  const _ScientificCalculatorContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scientific Calculator'),
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
        actions: [
          Consumer<ScientificCalculatorProvider>(
            builder: (context, provider, _) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  provider.angleMode,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              );
            },
          ),
          Consumer<ScientificCalculatorProvider>(
            builder: (context, provider, _) {
              if (provider.memory != null && provider.memory != 0) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  margin: const EdgeInsets.only(right: 8),
                  child: const Icon(Icons.memory, color: Colors.orange),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => _showHistory(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildDisplay(),
            const Divider(color: Colors.grey, height: 1),
            Expanded(
              child: _buildButtonGrid(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplay() {
    return Consumer<ScientificCalculatorProvider>(
      builder: (context, provider, _) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          color: Colors.grey[900],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Expression display
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Text(
                  provider.expression.isEmpty ? '0' : provider.expression,
                  style: TextStyle(
                    fontSize: 24,
                    color: Colors.grey[400],
                    fontFamily: 'Courier',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Result display
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Text(
                  provider.result,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'Courier',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildButtonGrid() {
    return Consumer<ScientificCalculatorProvider>(
      builder: (context, provider, _) {
        return Container(
          color: Colors.black,
          child: Column(
            children: [
              // Row 1: 2nd, MODE, Memory, Clear functions
              _buildButtonRow(context, [
                _CalcButton('2nd', color: provider.isSecondFunction ? Colors.orange : Colors.grey[800]!),
                _CalcButton('HYP', color: provider.isHyperbolic ? Colors.orange : Colors.grey[800]!),
                _CalcButton('MODE'),
                _CalcButton('MC'),
                _CalcButton('MR'),
                _CalcButton('M+'),
                _CalcButton('M-'),
                _CalcButton('MS'),
              ]),
              // Row 2: Functions
              _buildButtonRow(context, [
                _CalcButton('sin', textColor: Colors.lightBlue),
                _CalcButton('cos', textColor: Colors.lightBlue),
                _CalcButton('tan', textColor: Colors.lightBlue),
                _CalcButton('ln', textColor: Colors.lightGreen),
                _CalcButton('log', textColor: Colors.lightGreen),
                _CalcButton('!'),
                _CalcButton('('),
                _CalcButton(')'),
              ]),
              // Row 3: Powers and roots
              _buildButtonRow(context, [
                _CalcButton('x²'),
                _CalcButton('x³'),
                _CalcButton('xʸ'),
                _CalcButton('√'),
                _CalcButton('³√'),
                _CalcButton('eˣ'),
                _CalcButton('10ˣ'),
                _CalcButton('2ˣ'),
              ]),
              // Row 4: Special functions
              _buildButtonRow(context, [
                _CalcButton('abs'),
                _CalcButton('1/x'),
                _CalcButton('π', textColor: Colors.purple),
                _CalcButton('e', textColor: Colors.purple),
                _CalcButton('ANS', textColor: Colors.amber),
                _CalcButton('%'),
                _CalcButton('EXP'),
                _CalcButton('±'),
              ]),
              // Row 5: Numbers and operations (7-9)
              _buildButtonRow(context, [
                _CalcButton('C', color: Colors.red[700]!),
                _CalcButton('⌫', color: Colors.orange[700]!),
                _CalcButton('7', isNumber: true),
                _CalcButton('8', isNumber: true),
                _CalcButton('9', isNumber: true),
                _CalcButton('÷', color: Colors.orange),
                _CalcButton('^', color: Colors.orange),
                _CalcButton('|x|'),
              ]),
              // Row 6: Numbers and operations (4-6)
              _buildButtonRow(context, [
                _CalcButton('sin⁻¹', fontSize: 14, textColor: Colors.lightBlue),
                _CalcButton('cos⁻¹', fontSize: 14, textColor: Colors.lightBlue),
                _CalcButton('4', isNumber: true),
                _CalcButton('5', isNumber: true),
                _CalcButton('6', isNumber: true),
                _CalcButton('×', color: Colors.orange),
                _CalcButton('log₂', fontSize: 14, textColor: Colors.lightGreen),
                _CalcButton('sinh', fontSize: 14, textColor: Colors.cyan),
              ]),
              // Row 7: Numbers and operations (1-3)
              _buildButtonRow(context, [
                _CalcButton('tan⁻¹', fontSize: 14, textColor: Colors.lightBlue),
                _CalcButton('cosh', fontSize: 14, textColor: Colors.cyan),
                _CalcButton('1', isNumber: true),
                _CalcButton('2', isNumber: true),
                _CalcButton('3', isNumber: true),
                _CalcButton('−', color: Colors.orange),
                _CalcButton('tanh', fontSize: 14, textColor: Colors.cyan),
                _CalcButton('AC', color: Colors.red),
              ]),
              // Row 8: Bottom row (0, ., =, +)
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildButton(context, '0', isNumber: true),
                    ),
                    Expanded(
                      child: _buildButton(context, '.', isNumber: true),
                    ),
                    Expanded(
                      flex: 2,
                      child: _buildButton(context, '=', color: Colors.green),
                    ),
                    Expanded(
                      flex: 3,
                      child: _buildButton(context, '+', color: Colors.orange),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildButtonRow(BuildContext context, List<_CalcButton> buttons) {
    return Expanded(
      child: Row(
        children: buttons
            .map((btn) => Expanded(
                  child: _buildButton(
                    context,
                    btn.label,
                    color: btn.color,
                    textColor: btn.textColor,
                    isNumber: btn.isNumber,
                    fontSize: btn.fontSize,
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildButton(
    BuildContext context,
    String label, {
    Color? color,
    Color? textColor,
    bool isNumber = false,
    double? fontSize,
  }) {
    Color buttonColor = color ?? (isNumber ? Colors.grey[850]! : Colors.grey[800]!);
    Color buttonTextColor = textColor ?? Colors.white;

    return Consumer<ScientificCalculatorProvider>(
      builder: (context, provider, _) {
        return Container(
          margin: const EdgeInsets.all(2),
          child: Material(
            color: buttonColor,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => provider.onButtonPressed(label),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: fontSize ?? 18,
                    fontWeight: FontWeight.w500,
                    color: buttonTextColor,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showHistory(BuildContext context) {
    final provider = Provider.of<ScientificCalculatorProvider>(context, listen: false);
    final historyService = CalculationHistoryService();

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
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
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
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('Clear All'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: CalculationHistoryView(
                    onSelectExpression: (expression) {
                      provider.setExpression(expression);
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
}

class _CalcButton {
  final String label;
  final Color? color;
  final Color? textColor;
  final bool isNumber;
  final double? fontSize;

  _CalcButton(
    this.label, {
    this.color,
    this.textColor,
    this.isNumber = false,
    this.fontSize,
  });
}
