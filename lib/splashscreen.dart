import 'package:flutter/material.dart';
import'loginpage.dart';
import'homepage.dart';
// import'kds_api.dart';
import'sharedpref.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}
class _SplashscreenState extends State<Splashscreen> {
 
  @override
  void initState(){
    super.initState();
    Future.delayed(const Duration(seconds: 3), checklogin);
  }
  Future <void> checklogin() async{
    bool isLoggedIn = await SharedPref().isLoggedIn();
    if (!mounted) return;
    if(isLoggedIn){
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> const MyHomePage()));
    }
    else{
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> const LoginPage()));
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        
        child:  CircularProgressIndicator(),
      ),
    );
  }
}