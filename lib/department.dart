import 'package:flutter/material.dart';
import 'KDSlocationmodel.dart';

class DepartmentScreen extends StatelessWidget {

  final List<KdSlocation> locations;

  const DepartmentScreen({
    super.key,
    required this.locations,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Locations'),
      ),
      body: ListView.builder(
        itemCount: locations.length,
        itemBuilder: (context, index) {

          final location = locations[index];

          return ListTile(
            title: Text(location.title),
            subtitle: Text(location.titleAlias),
          );
        },
      ),
    );
  }
}