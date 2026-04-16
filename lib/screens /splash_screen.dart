// ignore_for_file: use_build_context_synchronously, dead_code, unnecessary_null_comparison

import 'package:chatra/constraints/constraints.dart';
import 'package:chatra/helper/services/auth_services.dart';
import 'package:chatra/screens%20/login_screen.dart';
import 'package:chatra/screens%20/home_screen.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {
      if (AuthService.user != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Image.asset('assets/images/chat.png', width: mq.width * .45),
          ),

          Positioned(
            bottom: mq.height * .08,
            width: mq.width,
            child: const Text(
              "Welcome app ..",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
