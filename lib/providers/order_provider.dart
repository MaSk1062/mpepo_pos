import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class OrderProvider with ChangeNotifier {
  final ApiService _apiService;

  List<Order> _orders = [];
  List<OrderItem> _cartItems = [];
  bool _isLoading = false;
  String? _error;

  OrderProvider(this._apiService);

  List<Order> get orders => _orders;
  List<OrderItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cart calculations
  double get cartSubtotal {
    return _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get cartTaxAmount {
    return cartSubtotal * 0.16; // 16% VAT
  }

  double get cartTotalAmount {
    return cartSubtotal + cartTaxAmount;
  }

  int get cartItemCount {
    return _cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  bool get isCartEmpty => _cartItems.isEmpty;

  // Cart operations
  void addToCart(Product product, {int quantity = 1}) {
    final existingItemIndex = _cartItems.indexWhere(
      (item) => item.productId == product.id,
    );

    if (existingItemIndex != -1) {
      // Update existing item
      final existingItem = _cartItems[existingItemIndex];
      final newQuantity = existingItem.quantity + quantity;
      final newTotalPrice = product.price * newQuantity;
      
      _cartItems[existingItemIndex] = OrderItem(
        id: existingItem.id,
        orderId: existingItem.orderId,
        productId: product.id,
        productName: product.name,
        quantity: newQuantity,
        unitPrice: product.price,
        totalPrice: newTotalPrice,
      );
    } else {
      // Add new item
      final totalPrice = product.price * quantity;
      _cartItems.add(OrderItem(
        id: 0, // Temporary ID for cart items
        orderId: 0, // Will be set when order is created
        productId: product.id,
        productName: product.name,
        quantity: quantity,
        unitPrice: product.price,
        totalPrice: totalPrice,
      ));
    }
    notifyListeners();
  }

  void removeFromCart(int productId) {
    _cartItems.removeWhere((item) => item.productId == productId);
    notifyListeners();
  }

  void updateCartItemQuantity(int productId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }

    final itemIndex = _cartItems.indexWhere((item) => item.productId == productId);
    if (itemIndex != -1) {
      final item = _cartItems[itemIndex];
      final newTotalPrice = item.unitPrice * quantity;
      
      _cartItems[itemIndex] = OrderItem(
        id: item.id,
        orderId: item.orderId,
        productId: item.productId,
        productName: item.productName,
        quantity: quantity,
        unitPrice: item.unitPrice,
        totalPrice: newTotalPrice,
      );
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  // Order operations
  Future<Order?> createOrder({
    String? customerName,
    String? customerPhone,
    String paymentMethod = 'cash',
  }) async {
    if (_cartItems.isEmpty) {
      _error = 'Cart is empty';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final orderData = {
        'items': _cartItems.map((item) => {
          'product_id': item.productId,
          'quantity': item.quantity,
        }).toList(),
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'payment_method': paymentMethod,
      };

      final response = await _apiService.createOrder(orderData);
      final order = Order.fromJson(response['order']);
      
      _orders.insert(0, order);
      clearCart();
      
      _isLoading = false;
      notifyListeners();
      return order;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> loadOrders({
    String? status,
    String? paymentStatus,
    String? dateFrom,
    String? dateTo,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getOrdersWithFilters(
        status: status,
        paymentStatus: paymentStatus,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );
      
      _orders = (response['orders'] as List<dynamic>)
          .map((json) => Order.fromJson(json))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Order?> getOrder(int orderId) async {
    try {
      final response = await _apiService.getOrder(orderId);
      return Order.fromJson(response['order']);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateOrderStatus(int orderId, String status) async {
    try {
      await _apiService.updateOrderStatus(orderId, status);
      
      // Update local order
      final orderIndex = _orders.indexWhere((o) => o.id == orderId);
      if (orderIndex != -1) {
        final updatedOrder = _orders[orderIndex];
        _orders[orderIndex] = Order(
          id: updatedOrder.id,
          orderNumber: updatedOrder.orderNumber,
          customerName: updatedOrder.customerName,
          customerPhone: updatedOrder.customerPhone,
          subtotal: updatedOrder.subtotal,
          taxAmount: updatedOrder.taxAmount,
          totalAmount: updatedOrder.totalAmount,
          status: status,
          paymentMethod: updatedOrder.paymentMethod,
          paymentStatus: updatedOrder.paymentStatus,
          createdBy: updatedOrder.createdBy,
          createdAt: updatedOrder.createdAt,
          updatedAt: DateTime.now(),
          completedAt: status == 'completed' ? DateTime.now() : updatedOrder.completedAt,
          items: updatedOrder.items,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePaymentStatus(int orderId, String paymentStatus) async {
    try {
      await _apiService.updateOrder(orderId, {'payment_status': paymentStatus});
      
      // Update local order
      final orderIndex = _orders.indexWhere((o) => o.id == orderId);
      if (orderIndex != -1) {
        final updatedOrder = _orders[orderIndex];
        _orders[orderIndex] = Order(
          id: updatedOrder.id,
          orderNumber: updatedOrder.orderNumber,
          customerName: updatedOrder.customerName,
          customerPhone: updatedOrder.customerPhone,
          subtotal: updatedOrder.subtotal,
          taxAmount: updatedOrder.taxAmount,
          totalAmount: updatedOrder.totalAmount,
          status: updatedOrder.status,
          paymentMethod: updatedOrder.paymentMethod,
          paymentStatus: paymentStatus,
          createdBy: updatedOrder.createdBy,
          createdAt: updatedOrder.createdAt,
          updatedAt: DateTime.now(),
          completedAt: updatedOrder.completedAt,
          items: updatedOrder.items,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> refreshOrders() async {
    await loadOrders();
  }
}
