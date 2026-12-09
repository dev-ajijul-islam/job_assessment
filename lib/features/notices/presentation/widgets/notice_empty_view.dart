import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Friendly empty state for "No notices yet", "You're all caught up", or empty category.
class NoticeEmptyView extends StatelessWidget {
  const NoticeEmptyView({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.campaign_outlined,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final noticeTheme = theme.extension<NoticeThemeExtension>()!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: noticeTheme.emptyCircleBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 38, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: noticeTheme.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
