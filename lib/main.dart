import 'package:flutter/material.dart';
// import'homepage.dart';
// import'loginpage.dart';
// import'kds_api.dart';
// import'datamodel.dart';
// import'sharedpref.dart';
import'splashscreen.dart';

void main () {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KDS',
      
      home: const Splashscreen(),
    );
  }
}



