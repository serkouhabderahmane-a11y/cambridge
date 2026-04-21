class GigCategoryModel {
  final int id;
  final String name;
  final String description;

  GigCategoryModel({
    required this.id,
    required this.name,
    required this.description,
  });

  // Factory method to create an instance from JSON
  factory GigCategoryModel.fromJson(Map<String, dynamic> json) {
    return GigCategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      description: json['description'] ?? "",
    );
  }

  // Method to convert an instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }
}
