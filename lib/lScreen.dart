import 'package:flutter/material.dart';
import 'categoriesapi.dart';
import 'KDSlocationmodel.dart';

import 'reportclass.dart';
import 'reportdatamodel.dart';
import 'sharedpref.dart';
import 'categoriesmodel.dart';
import'reportresponse.dart';

class LScreen extends StatefulWidget {
  final KdSlocation location;

  const LScreen({super.key, required this.location});

  @override
  State<LScreen> createState() => _LScreenState();
}

class _LScreenState extends State<LScreen> {
  late Future<List<Report>> _reportsFuture;
  late Future<List<CategoryModel>> _categoriesFuture;

  DateTime _dateFrom = DateTime.now().subtract(const Duration(days: 30));
  DateTime _dateTo = DateTime.now();
  String _selectedCategoryId = '-1';
  String _selectedCancellationId = '-1';

  final List<Map<String, String>> _cancellationFilters = const [
    {'label': 'All', 'value': '-1'},
    {'label': 'Cancel', 'value': 'cancel'},
    {'label': 'Non Cancel', 'value': 'noncancel'},
  ];

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _loadCategories();
    _reportsFuture = _loadReports();
  }

  Future<List<CategoryModel>> _loadCategories() async {
    try {
      return await CategoryService().getCategories();
    } catch (e) {
      debugPrint('Failed to load categories: $e');
      rethrow;
    }
  }

  String formatDateOnly(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<List<Report>> _loadReports({String? categoryId}) async {
    final baseUrl = await SharedPref().getBaseUrl();
    final tokenNo = await SharedPref().getdata();

    if (tokenNo == null || tokenNo.isEmpty) {
      throw Exception('Missing saved token');
    }

    return ReportApi().getReports(
      baseUrl,
      tokenNo,
      widget.location.groupId.toString(),
      formatDateOnly(_dateFrom),
      formatDateOnly(_dateTo),
      (categoryId ?? _selectedCategoryId) == '-1' ? null : (categoryId ?? _selectedCategoryId),
    );
  }

  void _reloadReports({String? categoryId}) {
    setState(() {
      _reportsFuture = _loadReports(categoryId: categoryId ?? _selectedCategoryId);
    });
  }

  List<Report> _filterByCancellation(List<Report> reports) {
    if (_selectedCancellationId == '-1') return reports;

    return reports.where((report) {
      final cancellation = report.cancellation.toLowerCase().replaceAll(
        RegExp(r'[^a-z0-9]'),
        '',
      );

      if (_selectedCancellationId == 'cancel') {
        return cancellation.contains('cancel') && !cancellation.contains('noncancel');
      }

      if (_selectedCancellationId == 'noncancel') {
        return cancellation.contains('noncancel') || cancellation.contains('noncancelled');
      }

      return true;
    }).toList();
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _dateFrom : _dateTo,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      if (isFrom) {
        _dateFrom = picked;
      } else {
        _dateTo = picked;
      }
      _reloadReports();
    });
  }

  void _showSummary(List<Report> reports) {
    final Map<String, double> agg = {};

    for (final r in reports) {
      final key = '${r.itemName.trim().toLowerCase()}|${r.unit.trim().toLowerCase()}';
      agg[key] = (agg[key] ?? 0) + r.qty;
    }

    final uniqueItems = agg.length;
    final totalQty = agg.values.fold<double>(0, (p, e) => p + e);

    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Summary', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Unique items: $uniqueItems'),
              Text('Total quantity: ${totalQty.toStringAsFixed(2)}'),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: ListView(
                  children: agg.entries.map((e) {
                    final parts = e.key.split('|');
                    final name = parts.first;
                    final unit = parts.length > 1 ? parts[1] : '';
                    return ListTile(
                      dense: true,
                      title: Text('${_capitalize(name)} ${unit.isNotEmpty ? '($unit)' : ''}'),
                      trailing: Text(e.value.toStringAsFixed(2)),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    const filterButtonWidth = 170.0;
    const filterButtonHeight = 48.0;

    return Scaffold(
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
                    onPressed: () => _reloadReports(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final reports = snapshot.data ?? [];
          final filteredReports = _filterByCancellation(reports);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      SizedBox(
                        width: filterButtonWidth,
                        height: filterButtonHeight,
                        child: OutlinedButton(
                          onPressed: () => _pickDate(isFrom: true),
                          child: Text('From: ${formatDateOnly(_dateFrom)}'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: filterButtonWidth,
                        height: filterButtonHeight,
                        child: OutlinedButton(
                          onPressed: () => _pickDate(isFrom: false),
                          child: Text('To: ${formatDateOnly(_dateTo)}'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: filterButtonWidth,
                        height: filterButtonHeight,
                        child: FutureBuilder<List<CategoryModel>>(
                          future: _categoriesFuture,
                          builder: (context, categorySnapshot) {
                            if (categorySnapshot.connectionState == ConnectionState.waiting) {
                              return const Center(
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              );
                            }

                            if (categorySnapshot.hasError) {
                              return OutlinedButton(
                                onPressed: () {
                                  setState(() {
                                    _categoriesFuture = _loadCategories();
                                  });
                                },
                                child: const Text('Retry categories'),
                              );
                            }

                            final fetchedCategories = categorySnapshot.data ?? [];

                            if (fetchedCategories.isEmpty) {
                              return const Center(child: Text('No categories'));
                            }

                            final dropdownItems = <DropdownMenuItem<String>>[
                              const DropdownMenuItem(value: '-1', child: Text('All')),
                              ...fetchedCategories.map((c) => DropdownMenuItem<String>(
                                    value: c.categoryID.toString(),
                                    child: Text(c.categoryName),
                                  )),
                            ];

                            final currentValue = dropdownItems.any((d) => d.value == _selectedCategoryId)
                                ? _selectedCategoryId
                                : '-1';

                            return DropdownButtonFormField<String>(
                              initialValue: currentValue,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              items: dropdownItems,
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() {
                                  _selectedCategoryId = value;
                                });
                                _reloadReports();
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: filterButtonWidth,
                        height: filterButtonHeight,
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedCancellationId,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          items: _cancellationFilters
                              .map((filter) => DropdownMenuItem<String>(
                                    value: filter['value'],
                                    child: Text(filter['label'] ?? ''),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _selectedCancellationId = value;
                              _reloadReports();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: filterButtonWidth,
                        height: filterButtonHeight,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => _showSummary(filteredReports),
                          child: const Text('Summary'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (filteredReports.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('No data available for the selected filters.'),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => _reloadReports(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredReports.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final report = filteredReports[index];
                      return Card(
                        child: ListTile(
                          title: Text(report.itemName),
                          subtitle: Text('Qty: ${report.qty} ${report.unit}'),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
