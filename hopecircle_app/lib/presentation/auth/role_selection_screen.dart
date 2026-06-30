import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../shared/widgets/custom_button.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  final String uid;
  const RoleSelectionScreen({super.key, required this.uid});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  UserRole? _selectedRole;
  bool _loading = false;

  final _roles = [
    _RoleOption(
      role: UserRole.donor,
      title: 'Donor',
      subtitle: 'I want to donate and help those in need',
      icon: Icons.volunteer_activism,
      gradient: AppColors.donorGradient,
    ),
    _RoleOption(
      role: UserRole.recipient,
      title: 'Recipient',
      subtitle: 'I need financial assistance for my case',
      icon: Icons.pan_tool,
      gradient: AppColors.primaryGradient,
    ),
  ];

  Future<void> _proceed() async {
    if (_selectedRole == null) return;
    setState(() => _loading = true);
    await ref.read(authNotifierProvider.notifier).setRole(widget.uid, _selectedRole!);
    if (!mounted) return;
    switch (_selectedRole!) {
      case UserRole.donor:
        context.go('/donor');
      case UserRole.recipient:
        context.go('/recipient');
      case UserRole.admin:
        context.go('/admin');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text('Select Your Role', style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 8),
              Text(
                'Choose how you want to participate in HopeCircle',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 40),
              ...List.generate(_roles.length, (i) {
                final option = _roles[i];
                final selected = _selectedRole == option.role;
                return GestureDetector(
                  onTap: () => setState(() => _selectedRole = option.role),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: selected ? option.gradient : null,
                      color: selected ? null : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? Colors.transparent : AppColors.border,
                        width: 1.5,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              )
                            ]
                          : [],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.white.withOpacity(0.2)
                                : AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            option.icon,
                            color: selected ? Colors.white : AppColors.primary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                option.title,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: selected ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                option.subtitle,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: selected
                                      ? Colors.white.withOpacity(0.85)
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (selected)
                          const Icon(Icons.check_circle, color: Colors.white, size: 24),
                      ],
                    ),
                  ),
                );
              }),
              const Spacer(),
              PrimaryButton(
                label: 'Continue',
                onPressed: _selectedRole != null ? _proceed : null,
                isLoading: _loading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleOption {
  final UserRole role;
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;

  const _RoleOption({
    required this.role,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
  });
}
