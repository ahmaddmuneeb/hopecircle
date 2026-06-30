import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../data/models/case_model.dart';
import '../../data/models/donation_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/case_provider.dart';
import '../../providers/donation_provider.dart';
import '../shared/widgets/custom_button.dart';

class RecipientHomeScreen extends ConsumerWidget {
  const RecipientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final casesAsync = ref.watch(recipientCasesProvider);
    final donationsAsync = ref.watch(recipientDonationsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            actions: [
              IconButton(
                onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
                icon: const Icon(Icons.logout, color: Colors.white),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Hello, ${user?.fullName.split(' ').first ?? ''}!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'We are here to help you',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  casesAsync.when(
                    data: (cases) {
                      final activeCases = cases.where((c) =>
                          c.status != CaseStatus.rejected &&
                          c.status != CaseStatus.completed).length;
                      final totalReceived = cases.fold<double>(0, (s, c) => s + c.amountReceived);

                      return Row(
                        children: [
                          _StatCard(
                            label: 'Active Cases',
                            value: activeCases.toString(),
                            icon: Icons.folder_open,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 12),
                          _StatCard(
                            label: 'Total Received',
                            value: AppHelpers.formatCurrency(totalReceived),
                            icon: Icons.account_balance_wallet,
                            color: AppColors.success,
                          ),
                        ],
                      );
                    },
                    loading: () => const SizedBox(height: 80),
                    error: (_, __) => const SizedBox(),
                  ),

                  const SizedBox(height: 24),

                  // Pending donations to confirm
                  donationsAsync.when(
                    data: (donations) {
                      final pending = donations.where((d) => d.status == DonationStatus.pending).toList();
                      if (pending.isEmpty) return const SizedBox();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.notification_important,
                                  color: AppColors.warning, size: 20),
                              const SizedBox(width: 8),
                              Text('${pending.length} Pending Confirmation${pending.length > 1 ? 's' : ''}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600, color: AppColors.warning)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...pending.map((d) => _PendingDonationCard(donation: d)),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                    loading: () => const SizedBox(),
                    error: (_, __) => const SizedBox(),
                  ),

                  // My Cases
                  const Text('My Cases',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // Cases list
          casesAsync.when(
            data: (cases) {
              if (cases.isEmpty) {
                return SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          const Icon(Icons.folder_open, size: 64, color: AppColors.textHint),
                          const SizedBox(height: 16),
                          const Text('No cases submitted yet'),
                          const SizedBox(height: 16),
                          PrimaryButton(
                            label: 'Submit a Case',
                            onPressed: () => context.go('/recipient/submit'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _MyCaseCard(caseModel: cases[i]),
                    childCount: cases.length,
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverToBoxAdapter(child: Text('Error: $e')),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/recipient/submit'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Submit Case', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 15)),
                  Text(label,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingDonationCard extends StatelessWidget {
  final DonationModel donation;

  const _PendingDonationCard({required this.donation});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.account_balance_wallet, color: AppColors.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${AppHelpers.formatCurrency(donation.amount)} from ${donation.donorName}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text('Tap to confirm you received this',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.go('/recipient/confirm-receipt/${donation.id}'),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}

class _MyCaseCard extends StatelessWidget {
  final CaseModel caseModel;

  const _MyCaseCard({required this.caseModel});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(caseModel.title,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppHelpers.statusColor(caseModel.status.name).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  AppHelpers.statusLabel(caseModel.status.name),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppHelpers.statusColor(caseModel.status.name),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(caseModel.category,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${AppHelpers.formatCurrency(caseModel.amountReceived)} / ${AppHelpers.formatCurrency(caseModel.amountNeeded)}',
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.primary),
              ),
              const Spacer(),
              Text(AppHelpers.timeAgo(caseModel.createdAt),
                  style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
            ],
          ),
        ],
      ),
    );
  }
}
