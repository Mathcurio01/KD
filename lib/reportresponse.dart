import 'reportdatamodel.dart';

class ReportResponse {
  final bool success;
  final String message;
  final List<ReportDataModel> data;

  ReportResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ReportResponse.fromJson(Map<String, dynamic> json) {
    return ReportResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => ReportDataModel.fromJson(e))
          .toList(),
    );
  }
}