import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/icons.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/awareness_article.dart';
import 'awareness_providers.dart';

class ArticleScreen extends ConsumerWidget {
  const ArticleScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(articlesProvider);
    return AppPage(
      title: 'Awareness',
      body: AsyncBody<List<AwarenessArticle>>(
        value: articles,
        data: (list) {
          final a = list.where((e) => e.id == id).firstOrNull;
          if (a == null) {
            return const EmptyState(
              icon: Icons.article_outlined,
              title: 'Article not found',
              message: 'This article is unavailable.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Row(
                children: [
                  IconBadge(a.category.icon, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${a.category.label} · ${a.readMinutes} min read',
                      style: context.tt.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(a.title, style: context.tt.headlineSmall),
              const SizedBox(height: 8),
              Text(
                a.summary,
                style: context.tt.bodyLarge?.copyWith(color: context.muted),
              ),
              const SizedBox(height: 18),
              for (final p in a.paragraphs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(p, style: context.tt.bodyLarge),
                ),
              const SectionHeader('Key points'),
              AppCard(
                child: Column(
                  children: [
                    for (final k in a.keyPoints)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 18,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(k, style: context.tt.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const InfoBanner(
                AppConstants.medicalDisclaimer,
                icon: Icons.health_and_safety_outlined,
              ),
            ],
          );
        },
      ),
    );
  }
}
