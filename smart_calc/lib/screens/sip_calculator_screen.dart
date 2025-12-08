import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/sip_calculator_provider.dart';
import '../services/sip_calculator_engine.dart';

class SipCalculatorScreen extends StatelessWidget {
  const SipCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SipCalculatorProvider()..calculate(),
      child: const _SipCalculatorContent(),
    );
  }
}

class _SipCalculatorContent extends StatelessWidget {
  const _SipCalculatorContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('SIP Calculator'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<SipCalculatorProvider>(context, listen: false).reset();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildInputsSection(),
            _buildResultsSection(),
            _buildYearlyBreakdownSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputsSection() {
    return Consumer<SipCalculatorProvider>(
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
                  color: Colors.green[700],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.input, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Investment Details',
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
                      label: 'Monthly Investment',
                      value: provider.monthlyInvestment,
                      min: 500,
                      max: 100000,
                      divisions: 199,
                      unit: '₹',
                      onChanged: provider.setMonthlyInvestment,
                    ),
                    _buildSliderInput(
                      label: 'Expected Annual Return',
                      value: provider.annualReturn,
                      min: 1,
                      max: 30,
                      divisions: 290,
                      unit: '%',
                      onChanged: provider.setAnnualReturn,
                    ),
                    _buildSliderInput(
                      label: 'Time Period',
                      value: provider.timePeriod,
                      min: 1,
                      max: 40,
                      divisions: 78,
                      unit: 'years',
                      onChanged: provider.setTimePeriod,
                    ),
                    _buildSliderInput(
                      label: 'Annual Step-up',
                      value: provider.stepUpPercentage,
                      min: 0,
                      max: 30,
                      divisions: 60,
                      unit: '%',
                      onChanged: provider.setStepUpPercentage,
                    ),
                    _buildSliderInput(
                      label: 'Inflation Rate',
                      value: provider.inflationRate,
                      min: 0,
                      max: 15,
                      divisions: 150,
                      unit: '%',
                      onChanged: provider.setInflationRate,
                    ),
                    const SizedBox(height: 16),
                    ExpansionTile(
                      title: const Text(
                        'Advanced Options',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      children: [
                        _buildTextInput(
                          label: 'Lump Sum Investment (Optional)',
                          value: provider.lumpSum,
                          unit: '₹',
                          onChanged: (value) => provider.setLumpSum(value),
                        ),
                        _buildSliderInput(
                          label: 'Expense Ratio',
                          value: provider.expenseRatio ?? 0,
                          min: 0,
                          max: 3,
                          divisions: 300,
                          unit: '%',
                          onChanged: (value) => provider.setExpenseRatio(value == 0 ? null : value),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildExpenseScenarioToggle(provider),
                    if (provider.showExpenseScenario) ...[
                      const Divider(height: 32),
                      _buildExpenseScenarioInputs(provider),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExpenseScenarioToggle(SipCalculatorProvider provider) {
    return Card(
      color: Colors.purple[50],
      child: SwitchListTile(
        title: const Text(
          'Retirement Expense Scenario',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: const Text('Calculate how long your corpus will last'),
        value: provider.showExpenseScenario,
        onChanged: (_) => provider.toggleExpenseScenario(),
        activeColor: Colors.purple[700],
      ),
    );
  }

  Widget _buildExpenseScenarioInputs(SipCalculatorProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Retirement Expenses',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.purple[700],
          ),
        ),
        const SizedBox(height: 16),
        _buildSliderInput(
          label: 'Monthly Expense',
          value: provider.monthlyExpense ?? 50000,
          min: 10000,
          max: 500000,
          divisions: 98,
          unit: '₹',
          onChanged: provider.setMonthlyExpense,
        ),
        _buildSliderInput(
          label: 'Expense Growth Rate',
          value: provider.expenseGrowthRate ?? 6,
          min: 0,
          max: 15,
          divisions: 150,
          unit: '%',
          onChanged: provider.setExpenseGrowthRate,
        ),
        _buildSliderInput(
          label: 'Keep Invested',
          value: provider.investmentAmount ?? 70,
          min: 0,
          max: 100,
          divisions: 100,
          unit: '%',
          onChanged: provider.setInvestmentAmount,
        ),
        _buildSliderInput(
          label: 'Safe Return Rate',
          value: provider.safeReturnRate ?? 8,
          min: 0,
          max: 15,
          divisions: 150,
          unit: '%',
          onChanged: provider.setSafeReturnRate,
        ),
      ],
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
              '${_formatValue(value)} $unit',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: Colors.green[700],
          onChanged: onChanged,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildTextInput({
    required String label,
    required double? value,
    required String unit,
    required Function(double?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
          border: const OutlineInputBorder(),
        ),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (text) {
          if (text.isEmpty) {
            onChanged(null);
          } else {
            onChanged(double.tryParse(text));
          }
        },
        controller: TextEditingController(
          text: value != null ? value.toInt().toString() : '',
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    return Consumer<SipCalculatorProvider>(
      builder: (context, provider, _) {
        final results = provider.results;
        if (results == null) return const SizedBox.shrink();

        final engine = SipCalculatorEngine();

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
                  color: Colors.blue[700],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.account_balance_wallet, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Investment Results',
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
                      icon: Icons.trending_up,
                      label: 'Total Invested',
                      value: engine.formatCurrency(results.totalInvested),
                      color: Colors.blue,
                    ),
                    if (results.totalDeducted > 0)
                      _buildResultCard(
                        icon: Icons.remove_circle_outline,
                        label: 'Total Deducted (Expense Ratio)',
                        value: engine.formatCurrency(results.totalDeducted),
                        color: Colors.red,
                      ),
                    _buildResultCard(
                      icon: Icons.account_balance,
                      label: 'Future Value',
                      value: engine.formatCurrency(results.futureValue),
                      color: Colors.green,
                    ),
                    _buildResultCard(
                      icon: Icons.trending_down,
                      label: 'Current Value (Inflation Adjusted)',
                      value: engine.formatCurrency(results.currentValue),
                      color: Colors.purple,
                    ),
                    _buildResultCard(
                      icon: Icons.show_chart,
                      label: 'Real Gains',
                      value: engine.formatCurrency(results.realGains),
                      color: Colors.orange,
                    ),
                    if (provider.showExpenseScenario && provider.retirementResults != null)
                      _buildRetirementResultsCard(provider.retirementResults!, engine),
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

  Widget _buildRetirementResultsCard(
    Map<String, dynamic> retirementResults,
    SipCalculatorEngine engine,
  ) {
    return Card(
      color: Colors.purple[50],
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_month, color: Colors.purple[700]),
                const SizedBox(width: 8),
                Text(
                  'Retirement Duration',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple[700],
                  ),
                ),
              ],
            ),
            const Divider(),
            _buildRetirementRow(
              'Corpus will last',
              '${retirementResults['yearsLasted'].toStringAsFixed(1)} years',
              Colors.purple,
            ),
            _buildRetirementRow(
              'Total Withdrawn',
              engine.formatCurrency(retirementResults['totalWithdrawn']),
              Colors.green,
            ),
            _buildRetirementRow(
              'Total Tax Paid',
              engine.formatCurrency(retirementResults['totalTaxPaid']),
              Colors.red,
            ),
            _buildRetirementRow(
              'Remaining Corpus',
              engine.formatCurrency(retirementResults['remainingCorpus']),
              Colors.blue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRetirementRow(String label, String value, MaterialColor color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildYearlyBreakdownSection() {
    return Consumer<SipCalculatorProvider>(
      builder: (context, provider, _) {
        final results = provider.results;
        if (results == null || results.yearlyData.isEmpty) {
          return const SizedBox.shrink();
        }

        final engine = SipCalculatorEngine();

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
                  color: Colors.orange[700],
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
                      'Year-wise Breakdown',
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
                  headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
                  columns: const [
                    DataColumn(label: Text('Year', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Monthly SIP', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Invested', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Total Invested', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Future Value', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Current Value', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: results.yearlyData.map((yearData) {
                    return DataRow(
                      cells: [
                        DataCell(Text(yearData.actualYear.toString())),
                        DataCell(Text(engine.formatCurrency(yearData.monthlyInvestment))),
                        DataCell(Text(engine.formatCurrency(yearData.yearlyInvestment))),
                        DataCell(Text(engine.formatCurrency(yearData.invested))),
                        DataCell(Text(
                          engine.formatCurrency(yearData.futureValue),
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                        )),
                        DataCell(Text(
                          engine.formatCurrency(yearData.currentValue),
                          style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold),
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
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }
}
