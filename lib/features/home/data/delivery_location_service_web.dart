// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:html' as html;

import 'package:dio/dio.dart';

import '../../../core/network/api_config.dart';
import '../domain/models/delivery_location.dart';
import 'delivery_location_service_base.dart';

DeliveryLocationService createDeliveryLocationService() {
  return WebDeliveryLocationService();
}

class WebDeliveryLocationService implements DeliveryLocationService {
  WebDeliveryLocationService({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;

  @override
  Future<DeliveryLocation> detect() async {
    final position = await _readBrowserPosition();
    final coordinates = position.coords;

    if (coordinates == null) {
      throw const DeliveryLocationException(
        'The browser did not return valid location coordinates.',
      );
    }

    final latitude = coordinates.latitude?.toDouble();
    final longitude = coordinates.longitude?.toDouble();

    if (latitude == null || longitude == null) {
      throw const DeliveryLocationException(
        'The browser did not return valid location coordinates.',
      );
    }

    return _reverseGeocode(
      latitude: latitude,
      longitude: longitude,
      accuracy: coordinates.accuracy?.toDouble() ?? 0,
    );
  }

  Future<html.Geoposition> _readBrowserPosition() async {
    try {
      return await html.window.navigator.geolocation.getCurrentPosition(
        enableHighAccuracy: true,
        timeout: const Duration(seconds: 12),
        maximumAge: Duration.zero,
      );
    } catch (_) {
      throw const DeliveryLocationException(
        'Location permission was denied or unavailable. Enter the delivery address manually.',
      );
    }
  }

  Future<DeliveryLocation> _reverseGeocode({
    required double latitude,
    required double longitude,
    required double accuracy,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/reverse-geocode',
        queryParameters: {'lat': latitude, 'lng': longitude},
      );
      final data = response.data;

      if (response.statusCode != 200 || data == null) {
        return _coordinatesOnly(latitude, longitude, accuracy);
      }

      return DeliveryLocation.fromJson({...data, 'accuracy': accuracy});
    } catch (_) {
      return _coordinatesOnly(latitude, longitude, accuracy);
    }
  }

  DeliveryLocation _coordinatesOnly(
    double latitude,
    double longitude,
    double accuracy,
  ) {
    return DeliveryLocation(
      latitude: latitude,
      longitude: longitude,
      accuracy: accuracy,
      addressLine: 'Pinned location from browser GPS',
    );
  }

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        validateStatus: (_) => true,
      ),
    );
  }
}
