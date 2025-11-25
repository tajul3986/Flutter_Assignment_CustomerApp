import 'package:get/get.dart';
import '../services/api_service.dart';

class AuthController extends GetxController {
  final isAuthenticated = false.obs;
  final isLoading = true.obs;
  final token = ''.obs;
  static const demoUser = 'admin@gmail.com';
  static const demoPass = 'admin1234';
  static const demoComId = '1';

  @override
  void onInit() {
    super.onInit();
    _loadToken();
  }

  Future<void> _loadToken() async {
    isLoading.value = true;
    final prefs = ApiService.prefs;
    final t = prefs.getString('auth_token') ?? '';
    if (t.isNotEmpty) {
      token.value = t;
      isAuthenticated.value = true;
    } else {
      isAuthenticated.value = false;
    }
    isLoading.value = false;
  }

  Future<void> login({required String userName, required String password, String comId = demoComId}) async {
    try {
      isLoading.value = true;
      final path = 'LogIn';
      final query = {
        'UserName': userName,
        'Password': password,
        'ComId': comId,
      };

      final resp = await ApiService.get(path, query: query);
      final data = resp.data;
      String? receivedToken;
      if (data is Map) {
        if (data.containsKey('token')) {
          receivedToken = data['token']?.toString();
        } else if (data.containsKey('Token')) {
          receivedToken = data['Token']?.toString();
        } else if (data.containsKey('message') && data['message'] is String && (data['message'] as String).contains('token=')) {
          // sometimes token returned inside message - weak heuristic
          final msg = data['message'] as String;
          final idx = msg.indexOf('token=');
          if (idx >= 0) {
            receivedToken = msg.substring(idx + 6);
          }
        }
      } else if (data is String) {
        // sometimes it returns a plain string token
        receivedToken = data;
      }

      // If no structured token found, fallback to searching response for common keys
      receivedToken ??= resp.headers.value('Authorization') ?? resp.headers.value('authorization');

      if (receivedToken != null && receivedToken.isNotEmpty) {
        // store
        await ApiService.prefs.setString('auth_token', receivedToken);
        token.value = receivedToken;
        isAuthenticated.value = true;
        Get.snackbar('Success', 'Logged in successfully',
            snackPosition: SnackPosition.BOTTOM);
        Get.offAllNamed('/customers');
      } else {
        // If there was no token but API responded OK, still allow login if a success flag exists
        final successFlag = (data is Map) &&
            ((data['success'] == true) || (data['Status'] == 1) || (data['status'] == 'ok'));
        if (successFlag) {
          // create a pseudo-token (last-resort) to allow calls
          final pseudo = 'pseudo_token_${DateTime.now().millisecondsSinceEpoch}';
          await ApiService.prefs.setString('auth_token', pseudo);
          token.value = pseudo;
          isAuthenticated.value = true;
          Get.snackbar('Success', 'Logged in (no token provided by API) — continuing with session token',
              snackPosition: SnackPosition.BOTTOM);
          Get.offAllNamed('/customers');
        } else {
          final message = (data is Map && (data['Message'] ?? data['message'] ?? data['msg']) != null)
              ? (data['Message'] ?? data['message'] ?? data['msg']).toString()
              : 'Login failed: no token returned';
          Get.snackbar('Login failed', message, snackPosition: SnackPosition.BOTTOM);
        }
      }
    } on Exception catch (e) {
      Get.snackbar('Network error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await ApiService.prefs.remove('auth_token');
    token.value = '';
    isAuthenticated.value = false;
    Get.offAllNamed('/login');
  }
}
