import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/datasources/sample_data.dart';
import '../../data/repositories/repository_providers.dart';
import 'auth_provider.dart';
import '../../core/constants/app_constants.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String _areaId = SampleData.defaultAreaId;
  bool _accepted = false;
  bool _showTermsError = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final valid = _form.currentState!.validate();
    setState(() => _showTermsError = !_accepted);
    if (!valid || !_accepted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(authProvider.notifier)
          .register(
            name: _name.text,
            email: _email.text,
            password: _password.text,
            areaId: _areaId,
          );
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Create account',
      showBack: true,
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            Text('Join Rare Pulse AI', style: context.tt.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'We collect only what is needed to personalise your experience.',
              style: context.tt.bodyMedium?.copyWith(color: context.muted),
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: 'Full name',
              hint: 'Your name',
              icon: Icons.person_outline_rounded,
              controller: _name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: Validators.name,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Email',
              hint: 'you@example.com',
              icon: Icons.mail_outline_rounded,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Password',
              hint: 'At least 8 characters, letters and numbers',
              icon: Icons.lock_outline_rounded,
              controller: _password,
              isPassword: true,
              textInputAction: TextInputAction.next,
              validator: Validators.password,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Confirm password',
              hint: 'Repeat password',
              icon: Icons.lock_outline_rounded,
              controller: _confirm,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: Validators.confirmPassword(() => _password.text),
            ),
            const SizedBox(height: 16),
            Text('Your area', style: context.tt.titleSmall),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _areaId,
              isExpanded: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.location_on_outlined, size: 20),
              ),
              items: [
                for (final a in SampleData.areas)
                  DropdownMenuItem(
                    value: a.id,
                    child: Text('${a.name}, ${a.city}'),
                  ),
              ],
              onChanged: (v) => setState(() => _areaId = v ?? _areaId),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              value: _accepted,
              onChanged: (v) => setState(() {
                _accepted = v ?? false;
                _showTermsError = false;
              }),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: context.cs.secondary,
              title: Text.rich(
                TextSpan(
                  style: context.tt.bodyMedium,
                  children: [
                    const TextSpan(text: 'I accept the Terms of Use and the '),
                    TextSpan(
                      text: 'Privacy information',
                      style: TextStyle(
                        color: context.cs.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
            ),
            if (_showTermsError)
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 8),
                child: Text(
                  'Please accept to continue',
                  style: context.tt.bodySmall?.copyWith(
                    color: context.cs.error,
                  ),
                ),
              ),
            TextButton(
              onPressed: () => context.push(Routes.privacy),
              style: TextButton.styleFrom(alignment: Alignment.centerLeft),
              child: const Text('Read privacy information'),
            ),
            if (_error != null) ...[
              InfoBanner(
                _error!,
                icon: Icons.error_outline_rounded,
                color: context.cs.error,
              ),
              const SizedBox(height: 12),
            ],
            PrimaryButton(
              label: 'Create account',
              loading: _loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 14),
            if (ref.watch(isDemoAuthProvider)) ...[
              const InfoBanner(
                'Accounts are created in demo mode on this device and are not verified server accounts.',
                icon: Icons.science_outlined,
              ),
              const SizedBox(height: 14),
            ],
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Already registered?', style: context.tt.bodyMedium),
                TextButton(
                  onPressed: () => context.go(Routes.login),
                  child: const Text('Log in'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
