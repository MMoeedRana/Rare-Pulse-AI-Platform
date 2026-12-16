import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/risk_style.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/risk_badge.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/risk_assessment.dart';
import '../../data/repositories/repository_providers.dart';
import 'area_providers.dart';

class HealthMapScreen extends ConsumerStatefulWidget {
  const HealthMapScreen({super.key});

  @override
  ConsumerState<HealthMapScreen> createState() => _HealthMapScreenState();
}

class _HealthMapScreenState extends ConsumerState<HealthMapScreen> {
  final _map = MapController();
  bool _tileFailed = false;
  bool _legendOpen = true;
  bool _locating = false;
  int _tileKey = 0;

  static const _center = LatLng(31.4850, 74.3300);

  void _onTileError() {
    if (_tileFailed) return;
    Future.microtask(() {
      if (mounted) setState(() => _tileFailed = true);
    });
  }

  Future<void> _locate(List<AreaRisk> list) async {
    setState(() => _locating = true);
    final svc = ref.read(locationServiceProvider);
    final area = await svc.nearestArea(list.map((e) => e.area).toList());
    final status = area == null ? await svc.status() : null;
    if (!mounted) return;
    setState(() => _locating = false);
    if (area != null) {
      ref.read(mapSelectionProvider.notifier).select(area.id);
      _map.move(LatLng(area.lat, area.lng), 13);
    } else {
      final msg = status == null
          ? 'No monitored area found near you.'
          : 'Location unavailable (${status.label.toLowerCase()}). Select an area on the map instead.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          action: status?.name == 'deniedForever'
              ? SnackBarAction(
                  label: 'Settings',
                  onPressed: ref.read(locationServiceProvider).openSettings,
                )
              : null,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final risks = ref.watch(areaRisksProvider);
    return Scaffold(
      body: AsyncBody<List<AreaRisk>>(
        value: risks,
        onRetry: () => ref.invalidate(areaRisksProvider),
        data: (list) {
          final selectedId = ref.watch(mapSelectionProvider);
          final selected = list
              .where((a) => a.area.id == selectedId)
              .firstOrNull;
          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: _center,
                  initialZoom: 11.6,
                  minZoom: 8,
                  maxZoom: 18,
                  onTap: (_, _) =>
                      ref.read(mapSelectionProvider.notifier).select(null),
                ),
                children: [
                  TileLayer(
                    key: ValueKey(_tileKey),
                    urlTemplate: AppConstants.osmTileUrl,
                    userAgentPackageName: AppConstants.userAgentPackage,
                    errorTileCallback: (tile, error, stack) => _onTileError(),
                  ),
                  CircleLayer(
                    circles: [
                      for (final r in list)
                        CircleMarker(
                          point: LatLng(r.area.lat, r.area.lng),
                          radius: 1500,
                          useRadiusInMeter: true,
                          color: r.level.color.withValues(alpha: 0.18),
                          borderColor: r.level.color.withValues(alpha: 0.7),
                          borderStrokeWidth: 1.5,
                        ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      for (final r in list)
                        Marker(
                          point: LatLng(r.area.lat, r.area.lng),
                          width: 56,
                          height: 56,
                          child: _AreaMarker(
                            risk: r,
                            selected: r.area.id == selectedId,
                            onTap: () {
                              ref
                                  .read(mapSelectionProvider.notifier)
                                  .select(r.area.id);
                              _map.move(
                                LatLng(r.area.lat, r.area.lng),
                                _map.camera.zoom,
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                  SimpleAttributionLayer.singleLink(
                    text: '© OpenStreetMap contributors',
                  ),
                ],
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TopBar(
                        onLocate: _locating ? null : () => _locate(list),
                        locating: _locating,
                      ),
                      const SizedBox(height: 8),
                      _Legend(
                        open: _legendOpen,
                        onToggle: () =>
                            setState(() => _legendOpen = !_legendOpen),
                      ),
                      if (_tileFailed) ...[
                        const SizedBox(height: 8),
                        _TileBanner(
                          onRetry: () => setState(() {
                            _tileFailed = false;
                            _tileKey++;
                          }),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: ContentWidth(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        28,
                      ),
                      child: selected == null
                          ? const _Hint()
                          : _AreaInfoCard(risk: selected),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AreaMarker extends StatelessWidget {
  const _AreaMarker({
    required this.risk,
    required this.selected,
    required this.onTap,
  });
  final AreaRisk risk;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Semantics(
      button: true,
      label: '${risk.area.name}, ${risk.level.label} risk',
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: selected ? 46 : 38,
          height: selected ? 46 : 38,
          decoration: BoxDecoration(
            color: risk.level.color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: selected ? 4 : 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 6,
              ),
            ],
          ),
          child: Icon(
            risk.level.icon,
            color: Colors.white,
            size: selected ? 22 : 18,
          ),
        ),
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onLocate, required this.locating});
  final VoidCallback? onLocate;
  final bool locating;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Health map', style: context.tt.titleMedium),
              Text(
                'Lahore · sample aggregated data',
                style: context.tt.bodySmall,
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Find my area',
          onPressed: onLocate,
          icon: locating
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location_rounded),
        ),
      ],
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.open, required this.onToggle});
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: AppCard(
      padding: const EdgeInsets.all(10),
      onTap: onToggle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.layers_outlined, size: 16),
              const SizedBox(width: 6),
              Text('Legend', style: context.tt.titleSmall),
              Icon(open ? Icons.expand_less : Icons.expand_more, size: 18),
            ],
          ),
          if (open)
            for (final l in RiskLevel.values.reversed)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: l.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${l.colorName} · ${l.label}',
                      style: context.tt.bodySmall,
                    ),
                  ],
                ),
              ),
        ],
      ),
    ),
  );
}

class _TileBanner extends StatelessWidget {
  const _TileBanner({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    borderColor: context.cs.error.withValues(alpha: 0.5),
    child: Row(
      children: [
        Icon(Icons.wifi_off_rounded, size: 18, color: context.cs.error),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Map tiles could not load. Check your connection.',
            style: context.tt.bodySmall,
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}

class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Icon(Icons.touch_app_outlined, color: context.cs.secondary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Tap an area marker to see its risk level and sample report summary.',
            style: context.tt.bodyMedium,
          ),
        ),
      ],
    ),
  );
}

class _AreaInfoCard extends StatelessWidget {
  const _AreaInfoCard({required this.risk});
  final AreaRisk risk;

  @override
  Widget build(BuildContext context) {
    final a = risk.assessment;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  risk.area.name,
                  style: context.tt.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              RiskBadge(risk.level, compact: true),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${a.currentTotal} sample reports (7 days) · ${Fmt.percent(a.changePercent)} vs baseline\nUpdated ${Fmt.ago(a.updatedAt)}',
            style: context.tt.bodySmall,
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'View area details',
            icon: Icons.insights_rounded,
            onPressed: () => context.push(Routes.area(risk.area.id)),
          ),
        ],
      ),
    );
  }
}
