import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../data/models/case_model.dart';
import '../../providers/case_provider.dart';

class CaseManagementScreen extends ConsumerStatefulWidget {
  const CaseManagementScreen({super.key});

  @override
  ConsumerState<CaseManagementScreen> createState() => _CaseManagementScreenState();
}

class _CaseManagementScreenState extends ConsumerState<CaseManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Case Management'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Pending AI'),
            Tab(text: 'Admin Review'),
            Tab(text: 'Verified'),
            Tab(text: 'All'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _CaseList(status: CaseStatus.aiReview),
          _CaseList(status: CaseStatus.adminReview),
          _CaseList(status: CaseStatus.verified),
          _CaseList(status: null),
        ],
      ),
    );
  }
}

class _CaseList extends ConsumerWidget {
  final CaseStatus? status;

  const _CaseList({this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final casesAsync = ref.watch(allCasesProvider(status));

    return casesAsync.when(
      data: (cases) {
        if (cases.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.inbox, size: 56, color: AppColors.textHint),
                SizedBox(height: 12),
                Text('No cases in this category',
                    style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: cases.length,
          itemBuilder: (ctx, i) => _AdminCaseCard(caseModel: cases[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _AdminCaseCard extends ConsumerWidget {
  final CaseModel caseModel;

  const _AdminCaseCard({required this.caseModel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool canReview = caseModel.status == CaseStatus.adminReview ||
        caseModel.status == CaseStatus.pending;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(caseModel.title,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      Text('${caseModel.recipientName} · ${caseModel.category}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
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

          // AI Report
          if (caseModel.aiAnalysis != null) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: AppColors.info, size: 14),
                      SizedBox(width: 6),
                      Text('AI Analysis',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: AppColors.info)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(caseModel.aiAnalysis!.summary,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _ScoreBadge(
                          label: 'Credibility',
                          score: caseModel.aiAnalysis!.credibilityScore),
                      const SizedBox(width: 8),
                      _ScoreBadge(
                          label: 'Urgency',
                          score: caseModel.aiAnalysis!.urgencyScore),
                      const SizedBox(width: 8),
                      _ScoreBadge(
                          label: 'Fraud Risk',
                          score: 1 - caseModel.aiAnalysis!.fraudScore,
                          inverted: true),
                    ],
                  ),
                  if (caseModel.aiAnalysis!.flags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.flag, size: 14, color: AppColors.warning),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Flags: ${caseModel.aiAnalysis!.flags.join(', ')}',
                            style: const TextStyle(fontSize: 11, color: AppColors.warning),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],

          // Description
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Text(
              caseModel.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
            ),
          ),

          // Footer
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Row(
              children: [
                Text('PKR ${caseModel.amountNeeded.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
                const Spacer(),
                Text(AppHelpers.timeAgo(caseModel.createdAt),
                    style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
              ],
            ),
          ),

          // Action Buttons
          if (canReview) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showRejectDialog(context, ref),
                      icon: const Icon(Icons.cancel, size: 16),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        minimumSize: const Size(0, 40),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _approve(context, ref),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    await ref.read(caseNotifierProvider.notifier).approveCase(caseModel.id);
    if (context.mounted) {
      AppHelpers.showSnackBar(context, 'Case approved and published', isSuccess: true);
    }
  }

  void _showRejectDialog(BuildContext context, WidgetRef ref) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reject Case'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please provide a reason for rejection:'),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'e.g. Documents not sufficient...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref
                  .read(caseNotifierProvider.notifier)
                  .rejectCase(caseModel.id, reasonCtrl.text.trim());
              if (context.mounted) {
                AppHelpers.showSnackBar(context, 'Case rejected', isError: true);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  final String label;
  final double score;
  final bool inverted;

  const _ScoreBadge({required this.label, required this.score, this.inverted = false});

  Color get _color {
    final s = inverted ? score : score;
    if (s >= 0.7) return AppColors.success;
    if (s >= 0.4) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label: ${(score * 100).toStringAsFixed(0)}%',
        style: TextStyle(fontSize: 10, color: _color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
