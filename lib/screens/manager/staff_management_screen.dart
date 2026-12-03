import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/role_constants.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/staff_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/common/role_badge.dart';

class StaffManagementScreen extends StatelessWidget {
  const StaffManagementScreen({super.key});

  void _openForm(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: const _StaffFormSheet(),
      ),
    );
  }

  Future<void> _toggle(
    BuildContext context,
    StaffProvider provider,
    String id,
    bool active,
  ) async {
    try {
      await provider.setActive(id, active);
      if (!context.mounted) return;
      showSnack(context, active ? 'Akun diaktifkan' : 'Akun dinonaktifkan');
    } on StaffException catch (error) {
      if (!context.mounted) return;
      showSnack(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final provider = context.watch<StaffProvider>();
    final currentUser = context.watch<AuthProvider>().user;
    final staff = provider.staff;

    Widget content;
    if (provider.isLoading && staff.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.only(top: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (staff.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.only(top: 48),
        child: EmptyStateView(
          icon: Icons.groups_outlined,
          message: 'Belum ada akun staf',
        ),
      );
    } else {
      content = Column(
        children: [
          for (final user in staff)
            Opacity(
              opacity: user.isActive ? 1 : 0.55,
              child: Card(
                elevation: 0,
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: scheme.primaryContainer,
                        child: Text(
                          user.initials,
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '@${user.username} • ${user.email}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                RoleBadge(role: user.role.label),
                                if (!user.isActive) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    'Nonaktif',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.error,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (user.id == currentUser?.id)
                        const Chip(
                          label: Text('Anda'),
                          visualDensity: VisualDensity.compact,
                        )
                      else
                        Switch(
                          value: user.isActive,
                          onChanged: (value) =>
                              _toggle(context, provider, user.id, value),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Tambah Staf'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: RefreshIndicator(
            onRefresh: provider.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: scheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${provider.activeCount} akun aktif. Akun staf dibuat oleh Manager, lalu username dan password dibagikan kepada staf.',
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                content,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StaffFormSheet extends StatefulWidget {
  const _StaffFormSheet();

  @override
  State<_StaffFormSheet> createState() => _StaffFormSheetState();
}

class _StaffFormSheetState extends State<_StaffFormSheet> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9._]+$');

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  UserRole role = UserRole.kasir;
  bool obscurePassword = true;

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    final provider = context.read<StaffProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final user = await provider.create(
        name: nameController.text,
        username: usernameController.text,
        email: emailController.text,
        password: passwordController.text,
        role: role,
      );
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Akun ${user.name} dibuat. Bagikan username dan password kepada staf'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } on StaffException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final submitting = context.watch<StaffProvider>().isSubmitting;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Tambah Akun Staf',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (value) => Validators.requiredText(value, 'Nama'),
                decoration: const InputDecoration(
                  labelText: 'Nama lengkap',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: usernameController,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  final text = (value ?? '').trim();
                  if (text.isEmpty) return 'Username wajib diisi';
                  if (text.length < 3) return 'Username minimal 3 karakter';
                  if (!_usernamePattern.hasMatch(text)) {
                    return 'Hanya huruf, angka, titik, dan garis bawah';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  final text = (value ?? '').trim();
                  if (text.isEmpty) return 'Email wajib diisi';
                  if (!_emailPattern.hasMatch(text)) return 'Format email tidak valid';
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: passwordController,
                obscureText: obscurePassword,
                validator: Validators.password,
                decoration: InputDecoration(
                  labelText: 'Password sementara',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => obscurePassword = !obscurePassword),
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<UserRole>(
                initialValue: role,
                decoration: const InputDecoration(
                  labelText: 'Peran',
                  prefixIcon: Icon(Icons.work_outline),
                ),
                items: [
                  for (final item in const [UserRole.kasir, UserRole.gudang])
                    DropdownMenuItem<UserRole>(
                      value: item,
                      child: Text(item.label),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => role = value);
                },
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: submitting ? null : submit,
                child: submitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : const Text('Buat Akun'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}