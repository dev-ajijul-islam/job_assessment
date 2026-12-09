// ignore_for_file: prefer_initializing_formals

import 'package:dio/dio.dart';

import '../domain/notice.dart';
import '../domain/notices_repository.dart';
import 'mock_notices_api.dart';
import 'notice_dto.dart';

/// Repository implementation backed by Dio and [MockNoticesInterceptor].
class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl({
    required Dio dio,
    required MockNoticesInterceptor mockInterceptor,
  }) : _dio = dio,
       _mockInterceptor = mockInterceptor;

  final Dio _dio;
  final MockNoticesInterceptor _mockInterceptor;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: unreadOnly ? {'filter': 'unread'} : null,
      );
      final data = response.data ?? const {};
      final rawNotices = (data['notices'] as List<dynamic>?) ?? const [];
      return rawNotices
          .map((item) => NoticeDto.fromJson(item as Map<String, dynamic>))
          .map((dto) => dto.toDomain())
          .toList();
    } on DioException catch (e) {
      throw NoticesLoadException(e.message ?? 'Could not load notices');
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('/notices/$id/read');
    } on DioException catch (e) {
      throw NoticeSaveException(e.message ?? 'Could not mark notice as read');
    }
  }

  @override
  Future<void> markAsUnread(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('/notices/$id/unread');
    } on DioException catch (e) {
      throw NoticeSaveException(e.message ?? 'Could not mark notice as unread');
    }
  }

  @override
  Future<int> markAllAsRead() async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/read-all',
      );
      final data = response.data ?? const {};
      return (data['updated'] as num?)?.toInt() ?? 0;
    } on DioException catch (e) {
      throw NoticeSaveException(
        e.message ?? 'Could not mark all notices as read',
      );
    }
  }

  @override
  Future<void> resetReadState() => _mockInterceptor.reset();
}
