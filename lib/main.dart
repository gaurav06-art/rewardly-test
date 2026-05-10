import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'services/firebase_service.dart';
import 'state/app_state_instance.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snap = await FirebaseFirestore.instance
          .collection('users').doc(user.uid).get();
      if (snap.exists) {
        final data = snap.data()!;
        final ts = data['lastFreeSpinTime'] as Timestamp?;
        final rewards = await FirebaseService.instance.loadRewards(user.uid);
        final displayName = data['displayName'] as String?;
        final email = data['email'] as String?;
        appState.setFirebaseUser(
          uid: user.uid,
          name: displayName ?? email?.split('@')[0] ?? 'User',
          email: email,
          photoUrl: data['photoURL'] as String?,
          coins: (data['coins'] as num?)?.toInt() ?? 0,
          lastSpinTime: ts?.toDate(),
          rewards: rewards,
        );
      }
    }
  } catch (_) {}
  runApp(const RewardlyApp());
}

class RewardlyApp extends StatelessWidget {
  const RewardlyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Rewardly',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: R.surface,
      colorScheme: const ColorScheme.dark(
        primary: R.magenta,
        secondary: R.darkPink,
        surface: R.surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: R.surface,
        foregroundColor: R.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      useMaterial3: false,
    ),
    home: const SplashScreen(),
  );
}
