import 'dart:async';
import 'dart:io';

import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

Response _errorResponse(String? url, int statusCode, String message) {
  return Response(
    requestOptions: RequestOptions(path: url ?? ''),
    statusCode: statusCode,
    data: {
      'message': message,
      'errors': message,
    },
  );
}

Future network({String? method, String? url, body, context}) async {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 25),
      sendTimeout: const Duration(seconds: 25),
    ),
  );
  SharedPreferences pref = await SharedPreferences.getInstance();
  var token = pref.getString('token');
  var headers = {
    'Authorization': 'Bearer $token',
  };
  Response? response;
  try {
    final options = Options(
      headers: headers,
      responseType: ResponseType.json,
      validateStatus: (status) => true,
    );
    if (method == "GET") {
      response = await dio.get(url!, options: options, data: body);
    } else if (method == "POST") {
      response = await dio.post(url!, options: options, data: body);
    } else if (method == "PUT") {
      response = await dio.put(url!, options: options, data: body);
    } else if (method == "DELETE") {
      response = await dio.delete(url!, options: options, data: body);
    }
    return response ?? _errorResponse(url, 500, 'Permintaan tidak valid.');
  } on DioException catch (e) {
    EasyLoading.dismiss();
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return _errorResponse(url, 408, 'Koneksi timeout, coba lagi beberapa saat.');
    }
    if (e.type == DioExceptionType.connectionError || e.error is SocketException) {
      return _errorResponse(url, 503, 'Tidak ada koneksi internet.');
    }
    return _errorResponse(url, e.response?.statusCode ?? 503, 'Gagal terhubung ke server.');
  } on TimeoutException {
    EasyLoading.dismiss();
    return _errorResponse(url, 408, 'Koneksi timeout, coba lagi beberapa saat.');
  } on SocketException {
    EasyLoading.dismiss();
    return _errorResponse(url, 503, 'Tidak ada koneksi internet.');
  } on HttpException catch (e) {
    EasyLoading.dismiss();
    return _errorResponse(url, 503, e.message);
  } catch (_) {
    EasyLoading.dismiss();
    return _errorResponse(url, 500, 'Terjadi kesalahan jaringan.');
  }
}
