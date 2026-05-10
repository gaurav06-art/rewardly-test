import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum RewardStatus { active, redeemed, expired }

class Brand {
  const Brand({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.reviewCount,
    this.isNearby = false,
    this.distanceKm = 0.0,
    this.tagline = '',
  });

  final String id;
  final String name;
  final String category;
  final double rating;
  final int reviewCount;
  final bool isNearby;
  final double distanceKm;
  final String tagline;
}

class Reward {
  Reward({
    required this.id,
    required this.brandId,
    required this.brandName,
    required this.title,
    required this.description,
    this.coinsRequired = 0,
    required this.discountPercent,
    required this.expiresAt,
    this.status = RewardStatus.active,
  });

  final String id;
  final String brandId;
  final String brandName;
  final String title;
  final String description;
  final int coinsRequired;
  final int discountPercent;
  final DateTime expiresAt;
  RewardStatus status;

  Duration get timeLeft => expiresAt.difference(DateTime.now());

  Reward copyWith({RewardStatus? status, DateTime? expiresAt}) => Reward(
        id: id, brandId: brandId, brandName: brandName, title: title,
        description: description, coinsRequired: coinsRequired,
        discountPercent: discountPercent,
        expiresAt: expiresAt ?? this.expiresAt,
        status: status ?? this.status,
      );

  Map<String, dynamic> toMap() => {
    'id': id, 'brandId': brandId, 'brandName': brandName,
    'title': title, 'description': description,
    'coinsRequired': coinsRequired, 'discountPercent': discountPercent,
    'expiresAt': Timestamp.fromDate(expiresAt),
    'status': status.name,
  };

  factory Reward.fromMap(Map<String, dynamic> m) => Reward(
    id: m['id'] as String,
    brandId: m['brandId'] as String,
    brandName: m['brandName'] as String,
    title: m['title'] as String,
    description: m['description'] as String,
    coinsRequired: (m['coinsRequired'] as num?)?.toInt() ?? 0,
    discountPercent: (m['discountPercent'] as num?)?.toInt() ?? 0,
    expiresAt: (m['expiresAt'] as Timestamp).toDate(),
    status: RewardStatus.values.firstWhere(
      (s) => s.name == m['status'], orElse: () => RewardStatus.active),
  );
}

class WheelSegment {
  const WheelSegment({
    required this.label,
    required this.color,
    required this.coins,
    this.sublabel = '',
    this.rewardKey,
    this.brandId,
  });

  final String label;
  final String sublabel;
  final Color color;
  final int coins;
  final String? rewardKey;
  final String? brandId;

  bool get isReward => rewardKey != null;
}
