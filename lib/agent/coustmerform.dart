import 'dart:convert';
import 'dart:io';
import 'package:finalsalesrep/agent/agentscreen.dart';
import 'package:finalsalesrep/common_api_class.dart';
import 'package:finalsalesrep/l10n/app_localization.dart';
import 'package:finalsalesrep/modelclasses/assignagency.dart';
import 'package:finalsalesrep/modelclasses/agencymodel.dart';
import 'package:flutter/services.dart';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// Placeholder customerform class
class coustmerform {
  Result? result;
  coustmerform({this.result});
  coustmerform.fromJson(Map<String, dynamic> json) {
    result = json['result'] != null ? Result.fromJson(json['result']) : null;
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (result != null) {
      data['result'] = result!.toJson();
    }
    return data;
  }
}

class Result {
  String? code;
  String? message;
  Result({this.code, this.message});
  Result.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    message = json['message'];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['code'] = code;
    data['message'] = message;
    return data;
  }
}

// OTP model class
class otp {
  String? jsonrpc;
  Null id;
  OtpResult? result;
  otp({this.jsonrpc, this.id, this.result});
  otp.fromJson(Map<String, dynamic> json) {
    jsonrpc = json['jsonrpc'];
    id = json['id'];
    result = json['result'] != null ? OtpResult.fromJson(json['result']) : null;
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['jsonrpc'] = jsonrpc;
    data['id'] = id;
    if (result != null) {
      data['result'] = result!.toJson();
    }
    return data;
  }
}

class OtpResult {
  String? status;
  String? message;
  OtpResult({this.status, this.message});
  OtpResult.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    return data;
  }
}

class Coustmer extends StatefulWidget {
  const Coustmer({super.key});
  @override
  State<Coustmer> createState() => _CoustmerState();
}

class _CoustmerState extends State<Coustmer> {


  String? _otpErrorMessage;
  File? faceImage;
  final ImagePicker _picker = ImagePicker();
  // bool _isOnline = false;
  bool _isofferTogle = false;
  bool _isemployed = false;
  bool _isLoading = false;
  int offerintresetedpeople = 0;
  int offernotintresetedpeople = 0;
  int count = 0;
  int addcount = 0;
  String latitude = "";
  String longitude = "";
  String? locationUrl = "";
  File? locationImage;
  String? _selectedJobType;
  String? _selectedGovDepartment;
  String? _selectedproffesion;
  String? _selectedPrivateProfession;
  String? _selectedCustomerType;
  String? _selectedPreviousNewspaper;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _otpController = TextEditingController();
  TextEditingController agency = TextEditingController();
  TextEditingController streetController = TextEditingController();
  TextEditingController landmarkController = TextEditingController();
  TextEditingController promoter = TextEditingController();
  TextEditingController age = TextEditingController();
  TextEditingController datecontroller = TextEditingController();
  TextEditingController timecontroller = TextEditingController();
  TextEditingController familyhead = TextEditingController();
  TextEditingController fathersname = TextEditingController();
  TextEditingController mothername = TextEditingController();
  TextEditingController spousename = TextEditingController();
  TextEditingController hno = TextEditingController();
  TextEditingController streetnumber = TextEditingController();
  TextEditingController city = TextEditingController();
  TextEditingController pincode = TextEditingController();
  TextEditingController adddress = TextEditingController();
  TextEditingController mobile = TextEditingController();
  TextEditingController reason_for_not_taking_eenadu = TextEditingController();
  TextEditingController job_designation = TextEditingController();
  TextEditingController job_proffesion = TextEditingController();
  TextEditingController privateCompanyController = TextEditingController();
  TextEditingController privatedesignationController = TextEditingController();
  TextEditingController privateProffesionController = TextEditingController();
  TextEditingController locationUrlController = TextEditingController();
  TextEditingController faceBase64Controller = TextEditingController();
  TextEditingController otherNewspaperController = TextEditingController();
  TextEditingController startCirculationController = TextEditingController();
  // NEW: Quantity Controller and Variable
  TextEditingController quantityController = TextEditingController(text: "1");
  int quantity = 1;
  String agents = '';
 List<Map<String, String>> getJobTypes(AppLocalizations localizations) {
  return [
    {'value': 'government_job', 'label': localizations.governmentJob},
    {'value': 'private_job', 'label': localizations.privateJob},
  ];
}

List<Map<String, String>> getGovDepartments(AppLocalizations localizations) {
  return [
    {'value': 'Central', 'label': localizations.central},
    {'value': 'PSU', 'label': localizations.psu},
    {'value': 'State', 'label': localizations.state},
  ];
}
  List<String> privateJobProfessions = [
    "Software Engineer",
    "Accountant",
    "Marketing Manager",
    "Sales Executive",
    "Graphic Designer",
    "HR Manager",
    "Project Manager",
    "Data Analyst",
    "Consultant",
    "Engineer",
    "Other"
  ];
List<Map<String, String>> getProfessions(AppLocalizations localizations) {
  return [
    {'value': 'farmer', 'label': localizations.farmer},
    {'value': 'doctor', 'label': localizations.doctor},
    {'value': 'teacher', 'label': localizations.teacher},
    {'value': 'lawyer', 'label': localizations.lawyer},
    {'value': 'Artist', 'label': localizations.artist},
  ];
}
 
 
 List<Map<String, String>> getPreviousNewspapers(
    AppLocalizations localizations) {
  return [
    {'value': 'Sakshi', 'label': localizations.sakshi},
    {'value': 'Andhra Jyothi', 'label': localizations.andhraJyothi},
    {'value': 'Namasthe Telangana', 'label': localizations.namastheTelangana},
    {'value': 'Deccan Chronicle', 'label': localizations.deccanChronicle},
    {'value': 'Times Of India', 'label': localizations.timesOfIndia},
    {'value': 'The Hindu', 'label': localizations.theHindu},
    {'value': 'Others', 'label': localizations.others},
  ];
}

List<Map<String, String>> getCustomerTypes(
    AppLocalizations localizations) {
  return [
    {'value': 'New User', 'label': localizations.newuser},
    {'value': 'Conversion', 'label': localizations.conversion},
    {'value': 'Old Eenadu User', 'label': localizations.oldeenaduuser},
  ];
}
  coustmerform? data;
  @override
  void initState() {
    super.initState();

    datecontroller.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    timecontroller.text = DateFormat('hh:mm a').format(DateTime.now());

    startCirculationController.text = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().add(const Duration(days: 1)));

    quantityController.text = "1";
    quantity = 1;

    _loadSavedData();
    getCurrentLocation();
  }
  // Future<void> _syncPending() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final agentapi = prefs.getString('apikey');
  //   if (agentapi != null) {
  //     await SyncManager().syncPendingForms(agentapi);
  //   }
  // }

  // Future<void> handleSubmit() async {
  //   final isValid = _formKey.currentState?.validate() ?? false;
  //   if (!isValid) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Please fill all required fields')),
  //     );
  //     return;
  //   }
  //   Map<String, dynamic> formMap = {
  //     "agent_name": agents,
  //     "agent_login": await SharedPreferences.getInstance()
  //         .then((p) => p.getString('agentlogin')),
  //     "unit_name": await SharedPreferences.getInstance()
  //         .then((p) => p.getString('unit')),
  //     "Agency": agency.text,
  //     "promoter": promoter.text,
  //     "date": datecontroller.text,
  //     "time": timecontroller.text,
  //     "family_head_name": familyhead.text,
  //     "father_name": fathersname.text,
  //     "mother_name": mothername.text,
  //     "spouse_name": spousename.text,
  //     "age": age.text,
  //     "house_number": hno.text,
  //     "street_number": streetnumber.text,
  //     "city": city.text,
  //     "pin_code": pincode.text,
  //     "address": adddress.text,
  //     "mobile_number": mobile.text,
  //     "reason_for_not_taking_eenadu_newsPaper":
  //         reason_for_not_taking_eenadu.text,
  //     "customer_type": _selectedCustomerType,
  //     "current_newspaper": _selectedCustomerType == "Conversion"
  //         ? (_selectedPreviousNewspaper ?? otherNewspaperController.text)
  //         : null,
  //     "free_offer_15_days": _isofferTogle,
  //     "employed": _isemployed,
  //     "job_type": _selectedJobType,
  //     "job_type_one": _selectedGovDepartment,
  //     "job_profession": job_proffesion.text,
  //     "job_designation": job_designation.text,
  //     "company_name": privateCompanyController.text,
  //     "profession": _selectedPrivateProfession == "Other"
  //         ? privateProffesionController.text
  //         : _selectedPrivateProfession ?? "",
  //     "job_designation_one": privatedesignationController.text,
  //     "latitude": latitude,
  //     "longitude": longitude,
  //     "street": streetController.text,
  //     "place": city.text,
  //     "location_address": landmarkController.text,
  //     "location_url": locationUrlController.text,
  //     "face_base64": faceBase64Controller.text,
  //     "Start_Circulating": startCirculationController.text,
  //     "quantity": quantity, // NEW: Quantity saved locally
  //   };
  //   if (!_isOnline) {
  //     await LocalDb().insertForm(formMap);
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('No internet: Form saved locally')),
  //     );
  //     await _refreshForm();
  //     return;
  //   }
  //   bool otpSent = await _sendOtp();
  //   if (!otpSent) return;
  //   _showOtpDialog();
  // }

  @override
  void dispose() {
    _otpController.dispose();
    agency.dispose();
    streetController.dispose();
    landmarkController.dispose();
    promoter.dispose();
    age.dispose();
    datecontroller.dispose();
    timecontroller.dispose();
    familyhead.dispose();
    fathersname.dispose();
    mothername.dispose();
    spousename.dispose();
    hno.dispose();
    streetnumber.dispose();
    city.dispose();
    pincode.dispose();
    adddress.dispose();
    mobile.dispose();
    reason_for_not_taking_eenadu.dispose();
    job_designation.dispose();
    job_proffesion.dispose();
    privateCompanyController.dispose();
    privatedesignationController.dispose();
    privateProffesionController.dispose();
    locationUrlController.dispose();
    faceBase64Controller.dispose();
    otherNewspaperController.dispose();
    startCirculationController.dispose();
    quantityController.dispose(); // NEW
    super.dispose();
  }

  // ... [All other methods like pickFaceImage, getCurrentLocation, etc. remain unchanged] ...
  Future<void> _loadSavedData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    final String? agentapi = prefs.getString('apikey');

    setState(() {
      agents = prefs.getString('name') ?? '';
      promoter.text = agents;
    });

    try {
      final response = await http.post(
        Uri.parse(
          "https://salesrep.esanchaya.com/api/get_current_pin_location",
        ),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "params": {
            "token": agentapi,
          }
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final agencyModel = assignagencymodel.fromJson(responseData);

        if (agencyModel.result?.success == true &&
            agencyModel.result?.data != null) {
          final agencyData = agencyModel.result!.data!;

          setState(() {
            agency.text = agencyData.locationName ?? '';
          });
        } else {
          setState(() {
            agency.clear();
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching agency: $e");
    }
  }

  Future<void> pickFaceImage() async {
    final XFile? img = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (img != null) {
      final bytes = await img.readAsBytes();
      setState(() {
        faceImage = File(img.path);
        faceBase64Controller.text = base64Encode(bytes);
      });
    }
  }

  Future<void> getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      await Geolocator.requestPermission();
      return;
    }
    // if (!_isOnline) return;
    try {
      Position currentPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      String googleMapsUrl =
          "https://www.google.com/maps/search/?api=1&query=${currentPosition.latitude},${currentPosition.longitude}";
      setState(() {
        latitude = currentPosition.latitude.toString();
        longitude = currentPosition.longitude.toString();
        locationUrl = googleMapsUrl;
        if (locationUrlController.text.isEmpty) {
          locationUrlController.text = googleMapsUrl;
        }
      });
      List<Placemark> placemarks = await placemarkFromCoordinates(
          currentPosition.latitude, currentPosition.longitude);
      Placemark placemark = placemarks[0];
      setState(() {
        if (streetController.text.isEmpty)
          streetController.text = placemark.street ?? "";
        if (city.text.isEmpty) city.text = placemark.locality ?? "";
        if (landmarkController.text.isEmpty)
          landmarkController.text = placemark.name ?? "";
        if (adddress.text.isEmpty) {
          final s = placemark.street ?? "";
          final l = placemark.locality ?? "";
          adddress.text = [s, l].where((e) => e.isNotEmpty).join(", ");
        }
        if (pincode.text.isEmpty) pincode.text = placemark.postalCode ?? "";
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error fetching address: $e")),
        );
      }
    }
  }

  Future<void> _launchUrl(Uri url) async {
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      print('Launch error: $e');
    }
  }

  Future<bool> _sendOtp() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? agentapi = prefs.getString('apikey');
    final String phone = mobile.text.trim();
    if (agentapi == null || phone.isEmpty || phone.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid token or phone number')),
      );
      return false;
    }
    final requestBody = {
      "params": {
        "token": agentapi,
        "phone": int.tryParse(phone) ?? 0,
      }
    };
    try {
      final response = await http.post(
        Uri.parse('https://salesrep.esanchaya.com/api/send_otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP sent successfully')),
        );
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send OTP: ${response.statusCode}')),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending OTP: $e')),
      );
      return false;
    }
  }

  Future<bool> _verifyOtp(String otpCode) async {
    final prefs = await SharedPreferences.getInstance();
    final String? agentapi = prefs.getString('apikey');
    final String phone = mobile.text.trim();
    if (agentapi == null || phone.isEmpty || otpCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid token, phone, or OTP')),
      );
      return false;
    }
    final requestBody = {
      "params": {
        "token": agentapi,
        "phone": phone,
        "otp": otpCode,
      }
    };
    try {
      final response = await http.post(
        Uri.parse('https://salesrep.esanchaya.com/api/verify_otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        final otpResponse = otp.fromJson(jsonResponse);
        if (otpResponse.result?.status == "success") {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(otpResponse.result?.message ??
                    'OTP verified successfully')),
          );
          return true;
        }else {
  _otpErrorMessage =
      otpResponse.result?.message ?? 'Invalid OTP. Please try again.';

  return false;
}
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to verify OTP: ${response.statusCode}')),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error verifying OTP: $e')),
      );
      return false;
    }
  }

void _showOtpDialog() {
  _otpErrorMessage = null;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (context, dialogSetState) {
          return AlertDialog(
            title: const Text('Enter OTP'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  decoration: InputDecoration(
                    labelText: 'OTP',
                    border: const OutlineInputBorder(),
                    errorText: _otpErrorMessage,
                  ),
                  onChanged: (value) {
                    if (_otpErrorMessage != null) {
                      dialogSetState(() {
                        _otpErrorMessage = null;
                      });
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        Navigator.of(dialogContext).pop();
                        _otpController.clear();
                      },
                child: const Text('Cancel'),
              ),

              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () async {
                        if (_otpController.text.trim().isEmpty) {
                          dialogSetState(() {
                            _otpErrorMessage = 'Please enter OTP';
                          });
                          return;
                        }

                        if (_otpController.text.trim().length != 4) {
                          dialogSetState(() {
                            _otpErrorMessage = 'OTP must be 4 digits';
                          });
                          return;
                        }

                        setState(() => _isLoading = true);

                        final isVerified =
                            await _verifyOtp(_otpController.text.trim());

                        if (!mounted) return;

                        setState(() => _isLoading = false);

                        if (isVerified) {
                          Navigator.of(dialogContext).pop();
                          _otpController.clear();

                          await _submitForm();
                        } else {
                          dialogSetState(() {
                            _otpErrorMessage =
                                _otpErrorMessage ?? 'Invalid OTP. Please try again.';
                          });
                        }
                      },
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Verify'),
              ),

              TextButton(
                onPressed: _isLoading
                    ? null
                    : () async {
                        setState(() => _isLoading = true);

                        final success = await _sendOtp();

                        if (!mounted) return;

                        setState(() => _isLoading = false);

                        if (success) {
                          dialogSetState(() {
                            _otpErrorMessage = null;
                          });
                          _otpController.clear();
                        }
                      },
                child: const Text('Resend OTP'),
              ),
            ],
          );
        },
      );
    },
  );
}



  Future<void> _submitForm() async {
    setState(() {
      _isLoading = true;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? agentapi = prefs.getString('apikey');
    final String? agentlog = prefs.getString('agentlogin');
    final String? unit = prefs.getString('unit');
    try {
      const url = 'https://salesrep.esanchaya.com/api/customer_form';
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "params": {
            "token": agentapi,
            "agent_name": agents,
            "agent_login": agentlog,
            "unit_name": unit,
            "Agency": agency.text,
            "promoter": promoter.text,
            "date": datecontroller.text,
            "time": timecontroller.text,
            "family_head_name": familyhead.text,
            "father_name": fathersname.text,
            "mother_name": mothername.text,
            "spouse_name": spousename.text,
            "age": age.text,
            "house_number": hno.text,
            "street_number": streetnumber.text,
            "city": city.text,
            "pin_code": pincode.text,
            "address": adddress.text,
            "mobile_number": mobile.text,
            "reason_for_not_taking_eenadu_newsPaper":
                reason_for_not_taking_eenadu.text,
            "customer_type": _selectedCustomerType,
          "current_newspaper": _selectedCustomerType == "Conversion"
    ? (_selectedPreviousNewspaper == "Others"
        ? otherNewspaperController.text.trim()
        : _selectedPreviousNewspaper)
    : null,
            "free_offer_15_days": _isofferTogle,
            "employed": _isemployed,
            "job_type": _selectedJobType,
            "job_type_one": _selectedGovDepartment,
            "job_profession": job_proffesion.text,
            "job_designation": job_designation.text,
            "company_name": privateCompanyController.text,
            "profession": _selectedPrivateProfession == "Other"
                ? privateProffesionController.text
                : _selectedPrivateProfession ?? "",
            "job_designation_one": privatedesignationController.text,
            "latitude": latitude,
            "longitude": longitude,
            "street": streetController.text,
            "place": city.text,
            "location_address": landmarkController.text,
            "location_url": locationUrlController.text,
            "face_base64": faceBase64Controller.text,
            "Start_Circulating": startCirculationController.text,
            "quantity": quantity, // NEW: Sent to server
          }
        }),
      );
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          data = coustmerform.fromJson(jsonResponse);
        });
        if (data?.result?.code == "200") {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Form submitted successfully")),
          );
          int houseVisited = prefs.getInt("house_visited") ?? 0;
          int targetLeft = prefs.getInt("target_left") ?? 0;
          int offerAccepted = prefs.getInt("offer_accepted") ?? 0;
          int offerRejected = prefs.getInt("offer_rejected") ?? 0;
          houseVisited += 1;
          if (targetLeft > 0) targetLeft -= 1;
          if (_isofferTogle) {
            offerAccepted += 1;
          } else {
            offerRejected += 1;
          }
          await prefs.setInt("house_visited", houseVisited);
          await prefs.setInt("target_left", targetLeft);
          await prefs.setInt("offer_accepted", offerAccepted);
          await prefs.setInt("offer_rejected", offerRejected);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Agentscreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    "Failed to submit form: ${data?.result?.message ?? 'Unknown error'}")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${response.statusCode}")),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $error")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Future<void> uploaddata() async {
  //   if (_formKey.currentState?.validate() ?? false) {
  //     setState(() {
  //       _isLoading = true;
  //     });

  //     final success = await _sendOtp();

  //     setState(() {
  //       _isLoading = false;
  //     });

  //     if (success) {
  //       _showOtpDialog();
  //     }
  //   } else {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Please fill all required fields'),
  //       ),
  //     );
  //   }
  // }

  void _showMissingFieldsDialog(List<String> missing) {
    final localizations = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(localizations.missingfields),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizations.pleasefillrequiredfields),
            SizedBox(height: 10),
            ...missing.map((f) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('• $f',
                      style: const TextStyle(
                          color: Colors.red, fontWeight: FontWeight.bold)),
                )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(localizations.ok),
          ),
        ],
      ),
    );
  }

  Future<void> uploaddata() async {
    final localizations = AppLocalizations.of(context)!;

    // Shows inline red errors under empty fields
    final formValid = _formKey.currentState?.validate() ?? false;

    // Collect missing mandatory fields for the popup
    final List<String> missing = [];
    if (familyhead.text.trim().isEmpty) missing.add(localizations.name);
    if (age.text.trim().isEmpty) missing.add(localizations.age);
    if (_selectedCustomerType == null) missing.add(localizations.customertype);

    // if (age.text.trim().isEmpty) missing.add(localizations.name);
    if (hno.text.trim().isEmpty) missing.add(localizations.houseNumber);
    if (streetnumber.text.trim().isEmpty) missing.add(localizations.streetNo);
    if (faceImage == null) missing.add(localizations.landmarkphoto);
    if (mobile.text.trim().length != 10) {
      missing.add('${localizations.mobilenumber} (10 digits)');
    }
    if (missing.isNotEmpty) {
      _showMissingFieldsDialog(missing);
      return;
    }

    if (!formValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = await _sendOtp();
    setState(() => _isLoading = false);

    if (success) {
      _showOtpDialog();
    }
  }

  void openGoogleMaps(String? latitude, String? longitude) {
    final Uri url = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');
    _launchUrl(url);
  }

  Future<void> _refreshForm() async {
    setState(() {
      _isofferTogle = false;
      _isemployed = false;
      _selectedJobType = null;
      _selectedGovDepartment = null;
      _selectedproffesion = null;
      _selectedPrivateProfession = null;
      _selectedCustomerType = null;
      _selectedPreviousNewspaper = null;
      agency.clear();
      promoter.clear();
      age.clear();
      fathersname.clear();
      mothername.clear();
      spousename.clear();
      familyhead.clear();
      hno.clear();
      streetnumber.clear();
      city.clear();
      pincode.clear();
      adddress.clear();
      mobile.clear();
      reason_for_not_taking_eenadu.clear();
      job_designation.clear();
      job_proffesion.clear();
      privateCompanyController.clear();
      privatedesignationController.clear();
      privateProffesionController.clear();
      locationUrlController.clear();
      faceBase64Controller.clear();
      otherNewspaperController.clear();
      startCirculationController.clear();
      streetController.clear();
      landmarkController.clear();
      datecontroller.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
      timecontroller.text = DateFormat('hh:mm a').format(DateTime.now());
      startCirculationController.text = DateFormat('yyyy-MM-dd')
          .format(DateTime.now().add(const Duration(days: 1)));
      latitude = "";
      longitude = "";
      locationUrl = "";
      quantity = 1;
      quantityController.text = "1";
    });
    await _loadSavedData();
    await getCurrentLocation();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Form refreshed successfully")),
    );
  }

  Future<void> _selectStartCirculationDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      setState(() {
        startCirculationController.text =
            DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        foregroundColor: Colors.black,
        backgroundColor: Colors.white,
        title: Text(
          localizations.customerform,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 30,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshForm,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 30),
                  textformfeild(
                    controller: agency,
                    label: localizations.agencyname,
                    need: true,
                    readOnly: true,
                    hunttext: "Agency cannot be empty",
                  ),
                  const SizedBox(height: 10),
                  textformfeild(
                    controller: promoter,
                    label: localizations.promotername,
                    need: true,
                    hunttext: "Promoter cannot be empty",
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: date(
                          needed: true,
                          Dcontroller: datecontroller,
                          date: localizations.date,
                          inputType: TextInputType.datetime,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: date(
                          needed: true,
                          Dcontroller: timecontroller,
                          date: localizations.time,
                          inputType: TextInputType.datetime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    localizations.subscriberDetails,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                TextFormField(
  controller: familyhead,
  keyboardType: TextInputType.name,
  textCapitalization: TextCapitalization.words,
  inputFormatters: [
    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
  ],
  decoration: InputDecoration(
    labelText: "${localizations.name} *",
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
    ),
  ),
  validator: (value) {
    if (value == null || value.trim().isEmpty) {
      return localizations.nameCannotBeEmpty;
    }

    if (!RegExp(r"^[a-zA-Z]+(?: [a-zA-Z]+)*$").hasMatch(value.trim())) {
      return "Only alphabets and spaces are allowed";
    }

    return null;
  },
),
                  const SizedBox(height: 10),
            TextFormField(
  controller: age,
  keyboardType: TextInputType.number,
  maxLength: 2,
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(2),
  ],
  decoration: InputDecoration(
    labelText: "${localizations.age} *",
    counterText: '',
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
    ),
  ),
  validator: (value) {
    if (value == null || value.trim().isEmpty) {
      return localizations.ageCannotBeEmpty;
    }

    final ageValue = int.tryParse(value);

    if (ageValue == null) {
      return "Enter a valid age";
    }

    if (ageValue < 18 || ageValue > 99) {
      return "Age must be between 18 and 99";
    }

    return null;
  },
),
                  const SizedBox(height: 5),
                  Text(
                    localizations.addressDetails,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: textformfeild(
                          controller: hno,
                          label: localizations.houseNumber,
                          need: true,
                          hunttext: localizations.houseNumberCannotBeEmpty,
                          keyboardType: TextInputType.text,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: textformfeild(
                          controller: streetnumber,
                          hunttext: localizations.streetnumbercannotbeempty,
                          label: localizations.streetNo,
                          need: true,
                          keyboardType: TextInputType.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: textformfeild(
                          hunttext: localizations.citycannotbeempty,
                          controller: city,
                          label: localizations.city,
                          keyboardType: TextInputType.text,
                          readOnly: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: textformfeild(
                          hunttext: "Pin code cannot be empty",
                          maxvalue: 6,
                          controller: pincode,
                          label: localizations.pinCode,
                          keyboardType: TextInputType.number,
                          readOnly: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  textformfeild(
                    controller: adddress,
                    label: localizations.address,
                    readOnly: true,
                  ),
                  const SizedBox(height: 10),
                  textformfeild(
                    controller: streetController,
                    label: localizations.streetNo,
                    hunttext: localizations.streetnumbercannotbeempty,
                    need: true,
                    readOnly: true,
                  ),
                  const SizedBox(height: 10),
                  textformfeild(
                    controller: landmarkController,
                    label: localizations.landmark,
                    hunttext: localizations.landmarkcannotbeempty,
                    need: true,
                    readOnly: true,
                  ),
                  SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      text: localizations.landmarkphoto,
                      style: TextStyle(fontWeight: FontWeight.bold),
                      children: [
                        TextSpan(
                          text: ' *',
                          style: TextStyle(
                              color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: pickFaceImage,
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: faceImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(faceImage!, fit: BoxFit.cover),
                            )
                          : Center(child: Text(localizations.taptoselectimage)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: () {
                      openGoogleMaps(latitude, longitude);
                    },
                    child: Text(
                      localizations.openlocationingooglemaps,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  // NEWSPAPER DETAILS WITH QUANTITY
                  Text(
                    localizations.newsPaperDetails,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // QUANTITY ROW (RIGHT CORNER)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        localizations.quantity,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              if (quantity > 1) {
                                setState(() {
                                  quantity--;
                                  quantityController.text = quantity.toString();
                                });
                              }
                            },
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          SizedBox(
                            width: 50,
                            child: TextFormField(
                              controller: quantityController,
                              textAlign: TextAlign.center,
                              keyboardType: TextInputType.number,
                              readOnly: true,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                quantity++;
                                quantityController.text = quantity.toString();
                              });
                            },
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _selectedCustomerType,
                    hint: Text(localizations.customertype),
                    isExpanded: true,
                items: getCustomerTypes(localizations).map((item) {
  return DropdownMenuItem<String>(
    value: item['value'],
    child: Text(item['label']!),
  );
}).toList(),
                    onChanged: (String? newValue) {
                                                  FocusScope.of(context).unfocus();

                      setState(() {
                        _selectedCustomerType = newValue;
                        if (newValue != "Conversion") {
                          _selectedPreviousNewspaper = null;
                          otherNewspaperController.clear();
                        }
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return localizations.pleaseSelectCustomerType;
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: localizations.customertype,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                  ),
                  if (_selectedCustomerType == "Conversion") ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _selectedPreviousNewspaper,
                      hint:  Text(localizations.currentNewspaper),
                      isExpanded: true,
                    items: getPreviousNewspapers(localizations).map((item) {
  return DropdownMenuItem<String>(
    value: item['value'],
    child: Text(item['label']!),
  );
}).toList(),
                      onChanged: (String? newValue) {
                                                    FocusScope.of(context).unfocus();

                        setState(() {
                          _selectedPreviousNewspaper = newValue;
                          if (newValue != "Others") {
                            otherNewspaperController.clear();
                          }
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return "Please select a newspaper";
                        }

                        if (value == "Others" &&
                            otherNewspaperController.text.trim().isEmpty) {
                          return "Please enter other newspaper name";
                        }

                        return null;
                      },
                      decoration:  InputDecoration(
                        labelText: localizations.currentNewspaper,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                      ),
                    ),
                    if (_selectedPreviousNewspaper == "Others") ...[
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: otherNewspaperController,
                        keyboardType: TextInputType.text,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: localizations.otherNewspaper,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (_selectedPreviousNewspaper == "Others" &&
                              (value == null || value.trim().isEmpty)) {
                            return "Please enter other newspaper name";
                          }

                          return null;
                        },
                      ),
                    ],
                  ],
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 70,
                    width: double.infinity,
                    child: TextFormField(
                      controller: startCirculationController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: localizations.startcirculation,
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(color: Colors.black),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide:
                              const BorderSide(color: Colors.black, width: 4),
                        ),
                        suffixIcon: const Icon(Icons.calendar_today),
                      ),
                      onTap: _selectStartCirculationDate,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localizations
                              .startcirculationdatecannotbeempty;
                        }
                        return null;
                      },
                    ),
                  ),
                  // ... [Rest of the form (Employed?, Job details, Mobile, Submit button) remains exactly the same] ...
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          localizations.employed,
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        _isemployed ? localizations.yes : localizations.no,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _isemployed ? Colors.green : Colors.red,
                        ),
                      ),
                      Switch(
                        inactiveThumbColor: Colors.white,
                        activeTrackColor: Colors.green,
                        inactiveTrackColor: Colors.red,
                        value: _isemployed,
                        onChanged: (value) {
                            FocusScope.of(context).unfocus();

                          setState(() {
                            _isemployed = value;
                            _selectedJobType = null;
                            _selectedGovDepartment = null;
                            privateCompanyController.clear();
                            privateProffesionController.clear();
                            _selectedPrivateProfession = null;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  if (_isemployed)
                    DropdownButtonFormField<String>(
                      value: _selectedJobType,
                      hint:  Text(localizations.jobtype),
                      isExpanded: true,
                  items: getJobTypes(localizations).map((item) {
  return DropdownMenuItem<String>(
    value: item['value'],
    child: Text(item['label']!),
  );
}).toList(),
                      onChanged: (String? newValue) {
                                                    FocusScope.of(context).unfocus();

                        setState(() {
                          _selectedJobType = newValue;
                          _selectedGovDepartment = null;
                          privateCompanyController.clear();
                          privateProffesionController.clear();
                          _selectedPrivateProfession = null;
                        });
                      },
                      decoration:  InputDecoration(
                        labelText: localizations.jobtype,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                      ),
                    ),
                  if (_selectedJobType == "government_job") ...[
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: _selectedGovDepartment,
                      hint: const Text("Select Department"),
                      isExpanded: true,
                    items: getGovDepartments(localizations).map((item) {
  return DropdownMenuItem<String>(
    value: item['value'],
    child: Text(item['label']!),
  );
}).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedGovDepartment = newValue;
                        });
                      },
                      decoration:  InputDecoration(
                        labelText: localizations.governmentJob,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                      ),
                    ),
                    if (_selectedGovDepartment != null) ...[
                      const SizedBox(height: 10),
                      textformfeild(
                        hunttext: "Field cannot be empty",
                        controller: job_designation,
                        label: localizations.jobDesignation
,
                      ),
                      const SizedBox(height: 10),
                      textformfeild(
                        hunttext: "Field cannot be empty",
                        controller: job_proffesion,
                        label: localizations.jobDepartment,
                      ),
                    ],
                  ],
                  if (_selectedJobType == "private_job") ...[
                    const SizedBox(height: 10),
                    textformfeild(
                      hunttext: "Field cannot be empty",
                      controller: privateCompanyController,
                      label: "Company Name",
                    ),
                    const SizedBox(height: 10),
                    textformfeild(
                      hunttext: "Field cannot be empty",
                      controller: privatedesignationController,
                      label: "Designation",
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _selectedPrivateProfession,
                      hint: Text(localizations.profession),
                      isExpanded: true,
                      items: privateJobProfessions.map((String profession) {
                        return DropdownMenuItem<String>(
                          value: profession,
                          child: Text(profession),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedPrivateProfession = newValue;
                          if (newValue != "Other") {
                            privateProffesionController.clear();
                          }
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return "Please select a profession";
                        }
                        if (value == "Other" &&
                            privateProffesionController.text.isEmpty) {
                          return "Please enter other profession";
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: "Profession",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                      ),
                    ),
                    if (_selectedPrivateProfession == "Other") ...[
                      const SizedBox(height: 10),
                      textformfeild(
                        hunttext: "Please enter other profession",
                        controller: privateProffesionController,
                        label: "Other Profession",
                        need: false,
                        keyboardType: TextInputType.text,
                      ),
                    ],
                  ],
       if (!_isemployed)
  FormField<String>(
    initialValue: _selectedproffesion,
    validator: (value) {
      if (value == null || value.isEmpty) {
        return "Please select a profession";
      }
      return null;
    },
    builder: (field) {
      final selectedProfession = getProfessions(localizations)
          .where((item) => item['value'] == _selectedproffesion)
          .firstOrNull;

      return InkWell(
        onTap: () async {
          // First close the mobile keyboard
          FocusManager.instance.primaryFocus?.unfocus();

          // Wait until keyboard is completely closed
          await Future.delayed(
            const Duration(milliseconds: 300),
          );

          if (!mounted) return;

          final selected = await showModalBottomSheet<String>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            builder: (context) {
              final professions = getProfessions(localizations);

              return SafeArea(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        "Select Profession",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...professions.map((item) {
                      return ListTile(
                        title: Text(item['label']!),
                        onTap: () {
                          Navigator.pop(context, item['value']);
                        },
                      );
                    }),
                  ],
                ),
              );
            },
          );

          if (selected != null && mounted) {
            setState(() {
              _selectedproffesion = selected;
            });

            field.didChange(selected);
          }
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: localizations.profession,
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            suffixIcon: const Icon(Icons.arrow_drop_down),
            errorText: field.errorText,
          ),
          child: Text(
            selectedProfession?['label'] ?? localizations.profession,
            style: TextStyle(
              fontSize: 16,
              color: selectedProfession == null
                  ? Colors.grey
                  : Colors.black,
            ),
          ),
        ),
      );
    },
  ),
                  const SizedBox(height: 20),

               TextFormField(
  controller: mobile,
  maxLength: 10,
  keyboardType: TextInputType.number,
  textInputAction: TextInputAction.done,

  onFieldSubmitted: (_) {
    FocusScope.of(context).unfocus();
  },

  inputFormatters: <TextInputFormatter>[
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(10),
  ],

  decoration: InputDecoration(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
    counterText: '',
    label: RichText(
      text: TextSpan(
        text: localizations.mobilenumber,
        style: const TextStyle(color: Colors.black54),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: Colors.red),
          ),
        ],
      ),
    ),
  ),

  validator: (value) {
    if (value == null || value.isEmpty) {
      return localizations.pleaseEnterMobileNumber;
    }

    if (value.length != 10) {
      return "Mobile number must be exactly 10 digits";
    }

    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(value)) {
      return localizations.enterValidIndianMobileNumber;
    }

    if (RegExp(r'^(\d)\1{9}$').hasMatch(value)) {
      return "Repeated numbers are not allowed";
    }

    if ([
      "1234567890",
      "0123456789",
      "9876543210",
      "0987654321",
    ].contains(value)) {
      return "Sequential numbers are not allowed";
    }

    return null;
  },
),
         
         
                  const SizedBox(height: 20),
                  Center(
                    child: _isLoading
                        ? const CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.blue),
                          )
                        : GestureDetector(
                            onTap: () async {
                              await uploaddata();
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(50)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 5.0,
                                    spreadRadius: 1.0,
                                    offset: const Offset(0, 3),
                                  )
                                ],
                              ),
                              height: MediaQuery.of(context).size.height / 18,
                              width: MediaQuery.of(context).size.height / 5,
                              child: Center(
                                child: Text(
                                  localizations.submit,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize:
                                        MediaQuery.of(context).size.height / 45,
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget imagePickerBox(File? image, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          border: Border.all(color: Colors.black),
        ),
        child: image != null
            ? Image.file(image, fit: BoxFit.cover)
            : const Center(
                child: Text(
                  "Tap to select image",
                  style: TextStyle(color: Colors.black),
                ),
              ),
      ),
    );
  }
}

SizedBox date({
  required TextEditingController Dcontroller,
  required String date,
  bool needed = false,
  required TextInputType inputType,
}) {
  return SizedBox(
    height: 50,
    width: 180,
    child: TextFormField(
      keyboardType: inputType,
      controller: Dcontroller,
      readOnly: needed,
      decoration: InputDecoration(
        labelText: date,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.black),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.black, width: 4),
        ),
      ),
    ),
  );
}

SizedBox textformfeild({
  required TextEditingController controller,
  required String label,
  String? hunttext,
  String? textForCounter,
  int? maxvalue,
  bool need = false,
  bool readOnly = false,
  TextInputType keyboardType = TextInputType.text,
}) {
  return SizedBox(
    height: label == "Mobile Number" ? 85 : 70,
    width: double.infinity,
    child: TextFormField(
      validator: need
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return hunttext ?? "$label is required";
              }
              return null;
            }
          : null,
      readOnly: readOnly,
      keyboardType: keyboardType,
      controller: controller,
      maxLength: maxvalue,
      decoration: InputDecoration(
        counterText: textForCounter,
        label: need
            ? Text.rich(
                TextSpan(
                  text: label,
                  children: const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(
                          color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              )
            : Text(label),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.black),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.black, width: 4),
        ),
      ),
    ),
  );
}
