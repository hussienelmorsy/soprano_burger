import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/network/api_config.dart';
import '../../home/domain/models/menu_item.dart';
import '../../home/domain/models/offer.dart';

class AdminApiClient {
  AdminApiClient({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;
  String? _token;

  bool get isLoggedIn => _token != null;

  Future<void> login({required String email, required String password}) async {
    final response = await _dio.post<dynamic>(
      '/api/auth/login',
      data: {'email': email, 'password': password},
    );
    final data = _decode(response);
    _token = data['token'] as String?;
  }

  Future<List<MenuItem>> fetchProducts() async {
    final response = await _dio.get<dynamic>(
      '/api/products',
      options: _authOptions(),
    );
    final data = _decode(response);
    return (data['products'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(MenuItem.fromJson)
        .toList()
      ..sort((left, right) => left.sortOrder.compareTo(right.sortOrder));
  }

  Future<List<Offer>> fetchOffers() async {
    final response = await _dio.get<dynamic>(
      '/api/offers',
      options: _authOptions(),
    );
    final data = _decode(response);
    return (data['offers'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(Offer.fromJson)
        .toList()
      ..sort((left, right) => left.sortOrder.compareTo(right.sortOrder));
  }

  Future<void> createProduct(Map<String, dynamic> payload) {
    return _send('POST', '/api/products', payload: payload);
  }

  Future<void> updateProduct(String id, Map<String, dynamic> payload) {
    return _send('PATCH', '/api/products/$id', payload: payload);
  }

  Future<void> deleteProduct(String id) {
    return _send('DELETE', '/api/products/$id');
  }

  Future<void> createOffer(Map<String, dynamic> payload) {
    return _send('POST', '/api/offers', payload: payload);
  }

  Future<void> updateOffer(String id, Map<String, dynamic> payload) {
    return _send('PATCH', '/api/offers/$id', payload: payload);
  }

  Future<void> deleteOffer(String id) {
    return _send('DELETE', '/api/offers/$id');
  }

  Future<void> _send(
    String method,
    String path, {
    Map<String, dynamic>? payload,
  }) async {
    final response = await _dio.request<dynamic>(
      path,
      data: payload,
      options: _authOptions(method: method),
    );
    _decode(response);
  }

  Options _authOptions({String method = 'GET'}) {
    return Options(
      method: method,
      headers: {if (_token != null) 'Authorization': 'Bearer $_token'},
    );
  }

  Map<String, dynamic> _decode(Response<dynamic> response) {
    final data = switch (response.data) {
      final Map<String, dynamic> map => map,
      final String text when text.trim().isNotEmpty =>
        jsonDecode(text) as Map<String, dynamic>,
      _ => <String, dynamic>{},
    };

    if (response.statusCode == null ||
        response.statusCode! < 200 ||
        response.statusCode! >= 300) {
      throw AdminApiException(data['message'] as String? ?? 'Request failed.');
    }

    return data;
  }

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.requestTimeout,
        receiveTimeout: ApiConfig.requestTimeout,
        contentType: Headers.jsonContentType,
        validateStatus: (_) => true,
      ),
    );
  }
}

class AdminApiException implements Exception {
  const AdminApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
