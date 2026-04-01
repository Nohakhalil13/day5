import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';
import 'product.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkUserStatus();
  }

  void checkUserStatus() async {
    // 1. استني ثانيتين عشان اللوجو يبان
    await Future.delayed(Duration(seconds: 2));

    // 2. افتحي الـ SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    
    // 3. اقرئي الـ Token (لو مش موجود هيرجع null)
    String? token = prefs.getString('user_token');

    // 4. الـ Logic بتاع التوجيه
    if (token != null && token.isNotEmpty) {
      // لو فيه توكين روح للرئيسية فوراً
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ProductsScreen()),
      );
    } else {
      // لو مفيش روح للـ Login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart, size: 80, color: Colors.white),
            SizedBox(height: 20),
            CircularProgressIndicator(color: Colors.white), // شكل لطيف أثناء التحقق
          ],
        ),
      ),
    );
  }
}