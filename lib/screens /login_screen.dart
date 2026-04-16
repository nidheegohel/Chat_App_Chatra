// import 'dart:developer';

// ignore_for_file: unrelated_type_equality_checks, use_build_context_synchronously

import 'dart:developer';
import 'dart:io';

import 'package:chatra/constraints/colors.dart';
import 'package:chatra/constraints/constraints.dart';
import 'package:chatra/helper/services/auth_services.dart';
import 'package:chatra/helper/utils/dialogs.dart';
import 'package:chatra/screens%20/home_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isAnimated = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(microseconds: 500), () {
      setState(() {
        _isAnimated = true;
      });
    });
  }

  Future<bool> _checkInternet() async {
    var connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult == ConnectivityResult.none) {
      return false;
    }

    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  void _handleGoogleLogin() async {
    Dialogs.showProgressBar(context);
    bool hasInternet = await _checkInternet();

    if (!hasInternet) {
      Navigator.pop(context);
      Dialogs.showSnackbar(context, "No Internet Connection");
      return;
    }

    try {
      UserCredential? userCredential = await _signInWithGoogle();

      if (userCredential != null) {
        log("User: ${userCredential.user}");
        log("Email: ${userCredential.user?.email}");
        log("Info: ${userCredential.additionalUserInfo}");

        if (await AuthService.userExists()) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          await AuthService.createUser().then(
            (value) => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            ),
          );
        }

        // Navigator.pop(context);

        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => const HomeScreen(),
        //   ),
        // );
      }
    } catch (e) {
      Navigator.pop(context);
      log("Google Login Error: $e");
      Dialogs.showSnackbar(context, "Login Failed");
    }
  }

  Future<UserCredential?> _signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        log("User cancelled login");
        return null;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      log("Google Sign-In Error: $e");
      return null;
    }
  }

  // signOut() async {
  //   await FirebaseAuth.instance.signOut();
  //   await GoogleSignIn.instance.signOut();
  // }

  @override
  Widget build(BuildContext context) {
    // mq = MediaQuery.of(context).size;
    return Scaffold(
      // backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text("Welcom to Chatra"),
        automaticallyImplyActions: false,
      ),
      body: Center(
        child: Stack(
          children: [
            AnimatedPositioned(
              top: mq.height * .15,
              width: mq.width * .5,
              right: _isAnimated ? mq.width * .25 : -mq.width * .5,
              duration: Duration(seconds: 1),
              child: Image.asset('assets/images/chat.png'),
            ),
            Positioned(
              bottom: mq.height * .15,
              width: mq.width * .9,
              left: mq.width * .05,
              height: mq.height * .06,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: orange),
                onPressed: () {
                  _handleGoogleLogin();
                  // Navigator.pushReplacement(
                  //   context,
                  //   MaterialPageRoute(builder: (_) => HomeScreen()),
                  // );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      "assets/images/google.png",
                      width: 24,
                      height: 24,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "Login with Google",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
