import 'package:flutter/material.dart';
import 'theme.dart';

import 'screens/home_screen.dart';
import 'screens/spin_screen.dart';
import 'screens/offers_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/rewards_screen.dart';
import 'screens/refer_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  runApp(const RewardlyApp());
}

class RewardlyApp extends StatelessWidget {
  const RewardlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rewardly',
      debugShowCheckedModeBanner: false,

      // 🌙 Global Premium Rewardly Theme
      themeMode: ThemeMode.system,
      theme: RewardlyTheme.darkTheme,
      darkTheme: RewardlyTheme.darkTheme,

      // Navigation
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/spin': (context) => const SpinScreen(),
        '/offers': (context) => const OffersScreen(),
        '/wallet': (context) => const WalletScreen(),
        '/rewards': (context) => const RewardsScreen(),
        '/refer': (context) => const ReferScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
