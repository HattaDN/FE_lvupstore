class PaymentMethodModel {
  final int id;
  final String name;
  final String code;
  final dynamic fee;
  final String? image;
  final String status;

  PaymentMethodModel({
    required this.id,
    required this.name,
    required this.code,
    required this.fee,
    this.image,
    required this.status,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id'],
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      fee: json['fee'] ?? 0,
      image: json['image'],
      status: json['status'] ?? 'active',
    );
  }

  double get feeAsDouble => double.tryParse(fee.toString()) ?? 0;
}
