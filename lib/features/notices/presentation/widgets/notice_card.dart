import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';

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
      NoticeCategory.classes => Icons.video_camera_back_outlined,
      NoticeCategory.general => Icons.notifications_none_rounded,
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
            ? Icons.mark_email_read_rounded
            : Icons.mark_email_unread_rounded,
        label: isUnread ? 'swipe_mark_read'.tr() : 'swipe_mark_unread'.tr(),
        color: theme.colorScheme.primary,
      ),
      secondaryBackground: _SwipeBackground(
        alignment: Alignment.centerRight,
        icon: isUnread
            ? Icons.mark_email_read_rounded
            : Icons.mark_email_unread_rounded,
        label: isUnread ? 'swipe_mark_read'.tr() : 'swipe_mark_unread'.tr(),
        color: theme.colorScheme.primary,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isUnread ? noticeTheme.unreadCardBg : noticeTheme.readCardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnread
                ? noticeTheme.unreadBorder
                : noticeTheme.readBorder,
            width: isUnread ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isUnread
                  ? theme.colorScheme.primary.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: isUnread ? 12 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Left accent stripe for Unread status
              if (isUnread)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                      ),
                    ),
                  ),
                ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  splashColor: theme.colorScheme.primary.withValues(alpha: 0.08),
                  highlightColor: theme.colorScheme.primary.withValues(alpha: 0.04),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      isUnread ? AppSpacing.lg + 2 : AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Icon container
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isUnread
                                    ? theme.colorScheme.primary.withValues(alpha: 0.12)
                                    : noticeTheme.skeletonHighlight,
                                borderRadius: BorderRadius.circular(12),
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
                            // Title & Meta
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (isUnread)
                                        Container(
                                          width: 7,
                                          height: 7,
                                          margin: const EdgeInsets.only(right: 6),
                                          decoration: BoxDecoration(
                                            color: theme.colorScheme.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      Expanded(
                                        child: Text(
                                          notice.localizedTitle(languageCode),
                                          style: theme.textTheme.titleMedium?.copyWith(
                                            fontWeight: isUnread
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            height: 1.25,
                                            color: isUnread
                                                ? theme.textTheme.titleMedium?.color
                                                : noticeTheme.mutedText.withValues(alpha: 0.9),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.access_time_rounded,
                                        size: 13,
                                        color: noticeTheme.mutedText,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        notice.publishedAt,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: noticeTheme.mutedText,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 3,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: noticeTheme.mutedText,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        categoryLabel,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: noticeTheme.mutedText,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            // Badge & Expand Arrow
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (isUnread)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'badge_new'.tr(),
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 10,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: AppSpacing.xs),
                                AnimatedRotation(
                                  turns: isExpanded ? 0.5 : 0.0,
                                  duration: const Duration(milliseconds: 220),
                                  child: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 22,
                                    color: noticeTheme.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        // Expanded Body Section
                        AnimatedCrossFade(
                          firstChild: const SizedBox.shrink(),
                          secondChild: Padding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.md,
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
                                    height: 1.55,
                                    color: theme.textTheme.bodyMedium?.color
                                        ?.withValues(alpha: 0.95),
                                  ),
                                ),
                                if (notice.attachmentUrl != null &&
                                    attachmentLabel != null) ...[
                                  const SizedBox(height: AppSpacing.md),
                                  InkWell(
                                    onTap: onAttachmentTap,
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: theme.colorScheme.primary.withValues(alpha: 0.25),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.attach_file_rounded,
                                            size: 16,
                                            color: theme.colorScheme.primary,
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              attachmentLabel,
                                              style: theme.textTheme.labelMedium?.copyWith(
                                                color: theme.colorScheme.primary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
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
            ],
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
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: AppSpacing.xs + 2),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
