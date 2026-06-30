import 'package:cloud_firestore/cloud_firestore.dart';

enum CaseStatus { pending, aiReview, adminReview, verified, funded, completed, rejected }

class AiAnalysis {
  final double fraudScore;
  final double urgencyScore;
  final double credibilityScore;
  final String summary;
  final List<String> flags;
  final String recommendation;
  final DateTime analyzedAt;

  const AiAnalysis({
    required this.fraudScore,
    required this.urgencyScore,
    required this.credibilityScore,
    required this.summary,
    required this.flags,
    required this.recommendation,
    required this.analyzedAt,
  });

  factory AiAnalysis.fromMap(Map<String, dynamic> map) {
    return AiAnalysis(
      fraudScore: (map['fraudScore'] ?? 0).toDouble(),
      urgencyScore: (map['urgencyScore'] ?? 0).toDouble(),
      credibilityScore: (map['credibilityScore'] ?? 0).toDouble(),
      summary: map['summary'] ?? '',
      flags: List<String>.from(map['flags'] ?? []),
      recommendation: map['recommendation'] ?? '',
      analyzedAt: (map['analyzedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'fraudScore': fraudScore,
    'urgencyScore': urgencyScore,
    'credibilityScore': credibilityScore,
    'summary': summary,
    'flags': flags,
    'recommendation': recommendation,
    'analyzedAt': Timestamp.fromDate(analyzedAt),
  };
}

class CaseModel {
  final String id;
  final String recipientId;
  final String recipientName;
  final String? recipientPhotoUrl;
  final String title;
  final String description;
  final String category;
  final double amountNeeded;
  final double amountReceived;
  final CaseStatus status;
  final List<String> documentUrls;
  final AiAnalysis? aiAnalysis;
  final String? aiGeneratedSummary;
  final String? adminNote;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime? verifiedAt;
  final DateTime? fundedAt;

  const CaseModel({
    required this.id,
    required this.recipientId,
    required this.recipientName,
    this.recipientPhotoUrl,
    required this.title,
    required this.description,
    required this.category,
    required this.amountNeeded,
    this.amountReceived = 0,
    this.status = CaseStatus.pending,
    this.documentUrls = const [],
    this.aiAnalysis,
    this.aiGeneratedSummary,
    this.adminNote,
    this.rejectionReason,
    required this.createdAt,
    this.verifiedAt,
    this.fundedAt,
  });

  double get progressPercent =>
      amountNeeded > 0 ? (amountReceived / amountNeeded).clamp(0.0, 1.0) : 0.0;

  bool get isFullyFunded => amountReceived >= amountNeeded;
  double get remainingAmount => (amountNeeded - amountReceived).clamp(0, double.infinity);

  factory CaseModel.fromMap(Map<String, dynamic> map, String id) {
    return CaseModel(
      id: id,
      recipientId: map['recipientId'] ?? '',
      recipientName: map['recipientName'] ?? '',
      recipientPhotoUrl: map['recipientPhotoUrl'],
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      amountNeeded: (map['amountNeeded'] ?? 0).toDouble(),
      amountReceived: (map['amountReceived'] ?? 0).toDouble(),
      status: CaseStatus.values.firstWhere(
        (s) => s.name == (map['status'] ?? 'pending'),
        orElse: () => CaseStatus.pending,
      ),
      documentUrls: List<String>.from(map['documentUrls'] ?? []),
      aiAnalysis: map['aiAnalysis'] != null
          ? AiAnalysis.fromMap(map['aiAnalysis'])
          : null,
      aiGeneratedSummary: map['aiGeneratedSummary'],
      adminNote: map['adminNote'],
      rejectionReason: map['rejectionReason'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      verifiedAt: (map['verifiedAt'] as Timestamp?)?.toDate(),
      fundedAt: (map['fundedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'recipientId': recipientId,
    'recipientName': recipientName,
    'recipientPhotoUrl': recipientPhotoUrl,
    'title': title,
    'description': description,
    'category': category,
    'amountNeeded': amountNeeded,
    'amountReceived': amountReceived,
    'status': status.name,
    'documentUrls': documentUrls,
    'aiAnalysis': aiAnalysis?.toMap(),
    'aiGeneratedSummary': aiGeneratedSummary,
    'adminNote': adminNote,
    'rejectionReason': rejectionReason,
    'createdAt': Timestamp.fromDate(createdAt),
    'verifiedAt': verifiedAt != null ? Timestamp.fromDate(verifiedAt!) : null,
    'fundedAt': fundedAt != null ? Timestamp.fromDate(fundedAt!) : null,
  };
}
