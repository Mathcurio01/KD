import 'package:flutter/material.dart';
import'KDSlocationmodel.dart';
import'lscreen.dart';
import'location_api.dart';
import 'sharedpref.dart';
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  List<KdSlocation> locations = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {

    try {

      final api = LocationService();
      final baseUrl = await SharedPref().getBaseUrl();
      final tokenNo = await SharedPref().getdata();

      if (tokenNo == null || tokenNo.isEmpty) {
        throw Exception('Missing saved token');
      }

      final result = await api.getLocations(
        baseUrl: baseUrl,
        tokenNo: tokenNo,
      );

      setState(() {
        locations = result;
        isLoading = false;
      });

    } catch (e) {

      setState(() {
        isLoading = false;
      });

      debugPrint('location load failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Departments'),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )

          : ListView.builder(
              itemCount: locations.length,

              itemBuilder: (context, index) {

                final item = locations[index];

                return Card(
                  child: ListTile(
                    title: Text(item.title),
                    subtitle: Text(item.titleAlias),

                    onTap: () {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LScreen(
                            location: item,
                          ),
                        ),
                      );

                    },
                  ),
                );
              },
            ),
    );
  }
}
