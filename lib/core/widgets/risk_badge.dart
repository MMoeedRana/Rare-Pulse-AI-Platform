import 'package:material_ui/material_ui.dart';

import '../../data/models/risk_assessment.dart';
import '../theme/risk_style.dart';

class RiskBadge extends StatelessWidget {
  const RiskBadge(this.level, {super.key, this.compact = false});
  final RiskLevel level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = level.color;
    return Semantics(
      label: '${level.label} risk',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 3 : 6,
        ),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '${level.label} risk',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 11.5 : 13,
                  fontWeight: FontWeight.w700,
                  color: Color.alphaBlend(
                    Colors.black.withValues(alpha: 0.28),
                    c,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
