import 'package:flutter/material.dart';
import 'package:kidapp/kds_api.dart';
import 'package:kidapp/location_api.dart';
import 'baseurl.dart';
import 'homepage.dart';
import 'sharedpref.dart';
import 'KDSlocationmodel.dart';

import 'department.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  TextEditingController textEditingController = TextEditingController();

  TextEditingController idController = TextEditingController();

  @override
  void dispose() {
    textEditingController.dispose();
    idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,

       
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const BaseUrl()),
          );
        },
        icon: const Icon(Icons.link),
        label: const Text('Link'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              const SizedBox(height: 20),

              // Name Field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),

                child: TextField(
                  controller: textEditingController,

                  decoration: const InputDecoration(
                    icon: Icon(Icons.lock, size: 30, color: Colors.black),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                    ),

                    labelText: 'Access Code',
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ID Field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),

                child: TextField(
                  controller: idController,

                  decoration: const InputDecoration(
                    icon: Icon(Icons.badge, size: 30, color: Colors.black),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                    ),

                    labelText: 'Enter ID',
                  ),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () async {
                  String name = textEditingController.text.trim();
                  String id = idController.text.trim();
                  String baseUrl = await SharedPref().getBaseUrl();

                  if (name.isEmpty || id.isEmpty) {
                    debugPrint('login false: empty fields');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter name and ID')),
                    );
                    return;
                  }

                  if (baseUrl.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please set the base URL first'),
                      ),
                    );
                    return;
                  }

                  try {
                    final dm = await Apiservice().login(
                      username: name,
                      password: name,
                      appCode: id,
                      deviceCode: "",
                      tokenNo: "",
                      baseUrl: baseUrl,
                    );
                    debugPrint('login true: ${dm.tokenNo}');
                    await SharedPref().savedata(dm.tokenNo);
                    await LocationService().getLocations(
                      baseUrl: baseUrl,
                      tokenNo: dm.tokenNo,
                    );
                    if (!mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyHomePage(),
                      ),
                    );
                  } catch (e) {
                    debugPrint('login false: $e');
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Login failed: $e')));
                  }
                },

                child: const Text(
                  'Login',

                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
