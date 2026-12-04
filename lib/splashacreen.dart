
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:finalsalesrep/login/loginscreen.dart';
import 'package:finalsalesrep/admin/adminscreen.dart';
import 'package:finalsalesrep/agent/agentscreen.dart';
import 'package:finalsalesrep/circulationhead/circulationhead.dart';
import 'package:finalsalesrep/regionalhead/reginoalheadscreen.dart';
import 'package:finalsalesrep/unit/circulationincharge/circulationinchargescreen.dart';
import 'package:finalsalesrep/unit/segmentincharge/segmentinchargescreen.dart';
import 'package:finalsalesrep/unit/unitmanager/unitmanagerscreen.dart';
import 'package:finalsalesrep/unit/officestaff.dart/officestaffscreen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {

    await Future.delayed(const Duration(seconds: 1));

    final prefs = await SharedPreferences.getInstance();

    final bool isLoggedIn =
        prefs.getBool("isLoggedIn") ?? false;

    final String role =
        (prefs.getString("userRole") ?? "").trim().toLowerCase();

    debugPrint("========== SPLASH DEBUG ==========");
    debugPrint("isLoggedIn: $isLoggedIn");
    debugPrint("userRole: $role");

    Widget nextScreen;

    if (!isLoggedIn) {
      nextScreen = const Loginscreen();
    } else {

      switch (role) {

        case 'admin':
          nextScreen = const Adminscreen();
          break;

        case 'office_staff':
          nextScreen = const OfficeStaffScreen();
          break;

        case 'agent':
          nextScreen = const Agentscreen();
          break;

        case 'unit_manager':
          nextScreen = const Unitmanagerscreen();
          break;

        case 'circulation_incharge':
          nextScreen = const Circulationinchargescreen();
          break;

        case 'segment_incharge':
          nextScreen = const Segmentinchargescreen();
          break;

        case 'region_head':
          nextScreen = const Reginoalheadscreen();
          break;

        case 'circulation_head':
          nextScreen = const CirculationHead();
          break;

        default:
          debugPrint("Unknown role: $role");
          await prefs.setBool("isLoggedIn", false);
          nextScreen = const Loginscreen();
      }
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => nextScreen,
      ),
    );
  }

  @override
 Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.white,
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/logo.jpg',
            height: 120,
          ),
          const SizedBox(height: 25),
          // const CircularProgressIndicator(),
        ],
      ),
    ),
  );
}
}
