import 'package:customer/screen/customer_list_screen.dart';
import 'package:customer/screen/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'services/api_service.dart';
import 'controller/auth_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService.init(); // SharedPreferences and Dio init
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize AuthController
    Get.put(AuthController());

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CustomerApp',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/customers', page: () => const CustomerListScreen()),
      ],
    );
  }
}
