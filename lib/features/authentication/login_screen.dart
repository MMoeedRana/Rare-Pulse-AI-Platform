import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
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

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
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
      await ref.read(authProvider.notifier).login(_email.text, _password.text);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _useDemo() => setState(() {
    _email.text = SampleData.demoEmail;
    _password.text = SampleData.demoPassword;
    _error = null;
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AppLogo(size: 60),
                ),
                const SizedBox(height: 24),
                Text('Welcome back', style: context.tt.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'Log in to continue to ${AppConstants.appName}.',
                  style: context.tt.bodyLarge?.copyWith(color: context.muted),
                ),
                const SizedBox(height: 28),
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
                  hint: 'Your password',
                  icon: Icons.lock_outline_rounded,
                  controller: _password,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  autofillHints: const [AutofillHints.password],
                  validator: (v) => Validators.required(v, 'Password'),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push(Routes.forgot),
                    child: const Text('Forgot password?'),
                  ),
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
                  label: 'Log in',
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 20),
                if (ref.watch(isDemoAuthProvider)) ...[
                  InfoBanner(
                    '${AppConstants.demoAccountNotice}\nTry ${SampleData.demoEmail} / ${SampleData.demoPassword}',
                    title: 'Demo mode',
                    icon: Icons.science_outlined,
                    color: context.cs.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  SecondaryButton(
                    label: 'Fill demo credentials',
                    icon: Icons.bolt_rounded,
                    onPressed: _useDemo,
                  ),
                ],
                const SizedBox(height: 24),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('New here?', style: context.tt.bodyMedium),
                    TextButton(
                      onPressed: () => context.go(Routes.register),
                      child: const Text('Create account'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
