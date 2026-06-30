import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../providers/case_provider.dart';
import '../shared/widgets/custom_button.dart';

class CaseDetailScreen extends ConsumerWidget {
  final String caseId;
  const CaseDetailScreen({super.key, required this.caseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final caseAsync = ref.watch(caseDetailProvider(caseId));

    return Scaffold(
      body: caseAsync.when(
        data: (caseModel) {
          if (caseModel == null) {
            return const Center(child: Text('Case not found'));
          }
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: caseModel.recipientPhotoUrl != null
                      ? CachedNetworkImage(
                          imageUrl: caseModel.recipientPhotoUrl!,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: AppColors.primary.withOpacity(0.1),
                          child: const Icon(Icons.person, size: 80, color: AppColors.textHint),
                        ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category + Verified badge
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              caseModel.category,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified, color: AppColors.success, size: 14),
                                SizedBox(width: 4),
                                Text('AI Verified',
                                    style: TextStyle(
                                        color: AppColors.success,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Text(
                        caseModel.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'by ${caseModel.recipientName}',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 20),

                      // Progress
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppHelpers.formatCurrency(caseModel.amountReceived),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              const Text('raised',
                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                AppHelpers.formatCurrency(caseModel.amountNeeded),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const Text('goal',
                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearPercentIndicator(
                        percent: caseModel.progressPercent,
                        lineHeight: 10,
                        backgroundColor: AppColors.surfaceVariant,
                        progressColor: AppColors.primary,
                        barRadius: const Radius.circular(5),
                        padding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(caseModel.progressPercent * 100).toStringAsFixed(0)}% funded · PKR ${AppHelpers.formatCurrency(caseModel.remainingAmount)} remaining',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // AI Summary
                      if (caseModel.aiGeneratedSummary != null) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.info.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.info.withOpacity(0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.auto_awesome, color: AppColors.info, size: 16),
                                  SizedBox(width: 6),
                                  Text('AI-Generated Summary',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.info,
                                          fontSize: 13)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                caseModel.aiGeneratedSummary!,
                                style: const TextStyle(
                                    fontSize: 14, color: AppColors.textPrimary, height: 1.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      const Text('Full Description',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(
                        caseModel.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                      ),

                      // AI Score
                      if (caseModel.aiAnalysis != null) ...[
                        const SizedBox(height: 24),
                        const Text('AI Verification Report',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 12),
                        _AiScoreRow(
                          label: 'Credibility Score',
                          score: caseModel.aiAnalysis!.credibilityScore,
                        ),
                        const SizedBox(height: 8),
                        _AiScoreRow(
                          label: 'Urgency Level',
                          score: caseModel.aiAnalysis!.urgencyScore,
                        ),
                        const SizedBox(height: 8),
                        _AiScoreRow(
                          label: 'Low Fraud Risk',
                          score: 1 - caseModel.aiAnalysis!.fraudScore,
                        ),
                      ],

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      bottomNavigationBar: caseAsync.when(
        data: (caseModel) => caseModel != null && !caseModel.isFullyFunded
            ? Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: PrimaryButton(
                  label: 'Donate Now',
                  onPressed: () => context.go('/donor/donate/${caseModel.id}'),
                  icon: const Icon(Icons.favorite, color: Colors.white, size: 18),
                ),
              )
            : const Padding(
                padding: EdgeInsets.all(20),
                child: Text('This case is fully funded!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w600)),
              ),
        loading: () => const SizedBox(height: 80),
        error: (_, __) => const SizedBox(),
      ),
    );
  }
}

class _AiScoreRow extends StatelessWidget {
  final String label;
  final double score;

  const _AiScoreRow({required this.label, required this.score});

  @override
  Widget build(BuildContext context) {
    final color = score >= 0.7
        ? AppColors.success
        : score >= 0.4
            ? AppColors.warning
            : AppColors.error;

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ),
        Expanded(
          flex: 3,
          child: LinearPercentIndicator(
            percent: score.clamp(0.0, 1.0),
            lineHeight: 8,
            backgroundColor: AppColors.surfaceVariant,
            progressColor: color,
            barRadius: const Radius.circular(4),
            padding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(score * 100).toStringAsFixed(0)}%',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }
}
