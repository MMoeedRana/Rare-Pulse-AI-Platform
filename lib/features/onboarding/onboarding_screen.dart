import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/services/location_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/repositories/repository_providers.dart';
import '../settings/settings_provider.dart';

class _Page {
  const _Page(this.icon, this.title, this.body);
  final IconData icon;
  final String title;
  final String body;
}

const _pages = [
  _Page(
    Icons.edit_note_rounded,
    'Report how you feel',
    'Select your symptoms, severity and duration. Reporting takes under a minute and needs no exact location.',
  ),
  _Page(
    Icons.map_rounded,
    'Monitor your area',
    'View risk levels by area on an interactive map. Green, amber and red show how activity compares to the usual baseline.',
  ),
  _Page(
    Icons.shield_outlined,
    'Stay informed and prepared',
    'Receive health alerts and learn simple prevention steps. Rare Pulse AI highlights patterns, it never diagnoses.',
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;
  LocationStatus? _locStatus;
  bool _asking = false;

  int get _count => _pages.length + 1; // + privacy/location page
  bool get _isLast => _index == _count - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish(String route) async {
    await ref.read(settingsProvider.notifier).completeOnboarding();
    if (mounted) context.go(route);
  }

  void _next() => _controller.nextPage(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
  );

  Future<void> _requestLocation() async {
    setState(() => _asking = true);
    final s = await ref.read(locationServiceProvider).request();
    if (!mounted) return;
    setState(() {
      _locStatus = s;
      _asking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isLast
                      ? null
                      : () => _controller.animateToPage(
                          _count - 1,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        ),
                  child: Text(_isLast ? '' : 'Skip'),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _index = i),
                  children: [
                    for (final p in _pages)
                      _Slide(icon: p.icon, title: p.title, body: p.body),
                    _PrivacyPage(
                      status: _locStatus,
                      asking: _asking,
                      onAllow: _requestLocation,
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? context.cs.secondary
                            : context.border,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: _isLast
                    ? Column(
                        children: [
                          PrimaryButton(
                            label: 'Create account',
                            onPressed: () => _finish(Routes.register),
                          ),
                          const SizedBox(height: 10),
                          SecondaryButton(
                            label: 'Log in',
                            onPressed: () => _finish(Routes.login),
                          ),
                        ],
                      )
                    : PrimaryButton(label: 'Next', onPressed: _next),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 24),
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            color: context.cs.secondary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 70, color: context.cs.secondary),
        ),
        const SizedBox(height: 36),
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.tt.headlineSmall,
        ),
        const SizedBox(height: 14),
        Text(
          body,
          textAlign: TextAlign.center,
          style: context.tt.bodyLarge?.copyWith(color: context.muted),
        ),
      ],
    ),
  );
}

class _PrivacyPage extends StatelessWidget {
  const _PrivacyPage({
    required this.status,
    required this.asking,
    required this.onAllow,
  });
  final LocationStatus? status;
  final bool asking;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    const bullets = [
      (
        Icons.location_searching_rounded,
        'Approximate area only',
        'Location is used to suggest your nearest area. You can always choose manually.',
      ),
      (
        Icons.lock_outline_rounded,
        'Your reports stay private',
        'Only aggregated area totals are shown. Individual reports are never public.',
      ),
      (
        Icons.tune_rounded,
        'You stay in control',
        'Change location permission any time in Settings.',
      ),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        children: [
          const SizedBox(height: 8),
          const IconBadge(Icons.privacy_tip_outlined, size: 72),
          const SizedBox(height: 20),
          Text(
            'Privacy & location',
            style: context.tt.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          for (final b in bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(b.$1, color: context.cs.secondary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.$2, style: context.tt.titleSmall),
                        Text(b.$3, style: context.tt.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          if (status == null)
            SecondaryButton(
              label: asking ? 'Requesting…' : 'Allow approximate location',
              icon: Icons.my_location_rounded,
              onPressed: asking ? null : onAllow,
            )
          else
            InfoBanner(
              status == LocationStatus.granted
                  ? 'Location allowed. Thank you.'
                  : 'Location: ${status!.label}. You can select your area manually.',
              icon: status == LocationStatus.granted
                  ? Icons.check_circle_outline
                  : Icons.info_outline,
            ),
          const SizedBox(height: 10),
          Text(
            AppConstants.medicalDisclaimer,
            textAlign: TextAlign.center,
            style: context.tt.bodySmall,
          ),
        ],
      ),
    );
  }
}
