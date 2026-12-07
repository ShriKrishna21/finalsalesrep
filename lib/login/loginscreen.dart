import 'dart:convert';
import 'package:finalsalesrep/admin/adminscreen.dart';
import 'package:finalsalesrep/agent/agentscreen.dart';
import 'package:finalsalesrep/circulationhead/circulationhead.dart';
import 'package:finalsalesrep/common_api_class.dart';
import 'package:finalsalesrep/database/masters.dart';
import 'package:finalsalesrep/regionalhead/reginoalheadscreen.dart';
import 'package:finalsalesrep/unit/circulationincharge/circulationinchargescreen.dart';
import 'package:finalsalesrep/unit/officestaff.dart/officestaffscreen.dart';
import 'package:finalsalesrep/unit/segmentincharge/segmentinchargescreen.dart';
import 'package:finalsalesrep/unit/unitmanager/unitmanagerscreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Loginscreen extends StatefulWidget {
  const Loginscreen({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> loginUser() async {
    setState(() => _isLoading = true);

    try {
      final username = usernameController.text.trim();
      final password = passwordController.text;

      final response = await http
          .post(
            Uri.parse(CommonApiClass.Loginscreen),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'params': {'login': username, 'password': password},
            }),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('LOGIN STATUS CODE: ${response.statusCode}');

      if (response.statusCode != 200) {
        _fail('Server error: ${response.statusCode}');
        return;
      }

      final rawJson = jsonDecode(response.body);
      final data = rawJson is Map ? rawJson['result'] : null;

      if (data is! Map) {
        debugPrint('LOGIN ERROR: ${rawJson is Map ? rawJson['error'] : rawJson}');
        _fail('Login failed: Invalid server response');
        return;
      }

      // Server sends false for empty fields
      String str(String key, {String fallback = ''}) {
        final v = data[key];
        return (v == null || v == false) ? fallback : v.toString();
      }

      if (str('code') != '200') {
        _fail('Username or Password is wrong');
        return;
      }

      final role = str('role');
      final status = str('status');

      if (role == 'agent' && status != 'active') {
        _fail('Your agent account status is "$status". '
            'Please contact CirculationIncharge.');
        return;
      }

      final Widget screen;
      switch (role) {
        case 'admin':
          screen = const Adminscreen();
          break;
        case 'Office_staff':
          screen = const OfficeStaffScreen();
          break;
        case 'agent':
          screen = const Agentscreen();
          break;
        case 'unit_manager':
          screen = const Unitmanagerscreen();
          break;
        case 'circulation_incharge':
          screen = const Circulationinchargescreen();
          break;
        case 'segment_incharge':
          screen = const Segmentinchargescreen();
          break;
        case 'region_head':
          screen = const Reginoalheadscreen();
          break;
        case 'circulation_head':
          screen = const CirculationHead();
          break;
        default:
          _fail('Unknown user role: $role');
          return;
      }

      final prefs = await SharedPreferences.getInstance();

      final sessionId = RegExp(r'session_id=([^;]+)')
          .firstMatch(response.headers['set-cookie'] ?? '')
          ?.group(1);
      if (sessionId != null) {
        await prefs.setString('session_id', sessionId);
      }

      await prefs.setString('apikey', str('api_key'));
      await prefs.setString('name', str('name'));
      await prefs.setString('agentname', str('name'));
      await prefs.setString('unit', str('unit'));
      await prefs.setString('role', role);
      await prefs.setString('userRole', role);
      await prefs.setInt('id', int.tryParse(str('user_id')) ?? 0);
      await prefs.setString('agentlogin', username);
      await prefs.setString('username', username);
      await prefs.setString('password', password);
      await prefs.setString('target', str('target', fallback: '0'));
      await prefs.setString('profile_image_base64', str('image_1920'));
      await prefs.setBool('isLoggedIn', true);

      // Load Agency Master (a failure here does not block login)
      try {
        final masterService = MasterService();
        await masterService.fetchAndSaveAgencyMaster();
        final agencies = await masterService.loadAgencyMaster();
        debugPrint('Total Agencies: ${agencies.length}');
      } catch (e) {
        debugPrint('Agency Master Error: $e');
      }

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => screen),
        (route) => false,
      );
    } catch (e, st) {
      debugPrint('LOGIN EXCEPTION: $e\n$st');
      _fail('Error: $e');
    }
  }

  // Stop the loader and show a red error message
  void _fail(String message) {
    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/loginbackground.jpg',
                fit: BoxFit.cover),
          ),
          Center(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                width: MediaQuery.of(context).size.width * 0.75,
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset('assets/images/logo.jpg',
                          height: MediaQuery.of(context).size.height / 4),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: usernameController,
                        validator: (v) => v!.trim().isEmpty
                            ? 'Username cannot be empty'
                            : null,
                        decoration: InputDecoration(
                          labelText: 'Username',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: passwordController,
                        obscureText: !_isPasswordVisible,
                        validator: (v) =>
                            v!.isEmpty ? 'Password cannot be empty' : null,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          suffixIcon: IconButton(
                            icon: Icon(_isPasswordVisible
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () => setState(() =>
                                _isPasswordVisible = !_isPasswordVisible),
                          ),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          fixedSize: const Size(250, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _isLoading
                            ? null
                            : () {
                                if (_formKey.currentState!.validate()) {
                                  loginUser();
                                }
                              },
                        child: _isLoading
                            ? const CircularProgressIndicator()
                            : const Text('LOGIN',
                                style: TextStyle(fontSize: 18)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}