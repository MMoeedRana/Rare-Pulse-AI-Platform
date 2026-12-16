import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/common_widgets.dart';
import '../authentication/auth_provider.dart';
import '../health_map/area_providers.dart';
import '../../core/constants/app_constants.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late String _areaId;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final u = ref.read(authProvider)!;
    _name = TextEditingController(text: u.name);
    _phone = TextEditingController(text: u.phone);
    _areaId = u.areaId;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(authProvider.notifier)
          .updateProfile(
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            areaId: _areaId,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile updated')));
      context.pop();
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final areas = ref.watch(areaRisksProvider).value ?? const [];
    return AppPage(
      title: 'Edit profile',
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Center(
              child: CircleAvatar(
                radius: 42,
                backgroundColor: context.cs.primary,
                child: Icon(
                  Icons.person_rounded,
                  size: 44,
                  color: context.cs.onPrimary,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'Profile picture upload is not available yet',
                style: context.tt.bodySmall,
              ),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Full name',
              icon: Icons.person_outline_rounded,
              controller: _name,
              textInputAction: TextInputAction.next,
              validator: Validators.name,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Phone (optional)',
              icon: Icons.phone_outlined,
              controller: _phone,
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
            ),
            const SizedBox(height: 16),
            Text('Preferred area', style: context.tt.titleSmall),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: areas.any((a) => a.area.id == _areaId)
                  ? _areaId
                  : null,
              isExpanded: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.location_on_outlined, size: 20),
              ),
              items: [
                for (final a in areas)
                  DropdownMenuItem(
                    value: a.area.id,
                    child: Text('${a.area.name}, ${a.area.city}'),
                  ),
              ],
              onChanged: (v) => setState(() => _areaId = v ?? _areaId),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              InfoBanner(
                _error!,
                icon: Icons.error_outline_rounded,
                color: context.cs.error,
              ),
              const SizedBox(height: 12),
            ],
            PrimaryButton(
              label: 'Save changes',
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
