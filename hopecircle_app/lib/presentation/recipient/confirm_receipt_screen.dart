import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pinput/pinput.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/donation_provider.dart';
import '../shared/widgets/custom_button.dart';

class ConfirmReceiptScreen extends ConsumerStatefulWidget {
  final String donationId;
  const ConfirmReceiptScreen({super.key, required this.donationId});

  @override
  ConsumerState<ConfirmReceiptScreen> createState() => _ConfirmReceiptScreenState();
}

class _ConfirmReceiptScreenState extends ConsumerState<ConfirmReceiptScreen> {
  String _otp = '';
  File? _selfie;
  bool _loading = false;
  int _step = 0; // 0: OTP, 1: Selfie, 2: Done

  Future<void> _takeSelfie() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 85,
    );
    if (picked != null) setState(() => _selfie = File(picked.path));
  }

  Future<void> _confirmReceipt() async {
    if (_otp.length < 6) {
      AppHelpers.showSnackBar(context, 'Please enter the 6-digit OTP', isError: true);
      return;
    }
    if (_selfie == null) {
      AppHelpers.showSnackBar(context, 'Please take a selfie to confirm', isError: true);
      return;
    }

    setState(() => _loading = true);
    try {
      final user = ref.read(currentUserProvider).valueOrNull!;
      final success = await ref
          .read(donationNotifierProvider.notifier)
          .confirmReceiptWithOtp(
            donationId: widget.donationId,
            otp: _otp,
            selfie: _selfie!,
            profilePhotoUrl: user.profilePhotoUrl ?? '',
          );

      if (!mounted) return;

      if (success) {
        setState(() => _step = 2);
      } else {
        AppHelpers.showSnackBar(context, 'Invalid OTP. Please check and try again.', isError: true);
      }
    } catch (e) {
      if (mounted) {
        AppHelpers.showSnackBar(context, 'Verification failed. Please try again.', isError: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Receipt'),
        automaticallyImplyLeading: _step < 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _step == 2 ? _buildSuccessView() : _buildVerificationView(),
      ),
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.verified, color: AppColors.success, size: 64),
          ),
          const SizedBox(height: 24),
          const Text(
            'Receipt Confirmed!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          const Text(
            'Your receipt has been verified with OTP and face matching. The donor has been notified and the donation is marked as delivered.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 32),
          PrimaryButton(
            label: 'Back to Dashboard',
            onPressed: () => context.go('/recipient'),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationView() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step indicator
          Row(
            children: [
              _StepDot(label: '1', active: _step >= 0, title: 'OTP'),
              Expanded(child: Divider(color: _step >= 1 ? AppColors.primary : AppColors.border)),
              _StepDot(label: '2', active: _step >= 1, title: 'Selfie'),
            ],
          ),

          const SizedBox(height: 32),

          // Step 0: OTP
          const Text(
            'Enter Confirmation Code',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'A 6-digit code was sent to your registered phone number via SMS.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 28),
          Center(
            child: Pinput(
              length: 6,
              onChanged: (v) => setState(() => _otp = v),
              onCompleted: (v) => setState(() {
                _otp = v;
                _step = 1;
              }),
              defaultPinTheme: PinTheme(
                width: 52,
                height: 56,
                textStyle: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
              ),
              focusedPinTheme: PinTheme(
                width: 52,
                height: 56,
                textStyle: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
              ),
            ),
          ),

          const SizedBox(height: 36),

          // Step 1: Selfie
          AnimatedOpacity(
            opacity: _step >= 1 ? 1 : 0.4,
            duration: const Duration(milliseconds: 300),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Take a Selfie',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Our AI will verify your identity by matching your selfie with your profile photo.',
                  style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                ),
                const SizedBox(height: 20),
                Center(
                  child: GestureDetector(
                    onTap: _step >= 1 ? _takeSelfie : null,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _selfie != null ? AppColors.success : AppColors.border,
                          width: 3,
                        ),
                        image: _selfie != null
                            ? DecorationImage(
                                image: FileImage(_selfie!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _selfie == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.camera_alt,
                                  size: 40,
                                  color: _step >= 1 ? AppColors.primary : AppColors.textHint,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap to Take\nSelfie',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _step >= 1 ? AppColors.primary : AppColors.textHint,
                                  ),
                                ),
                              ],
                            )
                          : const Align(
                              alignment: Alignment.bottomRight,
                              child: Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(Icons.check_circle, color: AppColors.success, size: 28),
                              ),
                            ),
                    ),
                  ),
                ),
                if (_selfie != null) ...[
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      onPressed: _takeSelfie,
                      child: const Text('Retake Selfie'),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 40),

          PrimaryButton(
            label: 'Verify & Confirm Receipt',
            onPressed: (_otp.length == 6 && _selfie != null) ? _confirmReceipt : null,
            isLoading: _loading,
            icon: const Icon(Icons.verified_user, color: Colors.white, size: 18),
          ),

          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(Icons.lock, size: 16, color: AppColors.textSecondary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your data is secure. Face matching is done by AI and is only used to confirm this transaction.',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final String label;
  final bool active;
  final String title;

  const _StepDot({required this.label, required this.active, required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.surfaceVariant,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : AppColors.textHint,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(title,
            style: TextStyle(
              fontSize: 11,
              color: active ? AppColors.primary : AppColors.textHint,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            )),
      ],
    );
  }
}
