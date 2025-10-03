class EInvoice {
  final int id;
  final int orderId;
  final String invoiceNumber;
  final String status;
  final String? taxAuthorityId;
  final DateTime? submittedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  EInvoice({
    required this.id,
    required this.orderId,
    required this.invoiceNumber,
    required this.status,
    this.taxAuthorityId,
    this.submittedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EInvoice.fromJson(Map<String, dynamic> json) {
    return EInvoice(
      id: json['id'],
      orderId: json['order_id'],
      invoiceNumber: json['invoice_number'],
      status: json['status'],
      taxAuthorityId: json['tax_authority_id'],
      submittedAt: json['submitted_at'] != null 
          ? DateTime.parse(json['submitted_at']) 
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'invoice_number': invoiceNumber,
      'status': status,
      'tax_authority_id': taxAuthorityId,
      'submitted_at': submittedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isSubmitted => status == 'submitted';
  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';
  bool get isApproved => status == 'approved';
}
