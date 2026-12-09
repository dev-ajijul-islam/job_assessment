import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/mock_failure_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/notice.dart';
import '../controllers/notices_controller.dart';
import '../widgets/debug_simulation_sheet.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_empty_view.dart';
import '../widgets/notice_error_view.dart';
import '../widgets/notice_skeleton_list.dart';

/// Single-screen Notice 101 board.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(noticesControllerProvider);
    final failureConfig = ref.watch(mockFailureControllerProvider);
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    ref.listen<NoticeUiEvent?>(noticeUiEventProvider, (prev, next) {
      if (next == null) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();

      switch (next) {
        case SaveNoticeFailedEvent(:final noticeId, :final attemptedMarkRead):
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                attemptedMarkRead
                    ? 'error_mark_read'.tr()
                    : 'error_mark_unread'.tr(),
              ),
              action: SnackBarAction(
                label: 'retry'.tr().toUpperCase(),
                onPressed: () {
                  final controller = ref.read(
                    noticesControllerProvider.notifier,
                  );
                  if (attemptedMarkRead) {
                    controller.markAsRead(noticeId);
                  } else {
                    controller.markAsUnread(noticeId);
                  }
                },
              ),
            ),
          );
        case MarkAllReadFailedEvent():
          messenger.showSnackBar(
            SnackBar(
              content: Text('error_mark_all_read'.tr()),
              action: SnackBarAction(
                label: 'retry'.tr().toUpperCase(),
                onPressed: () {
                  ref.read(noticesControllerProvider.notifier).markAllAsRead();
                },
              ),
            ),
          );
        case SwipeToggledEvent(:final noticeId, :final markedRead):
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                markedRead
                    ? 'marked_read_undo'.tr()
                    : 'marked_unread_undo'.tr(),
              ),
              action: SnackBarAction(
                label: 'undo'.tr().toUpperCase(),
                onPressed: () {
                  final controller = ref.read(
                    noticesControllerProvider.notifier,
                  );
                  if (markedRead) {
                    controller.markAsUnread(noticeId);
                  } else {
                    controller.markAsRead(noticeId);
                  }
                },
              ),
            ),
          );
      }

      ref.read(noticeUiEventProvider.notifier).clear();
    });

    final viewState = asyncState.asData?.value;
    final unreadCount = viewState?.unreadCount ?? 0;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'notices_title'.tr(),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (unreadCount > 0) ...[
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$unreadCount',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (viewState != null && unreadCount > 0)
            TextButton(
              onPressed: viewState.isMarkingAll
                  ? null
                  : () => ref
                        .read(noticesControllerProvider.notifier)
                        .markAllAsRead(),
              child: Text(
                'mark_all_read'.tr(),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          IconButton(
            tooltip: 'language_toggle_tooltip'.tr(),
            onPressed: () {
              final nextLocale = context.locale.languageCode == 'en'
                  ? const Locale('bn')
                  : const Locale('en');
              context.setLocale(nextLocale);
            },
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outline),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'language_code'.tr(),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'theme_toggle_tooltip'.tr(),
            onPressed: () {
              ref.read(appThemeModeProvider.notifier).toggle(brightness);
            },
            icon: Icon(
              brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'debug_menu_title'.tr(),
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                builder: (_) => const DebugSimulationSheet(),
              );
            },
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.tune_outlined),
                if (failureConfig.hasArmedFailure)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (viewState != null) _FilterBar(viewState: viewState),
          Expanded(
            child: asyncState.when(
              loading: () => const NoticeSkeletonList(),
              error: (error, stackTrace) => NoticeErrorView(
                onRetry: () =>
                    ref.read(noticesControllerProvider.notifier).refresh(),
              ),
              data: (data) {
                final filtered = data.filteredNotices;
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(noticesControllerProvider.notifier).refresh(),
                  child: filtered.isEmpty
                      ? LayoutBuilder(
                          builder: (context, constraints) =>
                              SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: constraints.maxHeight,
                                  ),
                                  child: _buildEmptyState(data),
                                ),
                              ),
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.sm,
                            AppSpacing.lg,
                            AppSpacing.xxl,
                          ),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final notice = filtered[index];
                            final isExpanded = data.expandedIds.contains(
                              notice.id,
                            );
                            return NoticeCard(
                              notice: notice,
                              isExpanded: isExpanded,
                              onTap: () => ref
                                  .read(noticesControllerProvider.notifier)
                                  .toggleExpand(notice.id),
                              onSwipeToggle: () {
                                final controller = ref.read(
                                  noticesControllerProvider.notifier,
                                );
                                if (notice.isRead) {
                                  controller.markAsUnread(
                                    notice.id,
                                    fromSwipe: true,
                                  );
                                } else {
                                  controller.markAsRead(
                                    notice.id,
                                    fromSwipe: true,
                                  );
                                }
                              },
                              onAttachmentTap: () {
                                final label =
                                    notice.localizedAttachmentLabel(
                                      context.locale.languageCode,
                                    ) ??
                                    notice.attachmentUrl ??
                                    '';
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'attachment_opened'.tr(args: [label]),
                                      ),
                                    ),
                                  );
                              },
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(NoticesViewState data) {
    if (data.notices.isEmpty) {
      return NoticeEmptyView(
        title: 'empty_all_title'.tr(),
        subtitle: 'empty_all_subtitle'.tr(),
      );
    }
    if (data.filter == NoticeFilter.unread) {
      return NoticeEmptyView(
        title: 'empty_unread_title'.tr(),
        subtitle: 'empty_unread_subtitle'.tr(),
        icon: Icons.done_all_rounded,
      );
    }
    return NoticeEmptyView(
      title: 'empty_category_title'.tr(),
      subtitle: 'empty_category_subtitle'.tr(),
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar({required this.viewState});

  final NoticesViewState viewState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(noticesControllerProvider.notifier);
    final unreadCount = viewState.unreadCount;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          FilterChip(
            label: Text('filter_all'.tr()),
            selected:
                viewState.filter == NoticeFilter.all &&
                viewState.selectedCategory == null,
            onSelected: (_) {
              controller.setFilter(NoticeFilter.all);
              if (viewState.selectedCategory != null) {
                controller.setCategory(null);
              }
            },
          ),
          const SizedBox(width: AppSpacing.sm),
          FilterChip(
            label: Text(
              unreadCount > 0
                  ? '${'filter_unread'.tr()} ($unreadCount)'
                  : 'filter_unread'.tr(),
            ),
            selected: viewState.filter == NoticeFilter.unread,
            onSelected: (_) {
              controller.setFilter(
                viewState.filter == NoticeFilter.unread
                    ? NoticeFilter.all
                    : NoticeFilter.unread,
              );
            },
          ),
          const SizedBox(width: AppSpacing.sm),
          FilterChip(
            label: Text('category_exams'.tr()),
            selected: viewState.selectedCategory == NoticeCategory.exams,
            onSelected: (_) => controller.setCategory(NoticeCategory.exams),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilterChip(
            label: Text('category_classes'.tr()),
            selected: viewState.selectedCategory == NoticeCategory.classes,
            onSelected: (_) => controller.setCategory(NoticeCategory.classes),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilterChip(
            label: Text('category_general'.tr()),
            selected: viewState.selectedCategory == NoticeCategory.general,
            onSelected: (_) => controller.setCategory(NoticeCategory.general),
          ),
        ],
      ),
    );
  }
}
