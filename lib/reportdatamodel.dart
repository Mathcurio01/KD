class Report {
  final int itemID;
  final String itemName;
  final double qty;
  final String unit;
  final String isComplimentary;
  final String cancellation;

  Report({
    required this.itemID,
    required this.itemName,
    required this.qty,
    required this.unit,
    required this.isComplimentary,
    required this.cancellation,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      itemID: _asInt(json['ItemID'] ?? json['itemID'] ?? json['ItemId'] ?? json['itemId']),
      itemName: _asString(json['ItemName'] ?? json['itemName']),
      qty: _asDouble(json['Qty'] ?? json['qty']),
      unit: _asString(json['Unit'] ?? json['unit']),
      isComplimentary: _asString(json['isComplimentary'] ?? json['IsComplimentary'] ?? json['is_complimentary']),
      cancellation: _asString(json['Cancellation'] ?? json['cancellation']),
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _asDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static String _asString(dynamic value) => value?.toString() ?? '';
}