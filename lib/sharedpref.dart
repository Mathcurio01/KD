import 'package:shared_preferences/shared_preferences.dart';

class SharedPref {
  static const String defaultBaseUrl = 'https://devatithi.intradeplus.com';

  Future<void> savedata(String tokenno) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('tokenno', tokenno);
  }

  Future<void> saveBaseUrl(String baseUrl) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('baseUrl', baseUrl);
  }

  Future<String> getBaseUrl() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('baseUrl') ?? defaultBaseUrl;
  }

  Future<void> removeBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('baseUrl');
  }


  Future<String?> getdata() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('tokenno');
  }

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('tokenno');
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('tokenno');
  }
}
