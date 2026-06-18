class ProductModel {
  final int id;
  final int categoryId;
  final String name;
  final dynamic price;
  final String? sku;
  final String status;
  final String? categoryName;
  final String? categoryDeveloper;

  ProductModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.price,
    this.sku,
    required this.status,
    this.categoryName,
    this.categoryDeveloper,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      categoryId: json['category_id'],
      name: json['name'] ?? '',
      price: json['price'],
      sku: json['sku'],
      status: json['status'] ?? 'ready',
      categoryName: json['Category']?['name'],
      categoryDeveloper: json['Category']?['developer'],
    );
  }

  double get priceAsDouble => double.tryParse(price.toString()) ?? 0;
}
