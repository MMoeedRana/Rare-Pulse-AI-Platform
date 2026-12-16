import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_constants.dart';

/// Centres content with a max width so layouts stay tidy on tablets/desktop.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = AppConstants.maxContentWidth,
    this.shrinkHeight = false,
  });
  final Widget child;
  final double maxWidth;

  /// Wrap to the child's height instead of filling (for bottom bars).
  final bool shrinkHeight;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: shrinkHeight ? 1 : null,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Standard scrolling page with app bar, back navigation and safe padding.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    this.children,
    this.body,
    this.actions,
    this.showBack = true,
    this.bottom,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.sm,
      AppSpacing.lg,
      AppSpacing.xl,
    ),
    this.appBarBottom,
  }) : assert(children != null || body != null);

  final String title;
  final List<Widget>? children;
  final Widget? body;
  final List<Widget>? actions;
  final bool showBack;
  final Widget? bottom;
  final EdgeInsets padding;
  final PreferredSizeWidget? appBarBottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        automaticallyImplyLeading: false,
        leading: showBack
            ? IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/home'),
              )
            : null,
        actions: actions,
        bottom: appBarBottom,
      ),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: body ?? ListView(padding: padding, children: children!),
        ),
      ),
      bottomNavigationBar: bottom == null
          ? null
          : SafeArea(
              child: ContentWidth(
                shrinkHeight: true,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: bottom,
                ),
              ),
            ),
    );
  }
}
