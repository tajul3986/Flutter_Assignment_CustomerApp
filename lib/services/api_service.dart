import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseLink = "https://www.pqstec.com/InvoiceApps/Values/";
  static const String imageBaseLink = "https://www.pqstec.com/InvoiceApps/";
  static late Dio dio;
  static late SharedPreferences prefs;

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    
    dio = Dio(BaseOptions(
      baseUrl: baseLink,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
      headers: {'Accept': 'application/json'},
    ));

    // Here is Interceptor
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = prefs.getString('auth_token');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (err, handler) {
        handler.next(err);
      },
    ));
  }

  static Future<Response> get(String path, {Map<String, dynamic>? query}) async {
    return await dio.get(path, queryParameters: query);
  }

  static Future<Response> post(String path, {Map<String, dynamic>? data, Map<String, dynamic>? query}) async {
    return await dio.post(path, data: data, queryParameters: query);
  }
}
