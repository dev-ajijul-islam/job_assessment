import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

/// Categories supported by Notice 101.
enum NoticeCategory {
  exams,
  classes,
  general;

  static NoticeCategory fromString(String value) {
    return switch (value.toLowerCase()) {
      'exams' => NoticeCategory.exams,
      'classes' => NoticeCategory.classes,
      _ => NoticeCategory.general,
    };
  }
}

/// Domain entity representing a school notice.
@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    required bool isRead,
    String? attachmentUrl,
    String? attachmentLabelEn,
    String? attachmentLabelBn,
  }) = _Notice;

  String localizedTitle(String languageCode) =>
      languageCode == 'bn' ? titleBn : titleEn;

  String localizedBody(String languageCode) =>
      languageCode == 'bn' ? bodyBn : bodyEn;

  String? localizedAttachmentLabel(String languageCode) =>
      languageCode == 'bn' ? attachmentLabelBn : attachmentLabelEn;
}
