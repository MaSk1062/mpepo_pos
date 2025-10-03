import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/report_provider.dart';

class WeeklyReportScreen extends StatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  @override
  void initState() {
    super.initState();
    _loadWeeklyReport();
  }

  Future<void> _loadWeeklyReport() async {
    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    await reportProvider.loadWeeklyReport();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadWeeklyReport,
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
                    'Error loading weekly report',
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
                    onPressed: _loadWeeklyReport,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (reportProvider.weeklyReport == null) {
            return const Center(
              child: Text('No weekly report data available'),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadWeeklyReport,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  Text(
                    'Week Summary',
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
                        '${reportProvider.weekOrders}',
                        Icons.receipt_long,
                        Colors.blue,
                      ),
                      _buildSummaryCard(
                        context,
                        'Total Sales',
                        'KES ${reportProvider.weekSales.toStringAsFixed(0)}',
                        Icons.attach_money,
                        Colors.green,
                      ),
                      _buildSummaryCard(
                        context,
                        'Completed',
                        '${reportProvider.weekOrders}',
                        Icons.check_circle,
                        Colors.orange,
                      ),
                      _buildSummaryCard(
                        context,
                        'Daily Average',
                        'KES ${reportProvider.weekAverageDaily.toStringAsFixed(0)}',
                        Icons.trending_up,
                        Colors.purple,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Daily Breakdown
                  Text(
                    'Daily Breakdown',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: _buildDailyBreakdownList(context, reportProvider),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Top Products
                  Text(
                    'Top Products This Week',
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
                  
                  const SizedBox(height: 24),
                  
                  // Category Breakdown
                  Text(
                    'Category Performance',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Card(
                    child: Column(
                      children: _buildCategoryBreakdownList(context, reportProvider),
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

  List<Widget> _buildDailyBreakdownList(BuildContext context, ReportProvider reportProvider) {
    final dailyBreakdown = reportProvider.weekDailyBreakdown;
    
    if (dailyBreakdown.isEmpty) {
      return [
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('No daily data available'),
        ),
      ];
    }

    return dailyBreakdown.entries.map((entry) {
      final date = entry.key;
      final data = entry.value as Map<String, dynamic>;
      final orders = data['orders'] as int;
      final sales = (data['sales'] as num).toDouble();
      final completed = data['completed'] as int;

      return ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Text(
            _getDayOfWeek(date),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        title: Text(_formatDate(date)),
        subtitle: Text('$orders orders • $completed completed'),
        trailing: Text(
          'KES ${sales.toStringAsFixed(0)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
    }).toList();
  }

  List<Widget> _buildTopProductsList(BuildContext context, ReportProvider reportProvider) {
    final topProducts = reportProvider.weekTopProducts;
    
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

  List<Widget> _buildCategoryBreakdownList(BuildContext context, ReportProvider reportProvider) {
    final categoryBreakdown = reportProvider.weekCategoryBreakdown;
    
    if (categoryBreakdown.isEmpty) {
      return [
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('No category data available'),
        ),
      ];
    }

    return categoryBreakdown.map((category) {
      final name = category['category_name'] as String;
      final revenue = (category['total_revenue'] as num).toDouble();
      final quantity = category['total_quantity'] as int;

      return ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: const Icon(
            Icons.category,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(name),
        subtitle: Text('$quantity items sold'),
        trailing: Text(
          'KES ${revenue.toStringAsFixed(0)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
    }).toList();
  }

  String _getDayOfWeek(String date) {
    try {
      final dateTime = DateTime.parse(date);
      final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return weekdays[dateTime.weekday - 1];
    } catch (e) {
      return 'N/A';
    }
  }

  String _formatDate(String date) {
    try {
      final dateTime = DateTime.parse(date);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } catch (e) {
      return date;
    }
  }
}
