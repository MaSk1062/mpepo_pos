import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../providers/order_provider.dart';
import '../../models/order.dart';
import '../../widgets/orders/order_tile.dart';
import '../../widgets/orders/order_filter_chip.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  String _selectedStatus = 'all';
  String _selectedPaymentStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    await orderProvider.loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrders,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Filter
                Text(
                  'Order Status',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      OrderFilterChip(
                        label: 'All',
                        isSelected: _selectedStatus == 'all',
                        onTap: () => setState(() => _selectedStatus = 'all'),
                      ),
                      const SizedBox(width: 8),
                      OrderFilterChip(
                        label: 'Pending',
                        isSelected: _selectedStatus == 'pending',
                        onTap: () => setState(() => _selectedStatus = 'pending'),
                      ),
                      const SizedBox(width: 8),
                      OrderFilterChip(
                        label: 'Confirmed',
                        isSelected: _selectedStatus == 'confirmed',
                        onTap: () => setState(() => _selectedStatus = 'confirmed'),
                      ),
                      const SizedBox(width: 8),
                      OrderFilterChip(
                        label: 'Completed',
                        isSelected: _selectedStatus == 'completed',
                        onTap: () => setState(() => _selectedStatus = 'completed'),
                      ),
                      const SizedBox(width: 8),
                      OrderFilterChip(
                        label: 'Cancelled',
                        isSelected: _selectedStatus == 'cancelled',
                        onTap: () => setState(() => _selectedStatus = 'cancelled'),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Payment Status Filter
                Text(
                  'Payment Status',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      OrderFilterChip(
                        label: 'All',
                        isSelected: _selectedPaymentStatus == 'all',
                        onTap: () => setState(() => _selectedPaymentStatus = 'all'),
                      ),
                      const SizedBox(width: 8),
                      OrderFilterChip(
                        label: 'Pending',
                        isSelected: _selectedPaymentStatus == 'pending',
                        onTap: () => setState(() => _selectedPaymentStatus = 'pending'),
                      ),
                      const SizedBox(width: 8),
                      OrderFilterChip(
                        label: 'Paid',
                        isSelected: _selectedPaymentStatus == 'paid',
                        onTap: () => setState(() => _selectedPaymentStatus = 'paid'),
                      ),
                      const SizedBox(width: 8),
                      OrderFilterChip(
                        label: 'Failed',
                        isSelected: _selectedPaymentStatus == 'failed',
                        onTap: () => setState(() => _selectedPaymentStatus = 'failed'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Orders List
          Expanded(
            child: Consumer<OrderProvider>(
              builder: (context, orderProvider, child) {
                if (orderProvider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (orderProvider.error != null) {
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
                          'Error loading orders',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          orderProvider.error!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadOrders,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                List<Order> filteredOrders = orderProvider.orders;

                // Apply status filter
                if (_selectedStatus != 'all') {
                  filteredOrders = filteredOrders
                      .where((order) => order.status == _selectedStatus)
                      .toList();
                }

                // Apply payment status filter
                if (_selectedPaymentStatus != 'all') {
                  filteredOrders = filteredOrders
                      .where((order) => order.paymentStatus == _selectedPaymentStatus)
                      .toList();
                }

                if (filteredOrders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No orders found',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Orders will appear here when created',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => context.go('/home/products'),
                          icon: const Icon(Icons.restaurant_menu),
                          label: const Text('Browse Products'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _loadOrders,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      return OrderTile(
                        order: order,
                        onTap: () => context.go('/home/orders/detail/${order.id}'),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/home/products'),
        icon: const Icon(Icons.add),
        label: const Text('New Order'),
      ),
    );
  }
}
