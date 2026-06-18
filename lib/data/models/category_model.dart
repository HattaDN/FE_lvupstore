class CategoryModel {
  final int id;
  final String name;
  final String? developer;
  final String? imageUrl;
  final String status;

  CategoryModel({
    required this.id,
    required this.name,
    this.developer,
    this.imageUrl,
    required this.status,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      name: json['name'] ?? '',
      developer: json['developer'],
      imageUrl: json['image_url'],
      status: json['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'developer': developer,
    'image_url': imageUrl,
    'status': status,
  };
}
