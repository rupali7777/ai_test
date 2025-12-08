import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/unit_converter_models.dart';
import '../services/unit_converter_provider.dart';

class UnitConverterScreen extends StatelessWidget {
  const UnitConverterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UnitConverterProvider(),
      child: const _UnitConverterContent(),
    );
  }
}

class _UnitConverterContent extends StatelessWidget {
  const _UnitConverterContent();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text('Unit Converter'),
          backgroundColor: Colors.indigo[700],
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Units', icon: Icon(Icons.straighten)),
              Tab(text: 'Currency', icon: Icon(Icons.currency_exchange)),
              Tab(text: 'Tip', icon: Icon(Icons.restaurant)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _UnitConverterTab(),
            _CurrencyConverterTab(),
            _TipCalculatorTab(),
          ],
        ),
      ),
    );
  }
}

// Unit Converter Tab
class _UnitConverterTab extends StatelessWidget {
  const _UnitConverterTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<UnitConverterProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildCategorySelector(provider),
              const SizedBox(height: 16),
              _buildUnitInputCard(provider),
              const SizedBox(height: 16),
              _buildSwapButton(provider),
              const SizedBox(height: 16),
              _buildUnitResultCard(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategorySelector(UnitConverterProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Category',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: UnitCategory.values.map((category) {
                final config = UnitCategoryConfig.get(category);
                final isSelected = provider.category == category;

                return ChoiceChip(
                  label: Text(config.name),
                  selected: isSelected,
                  onSelected: (_) => provider.setCategory(category),
                  selectedColor: Colors.indigo[100],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitInputCard(UnitConverterProvider provider) {
    final config = provider.currentCategoryConfig;
    final units = config.units.entries.toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'From',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Value',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                final number = double.tryParse(value);
                if (number != null) {
                  provider.setInputValue(number);
                }
              },
              controller: TextEditingController(
                text: provider.inputValue.toString(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: provider.fromUnit,
              decoration: const InputDecoration(
                labelText: 'Unit',
                border: OutlineInputBorder(),
              ),
              items: units.map((entry) {
                return DropdownMenuItem(
                  value: entry.key,
                  child: Text('${entry.value.name} (${entry.value.symbol})'),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) provider.setFromUnit(value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwapButton(UnitConverterProvider provider) {
    return Center(
      child: IconButton(
        icon: const Icon(Icons.swap_vert, size: 32),
        onPressed: provider.swapUnits,
        color: Colors.indigo[700],
      ),
    );
  }

  Widget _buildUnitResultCard(UnitConverterProvider provider) {
    final config = provider.currentCategoryConfig;
    final units = config.units.entries.toList();
    final result = provider.unitResult;

    return Card(
      color: Colors.indigo[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'To',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.indigo[200]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Result:', style: TextStyle(fontSize: 16)),
                  Text(
                    result != null ? provider.formatNumber(result) : '0',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo[700],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: provider.toUnit,
              decoration: const InputDecoration(
                labelText: 'Unit',
                border: OutlineInputBorder(),
              ),
              items: units.map((entry) {
                return DropdownMenuItem(
                  value: entry.key,
                  child: Text('${entry.value.name} (${entry.value.symbol})'),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) provider.setToUnit(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Currency Converter Tab
class _CurrencyConverterTab extends StatelessWidget {
  const _CurrencyConverterTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<UnitConverterProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildCurrencyInputCard(provider),
              const SizedBox(height: 16),
              _buildSwapButton(provider),
              const SizedBox(height: 16),
              _buildCurrencyResultCard(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCurrencyInputCard(UnitConverterProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'From',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                final number = double.tryParse(value);
                if (number != null) {
                  provider.setCurrencyAmount(number);
                }
              },
              controller: TextEditingController(
                text: provider.currencyAmount.toString(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: provider.fromCurrency,
              decoration: const InputDecoration(
                labelText: 'Currency',
                border: OutlineInputBorder(),
              ),
              items: Currency.supported.map((currency) {
                return DropdownMenuItem(
                  value: currency.code,
                  child: Text('${currency.code} - ${currency.name}'),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) provider.setFromCurrency(value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwapButton(UnitConverterProvider provider) {
    return Center(
      child: IconButton(
        icon: const Icon(Icons.swap_vert, size: 32),
        onPressed: provider.swapCurrencies,
        color: Colors.indigo[700],
      ),
    );
  }

  Widget _buildCurrencyResultCard(UnitConverterProvider provider) {
    return Card(
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'To',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (provider.isLoadingCurrency)
              const Center(child: CircularProgressIndicator())
            else if (provider.currencyError != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Text(
                  'Error: ${provider.currencyError}',
                  style: const TextStyle(color: Colors.red),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Result:', style: TextStyle(fontSize: 16)),
                    Text(
                      provider.currencyResult != null
                          ? provider.formatNumber(provider.currencyResult!)
                          : '0',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: provider.toCurrency,
              decoration: const InputDecoration(
                labelText: 'Currency',
                border: OutlineInputBorder(),
              ),
              items: Currency.supported.map((currency) {
                return DropdownMenuItem(
                  value: currency.code,
                  child: Text('${currency.code} - ${currency.name}'),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) provider.setToCurrency(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Tip Calculator Tab
class _TipCalculatorTab extends StatelessWidget {
  const _TipCalculatorTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<UnitConverterProvider>(
      builder: (context, provider, _) {
        final result = provider.tipResult;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTipInputCard(provider),
              const SizedBox(height: 16),
              _buildTipPresets(provider),
              const SizedBox(height: 16),
              if (result != null) _buildTipResultCard(result),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTipInputCard(UnitConverterProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bill Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Bill Amount (₹)',
                border: OutlineInputBorder(),
                prefixText: '₹ ',
              ),
              onChanged: (value) {
                final number = double.tryParse(value);
                if (number != null) {
                  provider.setBillAmount(number);
                }
              },
              controller: TextEditingController(
                text: provider.billAmount.toStringAsFixed(0),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tip: ${provider.tipPercentage.toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            Slider(
              value: provider.tipPercentage,
              min: 0,
              max: 30,
              divisions: 30,
              label: '${provider.tipPercentage.toStringAsFixed(0)}%',
              onChanged: provider.setTipPercentage,
            ),
            const SizedBox(height: 16),
            Text(
              'Split between: ${provider.numberOfPeople} ${provider.numberOfPeople == 1 ? "person" : "people"}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            Slider(
              value: provider.numberOfPeople.toDouble(),
              min: 1,
              max: 20,
              divisions: 19,
              label: provider.numberOfPeople.toString(),
              onChanged: (value) => provider.setNumberOfPeople(value.toInt()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipPresets(UnitConverterProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Presets',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TipPreset.presets.map((preset) {
                return ActionChip(
                  label: Text('${preset.emoji} ${preset.percentage}%'),
                  onPressed: () => provider.setTipPercentage(preset.percentage.toDouble()),
                  backgroundColor: Colors.orange[100],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipResultCard(Map<String, double> result) {
    return Card(
      color: Colors.amber[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            _buildResultRow('Bill Amount', result['billAmount']!),
            _buildResultRow('Tip Amount', result['tipAmount']!, isHighlight: true),
            const Divider(),
            _buildResultRow('Total', result['totalAmount']!, isBold: true),
            if (result['perPerson']! != result['totalAmount']!)
              _buildResultRow('Per Person', result['perPerson']!, color: Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, double value, {bool isBold = false, bool isHighlight = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '₹${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: isBold ? 20 : 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color ?? (isHighlight ? Colors.green[700] : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
