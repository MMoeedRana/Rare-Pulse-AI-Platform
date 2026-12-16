import 'package:material_ui/material_ui.dart';

import '../../data/models/symptom.dart';
import '../constants/app_constants.dart';
import '../theme/app_theme.dart';
import 'icons.dart';

class SymptomSelectCard extends StatelessWidget {
  const SymptomSelectCard({
    super.key,
    required this.symptom,
    required this.selected,
    required this.onTap,
  });
  final SymptomType symptom;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cs.secondary;
    return Semantics(
      selected: selected,
      button: true,
      label: symptom.label,
      child: Material(
        color: selected ? c.withValues(alpha: 0.12) : context.cs.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: selected ? c : context.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Row(
              children: [
                Icon(
                  symptom.icon,
                  size: 22,
                  color: selected ? c : context.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    symptom.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.tt.titleSmall,
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded, size: 18, color: c),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
