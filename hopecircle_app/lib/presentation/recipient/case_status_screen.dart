import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../data/models/case_model.dart';
import '../../providers/case_provider.dart';
import '../shared/widgets/case_card.dart';

class CaseStatusScreen extends ConsumerWidget {
  const CaseStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final casesAsync = ref.watch(recipientCasesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Case Status')),
      body: casesAsync.when(
        data: (cases) {
          if (cases.isEmpty) {
            return const Center(
              child: Text('No cases submitted yet'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: cases.length,
            itemBuilder: (ctx, i) {
              final c = cases[i];
              return _CaseStatusCard(caseModel: c);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _CaseStatusCard extends StatelessWidget {
  final CaseModel caseModel;

  const _CaseStatusCard({required this.caseModel});

  List<_StatusStep> get _steps => [
        _StatusStep('Submitted', CaseStatus.pending, Icons.send),
        _StatusStep('AI Review', CaseStatus.aiReview, Icons.auto_awesome),
        _StatusStep('Admin Review', CaseStatus.adminReview, Icons.admin_panel_settings),
        _StatusStep('Verified', CaseStatus.verified, Icons.verified),
        _StatusStep('Funded', CaseStatus.funded, Icons.monetization_on),
        _StatusStep('Completed', CaseStatus.completed, Icons.check_circle),
      ];

  int get _currentStepIndex {
    if (caseModel.status == CaseStatus.rejected) return -1;
    return _steps.indexWhere((s) => s.status == caseModel.status);
  }

  @override
  Widget build(BuildContext context) {
    final isRejected = caseModel.status == CaseStatus.rejected;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isRejected ? AppColors.error : AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isRejected
                  ? AppColors.error.withOpacity(0.05)
                  : AppColors.primary.withOpacity(0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(caseModel.title,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      Text(caseModel.category,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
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
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isRejected) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.cancel, color: AppColors.error, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Rejection reason: ${caseModel.rejectionReason ?? 'Not specified'}',
                            style: const TextStyle(fontSize: 13, color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Progress steps
                  ..._steps.asMap().entries.map((e) {
                    final idx = e.key;
                    final step = e.value;
                    final isDone = idx < _currentStepIndex;
                    final isCurrent = idx == _currentStepIndex;
                    final isPending = idx > _currentStepIndex;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: isDone
                                  ? AppColors.success
                                  : isCurrent
                                      ? AppColors.primary
                                      : AppColors.surfaceVariant,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isDone ? Icons.check : step.icon,
                              size: 16,
                              color: isPending ? AppColors.textHint : Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            step.label,
                            style: TextStyle(
                              fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
                              color: isPending ? AppColors.textHint : AppColors.textPrimary,
                            ),
                          ),
                          if (isCurrent) ...[
                            const Spacer(),
                            const Text(
                              'In Progress',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                ],

                // AI Analysis
                if (caseModel.aiAnalysis != null) ...[
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text('AI Analysis Summary',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(
                    caseModel.aiAnalysis!.summary,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
                  ),
                ],

                // Admin note
                if (caseModel.adminNote != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.admin_panel_settings,
                            size: 16, color: AppColors.adminBadge),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('Admin note: ${caseModel.adminNote}',
                              style: const TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 8),
                Text(
                  'Submitted ${AppHelpers.timeAgo(caseModel.createdAt)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusStep {
  final String label;
  final CaseStatus status;
  final IconData icon;

  const _StatusStep(this.label, this.status, this.icon);
}
