import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/calculation_history.dart';
import '../services/calculation_history_service.dart';

/// Widget for displaying and managing calculation history
class CalculationHistoryView extends StatefulWidget {
  final Function(String expression)? onSelectExpression;

  const CalculationHistoryView({
    Key? key,
    this.onSelectExpression,
  }) : super(key: key);

  @override
  State<CalculationHistoryView> createState() => _CalculationHistoryViewState();
}

class _CalculationHistoryViewState extends State<CalculationHistoryView> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.blue[600],
          child: TabBar(
            controller: _tabController,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(text: 'Recent'),
              Tab(text: 'Saved'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildRecentTab(),
              _buildSavedTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentTab() {
    return Consumer<CalculationHistoryService>(
      builder: (context, historyService, child) {
        final history = historyService.recentCalculations;

        if (history.isEmpty) {
          return _buildEmptyState('No recent calculations');
        }

        return ListView.builder(
          itemCount: history.length,
          itemBuilder: (context, index) {
            return _buildHistoryItem(history[index], historyService);
          },
        );
      },
    );
  }

  Widget _buildSavedTab() {
    return Consumer<CalculationHistoryService>(
      builder: (context, historyService, child) {
        final saved = historyService.savedCalculations;

        if (saved.isEmpty) {
          return _buildEmptyState('No saved calculations');
        }

        return ListView.builder(
          itemCount: saved.length,
          itemBuilder: (context, index) {
            return _buildHistoryItem(saved[index], historyService, isSaved: true);
          },
        );
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(
    CalculationHistory item,
    CalculationHistoryService service, {
    bool isSaved = false,
  }) {
    final dateFormat = DateFormat('MMM d, y h:mm a');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: () {
          if (widget.onSelectExpression != null) {
            widget.onSelectExpression!(item.expression);
            Navigator.pop(context);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.name != null && item.name!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Icon(Icons.bookmark, size: 16, color: Colors.blue[600]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.name!,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.expression,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '= ${item.result}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormat.format(item.timestamp),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'save') {
                        _showSaveDialog(item, service);
                      } else if (value == 'delete') {
                        service.removeCalculation(item.id);
                      } else if (value == 'use') {
                        if (widget.onSelectExpression != null) {
                          widget.onSelectExpression!(item.expression);
                          Navigator.pop(context);
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      if (item.name == null || item.name!.isEmpty)
                        const PopupMenuItem(
                          value: 'save',
                          child: Row(
                            children: [
                              Icon(Icons.bookmark_border),
                              SizedBox(width: 8),
                              Text('Save'),
                            ],
                          ),
                        )
                      else
                        const PopupMenuItem(
                          value: 'save',
                          child: Row(
                            children: [
                              Icon(Icons.edit),
                              SizedBox(width: 8),
                              Text('Rename'),
                            ],
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'use',
                        child: Row(
                          children: [
                            Icon(Icons.input),
                            SizedBox(width: 8),
                            Text('Use'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSaveDialog(CalculationHistory item, CalculationHistoryService service) {
    final controller = TextEditingController(text: item.name ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Calculation'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Enter a name for this calculation',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                service.updateCalculationName(item.id, controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
