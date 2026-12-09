import 'package:flutter_test/flutter_test.dart';
import 'package:job_assessment/features/notices/domain/notice.dart';

void main() {
  test('Notice localized helpers return EN or BN strings', () {
    const notice = Notice(
      id: 'n_001',
      category: NoticeCategory.classes,
      titleEn: 'Class rescheduled',
      titleBn: 'ক্লাসের সময় পরিবর্তন',
      bodyEn: 'Tomorrow Math class moves from 4 PM to 5 PM.',
      bodyBn: 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
      publishedAt: '09:45:00',
      isRead: false,
    );

    expect(notice.localizedTitle('en'), 'Class rescheduled');
    expect(notice.localizedTitle('bn'), 'ক্লাসের সময় পরিবর্তন');
    expect(
      notice.localizedBody('en'),
      'Tomorrow Math class moves from 4 PM to 5 PM.',
    );
    expect(
      notice.localizedBody('bn'),
      'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
    );
  });
}
