// ignore_for_file: prefer_initializing_formals

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/debug/mock_failure_controller.dart';
import '../../../core/storage/shared_preferences_provider.dart';

part 'mock_notices_api.g.dart';

const _readStateKey = 'notice_101_read_state_map';

class MockNoticesInterceptor extends Interceptor {
  MockNoticesInterceptor({
    required SharedPreferences prefs,
    required MockFailureController failureController,
    AssetBundle? assetBundle,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
    this.assetPath = 'assets/mock/notices.json',
  }) : _prefs = prefs,
       _failureController = failureController,
       _assetBundle = assetBundle ?? rootBundle;

  final SharedPreferences _prefs;
  final MockFailureController _failureController;
  final AssetBundle _assetBundle;
  final Duration loadDelay;
  final Duration saveDelay;
  final String assetPath;

  List<Map<String, dynamic>>? _inMemoryNotices;

  Future<List<Map<String, dynamic>>> _ensureLoaded() async {
    if (_inMemoryNotices != null) return _inMemoryNotices!;

    final raw = await _assetBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = (decoded['notices'] as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();

    final savedMap = _readSavedMap();
    for (final notice in list) {
      final id = notice['id'] as String;
      if (savedMap.containsKey(id)) {
        notice['is_read'] = savedMap[id];
      }
    }

    _inMemoryNotices = list;
    return list;
  }

  Map<String, bool> _readSavedMap() {
    final raw = _prefs.getString(_readStateKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value as bool));
  }

  Future<void> _persistReadState(List<Map<String, dynamic>> notices) async {
    final map = <String, bool>{
      for (final notice in notices)
        notice['id'] as String: notice['is_read'] as bool,
    };
    await _prefs.setString(_readStateKey, jsonEncode(map));
  }

  Future<void> reset() async {
    _inMemoryNotices = null;
    await _prefs.remove(_readStateKey);
  }

  Future<bool> _hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path;
    final method = options.method.toUpperCase();

    // Check actual internet connectivity
    final isOnline = await _hasInternetConnection();
    if (!isOnline) {
      return handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'No internet connection',
        ),
      );
    }

    if (method == 'GET' && path == '/notices') {
      await Future<void>.delayed(loadDelay);
      if (_failureController.consumeLoadFailure()) {
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            message: 'Simulated load failure',
          ),
        );
      }

      final notices = await _ensureLoaded();
      final unreadOnly = options.queryParameters['filter'] == 'unread';
      final filtered = unreadOnly
          ? notices.where((n) => n['is_read'] == false).toList()
          : notices;

      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'server_time': DateTime.now().toUtc().toIso8601String(),
            'notices': filtered
                .map((n) => Map<String, dynamic>.from(n))
                .toList(),
          },
        ),
      );
    }

    if (method == 'POST' && path == '/notices/read-all') {
      await Future<void>.delayed(saveDelay);
      if (_failureController.consumeSaveFailure()) {
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: options, statusCode: 500),
            message: 'Simulated mark-all-read failure',
          ),
        );
      }

      final notices = await _ensureLoaded();
      var updatedCount = 0;
      for (final notice in notices) {
        if (notice['is_read'] == false) {
          notice['is_read'] = true;
          updatedCount++;
        }
      }
      await _persistReadState(notices);

      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {'updated': updatedCount},
        ),
      );
    }

    final singleReadMatch = RegExp(r'^/notices/([^/]+)/(read|unread)$')
        .firstMatch(path);
    if (method == 'POST' && singleReadMatch != null) {
      final id = singleReadMatch.group(1)!;
      final markRead = singleReadMatch.group(2) == 'read';

      await Future<void>.delayed(saveDelay);
      if (_failureController.consumeSaveFailure()) {
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: options, statusCode: 500),
            message: 'Simulated save failure',
          ),
        );
      }

      final notices = await _ensureLoaded();
      final index = notices.indexWhere((n) => n['id'] == id);
      if (index == -1) {
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: options, statusCode: 404),
            message: 'Notice not found',
          ),
        );
      }

      notices[index]['is_read'] = markRead;
      await _persistReadState(notices);

      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {'id': id, 'is_read': markRead},
        ),
      );
    }

    handler.next(options);
  }
}

@Riverpod(keepAlive: true)
MockNoticesInterceptor mockNoticesInterceptor(Ref ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final failureController = ref.watch(mockFailureControllerProvider.notifier);
  return MockNoticesInterceptor(
    prefs: prefs,
    failureController: failureController,
  );
}

@Riverpod(keepAlive: true)
Dio noticesDio(Ref ref) {
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'));
  dio.interceptors.add(ref.watch(mockNoticesInterceptorProvider));
  return dio;
}
