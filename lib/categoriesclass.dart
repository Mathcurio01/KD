import 'package:flutter/material.dart';

import 'categoriesapi.dart';
import 'categoriesmodel.dart';
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {

  final CategoryService service = CategoryService();

  late Future<List<CategoryModel>> futureCategories;

  @override
  void initState() {
    super.initState();

    futureCategories = service.getCategories();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Categories"),
      ),

      body: FutureBuilder<List<CategoryModel>>(

        future: futureCategories,

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("No Data Found"),
            );
          }

          final categories = snapshot.data!;

          return ListView.builder(
            itemCount: categories.length,

            itemBuilder: (context, index) {

              final category = categories[index];

              return Card(
                child: ListTile(
                  title: Text(category.categoryName),

                  subtitle: Text(category.categoryDesc),

                  trailing: Text(
                    category.categoryID.toString(),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}