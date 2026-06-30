import 'package:cloud_firestore/cloud_firestore.dart';

enum DonationStatus { pending, confirmed, delivered, failed }
enum PaymentMethod { bankTransfer, easypaisa, jazzcash }

class ReceiptConfirmation {
  final String otpCode;
  final bool otpVerified;
  final String? selfieUrl;
  final double? faceMatchScore;
  final bool faceVerified;
  final DateTime? confirmedAt;

  const ReceiptConfirmation({
    required this.otpCode,
    this.otpVerified = false,
    this.selfieUrl,
    this.faceMatchScore,
    this.faceVerified = false,
    this.confirmedAt,
  });

  factory ReceiptConfirmation.fromMap(Map<String, dynamic> map) {
    return ReceiptConfirmation(
      otpCode: map['otpCode'] ?? '',
      otpVerified: map['otpVerified'] ?? false,
      selfieUrl: map['selfieUrl'],
      faceMatchScore: (map['faceMatchScore'] as num?)?.toDouble(),
      faceVerified: map['faceVerified'] ?? false,
      confirmedAt: (map['confirmedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'otpCode': otpCode,
    'otpVerified': otpVerified,
    'selfieUrl': selfieUrl,
    'faceMatchScore': faceMatchScore,
    'faceVerified': faceVerified,
    'confirmedAt': confirmedAt != null ? Timestamp.fromDate(confirmedAt!) : null,
  };
}

class DonationModel {
  final String id;
  final String donorId;
  final String donorName;
  final String caseId;
  final String caseTitle;
  final String recipientId;
  final String recipientName;
  final double amount;
  final PaymentMethod paymentMethod;
  final String transactionId;
  final DonationStatus status;
  final ReceiptConfirmation? receiptConfirmation;
  final DateTime donatedAt;
  final DateTime? deliveredAt;

  const DonationModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.caseId,
    required this.caseTitle,
    required this.recipientId,
    required this.recipientName,
    required this.amount,
    required this.paymentMethod,
    required this.transactionId,
    this.status = DonationStatus.pending,
    this.receiptConfirmation,
    required this.donatedAt,
    this.deliveredAt,
  });

  factory DonationModel.fromMap(Map<String, dynamic> map, String id) {
    return DonationModel(
      id: id,
      donorId: map['donorId'] ?? '',
      donorName: map['donorName'] ?? '',
      caseId: map['caseId'] ?? '',
      caseTitle: map['caseTitle'] ?? '',
      recipientId: map['recipientId'] ?? '',
      recipientName: map['recipientName'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      paymentMethod: PaymentMethod.values.firstWhere(
        (m) => m.name == (map['paymentMethod'] ?? 'bankTransfer'),
        orElse: () => PaymentMethod.bankTransfer,
      ),
      transactionId: map['transactionId'] ?? '',
      status: DonationStatus.values.firstWhere(
        (s) => s.name == (map['status'] ?? 'pending'),
        orElse: () => DonationStatus.pending,
      ),
      receiptConfirmation: map['receiptConfirmation'] != null
          ? ReceiptConfirmation.fromMap(map['receiptConfirmation'])
          : null,
      donatedAt: (map['donatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      deliveredAt: (map['deliveredAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'donorId': donorId,
    'donorName': donorName,
    'caseId': caseId,
    'caseTitle': caseTitle,
    'recipientId': recipientId,
    'recipientName': recipientName,
    'amount': amount,
    'paymentMethod': paymentMethod.name,
    'transactionId': transactionId,
    'status': status.name,
    'receiptConfirmation': receiptConfirmation?.toMap(),
    'donatedAt': Timestamp.fromDate(donatedAt),
    'deliveredAt': deliveredAt != null ? Timestamp.fromDate(deliveredAt!) : null,
  };
}
