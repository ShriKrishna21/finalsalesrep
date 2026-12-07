
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF512DA8),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    _checkLogin();
  }

  // Existing Login Navigation - Unchanged
  Future<void> _checkLogin() async {

    await Future.delayed(const Duration(seconds: 3));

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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF512DA8),
        systemNavigationBarIconBrightness: Brightness.light,
      ),

      child: Scaffold(
        backgroundColor: const Color(0xFF0D47A1),

        body: SizedBox.expand(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0D47A1),
                  Color(0xFF1565C0),
                  Color(0xFF512DA8),
                ],
              ),
            ),

            child: Stack(
              children: [

                // Background Decorative Circle 1
                Positioned(
                  top: -90,
                  right: -70,
                  child: Container(
                    height: 250,
                    width: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.07),
                    ),
                  ),
                ),

                // Background Decorative Circle 2
                Positioned(
                  bottom: 100,
                  left: -100,
                  child: Container(
                    height: 280,
                    width: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.06),
                    ),
                  ),
                ),

                // Safe Content Area
                SafeArea(
                  child: Column(
                    children: [

                      // Main App Content
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [

                              const Text(
                                'WELCOME TO',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  letterSpacing: 4,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              const SizedBox(height: 22),

                              // eSanchaya Main Logo
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.18),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),

                                child: Image.asset(
                                  'assets/images/logo.jpg',
                                  height: 135,
                                  width: 135,
                                  fit: BoxFit.contain,
                                ),
                              ),

                              const SizedBox(height: 22),

                              const Text(
                                'E-PROMOTIONS',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Powered By Card
                      Container(
                        width: 285,
                        padding: const EdgeInsets.symmetric(
                          vertical: 13,
                          horizontal: 12,
                        ),
                        margin: const EdgeInsets.only(bottom: 12),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 15,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),

                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            const Text(
                              'POWERED BY',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 3,
                                color: Color(0xFF555555),
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Image.asset(
                              'assets/images/Sunbright Circuit Tech Logo.png',
                              height: 58,
                              width: 175,
                              fit: BoxFit.contain,
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'A Division of Sunbright Multimedia Services LLP',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 9,
                                color: Color(0xFF666666),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Copyright
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '© ${DateTime.now().year} Sunbright Multimedia Services LLP',
                          style: const TextStyle(
                            fontSize: 9,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
