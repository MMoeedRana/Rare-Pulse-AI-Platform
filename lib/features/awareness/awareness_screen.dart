import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/health_info_card.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/awareness_article.dart';
import 'awareness_providers.dart';

class AwarenessScreen extends ConsumerStatefulWidget {
  const AwarenessScreen({super.key});

  @override
  ConsumerState<AwarenessScreen> createState() => _AwarenessScreenState();
}

class _AwarenessScreenState extends ConsumerState<AwarenessScreen> {
  String _query = '';
  AwarenessCategory? _category;

  @override
  Widget build(BuildContext context) {
    final articles = ref.watch(articlesProvider);
    return AppPage(
      title: 'Health awareness',
      body: AsyncBody<List<AwarenessArticle>>(
        value: articles,
        onRetry: () => ref.invalidate(articlesProvider),
        data: (all) {
          final q = _query.trim().toLowerCase();
          final list = all
              .where(
                (a) =>
                    (_category == null || a.category == _category) &&
                    (q.isEmpty ||
                        a.title.toLowerCase().contains(q) ||
                        a.summary.toLowerCase().contains(q) ||
                        a.category.label.toLowerCase().contains(q)),
              )
              .toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search prevention topics',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    for (final c in AwarenessCategory.values) ...[
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(c.label),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No articles found',
                    message: 'Try another search or category.',
                  ),
                )
              else
                for (final a in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: HealthInfoCard(
                      article: a,
                      onTap: () => context.push(Routes.article(a.id)),
                    ),
                  ),
              const SizedBox(height: 8),
              const InfoBanner(
                'Educational content only. It does not diagnose or treat any condition.',
                icon: Icons.health_and_safety_outlined,
              ),
            ],
          );
        },
      ),
    );
  }
}
