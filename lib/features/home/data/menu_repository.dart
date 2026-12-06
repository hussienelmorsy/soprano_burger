import 'package:dio/dio.dart';

import '../../../core/network/api_config.dart';
import '../domain/models/home_content.dart';
import 'soprano_content.dart';

abstract class MenuRepository {
  const MenuRepository();

  Future<HomeContent> loadHomeContent();

  Future<HomeContentLoadResult> loadHomeContentWithStatus() async {
    return HomeContentLoadResult(
      content: await loadHomeContent(),
      source: HomeContentSource.remote,
    );
  }
}

enum HomeContentSource { remote, local, fallback }

class HomeContentLoadResult {
  const HomeContentLoadResult({
    required this.content,
    required this.source,
    this.error,
  });

  final HomeContent content;
  final HomeContentSource source;
  final Object? error;

  bool get isOnline => source == HomeContentSource.remote;
  bool get isFallback => source == HomeContentSource.fallback;
}

class LocalMenuRepository implements MenuRepository {
  const LocalMenuRepository();

  @override
  Future<HomeContent> loadHomeContent() async {
    return SopranoContent.fallbackContent;
  }

  @override
  Future<HomeContentLoadResult> loadHomeContentWithStatus() async {
    return HomeContentLoadResult(
      content: SopranoContent.fallbackContent,
      source: HomeContentSource.local,
    );
  }
}

class ApiMenuRepository extends MenuRepository {
  ApiMenuRepository({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;

  @override
  Future<HomeContent> loadHomeContent() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/public');
      final data = response.data;

      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300 ||
          data == null) {
        throw MenuRepositoryException(
          'Menu service returned ${response.statusCode}.',
        );
      }

      return HomeContent.fromJson(data);
    } on DioException catch (error) {
      throw MenuRepositoryException(_networkMessage(error));
    }
  }

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.requestTimeout,
        receiveTimeout: ApiConfig.requestTimeout,
      ),
    );
  }
}

class ResilientMenuRepository implements MenuRepository {
  const ResilientMenuRepository({
    this.remote = const _DefaultRemoteRepository(),
    this.local = const LocalMenuRepository(),
  });

  final MenuRepository remote;
  final MenuRepository local;

  @override
  Future<HomeContent> loadHomeContent() async {
    return (await loadHomeContentWithStatus()).content;
  }

  @override
  Future<HomeContentLoadResult> loadHomeContentWithStatus() async {
    try {
      return HomeContentLoadResult(
        content: await remote.loadHomeContent(),
        source: HomeContentSource.remote,
      );
    } catch (error) {
      return HomeContentLoadResult(
        content: await local.loadHomeContent(),
        source: HomeContentSource.fallback,
        error: error,
      );
    }
  }
}

class MenuRepositoryException implements Exception {
  const MenuRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _DefaultRemoteRepository extends MenuRepository {
  const _DefaultRemoteRepository();

  @override
  Future<HomeContent> loadHomeContent() {
    return ApiMenuRepository().loadHomeContent();
  }
}

String _networkMessage(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.transformTimeout:
      return 'Connection timed out.';
    case DioExceptionType.connectionError:
    case DioExceptionType.unknown:
      return 'No internet connection or server is unreachable.';
    case DioExceptionType.badResponse:
      return 'Menu service is currently unavailable.';
    case DioExceptionType.cancel:
      return 'Request was cancelled.';
    case DioExceptionType.badCertificate:
      return 'Secure connection failed.';
  }
}
