import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/role_constants.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/common/app_logo.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

class _LoginColors {
  static const Color background = Color(0xFFF8FAFC);
  static const Color primary = Color(0xFF0D47A1);
  static const Color primaryLight = Color(0xFF1565C0);
  static const Color accent = Color(0xFF10B981);
  static const Color field = Color(0xFFF1F5F9);
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color errorBackground = Color(0xFFFEF2F2);
  static const Color error = Color(0xFFB91C1C);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController identifierController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool obscurePassword = true;
  DemoAccount? selectedDemo;

  @override
  void dispose() {
    identifierController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void fillDemo(DemoAccount account) {
    formKey.currentState?.reset();
    identifierController.text = account.identifier;
    passwordController.text = account.password;
    context.read<AuthProvider>().clearError();
    setState(() => selectedDemo = account);
  }

  void onCredentialChanged() {
    context.read<AuthProvider>().clearError();
    if (selectedDemo != null) setState(() => selectedDemo = null);
  }

  Future<void> submit() async {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final success = await auth.login(
      identifierController.text,
      passwordController.text,
    );
    if (!mounted || !success) return;
    navigator.pushNamedAndRemoveUntil(
      AppRoutes.homeFor(auth.user!.role),
      (route) => false,
    );
  }

  InputDecoration inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _LoginColors.textMuted),
      floatingLabelStyle: const TextStyle(
        color: _LoginColors.primary,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Icon(icon, color: _LoginColors.textMuted),
      suffixIcon: suffix,
      filled: true,
      fillColor: _LoginColors.field,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      disabledBorder: border(Colors.transparent),
      focusedBorder: border(_LoginColors.primary, 1.8),
      errorBorder: border(_LoginColors.error),
      focusedErrorBorder: border(_LoginColors.error, 1.8),
    );
  }

  Widget buildErrorBanner(String? message) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _LoginColors.errorBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _LoginColors.error.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 20,
                      color: _LoginColors.error,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        message,
                        style: const TextStyle(
                          color: _LoginColors.error,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget buildFormCard(AuthProvider auth) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - value)),
          child: child,
        ),
      ),
      child: Card(
        elevation: 8,
        margin: EdgeInsets.zero,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        shadowColor: _LoginColors.primary.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Selamat datang',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _LoginColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Masuk dengan akun staf Anda',
                  style: TextStyle(fontSize: 14, color: _LoginColors.textMuted),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: identifierController,
                  enabled: !auth.isLoading,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username],
                  validator: Validators.identifier,
                  onChanged: (_) => onCredentialChanged(),
                  decoration: inputDecoration(
                    label: 'Email atau username',
                    icon: Icons.person_outline,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: passwordController,
                  enabled: !auth.isLoading,
                  obscureText: obscurePassword,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  validator: Validators.password,
                  onChanged: (_) => onCredentialChanged(),
                  onFieldSubmitted: (_) => submit(),
                  decoration: inputDecoration(
                    label: 'Password',
                    icon: Icons.lock_outline,
                    suffix: IconButton(
                      tooltip: obscurePassword
                          ? 'Tampilkan password'
                          : 'Sembunyikan password',
                      onPressed: () =>
                          setState(() => obscurePassword = !obscurePassword),
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: _LoginColors.textMuted,
                      ),
                    ),
                  ),
                ),
                buildErrorBanner(auth.errorMessage),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _LoginColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          _LoginColors.primary.withValues(alpha: 0.6),
                      disabledForegroundColor: Colors.white70,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: auth.isLoading ? null : submit,
                    child: auth.isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Masuk'),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: _LoginColors.textMuted,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Akun staf dibuatkan oleh Manager. Hubungi Manager jika Anda belum memiliki akun.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: _LoginColors.textMuted,
                        ),
                      ),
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

  Widget buildDemoSection(AuthProvider auth) {
    final accounts = AuthService.demoAccounts;
    return Column(
      children: [
        const Row(
          children: [
            Expanded(child: Divider(color: _LoginColors.border)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'AKUN DEMO',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: _LoginColors.textMuted,
                ),
              ),
            ),
            Expanded(child: Divider(color: _LoginColors.border)),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Ketuk peran untuk mengisi akun secara otomatis',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: _LoginColors.textMuted),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (var i = 0; i < accounts.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _DemoRoleTile(
                  account: accounts[i],
                  selected: selectedDemo == accounts[i],
                  enabled: !auth.isLoading,
                  onTap: () => fillDemo(accounts[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final padding = MediaQuery.of(context).padding;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: _LoginColors.background,
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 280 + padding.top,
                child: const _HeaderBackground(),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      padding.top + 28,
                      20,
                      padding.bottom + 24,
                    ),
                    child: Column(
                      children: [
                        const _BrandHeader(),
                        const SizedBox(height: 28),
                        buildFormCard(auth),
                        if (kDebugMode) ...[
                          const SizedBox(height: 24),
                          buildDemoSection(auth),
                        ],
                        const SizedBox(height: 24),
                        const Text(
                          '${AppConstants.appName} v1.0',
                          style: TextStyle(
                            fontSize: 12,
                            color: _LoginColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderBackground extends StatelessWidget {
  const _HeaderBackground();

  Widget circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_LoginColors.primary, _LoginColors.primaryLight],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -40,
            child: circle(180, Colors.white.withValues(alpha: 0.07)),
          ),
          Positioned(
            bottom: -50,
            left: -30,
            child: circle(140, _LoginColors.accent.withValues(alpha: 0.2)),
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const AppLogo(size: 72),
        ),
        const SizedBox(height: 14),
        const Text(
          AppConstants.appName,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: _LoginColors.accent,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Sistem Manajemen Stok & Kasir Terpadu',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Colors.white70),
        ),
      ],
    );
  }
}

class _DemoRoleTile extends StatelessWidget {
  final DemoAccount account;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _DemoRoleTile({
    required this.account,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? _LoginColors.accent.withValues(alpha: 0.08)
                : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? _LoginColors.accent : _LoginColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected
                      ? _LoginColors.accent
                      : _LoginColors.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  selected ? Icons.check_rounded : account.role.icon,
                  size: 22,
                  color: selected ? Colors.white : _LoginColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                account.role.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: enabled
                      ? _LoginColors.textDark
                      : _LoginColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}