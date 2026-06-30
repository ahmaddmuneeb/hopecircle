import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/donation_model.dart';
import '../data/services/firebase_service.dart';
import '../data/services/api_service.dart';
import 'auth_provider.dart';

final donorDonationsProvider = StreamProvider<List<DonationModel>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(firebaseServiceProvider).donorDonationsStream(user.id);
});

final recipientDonationsProvider = StreamProvider<List<DonationModel>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(firebaseServiceProvider).recipientDonationsStream(user.id);
});

class DonationNotifier extends AsyncNotifier<void> {
  FirebaseService get _firebase => ref.read(firebaseServiceProvider);
  ApiService get _api => ref.read(apiServiceProvider);

  @override
  Future<void> build() async {}

  Future<String> makeDonation({
    required String caseId,
    required String caseTitle,
    required String recipientId,
    required String recipientName,
    required double amount,
    required PaymentMethod paymentMethod,
    required String transactionId,
  }) async {
    state = const AsyncLoading();
    try {
      final donor = ref.read(currentUserProvider).valueOrNull!;

      // Send OTP to recipient
      final otpResult = await _api.sendConfirmationOtp(
        donationId: 'temp',
        recipientPhone: '',
      );

      final donation = DonationModel(
        id: '',
        donorId: donor.id,
        donorName: donor.fullName,
        caseId: caseId,
        caseTitle: caseTitle,
        recipientId: recipientId,
        recipientName: recipientName,
        amount: amount,
        paymentMethod: paymentMethod,
        transactionId: transactionId,
        status: DonationStatus.pending,
        receiptConfirmation: ReceiptConfirmation(
          otpCode: otpResult['otp'] ?? '',
        ),
        donatedAt: DateTime.now(),
      );

      final donationId = await _firebase.createDonation(donation);
      state = const AsyncData(null);
      return donationId;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<bool> confirmReceiptWithOtp({
    required String donationId,
    required String otp,
    required File selfie,
    required String profilePhotoUrl,
  }) async {
    state = const AsyncLoading();
    try {
      // 1. Verify OTP
      final otpResult = await _api.verifyOtp(donationId: donationId, otp: otp);
      if (!(otpResult['verified'] ?? false)) {
        state = const AsyncData(null);
        return false;
      }

      // 2. Upload selfie
      final selfieUrl = await _firebase.uploadFile(selfie, 'confirmations/$donationId');

      // 3. AI face match
      final faceResult = await _api.verifyFaceMatch(
        profilePhotoUrl: profilePhotoUrl,
        selfieFile: selfie,
      );
      final matchScore = (faceResult['match_score'] ?? 0.0).toDouble();
      final faceVerified = matchScore >= 0.7;

      // 4. Update donation
      await _firebase.updateDonation(donationId, {
        'status': DonationStatus.delivered.name,
        'deliveredAt': DateTime.now().toIso8601String(),
        'receiptConfirmation': {
          'otpCode': otp,
          'otpVerified': true,
          'selfieUrl': selfieUrl,
          'faceMatchScore': matchScore,
          'faceVerified': faceVerified,
          'confirmedAt': DateTime.now().toIso8601String(),
        },
      });

      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }
}

final donationNotifierProvider =
    AsyncNotifierProvider<DonationNotifier, void>(DonationNotifier.new);
