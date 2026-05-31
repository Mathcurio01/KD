class CategoryModel {
  final int catType;
  final int categoryID;
  final String categoryName;
  final String categoryDesc;
  final int favourate;
  final int displayOrder;

  CategoryModel({
    required this.catType,
    required this.categoryID,
    required this.categoryName,
    required this.categoryDesc,
    required this.favourate,
    required this.displayOrder,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      catType: json['catType'] ?? 0,
      categoryID: json['categoryID'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      categoryDesc: json['categoryDesc'] ?? '',
      favourate: json['Favourate'] ?? 0,
      displayOrder: json['DisplayOrder'] ?? 0,
    );
  }
}