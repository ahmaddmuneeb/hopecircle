import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/case_model.dart';
import '../models/donation_model.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  User? get currentUser => _auth.currentUser;
  String? get currentUserId => _auth.currentUser?.uid;

  // ── Auth ──────────────────────────────────────────────────────────

  Future<UserCredential> signUp(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<UserCredential> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Users ─────────────────────────────────────────────────────────

  Future<void> createUser(UserModel user) =>
      _db.collection('users').doc(user.id).set(user.toMap());

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  Stream<UserModel?> userStream(String uid) =>
      _db.collection('users').doc(uid).snapshots().map(
            (doc) => doc.exists ? UserModel.fromMap(doc.data()!, doc.id) : null,
          );

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _db.collection('users').doc(uid).update(data);

  Future<List<UserModel>> getAllUsers() async {
    final snap = await _db.collection('users').orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) => UserModel.fromMap(d.data(), d.id)).toList();
  }

  // ── Cases ─────────────────────────────────────────────────────────

  Future<String> createCase(CaseModel caseModel) async {
    final ref = _db.collection('cases').doc();
    final updated = CaseModel(
      id: ref.id,
      recipientId: caseModel.recipientId,
      recipientName: caseModel.recipientName,
      recipientPhotoUrl: caseModel.recipientPhotoUrl,
      title: caseModel.title,
      description: caseModel.description,
      category: caseModel.category,
      amountNeeded: caseModel.amountNeeded,
      documentUrls: caseModel.documentUrls,
      createdAt: DateTime.now(),
    );
    await ref.set(updated.toMap());
    return ref.id;
  }

  Stream<List<CaseModel>> casesStream({CaseStatus? status, String? recipientId}) {
    Query query = _db.collection('cases').orderBy('createdAt', descending: true);
    if (status != null) query = query.where('status', isEqualTo: status.name);
    if (recipientId != null) query = query.where('recipientId', isEqualTo: recipientId);
    return query.snapshots().map(
          (snap) => snap.docs.map((d) => CaseModel.fromMap(d.data() as Map<String, dynamic>, d.id)).toList(),
        );
  }

  Stream<List<CaseModel>> verifiedCasesStream() {
    return _db
        .collection('cases')
        .where('status', isEqualTo: CaseStatus.verified.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => CaseModel.fromMap(d.data(), d.id))
            .toList());
  }

  Future<CaseModel?> getCase(String caseId) async {
    final doc = await _db.collection('cases').doc(caseId).get();
    if (!doc.exists) return null;
    return CaseModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> updateCase(String caseId, Map<String, dynamic> data) =>
      _db.collection('cases').doc(caseId).update(data);

  // ── Donations ─────────────────────────────────────────────────────

  Future<String> createDonation(DonationModel donation) async {
    final ref = _db.collection('donations').doc();
    await ref.set(donation.toMap());
    await _db.collection('cases').doc(donation.caseId).update({
      'amountReceived': FieldValue.increment(donation.amount),
      'status': CaseStatus.funded.name,
    });
    return ref.id;
  }

  Stream<List<DonationModel>> donorDonationsStream(String donorId) =>
      _db
          .collection('donations')
          .where('donorId', isEqualTo: donorId)
          .orderBy('donatedAt', descending: true)
          .snapshots()
          .map((snap) => snap.docs
              .map((d) => DonationModel.fromMap(d.data(), d.id))
              .toList());

  Stream<List<DonationModel>> recipientDonationsStream(String recipientId) =>
      _db
          .collection('donations')
          .where('recipientId', isEqualTo: recipientId)
          .orderBy('donatedAt', descending: true)
          .snapshots()
          .map((snap) => snap.docs
              .map((d) => DonationModel.fromMap(d.data(), d.id))
              .toList());

  Future<void> updateDonation(String donationId, Map<String, dynamic> data) =>
      _db.collection('donations').doc(donationId).update(data);

  // ── Storage ───────────────────────────────────────────────────────

  Future<String> uploadFile(File file, String folder) async {
    final ext = file.path.split('.').last;
    final fileName = '${_uuid.v4()}.$ext';
    final ref = _storage.ref().child('$folder/$fileName');
    final task = await ref.putFile(file);
    return await task.ref.getDownloadURL();
  }

  Future<List<String>> uploadMultipleFiles(List<File> files, String folder) async {
    final urls = <String>[];
    for (final file in files) {
      urls.add(await uploadFile(file, folder));
    }
    return urls;
  }

  // ── Admin Stats ───────────────────────────────────────────────────

  Future<Map<String, dynamic>> getAdminStats() async {
    final results = await Future.wait([
      _db.collection('cases').get(),
      _db.collection('donations').get(),
      _db.collection('users').get(),
    ]);

    final cases = results[0].docs;
    final donations = results[1].docs;
    final users = results[2].docs;

    double totalDonations = 0;
    for (final d in donations.docs) {
      totalDonations += (d.data()['amount'] ?? 0).toDouble();
    }

    return {
      'totalCases': cases.length,
      'pendingCases': cases.where((c) => c.data()['status'] == 'pending').length,
      'verifiedCases': cases.where((c) => c.data()['status'] == 'verified').length,
      'completedCases': cases.where((c) => c.data()['status'] == 'completed').length,
      'totalDonations': totalDonations,
      'totalDonationCount': donations.length,
      'totalUsers': users.length,
      'totalDonors': users.where((u) => u.data()['role'] == 'donor').length,
      'totalRecipients': users.where((u) => u.data()['role'] == 'recipient').length,
    };
  }
}

extension on QuerySnapshot {
  List<QueryDocumentSnapshot<Map<String, dynamic>>> get docs =>
      this.docs.cast<QueryDocumentSnapshot<Map<String, dynamic>>>();
}
