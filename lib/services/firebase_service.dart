import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/brand.dart';

class FirebaseService {
  FirebaseService._();
  static final instance = FirebaseService._();

  final _auth   = FirebaseAuth.instance;
  final _db     = FirebaseFirestore.instance;
  final _google = GoogleSignIn();

  Future<({String uid, String? name, String? email, String? photoUrl,
      int coins, DateTime? lastSpinTime})?>
      signInWithGoogle() async {
    try {
      final account = await _google.signIn();
      if (account == null) return null;
      final auth = await account.authentication;
      final cred = GoogleAuthProvider.credential(
          accessToken: auth.accessToken, idToken: auth.idToken);
      final uc  = await _auth.signInWithCredential(cred);
      final uid = uc.user!.uid;
      // Use GoogleSignInAccount directly — displayName is always populated by Google.
      final resolvedName = account.displayName ?? account.email.split('@')[0];

      final docRef = _db.collection('users').doc(uid);
      final snap   = await docRef.get();

      if (!snap.exists) {
        await docRef.set({
          'uid': uid,
          'email': uc.user!.email,
          'displayName': resolvedName,
          'photoURL': uc.user!.photoURL,
          'createdAt': FieldValue.serverTimestamp(),
          'coins': 850,
          'lastFreeSpinTime': null,
        });
        return (uid: uid, name: resolvedName, email: uc.user!.email,
                photoUrl: uc.user!.photoURL, coins: 850, lastSpinTime: null);
      } else {
        final data = snap.data()!;
        final ts   = data['lastFreeSpinTime'] as Timestamp?;
        return (
          uid:          uid,
          name:         resolvedName,
          email:        data['email'] as String?,
          photoUrl:     data['photoURL'] as String?,
          coins:        (data['coins'] as num?)?.toInt() ?? 0,
          lastSpinTime: ts?.toDate(),
        );
      }
    } catch (_) { return null; }
  }

  Future<List<Reward>> loadRewards(String uid) async {
    try {
      final snap = await _db
          .collection('users').doc(uid).collection('rewards')
          .orderBy('expiresAt', descending: true)
          .get();
      return snap.docs.map((d) => Reward.fromMap(d.data())).toList();
    } catch (_) { return []; }
  }

  Future<void> saveCoins(String uid, int coins) async {
    try {
      await _db.collection('users').doc(uid).update({'coins': coins});
    } catch (_) {}
  }

  Future<void> saveLastSpinTime(String uid, DateTime time) async {
    try {
      await _db.collection('users').doc(uid)
          .update({'lastFreeSpinTime': Timestamp.fromDate(time)});
    } catch (_) {}
  }

  Future<void> saveReward(String uid, Reward reward) async {
    try {
      await _db.collection('users').doc(uid)
          .collection('rewards').doc(reward.id).set(reward.toMap());
    } catch (_) {}
  }

  Future<void> updateReward(String uid, Reward reward) async {
    try {
      await _db.collection('users').doc(uid)
          .collection('rewards').doc(reward.id).update(reward.toMap());
    } catch (_) {}
  }
}
