import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/case_model.dart';
import '../data/services/firebase_service.dart';
import '../data/services/api_service.dart';
import 'auth_provider.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final verifiedCasesProvider = StreamProvider<List<CaseModel>>((ref) {
  return ref.watch(firebaseServiceProvider).verifiedCasesStream();
});

final allCasesProvider = StreamProvider.family<List<CaseModel>, CaseStatus?>((ref, status) {
  return ref.watch(firebaseServiceProvider).casesStream(status: status);
});

final recipientCasesProvider = StreamProvider<List<CaseModel>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(firebaseServiceProvider).casesStream(recipientId: user.id);
});

final caseDetailProvider = FutureProvider.family<CaseModel?, String>((ref, caseId) {
  return ref.watch(firebaseServiceProvider).getCase(caseId);
});

class CaseNotifier extends AsyncNotifier<void> {
  FirebaseService get _firebase => ref.read(firebaseServiceProvider);
  ApiService get _api => ref.read(apiServiceProvider);

  @override
  Future<void> build() async {}

  Future<String> submitCase({
    required String title,
    required String description,
    required String category,
    required double amountNeeded,
    required List<File> documents,
    required File? profilePhoto,
  }) async {
    state = const AsyncLoading();
    try {
      final user = ref.read(currentUserProvider).valueOrNull!;

      String? profilePhotoUrl;
      if (profilePhoto != null) {
        profilePhotoUrl = await _firebase.uploadFile(profilePhoto, 'profiles/${user.id}');
      }

      final documentUrls = await _firebase.uploadMultipleFiles(
        documents,
        'cases/${user.id}',
      );

      final newCase = CaseModel(
        id: '',
        recipientId: user.id,
        recipientName: user.fullName,
        recipientPhotoUrl: profilePhotoUrl ?? user.profilePhotoUrl,
        title: title,
        description: description,
        category: category,
        amountNeeded: amountNeeded,
        documentUrls: documentUrls,
        status: CaseStatus.pending,
        createdAt: DateTime.now(),
      );

      final caseId = await _firebase.createCase(newCase);

      // Trigger AI analysis in background
      await _firebase.updateCase(caseId, {'status': CaseStatus.aiReview.name});

      try {
        final aiResult = await _api.analyzeDocuments(
          caseId: caseId,
          documentUrls: documentUrls,
          caseDescription: description,
          category: category,
        );
        await _firebase.updateCase(caseId, {
          'aiAnalysis': aiResult['analysis'],
          'aiGeneratedSummary': aiResult['summary'],
          'status': CaseStatus.adminReview.name,
        });
      } catch (_) {
        // If AI fails, still move to admin review
        await _firebase.updateCase(caseId, {'status': CaseStatus.adminReview.name});
      }

      state = const AsyncData(null);
      return caseId;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> approveCase(String caseId, {String? note}) async {
    await _firebase.updateCase(caseId, {
      'status': CaseStatus.verified.name,
      'adminNote': note,
      'verifiedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> rejectCase(String caseId, String reason) async {
    await _firebase.updateCase(caseId, {
      'status': CaseStatus.rejected.name,
      'rejectionReason': reason,
    });
  }
}

final caseNotifierProvider = AsyncNotifierProvider<CaseNotifier, void>(CaseNotifier.new);
