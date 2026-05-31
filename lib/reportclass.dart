import 'package:flutter/material.dart';

import 'reportdatamodel.dart';
import'reportresponse.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {

  late Future<List<Report>> futureReports;

  @override
  void initState() {
    super.initState();

    futureReports = ReportApi().getReports(
      'https://devatithi.intradeplus.com',
      'tokenno',
      'groupId',
      '2024-01-01',
      '2024-12-31',
      null,
    
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text('Reports'),
      ),

      body: FutureBuilder<List<Report>>(

        future: futureReports,

        builder: (context, snapshot) {

          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error
          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          // Data
          final reports = snapshot.data ?? [];

          return ListView.separated(
            itemCount: reports.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final report = reports[index];
              return Card(
                child: ListTile(
                  title: Text(report.itemName),
                  subtitle: Text(
                    'Qty: ${report.qty} | Unit: ${report.unit}',
                  ),
                  trailing: Text(report.cancellation),
                ),
              );
            },
          );
        },
      ),
    );
  }
}