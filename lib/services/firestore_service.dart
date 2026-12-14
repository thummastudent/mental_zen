import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/journal_entry.dart';
import '../models/weekly_insight.dart';

class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _userDoc(uid).set({
      'name': name,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
      'reminderTime': '20:00',
    }, SetOptions(merge: true));
  }

  Future<String?> getReminderTime(String uid) async {
    if (uid.isEmpty) return null;
    final doc = await _userDoc(uid).get();
    return doc.data()?['reminderTime'] as String?;
  }

  Future<void> updateReminderTime({
    required String uid,
    required String reminderTime,
  }) async {
    await _userDoc(uid).update({'reminderTime': reminderTime});
  }

  Future<void> saveToken(String uid, String token) async {
    await _userDoc(uid).set({'fcmToken': token}, SetOptions(merge: true));
  }

  Future<void> removeToken(String uid) async {
    await _userDoc(uid).update({'fcmToken': FieldValue.delete()});
  }

  Stream<List<JournalEntry>> streamEntries(String uid) {
    if (uid.isEmpty) return const Stream.empty();
    return _userDoc(uid)
        .collection('entries')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(JournalEntry.fromDoc).toList());
  }

  Stream<JournalEntry?> streamEntry(String uid, String entryId) {
    if (uid.isEmpty || entryId.isEmpty) return const Stream.empty();
    return _userDoc(uid)
        .collection('entries')
        .doc(entryId)
        .snapshots()
        .map((doc) => doc.exists ? JournalEntry.fromDoc(doc) : null);
  }

  Future<void> addEntry({
    required String uid,
    required String text,
    required int mood,
    required List<String> tags,
    String? photoUrl,
  }) async {
    await _userDoc(uid).collection('entries').add({
      'text': text,
      'mood': mood,
      'tags': tags,
      'photoUrl': photoUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateEntry({
    required String uid,
    required String entryId,
    required String text,
    required int mood,
    required List<String> tags,
    String? photoUrl,
  }) async {
    await _userDoc(uid).collection('entries').doc(entryId).update({
      'text': text,
      'mood': mood,
      'tags': tags,
      'photoUrl': photoUrl,
    });
  }

  Future<void> deleteEntry({
    required String uid,
    required String entryId,
  }) async {
    await _userDoc(uid).collection('entries').doc(entryId).delete();
  }

  Stream<List<WeeklyInsight>> streamInsights(String uid) {
    if (uid.isEmpty) return const Stream.empty();
    return _userDoc(uid)
        .collection('insights')
        .orderBy('weekStart', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(WeeklyInsight.fromDoc).toList());
  }

  Future<void> deleteAllUserData(String uid) async {
    final entries = await _userDoc(uid).collection('entries').get();
    final insights = await _userDoc(uid).collection('insights').get();
    final batch = _db.batch();
    for (final doc in entries.docs) {
      batch.delete(doc.reference);
    }
    for (final doc in insights.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_userDoc(uid));
    await batch.commit();
  }
}
