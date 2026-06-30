import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../data/models/donation_model.dart';
import '../../providers/donation_provider.dart';

class DonationHistoryScreen extends ConsumerWidget {
  const DonationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final donationsAsync = ref.watch(donorDonationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Donation History')),
      body: donationsAsync.when(
        data: (donations) {
          if (donations.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 64, color: AppColors.textHint),
                  SizedBox(height: 16),
                  Text('No donations yet',
                      style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
                  SizedBox(height: 8),
                  Text('Start making a difference today!',
                      style: TextStyle(color: AppColors.textHint)),
                ],
              ),
            );
          }

          final totalDonated = donations.fold<double>(0, (s, d) => s + d.amount);
          final delivered = donations.where((d) => d.status == DonationStatus.delivered).length;

          return Column(
            children: [
              // Summary header
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.donorGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SummaryItem(
                        label: 'Total Donated',
                        value: AppHelpers.formatCurrency(totalDonated),
                      ),
                    ),
                    Container(width: 1, height: 40, color: Colors.white24),
                    Expanded(
                      child: _SummaryItem(
                        label: 'Delivered',
                        value: '$delivered/${donations.length}',
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: donations.length,
                  itemBuilder: (ctx, i) => _DonationTile(donation: donations[i]),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

class _DonationTile extends StatelessWidget {
  final DonationModel donation;

  const _DonationTile({required this.donation});

  Color get _statusColor {
    switch (donation.status) {
      case DonationStatus.delivered:
        return AppColors.success;
      case DonationStatus.confirmed:
        return AppColors.primary;
      case DonationStatus.pending:
        return AppColors.warning;
      case DonationStatus.failed:
        return AppColors.error;
    }
  }

  String get _statusLabel {
    switch (donation.status) {
      case DonationStatus.delivered:
        return 'Delivered';
      case DonationStatus.confirmed:
        return 'Confirmed';
      case DonationStatus.pending:
        return 'Pending';
      case DonationStatus.failed:
        return 'Failed';
    }
  }

  IconData get _statusIcon {
    switch (donation.status) {
      case DonationStatus.delivered:
        return Icons.check_circle;
      case DonationStatus.confirmed:
        return Icons.hourglass_top;
      case DonationStatus.pending:
        return Icons.schedule;
      case DonationStatus.failed:
        return Icons.cancel;
    }
  }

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  donation.caseTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                AppHelpers.formatCurrency(donation.amount),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('To: ${donation.recipientName}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const Spacer(),
              Icon(_statusIcon, color: _statusColor, size: 14),
              const SizedBox(width: 4),
              Text(_statusLabel,
                  style: TextStyle(fontSize: 12, color: _statusColor, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(AppHelpers.formatDateTime(donation.donatedAt),
                  style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
              const Spacer(),
              Text('Ref: ${donation.transactionId}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
            ],
          ),
          if (donation.status == DonationStatus.delivered &&
              donation.receiptConfirmation?.faceMatchScore != null) ...[
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.verified_user, color: AppColors.success, size: 14),
                const SizedBox(width: 6),
                Text(
                  'Face verified (${(donation.receiptConfirmation!.faceMatchScore! * 100).toStringAsFixed(0)}% match)',
                  style: const TextStyle(fontSize: 12, color: AppColors.success),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
