import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice.dart';

part 'notices_repository.g.dart';

class NoticesLoadException implements Exception {
  const NoticesLoadException([this.message = 'Failed to load notices']);
  final String message;

  @override
  String toString() => 'NoticesLoadException: $message';
}

class NoticeSaveException implements Exception {
  const NoticeSaveException([this.message = 'Failed to save notice state']);
  final String message;

  @override
  String toString() => 'NoticeSaveException: $message';
}

abstract interface class NoticesRepository {
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  Future<void> markAsRead(String id);

  Future<void> markAsUnread(String id);

  Future<int> markAllAsRead();

  Future<void> resetReadState();
}

@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) {
  throw UnimplementedError('noticesRepositoryProvider must be overridden');
}
