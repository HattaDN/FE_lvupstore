class TransactionModel {
  final int id;
  final String invoiceNumber;
  final int? userId;
  final int productId;
  final int paymentMethodId;
  final String targetUserId;
  final String? targetZoneId;
  final dynamic amountPaid;
  final String paymentStatus;
  final String deliveryStatus;
  final String? createdAt;

  // Nested relations
  final String? productName;
  final dynamic productPrice;
  final String? categoryName;
  final String? paymentMethodName;
  final String? paymentMethodCode;
  final String? username;
  final String? userEmail;

  TransactionModel({
    required this.id,
    required this.invoiceNumber,
    this.userId,
    required this.productId,
    required this.paymentMethodId,
    required this.targetUserId,
    this.targetZoneId,
    required this.amountPaid,
    required this.paymentStatus,
    required this.deliveryStatus,
    this.createdAt,
    this.productName,
    this.productPrice,
    this.categoryName,
    this.paymentMethodName,
    this.paymentMethodCode,
    this.username,
    this.userEmail,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      invoiceNumber: json['invoice_number'] ?? '',
      userId: json['user_id'],
      productId: json['product_id'],
      paymentMethodId: json['payment_method_id'],
      targetUserId: json['target_user_id'] ?? '',
      targetZoneId: json['target_zone_id'],
      amountPaid: json['amount_paid'],
      paymentStatus: json['payment_status'] ?? 'unpaid',
      deliveryStatus: json['delivery_status'] ?? 'pending',
      createdAt: json['created_at'],
      productName: json['Product']?['name'],
      productPrice: json['Product']?['price'],
      categoryName: json['Product']?['Category']?['name'],
      paymentMethodName: json['PaymentMethod']?['name'],
      paymentMethodCode: json['PaymentMethod']?['code'],
      username: json['User']?['username'],
      userEmail: json['User']?['email'],
    );
  }

  double get amountPaidAsDouble => double.tryParse(amountPaid.toString()) ?? 0;
}
