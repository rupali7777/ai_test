import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/loan_calculator_models.dart';
import '../services/loan_calculator_provider.dart';
import '../services/loan_calculator_engine.dart';

class InterestCalculatorScreen extends StatelessWidget {
  const InterestCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoanCalculatorProvider()..calculate(),
      child: const _InterestCalculatorContent(),
    );
  }
}

class _InterestCalculatorContent extends StatelessWidget {
  const _InterestCalculatorContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Interest Calculator'),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<LoanCalculatorProvider>(context, listen: false).reset();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildLoanTypeSelector(),
            _buildInputsSection(),
            _buildResultsSection(),
            _buildSuggestionsSection(),
            _buildPaymentScheduleSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoanTypeSelector() {
    return Consumer<LoanCalculatorProvider>(
      builder: (context, provider, _) {
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[700],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.category, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Select Loan Type',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: LoanType.values.map((type) {
                    final config = LoanTypeConfig.get(type);
                    final isSelected = provider.loanType == type;

                    return InkWell(
                      onTap: () => provider.setLoanType(type),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.red[50] : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? Colors.red[700]! : Colors.grey[300]!,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getLoanIcon(type),
                              size: 32,
                              color: isSelected ? Colors.red[700] : Colors.grey[600],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              config.name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? Colors.red[700] : Colors.grey[800],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              config.interestRange,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  provider.currentLoanConfig.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _getLoanIcon(LoanType type) {
    switch (type) {
      case LoanType.home:
        return Icons.home;
      case LoanType.car:
        return Icons.directions_car;
      case LoanType.personal:
        return Icons.person;
      case LoanType.creditCard:
        return Icons.credit_card;
    }
  }

  Widget _buildInputsSection() {
    return Consumer<LoanCalculatorProvider>(
      builder: (context, provider, _) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[700],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.tune, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Loan Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildSliderInput(
                      label: 'Loan Amount',
                      value: provider.loanAmount,
                      min: 10000,
                      max: 10000000,
                      divisions: 999,
                      unit: '₹',
                      onChanged: provider.setLoanAmount,
                    ),
                    if (provider.currentLoanConfig.requiresDownPayment)
                      _buildSliderInput(
                        label: 'Down Payment',
                        value: provider.downPayment,
                        min: 0,
                        max: provider.loanAmount * 0.5,
                        divisions: 100,
                        unit: '₹',
                        onChanged: provider.setDownPayment,
                      ),
                    _buildSliderInput(
                      label: 'Interest Rate',
                      value: provider.interestRate,
                      min: 0.1,
                      max: 50,
                      divisions: 499,
                      unit: '% p.a.',
                      onChanged: provider.setInterestRate,
                    ),
                    _buildSliderInput(
                      label: 'Tenure',
                      value: provider.tenure.toDouble(),
                      min: 1,
                      max: 360,
                      divisions: 359,
                      unit: 'months',
                      onChanged: (value) => provider.setTenure(value.toInt()),
                      displayTransform: (value) => '${value.toInt()} (${(value / 12).toStringAsFixed(1)} yrs)',
                    ),
                    const SizedBox(height: 16),
                    ExpansionTile(
                      title: const Text(
                        'Advanced Options',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      children: [
                        _buildSliderInput(
                          label: 'Processing Fee',
                          value: provider.processingFee,
                          min: 0,
                          max: 5,
                          divisions: 50,
                          unit: '%',
                          onChanged: provider.setProcessingFee,
                        ),
                        _buildSliderInput(
                          label: 'Additional Monthly Payment',
                          value: provider.additionalPayment,
                          min: 0,
                          max: 50000,
                          divisions: 100,
                          unit: '₹',
                          onChanged: provider.setAdditionalPayment,
                        ),
                      ],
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

  Widget _buildSliderInput({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String unit,
    required Function(double) onChanged,
    String Function(double)? displayTransform,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              displayTransform != null
                  ? displayTransform(value)
                  : '${_formatValue(value)} $unit',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue[700],
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: Colors.blue[700],
          onChanged: onChanged,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildResultsSection() {
    return Consumer<LoanCalculatorProvider>(
      builder: (context, provider, _) {
        final results = provider.results;
        if (results == null) return const SizedBox.shrink();

        final engine = LoanCalculatorEngine();

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green[700],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.calculate, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Loan Summary',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildResultCard(
                      icon: Icons.payments,
                      label: 'Monthly EMI',
                      value: engine.formatCurrency(results.emi),
                      color: Colors.blue,
                    ),
                    _buildResultCard(
                      icon: Icons.trending_up,
                      label: 'Total Interest',
                      value: engine.formatCurrency(results.totalInterest),
                      color: Colors.red,
                    ),
                    _buildResultCard(
                      icon: Icons.account_balance_wallet,
                      label: 'Total Cost',
                      value: engine.formatCurrency(results.totalCost),
                      color: Colors.purple,
                    ),
                    _buildResultCard(
                      icon: Icons.money_off,
                      label: 'Total Additional Costs',
                      value: engine.formatCurrency(results.financialLoss),
                      color: Colors.orange,
                    ),
                    if (results.interestSaved > 0)
                      _buildResultCard(
                        icon: Icons.savings,
                        label: 'Interest Saved',
                        value: engine.formatCurrency(results.interestSaved),
                        color: Colors.green,
                      ),
                    _buildTenureInfo(results.actualTenure),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResultCard({
    required IconData icon,
    required String label,
    required String value,
    required MaterialColor color,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color[100],
          child: Icon(icon, color: color[700]),
        ),
        title: Text(
          label,
          style: const TextStyle(fontSize: 14),
        ),
        trailing: Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color[700],
          ),
        ),
      ),
    );
  }

  Widget _buildTenureInfo(int actualTenure) {
    return Card(
      color: Colors.blue[50],
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: Icon(Icons.timer, color: Colors.blue[700]),
        title: const Text('Loan Duration'),
        trailing: Text(
          '$actualTenure months (${(actualTenure / 12).toStringAsFixed(1)} yrs)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.blue[700],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionsSection() {
    return Consumer<LoanCalculatorProvider>(
      builder: (context, provider, _) {
        final results = provider.results;
        if (results == null || results.suggestions.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber[700],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lightbulb, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Smart Suggestions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: results.suggestions.map((suggestion) {
                    return Card(
                      color: Colors.amber[50],
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(Icons.tips_and_updates, color: Colors.amber[700]),
                        title: Text(
                          suggestion,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentScheduleSection() {
    return Consumer<LoanCalculatorProvider>(
      builder: (context, provider, _) {
        final results = provider.results;
        if (results == null || results.paymentSchedule.isEmpty) {
          return const SizedBox.shrink();
        }

        final engine = LoanCalculatorEngine();

        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.teal[700],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.table_chart, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Payment Schedule',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(Colors.grey[100]),
                  columns: const [
                    DataColumn(label: Text('Month', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('EMI', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Principal', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Interest', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Balance', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: results.paymentSchedule.map((entry) {
                    return DataRow(
                      cells: [
                        DataCell(Text(entry.month.toString())),
                        DataCell(Text(engine.formatCurrency(entry.emi))),
                        DataCell(Text(
                          engine.formatCurrency(entry.principal),
                          style: const TextStyle(color: Colors.blue),
                        )),
                        DataCell(Text(
                          engine.formatCurrency(entry.interest),
                          style: const TextStyle(color: Colors.red),
                        )),
                        DataCell(Text(
                          engine.formatCurrency(entry.balance),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        )),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatValue(double value) {
    if (value >= 100000) {
      return '${(value / 100000).toStringAsFixed(2)}L';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    } else if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }
}
