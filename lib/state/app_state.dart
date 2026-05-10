import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/brand.dart';
import '../data/brands_data.dart';
import '../services/firebase_service.dart';

class AppState extends ChangeNotifier {
  int _coins = 250;
  int _totalCoinsEarned = 250;
  int _spinsCount = 0;
  DateTime? _lastSpinTime;
  String _selectedCategory = 'All';
  final List<Reward> _myRewards = [];
  final List<Map<String, dynamic>> _spinHistory = [];
  bool _notificationsEnabled = true;
  int _premiumSpins = 0;
  bool _premiumEverUnlocked = false;
  List<Brand> _premiumSlots = [];
  int _badgeCount = 0;
  String _userName = 'Rewardly User';
  String? _uid;
  String? _userPhotoUrl;
  String _userEmail = '';

  String? get uid => _uid;
  String? get userPhotoUrl => _userPhotoUrl;
  String get userEmail => _userEmail;

  int get coins => _coins;
  int get totalCoinsEarned => _totalCoinsEarned;
  int get spinsCount => _spinsCount;
  DateTime? get lastSpinTime => _lastSpinTime;
  String get selectedCategory => _selectedCategory;
  List<Reward> get myRewards => List.unmodifiable(_myRewards);
  List<Map<String, dynamic>> get spinHistory => List.unmodifiable(_spinHistory);
  bool get notificationsEnabled => _notificationsEnabled;
  bool get premiumOwned => _premiumEverUnlocked;
  bool get premiumEverUnlocked => _premiumEverUnlocked;
  int get premiumSpins => _premiumSpins;
  List<Brand> get premiumSlots => List.unmodifiable(_premiumSlots);
  int get badgeCount => _badgeCount;
  String get userName => _userName;

  bool get canSpin {
    if (_lastSpinTime == null) return true;
    return DateTime.now().difference(_lastSpinTime!).inHours >= 6;
  }

  Duration get timeUntilNextSpin {
    if (canSpin) return Duration.zero;
    final next = _lastSpinTime!.add(const Duration(hours: 6));
    return next.difference(DateTime.now());
  }

  String get formattedTimeUntilSpin {
    final d = timeUntilNextSpin;
    if (d == Duration.zero) return 'Spin Now!';
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  List<Reward> get activeRewards => _myRewards
      .where((r) =>
          r.status == RewardStatus.active &&
          r.expiresAt.isAfter(DateTime.now()))
      .toList();

  List<Reward> get redeemedRewards =>
      _myRewards.where((r) => r.status == RewardStatus.redeemed).toList();

  List<Reward> get expiredRewards => _myRewards
      .where((r) =>
          r.status == RewardStatus.expired ||
          (r.status == RewardStatus.active &&
              r.expiresAt.isBefore(DateTime.now())))
      .toList();

  List<Brand> get filteredBrands {
    if (_selectedCategory == 'All') return kBrands;
    return kBrands.where((b) => b.category == _selectedCategory).toList();
  }

  List<Brand> get nearbyBrands => (kBrands.where((b) => b.isNearby).toList()
    ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm)));

  void setFirebaseUser({
    required String uid,
    String? name,
    String? email,
    String? photoUrl,
    int coins = 850,
    DateTime? lastSpinTime,
    List<Reward>? rewards,
  }) {
    _uid = uid;
    _userPhotoUrl = photoUrl;
    if (name != null) _userName = name;
    if (email != null) _userEmail = email;
    _coins = coins;
    _totalCoinsEarned = coins;
    if (lastSpinTime != null) _lastSpinTime = lastSpinTime;
    if (rewards != null) { _myRewards.clear(); _myRewards.addAll(rewards); }
    notifyListeners();
  }

  void addCoins(int amount) {
    _coins += amount;
    _totalCoinsEarned += amount;
    if (_uid != null) FirebaseService.instance.saveCoins(_uid!, _coins);
    notifyListeners();
  }

  bool spendCoins(int amount) {
    if (_coins < amount) return false;
    _coins -= amount;
    if (_uid != null) FirebaseService.instance.saveCoins(_uid!, _coins);
    notifyListeners();
    return true;
  }

  void recordSpin(int coinsWon, {Reward? reward}) {
    _lastSpinTime = DateTime.now();
    _spinsCount++;
    if (coinsWon > 0) {
      _coins += coinsWon;
      _totalCoinsEarned += coinsWon;
    }
    if (reward != null) {
      _myRewards.insert(0, reward);
      _badgeCount++;
    }
    if (_uid != null) {
      FirebaseService.instance.saveCoins(_uid!, _coins);
      FirebaseService.instance.saveLastSpinTime(_uid!, _lastSpinTime!);
      if (reward != null) FirebaseService.instance.saveReward(_uid!, reward);
    }
    _spinHistory.add({
      'time': _lastSpinTime!.toIso8601String(),
      'coins': coinsWon,
      'reward': reward?.title,
    });
    notifyListeners();
  }

  void addReward(Reward reward) {
    _myRewards.insert(0, reward);
    _badgeCount++;
    if (_uid != null) FirebaseService.instance.saveReward(_uid!, reward);
    notifyListeners();
  }

  void redeemReward(String id) {
    final idx = _myRewards.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    _myRewards[idx] = _myRewards[idx].copyWith(status: RewardStatus.redeemed);
    if (_uid != null) FirebaseService.instance.updateReward(_uid!, _myRewards[idx]);
    notifyListeners();
  }

  void expireOldRewards() {
    final now = DateTime.now();
    bool changed = false;
    for (var i = 0; i < _myRewards.length; i++) {
      final r = _myRewards[i];
      if (r.status == RewardStatus.active && r.expiresAt.isBefore(now)) {
        _myRewards[i] = r.copyWith(status: RewardStatus.expired);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void clearBadge() {
    if (_badgeCount == 0) return;
    _badgeCount = 0;
    notifyListeners();
  }

  void setUserName(String name) {
    _userName = name;
    notifyListeners();
  }

  void setUserEmail(String email) {
    _userEmail = email;
    notifyListeners();
  }

  void toggleNotifications() {
    _notificationsEnabled = !_notificationsEnabled;
    notifyListeners();
  }

  bool _locationGranted = false;
  bool get locationGranted => _locationGranted;
  void setLocationGranted(bool v) { _locationGranted = v; notifyListeners(); }

  int _lifeCoupons = 0;
  int get lifeCoupons => _lifeCoupons;
  void addLifeCoupon() { _lifeCoupons++; notifyListeners(); }

  void reviveRewardFor48h(String id) {
    final idx = _myRewards.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    _myRewards[idx] = _myRewards[idx].copyWith(
        status: RewardStatus.active,
        expiresAt: DateTime.now().add(const Duration(hours: 48)));
    if (_uid != null) FirebaseService.instance.updateReward(_uid!, _myRewards[idx]);
    notifyListeners();
  }

  void unlockPremium() { _premiumEverUnlocked = true; _premiumSpins++; notifyListeners(); }
  void usePremiumSpin() { if (_premiumSpins > 0) { _premiumSpins--; notifyListeners(); } }

  void awardAdCoins() {
    _coins += 50;
    _totalCoinsEarned += 50;
    if (_uid != null) FirebaseService.instance.saveCoins(_uid!, _coins);
    notifyListeners();
  }

  void debugResetSpinTimer() { _lastSpinTime = null; notifyListeners(); }
  void debugAddCoins(int n) { _coins += n; _totalCoinsEarned += n; notifyListeners(); }

  void debugAddExpiredCoupon() {
    _myRewards.insert(0, Reward(
      id: 'debug_${DateTime.now().millisecondsSinceEpoch}',
      brandId: 'zara', brandName: 'Zara',
      title: '20% off at Zara',
      description: 'Debug expired coupon for Life Coupon testing.',
      discountPercent: 20,
      expiresAt: DateTime.now().subtract(const Duration(hours: 1)),
      status: RewardStatus.expired,
    ));
    notifyListeners();
  }

  void debugAddExpiringSoonCoupon() {
    _myRewards.insert(0, Reward(
      id: 'spin_${DateTime.now().millisecondsSinceEpoch}',
      brandId: 'nike', brandName: 'Nike',
      title: '15% off at Nike',
      description: 'Debug coupon expiring soon.',
      discountPercent: 15,
      expiresAt: DateTime.now().add(const Duration(hours: 2)),
      status: RewardStatus.active,
    ));
    notifyListeners();
  }

  void setPremiumSlots(List<Brand> slots) { _premiumSlots = List.from(slots); notifyListeners(); }

  void reviveReward(String id) {
    final idx = _myRewards.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    _myRewards[idx] = Reward(
      id: _myRewards[idx].id, brandId: _myRewards[idx].brandId,
      brandName: _myRewards[idx].brandName, title: _myRewards[idx].title,
      description: _myRewards[idx].description, coinsRequired: _myRewards[idx].coinsRequired,
      discountPercent: _myRewards[idx].discountPercent,
      expiresAt: DateTime.now().add(const Duration(days: 7)),
      status: RewardStatus.active,
    );
    if (_uid != null) FirebaseService.instance.updateReward(_uid!, _myRewards[idx]);
    notifyListeners();
  }

  WheelSegment spinWheel() {
    final idx = Random().nextInt(kFreeSegments.length);
    final seg = kFreeSegments[idx];
    Reward? reward;
    if (seg.rewardKey != null) {
      final pct = seg.rewardKey == 'twenty_pct' ? 20 : 10;
      final brand = kBrands[Random().nextInt(kBrands.length)];
      reward = Reward(
        id: 'spin_${DateTime.now().millisecondsSinceEpoch}',
        brandId: brand.id,
        brandName: brand.name,
        title: '$pct% Off at ${brand.name}',
        description: 'Show this code at checkout to get $pct% off your purchase.',
        discountPercent: pct,
        expiresAt: DateTime.now().add(const Duration(days: 7)),
      );
    }
    recordSpin(seg.coins, reward: reward);
    return seg;
  }
}
