import 'package:flutter/material.dart';
import 'summary_card.dart';

class QuickStatsGrid extends StatelessWidget {
  final int orders;
  final double sales;
  final int completed;
  final double changePercent;

  const QuickStatsGrid({
    super.key,
    required this.orders,
    required this.sales,
    required this.completed,
    required this.changePercent,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        SummaryCard(
          title: 'Orders',
          value: '$orders',
          icon: Icons.receipt_long,
          color: Colors.blue,
        ),
        SummaryCard(
          title: 'Sales',
          value: 'KES ${sales.toStringAsFixed(0)}',
          icon: Icons.attach_money,
          color: Colors.green,
        ),
        SummaryCard(
          title: 'Completed',
          value: '$completed',
          icon: Icons.check_circle,
          color: Colors.orange,
        ),
        SummaryCard(
          title: 'Change',
          value: '${changePercent.toStringAsFixed(1)}%',
          icon: changePercent >= 0 ? Icons.trending_up : Icons.trending_down,
          color: changePercent >= 0 ? Colors.green : Colors.red,
          subtitle: 'vs yesterday',
        ),
      ],
    );
  }
}
