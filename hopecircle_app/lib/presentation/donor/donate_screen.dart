import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/validators.dart';
import '../../data/models/donation_model.dart';
import '../../providers/case_provider.dart';
import '../../providers/donation_provider.dart';
import '../shared/widgets/custom_button.dart';
import '../shared/widgets/custom_text_field.dart';

class DonateScreen extends ConsumerStatefulWidget {
  final String caseId;
  const DonateScreen({super.key, required this.caseId});

  @override
  ConsumerState<DonateScreen> createState() => _DonateScreenState();
}

class _DonateScreenState extends ConsumerState<DonateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _txIdCtrl = TextEditingController();
  PaymentMethod _paymentMethod = PaymentMethod.bankTransfer;
  bool _loading = false;
  int _step = 0; // 0: amount, 1: payment details

  final _quickAmounts = [500, 1000, 2500, 5000, 10000];

  @override
  void dispose() {
    _amountCtrl.dispose();
    _txIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitDonation() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final caseModel = await ref.read(caseDetailProvider(widget.caseId).future);
      if (caseModel == null) throw Exception('Case not found');

      await ref.read(donationNotifierProvider.notifier).makeDonation(
            caseId: widget.caseId,
            caseTitle: caseModel.title,
            recipientId: caseModel.recipientId,
            recipientName: caseModel.recipientName,
            amount: double.parse(_amountCtrl.text),
            paymentMethod: _paymentMethod,
            transactionId: _txIdCtrl.text.trim(),
          );

      if (!mounted) return;
      _showSuccessDialog();
    } catch (e) {
      if (mounted) {
        AppHelpers.showSnackBar(context, 'Donation failed. Please try again.', isError: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: AppColors.success, size: 48),
            ),
            const SizedBox(height: 16),
            const Text('Donation Submitted!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'PKR ${_amountCtrl.text} has been submitted. The recipient will be notified to confirm receipt via OTP and selfie verification.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          PrimaryButton(
            label: 'Go to My Donations',
            onPressed: () {
              Navigator.pop(context);
              context.go('/donor/history');
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final caseAsync = ref.watch(caseDetailProvider(widget.caseId));

    return Scaffold(
      appBar: AppBar(title: const Text('Make a Donation')),
      body: caseAsync.when(
        data: (caseModel) => caseModel == null
            ? const Center(child: Text('Case not found'))
            : Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Case summary card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.favorite, color: AppColors.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(caseModel.title,
                                      style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Text('Needs ${AppHelpers.formatCurrency(caseModel.remainingAmount)} more',
                                      style: const TextStyle(
                                          color: AppColors.textSecondary, fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),
                      const Text('Choose Amount',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),

                      // Quick amount buttons
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _quickAmounts.map((amount) {
                          final selected = _amountCtrl.text == amount.toString();
                          return GestureDetector(
                            onTap: () => setState(() => _amountCtrl.text = amount.toString()),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: selected ? AppColors.primary : AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: selected ? AppColors.primary : AppColors.border),
                              ),
                              child: Text(
                                'PKR $amount',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: selected ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Custom Amount (PKR)',
                        hint: 'e.g. 3000',
                        controller: _amountCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) => Validators.amount(v, min: 100),
                        prefixIcon: const Icon(Icons.currency_rupee),
                      ),

                      const SizedBox(height: 28),
                      const Text('Payment Method',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),

                      ...PaymentMethod.values.map((method) => _PaymentMethodTile(
                            method: method,
                            selected: _paymentMethod == method,
                            onTap: () => setState(() => _paymentMethod = method),
                          )),

                      const SizedBox(height: 20),

                      // Transfer details
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.info_outline, color: AppColors.warning, size: 18),
                                SizedBox(width: 8),
                                Text('Transfer Details',
                                    style: TextStyle(fontWeight: FontWeight.w600)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (_paymentMethod == PaymentMethod.bankTransfer) ...[
                              _DetailRow('Bank', AppStrings.bankName),
                              _DetailRow('Account Title', AppStrings.accountTitle),
                              _DetailRow('Account No.', AppStrings.accountNumber),
                              _DetailRow('IBAN', AppStrings.ibanNumber),
                            ] else if (_paymentMethod == PaymentMethod.easypaisa)
                              _DetailRow('EasyPaisa', AppStrings.easypaisa)
                            else
                              _DetailRow('JazzCash', AppStrings.jazzcash),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Transaction ID / Reference Number',
                        hint: 'Enter transaction ID after transfer',
                        controller: _txIdCtrl,
                        prefixIcon: const Icon(Icons.receipt_outlined),
                        validator: (v) => Validators.required(v, 'Transaction ID'),
                      ),

                      const SizedBox(height: 32),
                      PrimaryButton(
                        label: 'Confirm Donation',
                        onPressed: _submitDonation,
                        isLoading: _loading,
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  String get _label {
    switch (method) {
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer (HBL)';
      case PaymentMethod.easypaisa:
        return 'EasyPaisa';
      case PaymentMethod.jazzcash:
        return 'JazzCash';
    }
  }

  IconData get _icon {
    switch (method) {
      case PaymentMethod.bankTransfer:
        return Icons.account_balance;
      case PaymentMethod.easypaisa:
        return Icons.phone_android;
      case PaymentMethod.jazzcash:
        return Icons.mobile_friendly;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withOpacity(0.05) : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(_icon, color: selected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 12),
            Text(_label, style: TextStyle(
              fontWeight: FontWeight.w500,
              color: selected ? AppColors.primary : AppColors.textPrimary,
            )),
            const Spacer(),
            if (selected) const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
