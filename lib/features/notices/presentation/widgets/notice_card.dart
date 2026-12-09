import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';

/// Displays a single notice card with in-place expansion, non-color unread cues,
/// swipe-to-toggle read state, and optional attachment chip.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.isExpanded,
    required this.onTap,
    required this.onSwipeToggle,
    required this.onAttachmentTap,
  });

  final Notice notice;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback onSwipeToggle;
  final VoidCallback onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final noticeTheme = theme.extension<NoticeThemeExtension>()!;
    final languageCode = context.locale.languageCode;
    final isUnread = !notice.isRead;

    final categoryLabel = switch (notice.category) {
      NoticeCategory.exams => 'category_exams'.tr(),
      NoticeCategory.classes => 'category_classes'.tr(),
      NoticeCategory.general => 'category_general'.tr(),
    };

    final categoryIcon = switch (notice.category) {
      NoticeCategory.exams => Icons.assignment_outlined,
      NoticeCategory.classes => Icons.videocam_outlined,
      NoticeCategory.general => Icons.campaign_outlined,
    };

    final attachmentLabel = notice.localizedAttachmentLabel(languageCode);

    return Dismissible(
      key: ValueKey('dismiss_${notice.id}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (_) async {
        onSwipeToggle();
        return false;
      },
      background: _SwipeBackground(
        alignment: Alignment.centerLeft,
        icon: isUnread
            ? Icons.mark_email_read_outlined
            : Icons.mark_email_unread_outlined,
        label: isUnread ? 'swipe_mark_read'.tr() : 'swipe_mark_unread'.tr(),
        color: theme.colorScheme.primary,
      ),
      secondaryBackground: _SwipeBackground(
        alignment: Alignment.centerRight,
        icon: isUnread
            ? Icons.mark_email_read_outlined
            : Icons.mark_email_unread_outlined,
        label: isUnread ? 'swipe_mark_read'.tr() : 'swipe_mark_unread'.tr(),
        color: theme.colorScheme.primary,
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: isUnread ? 1.0 : 0.72,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            color: isUnread ? noticeTheme.unreadCardBg : noticeTheme.readCardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isUnread
                  ? noticeTheme.unreadBorder
                  : noticeTheme.readBorder,
              width: isUnread ? 1.4 : 1.0,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: isUnread
                                ? theme.colorScheme.primary.withValues(
                                    alpha: 0.14,
                                  )
                                : noticeTheme.skeletonHighlight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            categoryIcon,
                            size: 22,
                            color: isUnread
                                ? theme.colorScheme.primary
                                : noticeTheme.mutedText,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (isUnread) ...[
                                    Container(
                                      width: 8,
                                      height: 8,
                                      margin: const EdgeInsets.only(
                                        right: AppSpacing.xs + 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                  Expanded(
                                    child: Text(
                                      notice.localizedTitle(languageCode),
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: isUnread
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                '${notice.publishedAt} • $categoryLabel',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: noticeTheme.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (isUnread)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: noticeTheme.badgeBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'badge_new'.tr(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: noticeTheme.badgeText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            const SizedBox(height: AppSpacing.xs),
                            Icon(
                              isExpanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              size: 20,
                              color: noticeTheme.mutedText,
                            ),
                          ],
                        ),
                      ],
                    ),
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Padding(
                        padding: const EdgeInsets.only(
                          top: AppSpacing.md,
                          left: 54,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Divider(
                              height: 1,
                              color: isUnread
                                  ? noticeTheme.unreadBorder
                                  : noticeTheme.readBorder,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              notice.localizedBody(languageCode),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.5,
                              ),
                            ),
                            if (notice.attachmentUrl != null &&
                                attachmentLabel != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              ActionChip(
                                avatar: Icon(
                                  Icons.attach_file,
                                  size: 16,
                                  color: theme.colorScheme.primary,
                                ),
                                label: Text(attachmentLabel),
                                onPressed: onAttachmentTap,
                              ),
                            ],
                          ],
                        ),
                      ),
                      crossFadeState: isExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 220),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.icon,
    required this.label,
    required this.color,
  });

  final Alignment alignment;
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
