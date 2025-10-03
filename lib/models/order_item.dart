class OrderItem {
  final int id;
  final int orderId;
  final int productId;
  final String? productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      orderId: json['order_id'],
      productId: json['product_id'],
      productName: json['product_name'],
      quantity: json['quantity'],
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
    };
  }

  String get formattedUnitPrice => 'KES ${unitPrice.toStringAsFixed(2)}';
  String get formattedTotalPrice => 'KES ${totalPrice.toStringAsFixed(2)}';

  @override
  String toString() {
    return 'OrderItem(id: $id, productName: $productName, quantity: $quantity)';
  }
}
