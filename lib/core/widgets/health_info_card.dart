import 'package:material_ui/material_ui.dart';

import '../../data/models/awareness_article.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';
import 'common_widgets.dart';
import 'icons.dart';

class HealthInfoCard extends StatelessWidget {
  const HealthInfoCard({super.key, required this.article, required this.onTap});
  final AwarenessArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          IconBadge(article.category.icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.category.label.toUpperCase(),
                  style: context.tt.bodySmall?.copyWith(
                    color: context.cs.secondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  article.title,
                  style: context.tt.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${article.readMinutes} min read',
                  style: context.tt.bodySmall,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: context.muted),
        ],
      ),
    );
  }
}
