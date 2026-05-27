class Report {
  final int itemId;
  final String itemName;
  final double qty;
  final String unit;
  final String isComplimentary;
  final String cancellation;


  Report({
    required this.itemId,
    required this.itemName,
    required this.qty,
    required this.unit,
    required this.isComplimentary,
    required this.cancellation,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      itemId: _asInt(json['ItemID'] ?? json['itemId'] ?? json['itemID']),
      itemName: _asString(json['ItemName'] ?? json['itemName']),
      qty: _asDouble(json['Qty'] ?? json['qty']),
      unit: _asString(json['Unit'] ?? json['unit']),
      isComplimentary: _asString(
        json['isComplimentary'] ?? json['IsComplimentary'] ?? json['is_complimentary'],
      ),
      cancellation: _asString(json['Cancellation'] ?? json['cancellation']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ItemID': itemId,
      'ItemName': itemName,
      'Qty': qty,
      'Unit': unit,
      'isComplimentary': isComplimentary,
      'Cancellation': cancellation,
    };
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _asDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static String _asString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }
}

typedef ReportDataModel = Report;
