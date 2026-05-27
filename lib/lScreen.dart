import 'package:flutter/material.dart';
import 'KDSlocationmodel.dart';
import 'reportapi.dart';
import 'reportdatamodel.dart';
import 'sharedpref.dart';

class LScreen extends StatefulWidget {
  final KdSlocation location;

  const LScreen({
    super.key,
    required this.location,
  });

  @override
  State<LScreen> createState() => _LScreenState();
}

class _LScreenState extends State<LScreen> {
  late Future<List<Report>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _reportsFuture = _loadReports();
  }

  Future<List<Report>> _loadReports() async {
    final baseUrl = await SharedPref().getBaseUrl();
    final tokenNo = await SharedPref().getdata();

    if (tokenNo == null || tokenNo.isEmpty) {
      throw Exception('Missing saved token');
    }

    return ReportService().getReports(
      baseUrl: baseUrl,
      tokenNo: tokenNo,
      locationId: widget.location.groupId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.location.title),
      ),
      body: FutureBuilder<List<Report>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'Failed to load report:\n${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _reportsFuture = _loadReports();
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final reports = snapshot.data ?? [];

          if (reports.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No KOT report found'),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _reportsFuture = _loadReports();
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: reports.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final report = reports[index];
              return Card(
                child: ListTile(
                  title: Text(report.itemName),
                  subtitle: Text('Qty: ${report.qty} | Unit: ${report.unit}'),
                  trailing: Text('#${report.itemId}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}