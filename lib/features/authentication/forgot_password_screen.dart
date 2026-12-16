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
import '../../data/repositories/repository_providers.dart';
import 'auth_provider.dart';
import '../../core/constants/app_constants.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).sendPasswordReset(_email.text);
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Forgot password',
      showBack: true,
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            const Center(child: IconBadge(Icons.lock_reset_rounded, size: 72)),
            const SizedBox(height: 20),
            Text(
              'Reset your password',
              style: context.tt.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the email linked to your account.',
              style: context.tt.bodyMedium?.copyWith(color: context.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            if (_sent) ...[
              InfoBanner(
                ref.watch(isDemoAuthProvider)
                    ? 'Demo mode: no email was sent. With a real account provider, a reset link would be delivered to this address.'
                    : 'If an account exists for this email, a reset link has been sent.',
                title: ref.watch(isDemoAuthProvider)
                    ? 'Demo request recorded'
                    : 'Check your inbox',
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Back to login',
                onPressed: () => context.go(Routes.login),
              ),
            ] else ...[
              AppTextField(
                label: 'Email',
                hint: 'you@example.com',
                icon: Icons.mail_outline_rounded,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                validator: Validators.email,
              ),
              const SizedBox(height: 20),
              if (_error != null) ...[
                InfoBanner(
                  _error!,
                  icon: Icons.error_outline_rounded,
                  color: context.cs.error,
                ),
                const SizedBox(height: 12),
              ],
              PrimaryButton(
                label: 'Send reset link',
                loading: _loading,
                onPressed: _submit,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
