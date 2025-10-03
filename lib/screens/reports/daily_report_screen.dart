import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/report_provider.dart';

class DailyReportScreen extends StatefulWidget {
  const DailyReportScreen({super.key});

  @override
  State<DailyReportScreen> createState() => _DailyReportScreenState();
}

class _DailyReportScreenState extends State<DailyReportScreen> {
  @override
  void initState() {
    super.initState();
    _loadDailyReport();
  }

  Future<void> _loadDailyReport() async {
    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    await reportProvider.loadDailyReport();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDailyReport,
          ),
        ],
      ),
      body: Consumer<ReportProvider>(
        builder: (context, reportProvider, child) {
          if (reportProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (reportProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading daily report',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    reportProvider.error!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadDailyReport,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (reportProvider.dailyReport == null) {
            return const Center(
              child: Text('No daily report data available'),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadDailyReport,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  Text(
                    'Summary',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildSummaryCard(
                        context,
                        'Total Orders',
                        '${reportProvider.todayOrders}',
                        Icons.receipt_long,
                        Colors.blue,
                      ),
                      _buildSummaryCard(
                        context,
                        'Total Sales',
                        'KES ${reportProvider.todaySales.toStringAsFixed(0)}',
                        Icons.attach_money,
                        Colors.green,
                      ),
                      _buildSummaryCard(
                        context,
                        'Completed',
                        '${reportProvider.todayCompleted}',
                        Icons.check_circle,
                        Colors.orange,
                      ),
                      _buildSummaryCard(
                        context,
                        'Tax Collected',
                        'KES ${reportProvider.todayTax.toStringAsFixed(0)}',
                        Icons.account_balance,
                        Colors.purple,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Payment Methods Breakdown
                  Text(
                    'Payment Methods',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: _buildPaymentMethodList(context, reportProvider),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Top Products
                  Text(
                    'Top Products',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Card(
                    child: Column(
                      children: _buildTopProductsList(context, reportProvider),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPaymentMethodList(BuildContext context, ReportProvider reportProvider) {
    final paymentMethods = reportProvider.todayPaymentMethods;
    
    if (paymentMethods.isEmpty) {
      return [
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('No payment data available'),
        ),
      ];
    }

    return paymentMethods.entries.map((entry) {
      final method = entry.key;
      final data = entry.value as Map<String, dynamic>;
      final count = data['count'] as int;
      final amount = (data['amount'] as num).toDouble();

      return ListTile(
        leading: Icon(_getPaymentMethodIcon(method)),
        title: Text(_getPaymentMethodDisplayName(method)),
        subtitle: Text('$count transactions'),
        trailing: Text(
          'KES ${amount.toStringAsFixed(0)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
    }).toList();
  }

  List<Widget> _buildTopProductsList(BuildContext context, ReportProvider reportProvider) {
    final topProducts = reportProvider.todayTopProducts;
    
    if (topProducts.isEmpty) {
      return [
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('No product data available'),
        ),
      ];
    }

    return topProducts.asMap().entries.map((entry) {
      final index = entry.key;
      final product = entry.value;
      final name = product['product_name'] as String;
      final quantity = product['total_quantity'] as int;
      final revenue = (product['total_revenue'] as num).toDouble();

      return ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Text(
            '${index + 1}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(name),
        subtitle: Text('$quantity sold'),
        trailing: Text(
          'KES ${revenue.toStringAsFixed(0)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
    }).toList();
  }

  IconData _getPaymentMethodIcon(String method) {
    switch (method) {
      case 'cash':
        return Icons.money;
      case 'card':
        return Icons.credit_card;
      case 'mobile_money':
        return Icons.phone_android;
      default:
        return Icons.payment;
    }
  }

  String _getPaymentMethodDisplayName(String method) {
    switch (method) {
      case 'cash':
        return 'Cash';
      case 'card':
        return 'Card';
      case 'mobile_money':
        return 'Mobile Money';
      default:
        return method;
    }
  }
}
