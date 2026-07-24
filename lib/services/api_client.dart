import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saas_user/app/app.locator.dart';

class ApiClient {
  late final Dio dio;
  late String baseUrl;
  String? _accessToken;
  String? _refreshToken;
  Dio? _cleanDio;

  ApiClient() {
    // Dynamically set default base URL based on platform
    if (kIsWeb) {
      baseUrl = 'http://localhost:5000/api';
    } else {
      try {
        if (Platform.isAndroid) {
          baseUrl = 'http://10.0.2.2:5000/api';
        } else {
          baseUrl = 'http://localhost:5000/api';
        }
      } catch (_) {
        baseUrl = 'http://192.168.0.174:5000/api'; // Fallback
      }
    }

    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_accessToken != null) {
          options.headers['Authorization'] = 'Bearer $_accessToken';
        }
        return handler.next(options);
      },
      onError: (DioException error, handler) async {
        if (error.response?.statusCode == 401 && _refreshToken != null) {
          final refreshed = await _attemptTokenRefresh();
          if (refreshed) {
            final requestOptions = error.requestOptions;
            requestOptions.headers['Authorization'] = 'Bearer $_accessToken';
            final opts = Options(
              method: requestOptions.method,
              headers: requestOptions.headers,
              responseType: requestOptions.responseType,
            );
            try {
              final clonedResponse = await dio.request(
                requestOptions.path,
                data: requestOptions.data,
                queryParameters: requestOptions.queryParameters,
                options: opts,
              );
              return handler.resolve(clonedResponse);
            } catch (e) {
              return handler.next(error);
            }
          }
        }
        return handler.next(error);
      },
    ));

    _loadTokens();
  }

  void _loadTokens() {
    final prefs = locator<SharedPreferences>();
    _accessToken = prefs.getString('access_token');
    _refreshToken = prefs.getString('refresh_token');
    final savedBaseUrl = prefs.getString('base_url');
    if (savedBaseUrl != null && savedBaseUrl.isNotEmpty) {
      baseUrl = savedBaseUrl;
      dio.options.baseUrl = baseUrl;
    }
  }

  Future<void> saveTokens(String access, String refresh) async {
    _accessToken = access;
    _refreshToken = refresh;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', access);
    await prefs.setString('refresh_token', refresh);
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }

  Future<void> saveBaseUrl(String url) async {
    baseUrl = url;
    dio.options.baseUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('base_url', url);
  }

  bool get isAuthenticated => _accessToken != null;

  String? get authToken => _accessToken;

  Future<Map<String, dynamic>> get(String path) async {
    try {
      final response = await dio.get(path);
      return _parseResponse(response);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> post(
      String path, Map<String, dynamic> body) async {
    try {
      final response = await dio.post(path, data: body);
      return _parseResponse(response);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> put(
      String path, Map<String, dynamic> body) async {
    try {
      final response = await dio.put(path, data: body);
      return _parseResponse(response);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final response = await dio.delete(path);
      return _parseResponse(response);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<bool> _attemptTokenRefresh() async {
    try {
      // Create a clean Dio instance to avoid interceptor recursion/logging issues
      final refreshDio = Dio(BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ));
      final response = await refreshDio.post(
        '/customer/auth/refresh-token',
        data: {'refreshToken': _refreshToken},
      );

      if (response.statusCode == 200) {
        final decoded = response.data;
        if (decoded is Map<String, dynamic> && decoded['success'] == true) {
          final data = decoded['data'];
          await saveTokens(data['accessToken'], data['refreshToken']);
          return true;
        }
      }
      await clearTokens();
      return false;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> _parseResponse(Response response) {
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data;
    } else if (data is String) {
      return jsonDecode(data);
    } else {
      throw Exception('Invalid response format');
    }
  }

  String _getErrorMessage(DioException error) {
    if (error.response?.data != null) {
      final data = error.response!.data;
      if (data is Map<String, dynamic> && data['message'] != null) {
        return data['message'].toString();
      }
    }
    return error.message ?? 'An error occurred';
  }

  Dio get cleanDio {
    if (_cleanDio == null) {
      _cleanDio = Dio(BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ));
      _cleanDio!.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_accessToken != null) {
            options.headers['Authorization'] = 'Bearer $_accessToken';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401 && _refreshToken != null) {
            final refreshed = await _attemptTokenRefresh();
            if (refreshed) {
              final requestOptions = error.requestOptions;
              requestOptions.headers['Authorization'] = 'Bearer $_accessToken';
              final opts = Options(
                method: requestOptions.method,
                headers: requestOptions.headers,
                responseType: requestOptions.responseType,
              );
              try {
                final clonedResponse = await _cleanDio!.request(
                  requestOptions.path,
                  data: requestOptions.data,
                  queryParameters: requestOptions.queryParameters,
                  options: opts,
                );
                return handler.resolve(clonedResponse);
              } catch (e) {
                return handler.next(error);
              }
            }
          }
          return handler.next(error);
        },
      ));
    }
    _cleanDio!.options.baseUrl = baseUrl;
    return _cleanDio!;
  }
}
